#include <chrono>
// g5 ternary LUT GEMM for TQ2_0 weights (research hook, enabled by env G5_LUT=1, N >= G5_MIN_N tokens).
// Port of bench/kernel_bench_neon.cpp: 5 trits per byte index, 243 x 8 int16 table per group, R=16 rows, GT=24.
// Activations: per-token int8 absmax (symmetric +-127). Weights: TQ2_0 with one fp16 scale per row (checked).
#include <arm_neon.h>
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
#include <sys/mman.h>
#include <unistd.h>

#include "ggml.h"
#include "ggml-impl.h"
#define GGML_COMMON_DECL_CPP
#include "ggml-common.h"

namespace {
#ifndef REGLUT_GT
#define REGLUT_GT 24  // groups per table tile; build-time on NEON (-DREGLUT_GT=16 is best on Cortex-A78AE, 24 on M1). g*GT <= 258 keeps int16 sums safe.
#endif
static_assert(REGLUT_GT >= 1 && 5 * REGLUT_GT <= 258, "int16 flush bound");
constexpr int R = 16, GT = REGLUT_GT;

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
    // G5_DROP=1: after a successful repack, release the TQ2_0 pages of this matrix (file-backed mmap, clean), so only the
    // repacked copy stays resident. Needs G5_MIN_N=1, or the stock path would fault the pages back in for N < G5_MIN_N.
    if (ok && getenv("G5_DROP") && atoi(getenv("G5_DROP"))) {
        const size_t pg = (size_t)sysconf(_SC_PAGESIZE), bytes = (size_t)M * nb * sizeof(block_tq2_0);
        uintptr_t a = ((uintptr_t)data + pg - 1) & ~(uintptr_t)(pg - 1), e = ((uintptr_t)data + bytes) & ~(uintptr_t)(pg - 1);
        if (e > a) madvise((void*)a, e - a, MADV_DONTNEED);
    }
    cache[data] = p;
    return p;
}

inline void build5(int16_t* T, const int8_t* X, int NP, int g0, int ng) {
    for (int g = 0; g < ng; g++) {
        const int k = 5 * (g0 + g);
        int16_t* Tg = T + (size_t)g * 243 * 8;
        const int8_t* xp = X + (size_t)k * NP;
        int16x8_t x0 = vmovl_s8(vld1_s8(xp)), x1 = vmovl_s8(vld1_s8(xp + NP)), x2 = vmovl_s8(vld1_s8(xp + 2 * NP));
        int16x8_t x3 = vmovl_s8(vld1_s8(xp + 3 * NP)), x4 = vmovl_s8(vld1_s8(xp + 4 * NP));
        const int16x8_t z = vdupq_n_s16(0);
        int16x8_t P[9], Q[9];
        P[0] = vnegq_s16(vaddq_s16(x0, x1)); P[1] = vnegq_s16(x0); P[2] = vsubq_s16(x1, x0);
        P[3] = vnegq_s16(x1); P[4] = z; P[5] = x1; P[6] = vsubq_s16(x0, x1); P[7] = x0; P[8] = vaddq_s16(x0, x1);
        Q[0] = vnegq_s16(vaddq_s16(x2, x3)); Q[1] = vnegq_s16(x2); Q[2] = vsubq_s16(x3, x2);
        Q[3] = vnegq_s16(x3); Q[4] = z; Q[5] = x3; Q[6] = vsubq_s16(x2, x3); Q[7] = x2; Q[8] = vaddq_s16(x2, x3);
        const int16x8_t nx4 = vnegq_s16(x4);
        for (int i = 0; i < 9; i++)
            for (int j = 0; j < 9; j++) {
                int16x8_t b = vaddq_s16(P[i], Q[j]);
                int16_t* e = Tg + (size_t)((i * 9 + j) * 3) * 8;
                vst1q_s16(e, vaddq_s16(b, nx4)); vst1q_s16(e + 8, b); vst1q_s16(e + 16, vaddq_s16(b, x4));
            }
    }
}

inline void rows16(const uint8_t* __restrict idx, const int16_t* __restrict T, int32_t* __restrict y, int ng, bool first) {
    int16x8_t a[R];
    for (int r = 0; r < R; r++) a[r] = vdupq_n_s16(0);
    for (int g = 0; g < ng; g++) {
        const char* Tg = (const char*)(T + (size_t)g * 243 * 8);
        uint64_t v, u;
        memcpy(&v, idx + g * R, 8);
        memcpy(&u, idx + g * R + 8, 8);
#pragma unroll
        for (int r = 0; r < 8; r++) a[r] = vaddq_s16(a[r], vld1q_s16((const int16_t*)(Tg + (((v >> (8 * r)) & 0xff) << 4))));
#pragma unroll
        for (int r = 0; r < 8; r++) a[8 + r] = vaddq_s16(a[8 + r], vld1q_s16((const int16_t*)(Tg + (((u >> (8 * r)) & 0xff) << 4))));
    }
    for (int r = 0; r < R; r++) {
        int32_t* yp = y + r * 8;
        int32x4_t lo = vmovl_s16(vget_low_s16(a[r])), hi = vmovl_high_s16(a[r]);
        if (!first) { lo = vaddq_s32(lo, vld1q_s32(yp)); hi = vaddq_s32(hi, vld1q_s32(yp + 4)); }
        vst1q_s32(yp, lo); vst1q_s32(yp + 4, hi);
    }
}

// ---- hand SDOT baseline (port of bench/kernel_bench_neon.cpp sdot_blk<2,8,true>), G5_LUT=2
struct SPacked { bool ok = false; int M = 0, K = 0, ws = 0; std::vector<uint8_t> w; std::vector<float> wscale; };
std::unordered_map<const void*, SPacked*> scache;
SPacked* srepack(const void* data, int M, int K) {
    std::lock_guard<std::mutex> lk(mu);
    auto it = scache.find(data);
    if (it != scache.end()) return it->second;
    SPacked* p = new SPacked(); p->M = M; p->K = K; p->ws = K / 4;
    const int nb = K / QK_K;
    bool ok = (M % 2 == 0) && (K % QK_K == 0);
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
        for (int c = 0; c < K / 64; c++)
            for (int j = 0; j < 16; j++) {
                uint8_t v = 0;
                for (int t = 0; t < 4; t++) v |= (uint8_t)((w[c * 64 + 16 * t + j] + 1) << (2 * t));
                o[c * 16 + j] = v;
            }
    }
    p->ok = ok;
    if (!ok) { p->w.clear(); p->w.shrink_to_fit(); }
    if (getenv("G5_VERBOSE")) fprintf(stderr, "sdot: repack %p M=%d K=%d ok=%d\n", data, M, K, (int)ok);
    scache[data] = p;
    return p;
}
inline void sdot_blk(const uint8_t* __restrict Wp, size_t ws, const int8_t* __restrict XT, size_t xs, int K, int32_t (*out)[8]) {
    constexpr int RR = 2, NT = 8;
    int32x4_t acc[RR][NT];
    for (int r = 0; r < RR; r++) for (int n = 0; n < NT; n++) acc[r][n] = vdupq_n_s32(0);
    const uint8x16_t m3 = vdupq_n_u8(3);
    for (int k = 0; k < K; k += 64) {
        uint8x16_t p[RR];
        for (int r = 0; r < RR; r++) p[r] = vld1q_u8(Wp + r * ws + k / 4);
#pragma unroll
        for (int s = 0; s < 4; s++) {
            int8x16_t w[RR];
#pragma unroll
            for (int r = 0; r < RR; r++) {
                uint8x16_t q = (s == 0) ? vandq_u8(p[r], m3) : (s == 1) ? vandq_u8(vshrq_n_u8(p[r], 2), m3)
                             : (s == 2) ? vandq_u8(vshrq_n_u8(p[r], 4), m3) : vshrq_n_u8(p[r], 6);
                w[r] = vreinterpretq_s8_u8(q);
            }
#pragma unroll
            for (int n = 0; n < NT; n++) {
                int8x16_t a = vld1q_s8(XT + n * xs + k + 16 * s);
#pragma unroll
                for (int r = 0; r < RR; r++) acc[r][n] = vdotq_s32(acc[r][n], w[r], a);
            }
        }
    }
    for (int r = 0; r < RR; r++) for (int n = 0; n < NT; n++) out[r][n] = vaddvq_s32(acc[r][n]);
}
int sdot_mul_mat(int ith, int nth, const void* wd, int M, int K, const float* src1, size_t nb11, int N, float* dst, size_t nb1) {
    SPacked* p = srepack(wd, M, K);
    if (!p->ok) return 0;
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
        int32_t sum = 0;
        for (int k = 0; k < K; k++) { int8_t q = (int8_t)lrintf(x[k] * inv); XT[(size_t)n * K + k] = q; sum += q; }
        S[n] = sum;
    }
    const int rbs = M / 2;
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    int32_t o[2][8];
    for (int tg = 0; tg < NP; tg += 8)
        for (int rb = rb0; rb < rb1; rb++) {
            sdot_blk(p->w.data() + (size_t)rb * 2 * p->ws, p->ws, XT.data() + (size_t)tg * K, K, K, o);
            for (int r = 0; r < 2; r++) {
                const int row = rb * 2 + r;
                for (int n = tg; n < std::min(N, tg + 8); n++)
                    ((float*)((char*)dst + (size_t)n * nb1))[row] = (float)(o[r][n - tg] - S[n]) * p->wscale[row] * xs[n];
            }
        }
    return 1;
}
}  // namespace

extern "C" int ggml_g5_enabled(void) {
    static int en = -1;
    if (en < 0) { const char* e = getenv("G5_LUT"); en = (e && atoi(e) > 0) ? atoi(e) : 0; }  // 1 = g5 LUT, 2 = hand SDOT (R2xNT8, 2-bit packed) }
    return en;
}
extern "C" int ggml_g5_min_n(void) {
    static int n = -1;
    if (n < 0) { const char* e = getenv("G5_MIN_N"); n = e ? atoi(e) : 4; }  // measured M1 crossover N* = 3-4 in prefill and batched decode (RESULTS 1.9)
    return n;
}

// Returns 1 if handled (this thread's rows written), 0 to fall back. Same answer on all threads for one tensor.
// src1: f32 [N][K] row stride nb11 bytes; dst: f32 [N][M] row stride nb1 bytes.
static int g5_mul_mat_old(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                          float* dst, size_t nb1) {
    Packed* p = repack(w, M, K);
    if (!p->ok) return 0;
    const int ntiles = (N + 7) / 8, NP = ntiles * 8, Kp = p->ng * 5, rbs = M / R;
    thread_local std::vector<int8_t> X;
    thread_local std::vector<float> xs;
    thread_local std::vector<int16_t> T;
    thread_local std::vector<int32_t> Y;
    X.assign((size_t)Kp * NP, 0);
    xs.assign(NP, 0.f);
    for (int n = 0; n < N; n++) {
        const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
        float amax = 0.f;
        for (int k = 0; k < K; k++) amax = fmaxf(amax, fabsf(x[k]));
        const float s = amax / 127.f, inv = amax > 0.f ? 127.f / amax : 0.f;
        xs[n] = s;
        for (int k = 0; k < K; k++) X[(size_t)k * NP + n] = (int8_t)lrintf(x[k] * inv);
    }
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    if (rb0 >= rb1) return 1;
    T.resize((size_t)GT * 243 * 8);
    Y.resize((size_t)(rb1 - rb0) * R * 8);
    for (int nt = 0; nt < ntiles; nt++) {
        for (int tile = 0; tile < p->ktiles; tile++) {
            const int ng = std::min(GT, p->ng - tile * GT);
            build5(T.data(), X.data() + nt * 8, NP, tile * GT, ng);
            for (int rb = rb0; rb < rb1; rb++)
                rows16(p->idx.data() + ((size_t)tile * rbs + rb) * GT * R, T.data(), Y.data() + (size_t)(rb - rb0) * R * 8, ng, tile == 0);
        }
        for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
            float* d = (float*)((char*)dst + (size_t)n * nb1);
            const float sx = xs[n];
            for (int r = rb0 * R; r < rb1 * R; r++) d[r] = (float)Y[(size_t)(r - rb0 * R) * 8 + (n - nt * 8)] * p->wscale[r] * sx;
        }
    }
    return 1;
}

// ---- shared work (env G5_SHARE: bit 0 = shared quantization, bit 1 = shared tables, bit 2 = new code path with NEON
// quantization but nothing shared (control); 0 = old per-thread behaviour above).
// All nth threads enter the hook for the same node and ggml puts a barrier after every node, so global scratch written
// inside one hook call is safe between nodes. Port of the x86 G5_SHARE design.
struct ggml_threadpool;
extern "C" void ggml_barrier(struct ggml_threadpool* tp);
namespace {
std::atomic<int> g_gen{0};  // bumped at every ggml_graph_compute: a cached quantization never survives a graph evaluation
struct QKey {
    int gen = -1; const void* t = nullptr; const void* d = nullptr; int N = 0, K = 0; size_t nb11 = 0;
    bool operator==(const QKey& o) const { return gen == o.gen && t == o.t && d == o.d && N == o.N && K == o.K && nb11 == o.nb11; }
};
struct SharedQ { QKey key; std::vector<int8_t> X; std::vector<float> xs, amax; } gq;
int env_int(const char* n, int d) { const char* e = getenv(n); return e ? atoi(e) : d; }
const int SHARE = env_int("G5_SHARE", 0);
constexpr int MAXT = 64;
const int32_t* g_ypart[MAXT];

inline float absmax_row(const float* x, int K) {
    float32x4_t m = vdupq_n_f32(0.f);
    int k = 0;
    for (; k + 4 <= K; k += 4) m = vmaxq_f32(m, vabsq_f32(vld1q_f32(x + k)));
    float a = vmaxvq_f32(m);
    for (; k < K; k++) a = fmaxf(a, fabsf(x[k]));
    return a;
}
// q[k*stride] = round-to-nearest-even(x[k]*inv), same values as lrintf(x*inv)
inline void quant_row(const float* x, int K, float inv, int8_t* q, size_t stride) {
    int k = 0;
    for (; k + 4 <= K; k += 4) {
        int32x4_t v = vcvtnq_s32_f32(vmulq_n_f32(vld1q_f32(x + k), inv));
        q[(size_t)k * stride] = (int8_t)vgetq_lane_s32(v, 0);
        q[(size_t)(k + 1) * stride] = (int8_t)vgetq_lane_s32(v, 1);
        q[(size_t)(k + 2) * stride] = (int8_t)vgetq_lane_s32(v, 2);
        q[(size_t)(k + 3) * stride] = (int8_t)vgetq_lane_s32(v, 3);
    }
    for (; k < K; k++) q[(size_t)k * stride] = (int8_t)lrintf(x[k] * inv);
}

void get_quant(int ith, int nth, ggml_threadpool* tp, const void* src1t, const float* src1, size_t nb11, int N, int K,
               int Kp, int NP, const int8_t*& Xo, const float*& xso, std::vector<int8_t>& Xl, std::vector<float>& xsl) {
    if (!(SHARE & 1)) {
        Xl.assign((size_t)Kp * NP, 0); xsl.assign(NP, 0.f);
        for (int n = 0; n < N; n++) {
            const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
            const float amax = absmax_row(x, K), inv = amax > 0.f ? 127.f / amax : 0.f;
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

// hand SDOT with shared quantization (G5_LUT=2 and G5_SHARE bit 0): the fair control for the sharing comparison. Threads split
// the N tokens, quantize each once into a token-major buffer (the layout sdot_blk reads), then every thread uses all of it.
// Same rounding as sdot_mul_mat (vcvtnq = lrintf, round to nearest even), so the output is bit-identical to the unshared SDOT.
struct SharedQS { QKey key; std::vector<int8_t> X; std::vector<float> xs; std::vector<int32_t> S; } gqs;
int sdot_mul_mat_shared(int ith, int nth, const void* wd, int M, int K, const float* src1, size_t nb11, int N, float* dst,
                        size_t nb1, ggml_threadpool* tp, const void* src1t) {
    SPacked* p = srepack(wd, M, K);
    if (!p->ok) return 0;
    const int NP = (N + 7) / 8 * 8;
    QKey key; key.gen = g_gen.load(std::memory_order_relaxed); key.t = src1t; key.d = src1; key.N = N; key.K = K; key.nb11 = nb11;
    if (!(key == gqs.key)) {
        if (ith == 0) { gqs.key = QKey(); gqs.X.assign((size_t)NP * K, 0); gqs.xs.assign(NP, 0.f); gqs.S.assign(NP, 0); }
        ggml_barrier(tp);
        const int n0 = (int)((long)N * ith / nth), n1 = (int)((long)N * (ith + 1) / nth);
        for (int n = n0; n < n1; n++) {
            const float* x = (const float*)((const char*)src1 + (size_t)n * nb11);
            const float amax = absmax_row(x, K), inv = amax > 0.f ? 127.f / amax : 0.f;
            gqs.xs[n] = amax / 127.f;
            int8_t* q = gqs.X.data() + (size_t)n * K;
            quant_row(x, K, inv, q, 1);
            int32_t sum = 0;
            for (int k = 0; k < K; k++) sum += q[k];
            gqs.S[n] = sum;
        }
        ggml_barrier(tp);
        if (ith == 0) gqs.key = key;
    }
    const int8_t* XT = gqs.X.data(); const float* xs = gqs.xs.data(); const int32_t* S = gqs.S.data();
    const int rbs = M / 2;
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    int32_t o[2][8];
    for (int tg = 0; tg < NP; tg += 8)
        for (int rb = rb0; rb < rb1; rb++) {
            sdot_blk(p->w.data() + (size_t)rb * 2 * p->ws, p->ws, XT + (size_t)tg * K, K, K, o);
            for (int r = 0; r < 2; r++) {
                const int row = rb * 2 + r;
                for (int n = tg; n < std::min(N, tg + 8); n++)
                    ((float*)((char*)dst + (size_t)n * nb1))[row] = (float)(o[r][n - tg] - S[n]) * p->wscale[row] * xs[n];
            }
        }
    return 1;
}

int g5_mul_mat_shared(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N, float* dst,
                      size_t nb1, ggml_threadpool* tp, const void* src1t) {
    Packed* p = repack(w, M, K);
    if (!p->ok) return 0;
    const int ntiles = (N + 7) / 8, NP = ntiles * 8, Kp = p->ng * 5, rbs = M / R;
    thread_local std::vector<int8_t> Xl;
    thread_local std::vector<float> xsl;
    thread_local std::vector<int16_t> T;
    thread_local std::vector<int32_t> Y;
    const int8_t* X; const float* xs;
    get_quant(ith, nth, tp, src1t, src1, nb11, N, K, Kp, NP, X, xs, Xl, xsl);
    T.resize((size_t)GT * 243 * 8);
    // G5_ABL (profiling only, wrong outputs): bit0 skips the table build, bit1 the lookup. Off by default.
    static const int ABL = env_int("G5_ABL", 0);
    auto run_tiles = [&](int nt, int tile0, int tile1, int rbA, int rbB) {
        for (int tile = tile0; tile < tile1; tile++) {
            const int ng = std::min(GT, p->ng - tile * GT);
            const uint8_t* ib = p->idx.data() + (size_t)tile * rbs * GT * R;
            if (!(ABL & 1)) build5(T.data(), X + nt * 8, NP, tile * GT, ng);
            if (!(ABL & 2)) for (int rb = rbA; rb < rbB; rb++)
                rows16(ib + (size_t)rb * GT * R, T.data(), Y.data() + (size_t)(rb - rbA) * R * 8, ng, tile == tile0);
        }
    };
    if (!(SHARE & 2)) {  // old row split, tables rebuilt by every thread
        const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
        if (rb0 >= rb1) return 1;
        Y.resize((size_t)(rb1 - rb0) * R * 8);
        for (int nt = 0; nt < ntiles; nt++) {
            run_tiles(nt, 0, p->ktiles, rb0, rb1);
            for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
                float* d = (float*)((char*)dst + (size_t)n * nb1);
                for (int r = rb0 * R; r < rb1 * R; r++) d[r] = (float)Y[(size_t)(r - rb0 * R) * 8 + (n - nt * 8)] * p->wscale[r] * xs[n];
            }
        }
        return 1;
    }
    Y.resize((size_t)M * 8);
    // whole-tile split (thread i owns tiles i, i + nth, ...) when it is nearly balanced: the balanced split below makes threads
    // rebuild tables for tiles cut at range ends, which cost more than it saved on M1 at 6T N = 512 (64 tiles, imbalance 1.03).
    // G5_BALANCE_X100: 100 x the imbalance above which the balanced split is used (default 110; 100 = balanced whenever uneven).
    static const float BAL = env_int("G5_BALANCE_X100", 110) / 100.f;
    // G5_DYN=c (c >= 1): dynamic split for cores of unequal speed (big.LITTLE, Oryon 4.32/3.53 GHz). Work units are
    // (token tile, row chunk) with c row chunks per tile; threads claim units from a shared counter, so fast cores take more.
    // A unit rebuilds its tile's tables, so c > 1 trades table rebuilds for balance. Every (token, row) is written once: bit-exact.
    static const int DYN = env_int("G5_DYN", 0);
    if (DYN > 0 && ntiles >= nth) {  // fewer tiles than threads: split-K below is better
        static std::atomic<long> ctr{0};
        if (ith == 0) ctr.store(0, std::memory_order_relaxed);
        ggml_barrier(tp);  // the barrier ggml puts after every node keeps the next call's reset from racing this one
        const int rc = std::max(1, std::min(std::max(DYN, (4 * nth + ntiles - 1) / ntiles), rbs));
        const long units = (long)ntiles * rc;
        for (long u; (u = ctr.fetch_add(1, std::memory_order_relaxed)) < units;) {
            const int nt = (int)(u / rc), c = (int)(u % rc);
            const int rbA = (int)((long)rbs * c / rc), rbB = (int)((long)rbs * (c + 1) / rc);
            run_tiles(nt, 0, p->ktiles, rbA, rbB);
            for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
                float* d = (float*)((char*)dst + (size_t)n * nb1);
                for (int r = rbA * R; r < rbB * R; r++) d[r] = (float)Y[(size_t)(r - rbA * R) * 8 + (n - nt * 8)] * p->wscale[r] * xs[n];
            }
        }
        return 1;
    }
    if (ntiles >= nth &&(float)((ntiles + nth - 1) / nth) * nth / ntiles <= BAL) {
        for (int nt = ith; nt < ntiles; nt += nth) {
            run_tiles(nt, 0, p->ktiles, 0, rbs);
            for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
                float* d = (float*)((char*)dst + (size_t)n * nb1);
                for (int r = 0; r < M; r++) d[r] = (float)Y[(size_t)r * 8 + (n - nt * 8)] * p->wscale[r] * xs[n];
            }
        }
        return 1;
    }
    if (ntiles >= nth) {
        // token split: the (token tile, row block) units are cut into nth equal contiguous ranges, so threads stay balanced
        // when ntiles % nth != 0. A thread whose range starts or ends inside a token tile rebuilds that tile's tables for its
        // own rows. Every (token, row) is written by exactly one thread, no reduction.
        const long units = (long)ntiles * rbs;
        const long u0 = units * ith / nth, u1 = units * (ith + 1) / nth;
        for (long u = u0; u < u1;) {
            const int nt = (int)(u / rbs), rbA = (int)(u % rbs);
            const int rbB = (int)std::min<long>(rbs, rbA + (u1 - u));
            run_tiles(nt, 0, p->ktiles, rbA, rbB);
            for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
                float* d = (float*)((char*)dst + (size_t)n * nb1);
                for (int r = rbA * R; r < rbB * R; r++) d[r] = (float)Y[(size_t)(r - rbA * R) * 8 + (n - nt * 8)] * p->wscale[r] * xs[n];
            }
            u += rbB - rbA;
        }
        return 1;
    }
    // split-K: fewer token tiles than threads. Thread i builds tables only for K tiles [kt0, kt1), all rows, then int32
    // partials are reduced over rows (integer sums, so the result is order independent and bit-exact).
    const int kt0 = (int)((long)p->ktiles * ith / nth), kt1 = (int)((long)p->ktiles * (ith + 1) / nth);
    const int rb0 = (int)((long)rbs * ith / nth), rb1 = (int)((long)rbs * (ith + 1) / nth);
    for (int nt = 0; nt < ntiles; nt++) {
        if (kt0 < kt1) run_tiles(nt, kt0, kt1, 0, rbs); else std::fill(Y.begin(), Y.end(), 0);
        g_ypart[ith] = Y.data();
        ggml_barrier(tp);
        for (int n = nt * 8; n < std::min(N, nt * 8 + 8); n++) {
            float* d = (float*)((char*)dst + (size_t)n * nb1);
            const int c = n - nt * 8;
            for (int r = rb0 * R; r < rb1 * R; r++) {
                int32_t s = 0;
                for (int t = 0; t < nth; t++) s += g_ypart[t][(size_t)r * 8 + c];
                d[r] = (float)s * p->wscale[r] * xs[n];
            }
        }
        ggml_barrier(tp);  // partials are overwritten by the next token tile
    }
    return 1;
}
}  // namespace

extern "C" void ggml_g5_new_graph(void) { g_gen.fetch_add(1, std::memory_order_relaxed); }

// G5_PROF=1: thread 0 accumulates time spent inside the hook per N; printed at exit (diagnostic only).
namespace { struct Prof { double t[65] = {}; long c[65] = {}; ~Prof() { for (int n = 0; n < 65; n++) if (c[n])
    fprintf(stderr, "g5prof N=%d calls=%ld total_ms=%.1f us_per_call=%.1f\n", n, c[n], t[n] * 1e3, t[n] * 1e6 / c[n]); } } g_prof;
const int PROF = env_int("G5_PROF", 0); }
static int g5_dispatch(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                       float* dst, size_t nb1, void* tp, const void* src1t);
extern "C" int ggml_g5_mul_mat(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                               float* dst, size_t nb1, void* tp, const void* src1t) {
    if (!PROF || ith) return g5_dispatch(ith, nth, w, M, K, src1, nb11, N, dst, nb1, tp, src1t);
    auto t0 = std::chrono::steady_clock::now();
    int r = g5_dispatch(ith, nth, w, M, K, src1, nb11, N, dst, nb1, tp, src1t);
    int b = N < 64 ? N : 64; g_prof.t[b] += std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count(); g_prof.c[b]++;
    return r;
}
static int g5_dispatch(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N,
                       float* dst, size_t nb1, void* tp, const void* src1t) {
    if (ggml_g5_enabled() == 2) return ((SHARE & 1) && nth <= MAXT) ? sdot_mul_mat_shared(ith, nth, w, M, K, src1, nb11, N, dst, nb1, (ggml_threadpool*)tp, src1t)
                                                                     : sdot_mul_mat(ith, nth, w, M, K, src1, nb11, N, dst, nb1);
    if (SHARE && nth <= MAXT) return g5_mul_mat_shared(ith, nth, w, M, K, src1, nb11, N, dst, nb1, (ggml_threadpool*)tp, src1t);
    return g5_mul_mat_old(ith, nth, w, M, K, src1, nb11, N, dst, nb1);
}
