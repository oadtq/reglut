// x86 (SSE4.1 / AVX2 / AVX-VNNI) port of src/reglut_neon.cpp.
// reg-lut (g = 5) ternary LUT GEMM for TQ2_0 weights (research hook, enabled by env G5_LUT=1, N >= G5_MIN_N tokens).
// Port of bench/kernel_bench_neon.cpp: 5 trits per byte index, 243 x 8 int16 table per group, R=16 rows, GT=24.
// Activations: per-token int8 absmax (symmetric +-127). Weights: TQ2_0 with one fp16 scale per row (checked).
#include <immintrin.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <atomic>
#include <mutex>
#include <unordered_map>
#include <vector>

#include "ggml.h"
#include "ggml-impl.h"
#define GGML_COMMON_DECL_CPP
#include "ggml-common.h"

// Opt-in quantization timer (env G5_QPROF=1): thread 0 sums wall time of activation quantization and of the whole hook
// call (after repack) per (M, K); printed to stderr at exit. Diagnostic only.
#include <chrono>
namespace {
struct QP { int M, K; double q_ns, all_ns; long n; };
std::vector<QP> g_qp; std::mutex g_qpmu;
const bool QPROF = getenv("G5_QPROF") != nullptr;
inline double qp_now() { return std::chrono::duration<double, std::nano>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
void qp_dump() { for (auto& e : g_qp) fprintf(stderr, "g5qp M=%d K=%d quant %.1f ms total %.1f ms n=%ld\n", e.M, e.K, e.q_ns / 1e6, e.all_ns / 1e6, e.n); }
void qp_add(int M, int K, double q, double all) {
    std::lock_guard<std::mutex> lk(g_qpmu);
    if (g_qp.empty()) atexit(qp_dump);
    for (auto& e : g_qp) if (e.M == M && e.K == K) { e.q_ns += q; e.all_ns += all; e.n++; return; }
    g_qp.push_back({M, K, q, all, 1});
}
}  // namespace

namespace {
constexpr int R = 16;
// Groups per table tile (env G5_GT, default 24) and tokens per table row (env G5_W: 8 = SSE rows, 16 = AVX2 rows).
// Table bytes per tile = GT * 243 * W * 2; keep it inside L1d (48 KB on this P-core: GT <= 10 at W = 8, <= 5 at W = 16).
// int16 accumulators: |sum| <= GT * 5 * 127 < 32767 needs GT <= 51.
int env_int(const char* n, int d) { const char* e = getenv(n); return e ? atoi(e) : d; }
const int GT = std::min(51, std::max(1, env_int("G5_GT", 24)));
const int WT = env_int("G5_W", 8) == 16 ? 16 : 8;

struct Packed {
    bool ok = false;
    int M = 0, K = 0, ng = 0, ktiles = 0;
    std::vector<uint8_t> idx;   // [tile][rb][GT][R]
    std::vector<float> wscale;  // [M]
};
std::mutex mu;
std::unordered_map<const void*, Packed*> cache;

Packed* repack(const void* data, int M, int K) {
    std::lock_guard<std::mutex> lk(mu);
    auto it = cache.find(data);
    if (it != cache.end()) return it->second;
    Packed* p = new Packed();
    p->M = M; p->K = K;
    p->ng = (K + 4) / 5;
    p->ktiles = (p->ng + GT - 1) / GT;
    const int nb = K / QK_K, rbs = M / R;
    const block_tq2_0* W = (const block_tq2_0*)data;
    p->wscale.assign(M, 0.f);
    bool ok = (M % R == 0) && (K % QK_K == 0);
    std::vector<int8_t> w(K + 5);
    if (ok) p->idx.assign((size_t)p->ktiles * rbs * GT * R, 121);
    for (int r = 0; ok && r < M; r++) {
        const block_tq2_0* b = W + (size_t)r * nb;
        float s = 0.f;
        for (int i = 0; i < nb; i++) {
            float d = GGML_FP16_TO_FP32(b[i].d);
            if (d == 0.f) continue;
            if (s == 0.f) s = d; else if (d != s) { ok = false; break; }
            for (int e = 0; e < QK_K; e++) {
                int j = (e / 128) * 32, rem = e % 128, l = rem / 32, m = rem % 32;
                (void)0;
                int q = (b[i].qs[j + m] >> (2 * l)) & 3;
                w[i * QK_K + e] = (int8_t)(q - 1);
            }
        }
        if (!ok) break;
        for (int i = 0; i < nb; i++) if (GGML_FP16_TO_FP32(b[i].d) == 0.f) memset(&w[i * QK_K], 0, QK_K);
        for (int e = K; e < K + 5; e++) w[e] = 0;
        p->wscale[r] = s;
        const int rb = r / R, rr = r % R;
        for (int g = 0; g < p->ng; g++) {
            const int8_t* x = &w[5 * g];
            int code = ((x[0] + 1) * 3 + (x[1] + 1)) * 27 + ((x[2] + 1) * 3 + (x[3] + 1)) * 3 + (x[4] + 1);
            int tile = g / GT, gg = g % GT;
            p->idx[(((size_t)tile * rbs + rb) * GT + gg) * R + rr] = (uint8_t)code;
        }
    }
    p->ok = ok;
    if (!ok) { p->idx.clear(); p->idx.shrink_to_fit(); }
    if (getenv("G5_VERBOSE")) fprintf(stderr, "g5: repack %p M=%d K=%d ok=%d\n", data, M, K, (int)ok);
    cache[data] = p;
    return p;
}

// Per-token int8 absmax quantization, vectorized (lrintf is a libm call on x86 and dominated multi-thread runs).
// Rounds to nearest even like lrintf under the default rounding mode. Returns sum of codes.
inline int32_t quant_row(const float* x, int K, float inv, int8_t* q, size_t stride) {
    int32_t sum = 0;
    int k = 0;
    const __m256 vi = _mm256_set1_ps(inv);
    alignas(32) int32_t t[8];
    for (; k + 8 <= K; k += 8) {
        __m256i v = _mm256_cvtps_epi32(_mm256_mul_ps(_mm256_loadu_ps(x + k), vi));
        _mm256_store_si256((__m256i*)t, v);
        for (int j = 0; j < 8; j++) { q[(size_t)(k + j) * stride] = (int8_t)t[j]; sum += t[j]; }
    }
    for (; k < K; k++) { int v = (int)nearbyintf(x[k] * inv); q[(size_t)k * stride] = (int8_t)v; sum += v; }
    return sum;
}

inline void build5(int16_t* T, const int8_t* X, int NP, int g0, int ng) {
    auto ld = [](const int8_t* p) { return _mm_cvtepi8_epi16(_mm_loadl_epi64((const __m128i*)p)); };
    const __m128i z = _mm_setzero_si128();
    for (int g = 0; g < ng; g++) {
        const int k = 5 * (g0 + g);
        int16_t* Tg = T + (size_t)g * 243 * 8;
        const int8_t* xp = X + (size_t)k * NP;
        __m128i x0 = ld(xp), x1 = ld(xp + NP), x2 = ld(xp + 2 * NP), x3 = ld(xp + 3 * NP), x4 = ld(xp + 4 * NP);
        __m128i P[9], Q[9];
        P[0] = _mm_sub_epi16(z, _mm_add_epi16(x0, x1)); P[1] = _mm_sub_epi16(z, x0); P[2] = _mm_sub_epi16(x1, x0);
        P[3] = _mm_sub_epi16(z, x1); P[4] = z; P[5] = x1; P[6] = _mm_sub_epi16(x0, x1); P[7] = x0; P[8] = _mm_add_epi16(x0, x1);
        Q[0] = _mm_sub_epi16(z, _mm_add_epi16(x2, x3)); Q[1] = _mm_sub_epi16(z, x2); Q[2] = _mm_sub_epi16(x3, x2);
        Q[3] = _mm_sub_epi16(z, x3); Q[4] = z; Q[5] = x3; Q[6] = _mm_sub_epi16(x2, x3); Q[7] = x2; Q[8] = _mm_add_epi16(x2, x3);
        for (int i = 0; i < 9; i++)
            for (int j = 0; j < 9; j++) {
                __m128i b = _mm_add_epi16(P[i], Q[j]);
                __m128i* e = (__m128i*)(Tg + (size_t)((i * 9 + j) * 3) * 8);
                _mm_storeu_si128(e, _mm_sub_epi16(b, x4)); _mm_storeu_si128(e + 1, b); _mm_storeu_si128(e + 2, _mm_add_epi16(b, x4));
            }
    }
}

// AVX2 variants: W = 16 tokens per table row (one ymm). Rows are processed 8 at a time (8 ymm accumulators).
inline void build5_16(int16_t* T, const int8_t* X, int NP, int g0, int ng) {
    auto ld = [](const int8_t* p) { return _mm256_cvtepi8_epi16(_mm_loadu_si128((const __m128i*)p)); };
    const __m256i z = _mm256_setzero_si256();
    for (int g = 0; g < ng; g++) {
        const int k = 5 * (g0 + g);
        int16_t* Tg = T + (size_t)g * 243 * 16;
        const int8_t* xp = X + (size_t)k * NP;
        __m256i x0 = ld(xp), x1 = ld(xp + NP), x2 = ld(xp + 2 * NP), x3 = ld(xp + 3 * NP), x4 = ld(xp + 4 * NP);
        __m256i P[9], Q[9];
        P[0] = _mm256_sub_epi16(z, _mm256_add_epi16(x0, x1)); P[1] = _mm256_sub_epi16(z, x0); P[2] = _mm256_sub_epi16(x1, x0);
        P[3] = _mm256_sub_epi16(z, x1); P[4] = z; P[5] = x1; P[6] = _mm256_sub_epi16(x0, x1); P[7] = x0; P[8] = _mm256_add_epi16(x0, x1);
        Q[0] = _mm256_sub_epi16(z, _mm256_add_epi16(x2, x3)); Q[1] = _mm256_sub_epi16(z, x2); Q[2] = _mm256_sub_epi16(x3, x2);
        Q[3] = _mm256_sub_epi16(z, x3); Q[4] = z; Q[5] = x3; Q[6] = _mm256_sub_epi16(x2, x3); Q[7] = x2; Q[8] = _mm256_add_epi16(x2, x3);
        for (int i = 0; i < 9; i++)
            for (int j = 0; j < 9; j++) {
                __m256i b = _mm256_add_epi16(P[i], Q[j]);
                __m256i* e = (__m256i*)(Tg + (size_t)((i * 9 + j) * 3) * 16);
                _mm256_storeu_si256(e, _mm256_sub_epi16(b, x4)); _mm256_storeu_si256(e + 1, b); _mm256_storeu_si256(e + 2, _mm256_add_epi16(b, x4));
            }
    }
}
inline void rows8_16(const uint8_t* __restrict idx, const int16_t* __restrict T, int32_t* __restrict y, int ng, bool first) {
    __m256i a[8];
    for (int r = 0; r < 8; r++) a[r] = _mm256_setzero_si256();
    for (int g = 0; g < ng; g++) {
        const char* Tg = (const char*)(T + (size_t)g * 243 * 16);
        uint64_t v;
        memcpy(&v, idx + g * R, 8);
#pragma GCC unroll 8
        for (int r = 0; r < 8; r++) a[r] = _mm256_add_epi16(a[r], _mm256_loadu_si256((const __m256i*)(Tg + (((v >> (8 * r)) & 0xff) << 5))));
    }
    for (int r = 0; r < 8; r++) {
        int32_t* yp = y + r * 16;
        __m256i lo = _mm256_cvtepi16_epi32(_mm256_castsi256_si128(a[r])), hi = _mm256_cvtepi16_epi32(_mm256_extracti128_si256(a[r], 1));
        if (!first) { lo = _mm256_add_epi32(lo, _mm256_loadu_si256((const __m256i*)yp)); hi = _mm256_add_epi32(hi, _mm256_loadu_si256((const __m256i*)(yp + 8))); }
        _mm256_storeu_si256((__m256i*)yp, lo); _mm256_storeu_si256((__m256i*)(yp + 8), hi);
    }
}

inline void rows16(const uint8_t* __restrict idx, const int16_t* __restrict T, int32_t* __restrict y, int ng, bool first) {
    __m128i a[R];
    for (int r = 0; r < R; r++) a[r] = _mm_setzero_si128();
    for (int g = 0; g < ng; g++) {
        const char* Tg = (const char*)(T + (size_t)g * 243 * 8);
        uint64_t v, u;
        memcpy(&v, idx + g * R, 8);
        memcpy(&u, idx + g * R + 8, 8);
#pragma GCC unroll 8
        for (int r = 0; r < 8; r++) a[r] = _mm_add_epi16(a[r], _mm_loadu_si128((const __m128i*)(Tg + (((v >> (8 * r)) & 0xff) << 4))));
#pragma GCC unroll 8
        for (int r = 0; r < 8; r++) a[8 + r] = _mm_add_epi16(a[8 + r], _mm_loadu_si128((const __m128i*)(Tg + (((u >> (8 * r)) & 0xff) << 4))));
    }
    for (int r = 0; r < R; r++) {
        int32_t* yp = y + r * 8;
        __m256i w = _mm256_cvtepi16_epi32(a[r]);
        if (!first) w = _mm256_add_epi32(w, _mm256_loadu_si256((const __m256i*)yp));
        _mm256_storeu_si256((__m256i*)yp, w);
    }
}

// ---- hand int8 dot baseline (AVX-VNNI vpdpbusd: u8 weights {0,1,2} x s8 activations, minus sum(x)), G5_LUT=2.
// Built with target("avxvnni") so the file compiles on hosts without AVX-VNNI; it only runs when G5_LUT=2 is set on a VNNI CPU.
// x86 layout: 128 weights per 32 bytes; byte j, plane t (2 bits) holds weight c*128 + 32*t + j.
struct SPacked { bool ok = false; int M = 0, K = 0, ws = 0; std::vector<uint8_t> w; std::vector<float> wscale; };
std::unordered_map<const void*, SPacked*> scache;
SPacked* srepack(const void* data, int M, int K) {
    std::lock_guard<std::mutex> lk(mu);
    auto it = scache.find(data);
    if (it != scache.end()) return it->second;
    SPacked* p = new SPacked(); p->M = M; p->K = K; p->ws = K / 4;
    const int nb = K / QK_K;
    bool ok = (M % 4 == 0) && (K % QK_K == 0);
    const block_tq2_0* W = (const block_tq2_0*)data;
    std::vector<int8_t> w(K);
    if (ok) { p->w.assign((size_t)M * p->ws, 0x55); p->wscale.assign(M, 0.f); }
    for (int r = 0; ok && r < M; r++) {
        const block_tq2_0* b = W + (size_t)r * nb;
        float s = 0.f;
        for (int i = 0; i < nb; i++) {
            float d = GGML_FP16_TO_FP32(b[i].d);
            for (int e = 0; e < QK_K; e++) {
                int j = (e / 128) * 32, rem = e % 128, l = rem / 32, m = rem % 32;
                w[i * QK_K + e] = d == 0.f ? 0 : (int8_t)(((b[i].qs[j + m] >> (2 * l)) & 3) - 1);
            }
            if (d == 0.f) continue;
            if (s == 0.f) s = d; else if (d != s) { ok = false; break; }
        }
        if (!ok) break;
        p->wscale[r] = s;
        uint8_t* o = p->w.data() + (size_t)r * p->ws;
        for (int c = 0; c < K / 128; c++)
            for (int j = 0; j < 32; j++) {
                uint8_t v = 0;
                for (int t = 0; t < 4; t++) v |= (uint8_t)((w[c * 128 + 32 * t + j] + 1) << (2 * t));
                o[c * 32 + j] = v;
            }
    }
    p->ok = ok;
    if (!ok) { p->w.clear(); p->w.shrink_to_fit(); }
    if (getenv("G5_VERBOSE")) fprintf(stderr, "sdot: repack %p M=%d K=%d ok=%d\n", data, M, K, (int)ok);
    scache[data] = p;
    return p;
}
inline int32_t hsum(__m256i v) {
    __m128i s = _mm_add_epi32(_mm256_castsi256_si128(v), _mm256_extracti128_si256(v, 1));
    s = _mm_add_epi32(s, _mm_shuffle_epi32(s, 0x4e));
    s = _mm_add_epi32(s, _mm_shuffle_epi32(s, 0xb1));
    return _mm_cvtsi128_si32(s);
}
template <int RR, int NT, bool NV>
__attribute__((target("avxvnni"))) inline void sdot_blk(const uint8_t* __restrict Wp, size_t ws, const int8_t* __restrict XT, size_t xs, int K, int32_t* out) {
    __m256i acc[RR][NT];
    for (int r = 0; r < RR; r++) for (int n = 0; n < NT; n++) acc[r][n] = _mm256_setzero_si256();
    const __m256i m3 = _mm256_set1_epi8(3), one16 = _mm256_set1_epi16(1);
    for (int k = 0; k < K; k += 128) {
        __m256i p[RR];
        for (int r = 0; r < RR; r++) p[r] = _mm256_loadu_si256((const __m256i*)(Wp + r * ws + k / 4));
#pragma GCC unroll 4
        for (int s = 0; s < 4; s++) {
            __m256i w[RR];
#pragma GCC unroll 8
            for (int r = 0; r < RR; r++) w[r] = _mm256_and_si256(_mm256_srli_epi16(p[r], 2 * s), m3);
#pragma GCC unroll 8
            for (int n = 0; n < NT; n++) {
                __m256i a = _mm256_loadu_si256((const __m256i*)(XT + n * xs + k + 32 * s));
#pragma GCC unroll 8
                for (int r = 0; r < RR; r++) {
                    if (NV) acc[r][n] = _mm256_add_epi32(acc[r][n], _mm256_madd_epi16(_mm256_maddubs_epi16(w[r], a), one16));  // AVX2 only: no VNNI
                    else acc[r][n] = _mm256_dpbusd_avx_epi32(acc[r][n], w[r], a);
                }
            }
        }
    }
    for (int r = 0; r < RR; r++) for (int n = 0; n < NT; n++) out[r * NT + n] = hsum(acc[r][n]);
}
template <int RR, int NT, bool NV = false>
__attribute__((target("avxvnni"))) void sdot_run(SPacked* p, int ith, int nth, int M, int K, int N, int NP, const int8_t* XT, const int32_t* S, const float* xs, float* dst, size_t nb1) {
    const int rbs = M / RR;
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    int32_t o[RR * NT];
    for (int tg = 0; tg < NP; tg += NT)
        for (int rb = rb0; rb < rb1; rb++) {
            sdot_blk<RR, NT, NV>(p->w.data() + (size_t)rb * RR * p->ws, p->ws, XT + (size_t)tg * K, K, K, o);
            for (int r = 0; r < RR; r++) {
                const int row = rb * RR + r;
                for (int n = tg; n < std::min(N, tg + NT); n++)
                    ((float*)((char*)dst + (size_t)n * nb1))[row] = (float)(o[r * NT + n - tg] - S[n]) * p->wscale[row] * xs[n];
            }
        }
}
int sdot_mul_mat(int ith, int nth, const void* wd, int M, int K, const float* src1, size_t nb11, int N, float* dst, size_t nb1) {
    SPacked* p = srepack(wd, M, K);
    if (!p->ok) return 0;
    static int var = -1;
    if (var < 0) { const char* e = getenv("G5_SDOT_VAR"); var = e ? atoi(e) : 0; }
    const int NT = var == 1 ? 4 : var == 2 ? 2 : 4;
    static int nv = -1;
    if (nv < 0) { const char* e = getenv("G5_SDOT_NV"); nv = e ? atoi(e) : 0; }
    const int NP = (N + 7) / 8 * 8;
    thread_local std::vector<int8_t> XT;
    thread_local std::vector<float> xs;
    thread_local std::vector<int32_t> S;
    XT.assign((size_t)NP * K, 0); xs.assign(NP, 0.f); S.assign(NP, 0);
    for (int n = 0; n < N; n++) {
        const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
        float amax = 0.f;
        for (int k = 0; k < K; k++) amax = fmaxf(amax, fabsf(x[k]));
        const float inv = amax > 0.f ? 127.f / amax : 0.f;
        xs[n] = amax / 127.f;
        S[n] = quant_row(x, K, inv, XT.data() + (size_t)n * K, 1);
    }
    (void)NT;
    if (var == 1) sdot_run<4, 4>(p, ith, nth, M, K, N, NP, XT.data(), S.data(), xs.data(), dst, nb1);
    else if (var == 2) sdot_run<4, 2>(p, ith, nth, M, K, N, NP, XT.data(), S.data(), xs.data(), dst, nb1);
    else if (nv) sdot_run<2, 4, true>(p, ith, nth, M, K, N, NP, XT.data(), S.data(), xs.data(), dst, nb1);  // G5_SDOT_NV=1: same kernel without VNNI
    else sdot_run<2, 4>(p, ith, nth, M, K, N, NP, XT.data(), S.data(), xs.data(), dst, nb1);
    return 1;
}
}  // namespace

extern "C" int ggml_g5_enabled(void) {
    static int en = -1;
    if (en < 0) { const char* e = getenv("G5_LUT"); en = (e && atoi(e) > 0) ? atoi(e) : 0; }  // 1 = g5 LUT, 2 = hand SDOT (AVX-VNNI, G5_SDOT_VAR picks RRxNT) }
    return en;
}
extern "C" int ggml_g5_min_n(void) {
    static int n = -1;
    if (n < 0) { const char* e = getenv("G5_MIN_N"); n = e ? atoi(e) : 6; }
    return n;
}

// Returns 1 if handled (this thread's rows written), 0 to fall back. Same answer on all threads for one tensor.
// src1: f32 [N][K] row stride nb11 bytes; dst: f32 [N][M] row stride nb1 bytes.
static int g5_mul_mat_old(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                               float* dst, size_t nb1) {
    Packed* p = repack(w, M, K);
    if (!p->ok) return 0;
    const int W = WT, ntiles = (N + W - 1) / W, NP = ntiles * W, Kp = p->ng * 5, rbs = M / R;
    thread_local std::vector<int8_t> X;
    thread_local std::vector<float> xs;
    thread_local std::vector<int16_t> T;
    thread_local std::vector<int32_t> Y;
    const double qt0 = (QPROF && ith == 0) ? qp_now() : 0;
    X.assign((size_t)Kp * NP, 0);
    xs.assign(NP, 0.f);
    for (int n = 0; n < N; n++) {
        const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
        float amax = 0.f;
        for (int k = 0; k < K; k++) amax = fmaxf(amax, fabsf(x[k]));
        const float s = amax / 127.f, inv = amax > 0.f ? 127.f / amax : 0.f;
        xs[n] = s;
        quant_row(x, K, inv, X.data() + n, NP);
    }
    const double qt1 = (QPROF && ith == 0) ? qp_now() : 0;
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    if (rb0 >= rb1) return 1;
    T.resize((size_t)GT * 243 * W);
    Y.resize((size_t)(rb1 - rb0) * R * W);
    for (int nt = 0; nt < ntiles; nt++) {
        for (int tile = 0; tile < p->ktiles; tile++) {
            const int ng = std::min(GT, p->ng - tile * GT);
            const uint8_t* ib = p->idx.data() + (size_t)tile * rbs * GT * R;
            if (W == 16) {
                build5_16(T.data(), X.data() + nt * W, NP, tile * GT, ng);
                for (int rb = rb0; rb < rb1; rb++)
                    for (int h = 0; h < 2; h++)
                        rows8_16(ib + (size_t)rb * GT * R + 8 * h, T.data(), Y.data() + ((size_t)(rb - rb0) * R + 8 * h) * W, ng, tile == 0);
            } else {
                build5(T.data(), X.data() + nt * W, NP, tile * GT, ng);
                for (int rb = rb0; rb < rb1; rb++)
                    rows16(ib + (size_t)rb * GT * R, T.data(), Y.data() + (size_t)(rb - rb0) * R * W, ng, tile == 0);
            }
        }
        for (int n = nt * W; n < std::min(N, nt * W + W); n++) {
            float* d = (float*)((char*)dst + (size_t)n * nb1);
            const float sx = xs[n];
            for (int r = rb0 * R; r < rb1 * R; r++) d[r] = (float)Y[(size_t)(r - rb0 * R) * W + (n - nt * W)] * p->wscale[r] * sx;
        }
    }
    if (QPROF && ith == 0) qp_add(M, K, qt1 - qt0, qp_now() - qt0);
    return 1;
}

// ---- shared work (env G5_SHARE: bit 0 = shared quantization, bit 1 = shared tables; 0 = old behaviour).
// All nth threads enter the hook for the same node, and ggml puts a barrier after every node, so global scratch written
// inside one hook call is safe between nodes. ggml_barrier is the ggml thread-pool barrier (OpenMP or native pool).
struct ggml_threadpool;
extern "C" void ggml_barrier(struct ggml_threadpool* tp);
namespace {
std::atomic<int> g_gen{0};  // bumped at every ggml_graph_compute: a cached quantization never survives a graph evaluation
struct QKey {
    int gen = -1; const void* t = nullptr; const void* d = nullptr; int N = 0, K = 0; size_t nb11 = 0;
    bool operator==(const QKey& o) const { return gen == o.gen && t == o.t && d == o.d && N == o.N && K == o.K && nb11 == o.nb11; }
};
struct SharedQ { QKey key; std::vector<int8_t> X; std::vector<float> xs, amax; } gq;
const int SHARE = env_int("G5_SHARE", 0);
const int RC = env_int("G5_RC", 0);  // rows per chunk in the token-split path (0 = all rows)
// Shape switch (bytes, 0 = off): if the per-thread token-split accumulator M * W * 4 exceeds G5_RSB, use the row split, so each
// thread streams only its share of the weights (as Vec-LUT does) instead of the whole matrix.
const long RSB = env_int("G5_RSB", 0);
constexpr int MAXT = 64;
const int32_t* g_ypart[MAXT];

inline float absmax_row(const float* x, int K) {
    __m256 m = _mm256_setzero_ps();
    const __m256 mask = _mm256_castsi256_ps(_mm256_set1_epi32(0x7fffffff));
    int k = 0;
    for (; k + 8 <= K; k += 8) m = _mm256_max_ps(m, _mm256_and_ps(_mm256_loadu_ps(x + k), mask));
    alignas(32) float t[8]; _mm256_store_ps(t, m);
    float a = 0.f;
    for (int j = 0; j < 8; j++) a = fmaxf(a, t[j]);
    for (; k < K; k++) a = fmaxf(a, fabsf(x[k]));
    return a;
}

// Produces X [Kp][NP] int8 and xs [NP]; same values as the per-thread path (per-token absmax, round-to-nearest-even).
void get_quant(int ith, int nth, ggml_threadpool* tp, const void* src1t, const float* src1, size_t nb11, int N, int K,
               int Kp, int NP, const int8_t*& Xo, const float*& xso, std::vector<int8_t>& Xl, std::vector<float>& xsl) {
    if (!(SHARE & 1)) {
        Xl.assign((size_t)Kp * NP, 0); xsl.assign(NP, 0.f);
        for (int n = 0; n < N; n++) {
            const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
            float amax = 0.f;
            for (int k = 0; k < K; k++) amax = fmaxf(amax, fabsf(x[k]));
            const float inv = amax > 0.f ? 127.f / amax : 0.f;
            xsl[n] = amax / 127.f;
            quant_row(x, K, inv, Xl.data() + n, NP);
        }
        Xo = Xl.data(); xso = xsl.data();
        return;
    }
    QKey key; key.gen = g_gen.load(std::memory_order_relaxed); key.t = src1t; key.d = src1; key.N = N; key.K = K; key.nb11 = nb11;
    const bool need = !(key == gq.key);  // same answer on all threads: gq.key changes only after the last barrier below
    if (need) {
        if (ith == 0) { gq.key = QKey(); gq.X.assign((size_t)Kp * NP, 0); gq.xs.assign(NP, 0.f); gq.amax.assign(NP, 0.f); }
        ggml_barrier(tp);
        const int n0 = (int)((long)N * ith / nth), n1 = (int)((long)N * (ith + 1) / nth);
        for (int n = n0; n < n1; n++) {
            float a = absmax_row((const float*)((const char*)src1 + (size_t)n * nb11), K);
            gq.amax[n] = a; gq.xs[n] = a / 127.f;
        }
        ggml_barrier(tp);
        // k slices in multiples of 64 rows: X rows are NP bytes, so slices of different threads share no cache line
        const int kb = (K + 63) / 64;
        const int k0 = std::min(K, (int)((long)kb * ith / nth) * 64), k1 = std::min(K, (int)((long)kb * (ith + 1) / nth) * 64);
        if (k0 < k1)
            for (int n = 0; n < N; n++) {
                const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
                const float a = gq.amax[n], inv = a > 0.f ? 127.f / a : 0.f;
                quant_row(x + k0, k1 - k0, inv, gq.X.data() + (size_t)k0 * NP + n, NP);
            }
        ggml_barrier(tp);
        if (ith == 0) gq.key = key;
    }
    Xo = gq.X.data(); xso = gq.xs.data();
}

int g5_mul_mat_shared(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N, float* dst,
                      size_t nb1, ggml_threadpool* tp, const void* src1t) {
    Packed* p = repack(w, M, K);
    if (!p->ok) return 0;
    const int W = WT, ntiles = (N + W - 1) / W, NP = ntiles * W, Kp = p->ng * 5, rbs = M / R;
    thread_local std::vector<int8_t> Xl;
    thread_local std::vector<float> xsl;
    thread_local std::vector<int16_t> T;
    thread_local std::vector<int32_t> Y;
    const int8_t* X; const float* xs;
    const double qt0 = (QPROF && ith == 0) ? qp_now() : 0;
    get_quant(ith, nth, tp, src1t, src1, nb11, N, K, Kp, NP, X, xs, Xl, xsl);
    const double qt1 = (QPROF && ith == 0) ? qp_now() : 0;
    struct QPGuard { int M, K; double a, b; bool on; ~QPGuard() { if (on) qp_add(M, K, b - a, qp_now() - a); } } qpg{M, K, qt0, qt1, QPROF && ith == 0};
    T.resize((size_t)GT * 243 * W);
    auto run_tiles = [&](int nt, int tile0, int tile1, int rbA, int rbB) {
        for (int tile = tile0; tile < tile1; tile++) {
            const int ng = std::min(GT, p->ng - tile * GT);
            const uint8_t* ib = p->idx.data() + (size_t)tile * rbs * GT * R;
            if (W == 16) {
                build5_16(T.data(), X + nt * W, NP, tile * GT, ng);
                for (int rb = rbA; rb < rbB; rb++)
                    for (int h = 0; h < 2; h++)
                        rows8_16(ib + (size_t)rb * GT * R + 8 * h, T.data(), Y.data() + ((size_t)(rb - rbA) * R + 8 * h) * W, ng, tile == tile0);
            } else {
                build5(T.data(), X + nt * W, NP, tile * GT, ng);
                for (int rb = rbA; rb < rbB; rb++)
                    rows16(ib + (size_t)rb * GT * R, T.data(), Y.data() + (size_t)(rb - rbA) * R * W, ng, tile == tile0);
            }
        }
    };
    if (!(SHARE & 2) || (RSB > 0 && (long)M * W * 4 > RSB)) {  // row split, tables rebuilt by every thread
        const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
        if (rb0 >= rb1) return 1;
        Y.resize((size_t)(rb1 - rb0) * R * W);
        for (int nt = 0; nt < ntiles; nt++) {
            run_tiles(nt, 0, p->ktiles, rb0, rb1);
            for (int n = nt * W; n < std::min(N, nt * W + W); n++) {
                float* d = (float*)((char*)dst + (size_t)n * nb1);
                for (int r = rb0 * R; r < rb1 * R; r++) d[r] = (float)Y[(size_t)(r - rb0 * R) * W + (n - nt * W)] * p->wscale[r] * xs[n];
            }
        }
        return 1;
    }
    if (ntiles >= nth) {
        // token split: thread i owns token tiles i, i + nth, ...; no reduction. Rows are swept in chunks of RC rows so the
        // int32 accumulator (RC * W * 4 bytes) stays in L2; tables are rebuilt once per chunk (RC = 0: all rows, one chunk).
        const int cb = RC > 0 ? std::max(1, RC / R) : rbs;
        Y.resize((size_t)std::min(cb, rbs) * R * W);
        for (int nt = ith; nt < ntiles; nt += nth)
            for (int rbA = 0; rbA < rbs; rbA += cb) {
                const int rbB = std::min(rbs, rbA + cb);
                run_tiles(nt, 0, p->ktiles, rbA, rbB);
                for (int n = nt * W; n < std::min(N, nt * W + W); n++) {
                    float* d = (float*)((char*)dst + (size_t)n * nb1);
                    for (int r = rbA * R; r < rbB * R; r++) d[r] = (float)Y[(size_t)(r - rbA * R) * W + (n - nt * W)] * p->wscale[r] * xs[n];
                }
            }
        return 1;
    }
    Y.resize((size_t)M * W);
    // split-K: fewer token tiles than threads. Thread i builds tables only for K tiles [kt0, kt1), all rows, then int32
    // partials are reduced over rows (integer sums, so the result is order independent and bit-exact).
    const int kt0 = (int)((long)p->ktiles * ith / nth), kt1 = (int)((long)p->ktiles * (ith + 1) / nth);
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    for (int nt = 0; nt < ntiles; nt++) {
        if (kt0 < kt1) run_tiles(nt, kt0, kt1, 0, rbs); else std::fill(Y.begin(), Y.end(), 0);
        g_ypart[ith] = Y.data();
        ggml_barrier(tp);
        for (int n = nt * W; n < std::min(N, nt * W + W); n++) {
            float* d = (float*)((char*)dst + (size_t)n * nb1);
            const int c = n - nt * W;
            for (int r = rb0 * R; r < rb1 * R; r++) {
                int32_t s = 0;
                for (int t = 0; t < nth; t++) s += g_ypart[t][(size_t)r * W + c];
                d[r] = (float)s * p->wscale[r] * xs[n];
            }
        }
        ggml_barrier(tp);  // partials are overwritten by the next token tile
    }
    return 1;
}
}  // namespace

extern "C" void ggml_g5_new_graph(void) { g_gen.fetch_add(1, std::memory_order_relaxed); }

extern "C" int ggml_g5_mul_mat(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                               float* dst, size_t nb1, void* tp, const void* src1t) {
    if (ggml_g5_enabled() == 2) return sdot_mul_mat(ith, nth, w, M, K, src1, nb11, N, dst, nb1);
    if (SHARE && nth <= MAXT) return g5_mul_mat_shared(ith, nth, w, M, K, src1, nb11, N, dst, nb1, (ggml_threadpool*)tp, src1t);
    return g5_mul_mat_old(ith, nth, w, M, K, src1, nb11, N, dst, nb1);
}
