// Synthetic microbenchmark: lane-matched ternary LUT GEMM (idea A) vs int8 SDOT ternary GEMM on M1 NEON.
// Y[M][N] (int32) = W[M][K] (ternary) * X[K][N] (int8). No model. See MANIFEST.md.
#include <arm_neon.h>
#include <atomic>
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <thread>
#include <vector>

static double now_ns() {
    return std::chrono::duration<double, std::nano>(std::chrono::steady_clock::now().time_since_epoch()).count();
}
static uint64_t rs = 88172645463325252ULL;  // seed fixed
static inline uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static void* amalloc(size_t n) { void* p = nullptr; if (posix_memalign(&p, 128, (n + 127) & ~size_t(127))) abort(); return p; }

// ---------------------------------------------------------------- thread pool (spinning, caller is thread 0)
struct Pool {
    int nt;
    std::vector<std::thread> th;
    std::atomic<int> gen{0}, done{0}, bcnt{0}, bgen{0};
    std::atomic<bool> quit{false};
    std::function<void(int)> job;
    explicit Pool(int n) : nt(n) {
        for (int t = 1; t < n; t++)
            th.emplace_back([this, t] {
                int seen = 0; unsigned spin = 0;
                for (;;) {
                    int g;
                    while ((g = gen.load(std::memory_order_acquire)) == seen) {
                        if (quit.load(std::memory_order_relaxed)) return;
                        if ((++spin & 0x3ff) == 0) std::this_thread::yield();
                    }
                    seen = g;
                    job(t);
                    done.fetch_add(1, std::memory_order_release);
                }
            });
    }
    ~Pool() { quit = true; for (auto& t : th) t.join(); }
    void barrier() {
        int g = bgen.load(std::memory_order_acquire);
        if (bcnt.fetch_add(1) + 1 == nt) { bcnt.store(0); bgen.fetch_add(1, std::memory_order_release); }
        else while (bgen.load(std::memory_order_acquire) == g) {}
    }
    void run(const std::function<void(int)>& f) {
        if (nt == 1) { f(0); return; }
        job = f; done.store(0);
        gen.fetch_add(1, std::memory_order_release);
        f(0);
        while (done.load(std::memory_order_acquire) != nt - 1) {}
    }
};

// ---------------------------------------------------------------- data
struct Data {
    int M, K;
    int8_t* W8;        // [M][K] ternary true values, row stride K (reference only)
    int8_t* W8p;       // [M][WS] ternary int8, padded stride (SDOT int8 variant)
    uint8_t* W2p;      // [M][K/4+16] packed code w+1, 4 per byte, plane s of 16 at bits 2s per 64-chunk
    int WS, W2S;
    uint8_t* idx[2];   // lut index arrays for R=8 (idx[0]) and R=4 (idx[1]) with GT stored in the struct below
};

static constexpr int PADB = 128;

// ---------------------------------------------------------------- LUT kernel
template <int NV, int GT>
static inline void build_tables(int16_t* T, const int8_t* X, int NP, int k0, int nt) {
    for (int g = 0; g < GT; g++) {
        const int k = k0 + 4 * g;
        int16_t* Tg = T + (size_t)g * 81 * 8 * NV;
        for (int u = 0; u < NV; u++) {
            const int8_t* xp = X + (size_t)k * NP + nt * 8 * NV + 8 * u;
            int16x8_t x0 = vmovl_s8(vld1_s8(xp)), x1 = vmovl_s8(vld1_s8(xp + NP));
            int16x8_t x2 = vmovl_s8(vld1_s8(xp + 2 * NP)), x3 = vmovl_s8(vld1_s8(xp + 3 * NP));
            int16x8_t P[9], Q[9];
            const int16x8_t z = vdupq_n_s16(0);
            P[0] = vnegq_s16(vaddq_s16(x0, x1)); P[1] = vnegq_s16(x0); P[2] = vsubq_s16(x1, x0);
            P[3] = vnegq_s16(x1); P[4] = z; P[5] = x1; P[6] = vsubq_s16(x0, x1); P[7] = x0; P[8] = vaddq_s16(x0, x1);
            Q[0] = vnegq_s16(vaddq_s16(x2, x3)); Q[1] = vnegq_s16(x2); Q[2] = vsubq_s16(x3, x2);
            Q[3] = vnegq_s16(x3); Q[4] = z; Q[5] = x3; Q[6] = vsubq_s16(x2, x3); Q[7] = x2; Q[8] = vaddq_s16(x2, x3);
            for (int i = 0; i < 9; i++)
                for (int j = 0; j < 9; j++)
                    vst1q_s16(Tg + (size_t)(i * 9 + j) * 8 * NV + 8 * u, vaddq_s16(P[i], Q[j]));
        }
    }
}

// R rows x NV*8 lanes over GT groups; int16 accumulators in registers, widened to int32 once per GT groups.
template <int R, int NV, int GT>
static inline void lut_rows(const uint8_t* __restrict idx, const int16_t* __restrict T, int32_t* __restrict y, bool first) {
    int16x8_t a[R][NV];
    for (int r = 0; r < R; r++) for (int u = 0; u < NV; u++) a[r][u] = vdupq_n_s16(0);
    for (int g = 0; g < GT; g++) {
        const int16_t* Tg = T + (size_t)g * 81 * 8 * NV;
        uint64_t v;
        if constexpr (R == 8) memcpy(&v, idx + g * 8, 8); else { uint32_t v4; memcpy(&v4, idx + g * 4, 4); v = v4; }
#pragma unroll
        for (int r = 0; r < R; r++) {
            const unsigned i = (unsigned)((v >> (8 * r)) & 0xff);
#pragma unroll
            for (int u = 0; u < NV; u++) a[r][u] = vaddq_s16(a[r][u], vld1q_s16(Tg + (size_t)i * 8 * NV + 8 * u));
        }
    }
    for (int r = 0; r < R; r++)
        for (int u = 0; u < NV; u++) {
            int32_t* yp = y + r * 8 * NV + 8 * u;
            int32x4_t lo = vmovl_s16(vget_low_s16(a[r][u])), hi = vmovl_high_s16(a[r][u]);
            if (!first) { lo = vaddq_s32(lo, vld1q_s32(yp)); hi = vaddq_s32(hi, vld1q_s32(yp + 4)); }
            vst1q_s32(yp, lo); vst1q_s32(yp + 4, hi);
        }
}

struct LutCfg { const char* name; int NV, R, GT; bool ksplit; };

struct LutBuf {  // per-config buffers
    int16_t* T[16]; int32_t* Y[16]; size_t ysz;
};

template <int R, int NV, int GT>
static void lut_run(Pool& pool, bool ksplit, bool lookup, const uint8_t* idx, const int8_t* X, int NP, int M, int K, int ntiles,
                    LutBuf& buf) {
    const int nthr = pool.nt;
    const int ktiles = K / (4 * GT), rbs = M / R;
    const size_t ystride = (size_t)ntiles * M * 8 * NV;
    pool.run([&](int t) {
        int16_t* T = buf.T[t];
        int t0 = 0, t1 = ktiles, rb0 = 0, rb1 = rbs;
        int32_t* Y = buf.Y[0];
        if (ksplit) { t0 = (int)((long)ktiles * t / nthr); t1 = (int)((long)ktiles * (t + 1) / nthr); Y = buf.Y[t]; }
        else { rb0 = (int)((long)rbs * t / nthr); rb1 = (int)((long)rbs * (t + 1) / nthr); }
        for (int tile = t0; tile < t1; tile++)
            for (int nt = 0; nt < ntiles; nt++) {
                build_tables<NV, GT>(T, X, NP, tile * 4 * GT, nt);
                if (!lookup) continue;
                for (int rb = rb0; rb < rb1; rb++)
                    lut_rows<R, NV, GT>(idx + ((size_t)tile * rbs + rb) * GT * R, T,
                                        Y + ((size_t)nt * M + (size_t)rb * R) * 8 * NV, tile == t0);
            }
        if (ksplit && lookup) {
            pool.barrier();
            const size_t n4 = ystride / 4;  // int32x4 units
            size_t a0 = n4 * t / nthr, a1 = n4 * (t + 1) / nthr;
            for (size_t i = a0; i < a1; i++) {
                int32x4_t s = vld1q_s32(buf.Y[0] + 4 * i);
                for (int p = 1; p < nthr; p++) s = vaddq_s32(s, vld1q_s32(buf.Y[p] + 4 * i));
                vst1q_s32(buf.Y[0] + 4 * i, s);
            }
        }
    });
}


// ---------------------------------------------------------------- g = 5 LUT kernel (243 entries x 8 int16 = 3.9 KB per group)
// code = ((w0+1)*3+(w1+1))*27 + ((w2+1)*3+(w3+1))*3 + (w4+1); X padded to Kp (multiple of 5*GT) with zeros.
template <int GT>
static inline void build5(int16_t* T, const int8_t* X, int NP, int k0, int nt) {
    for (int g = 0; g < GT; g++) {
        const int k = k0 + 5 * g;
        int16_t* Tg = T + (size_t)g * 243 * 8;
        const int8_t* xp = X + (size_t)k * NP + nt * 8;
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
// R in {8,16} rows; index bytes per group: R; R=16 reads two u64.
template <int R, int GT, int PF = 0>
static inline void lut5_rows(const uint8_t* __restrict idx, const int16_t* __restrict T, int32_t* __restrict y, bool first) {
    int16x8_t a[R];
    for (int r = 0; r < R; r++) a[r] = vdupq_n_s16(0);
    for (int g = 0; g < GT; g++) {
        const char* Tg = (const char*)(T + (size_t)g * 243 * 8);
        uint64_t v, u = 0;
        if constexpr (PF > 0) __builtin_prefetch(idx + g * R + PF);
        memcpy(&v, idx + g * R, 8);
        if constexpr (R == 16) memcpy(&u, idx + g * R + 8, 8);
#pragma unroll
        for (int r = 0; r < 8; r++) a[r] = vaddq_s16(a[r], vld1q_s16((const int16_t*)(Tg + (((v >> (8 * r)) & 0xff) << 4))));
        if constexpr (R == 16) {
#pragma unroll
            for (int r = 0; r < 8; r++) a[8 + r] = vaddq_s16(a[8 + r], vld1q_s16((const int16_t*)(Tg + (((u >> (8 * r)) & 0xff) << 4))));
        }
    }
    for (int r = 0; r < R; r++) {
        int32_t* yp = y + r * 8;
        int32x4_t lo = vmovl_s16(vget_low_s16(a[r])), hi = vmovl_high_s16(a[r]);
        if (!first) { lo = vaddq_s32(lo, vld1q_s32(yp)); hi = vaddq_s32(hi, vld1q_s32(yp + 4)); }
        vst1q_s32(yp, lo); vst1q_s32(yp + 4, hi);
    }
}
template <int R, int GT, int PF = 0>
__attribute__((noinline)) static void lut5_run(bool lookup, const uint8_t* idx, const int8_t* X, int NP, int M, int Kp, int ntiles, int16_t* T, int32_t* Y) {
    const int ktiles = Kp / (5 * GT), rbs = M / R;
    for (int tile = 0; tile < ktiles; tile++)
        for (int nt = 0; nt < ntiles; nt++) {
            build5<GT>(T, X, NP, tile * 5 * GT, nt);
            if (!lookup) continue;
            for (int rb = 0; rb < rbs; rb++)
                lut5_rows<R, GT, PF>(idx + ((size_t)tile * rbs + rb) * GT * R, T, Y + ((size_t)nt * M + (size_t)rb * R) * 8, tile == 0);
        }
}
// Multi-thread version (T > 1): row-parallel like the real kernel without sharing (G5_SHARE=0): every thread builds every table into its
// own buffer (T + t * GT*243*8) and does its own row-block range. With T = 1 the single-thread lut5_run above is used unchanged.
template <int R, int GT, int PF = 0>
__attribute__((noinline)) static void lut5_run_mt(Pool& pool, bool lookup, const uint8_t* idx, const int8_t* X, int NP, int M, int Kp, int ntiles, int16_t* T, int32_t* Y) {
    const int ktiles = Kp / (5 * GT), rbs = M / R, nth = pool.nt;
    pool.run([&](int t) {
        int16_t* Tt = T + (size_t)t * GT * 243 * 8;
        const int rb0 = (int)((long)rbs * t / nth), rb1 = (int)((long)rbs * (t + 1) / nth);
        for (int tile = 0; tile < ktiles; tile++)
            for (int nt = 0; nt < ntiles; nt++) {
                build5<GT>(Tt, X, NP, tile * 5 * GT, nt);
                if (!lookup) continue;
                for (int rb = rb0; rb < rb1; rb++)
                    lut5_rows<R, GT, PF>(idx + ((size_t)tile * rbs + rb) * GT * R, Tt, Y + ((size_t)nt * M + (size_t)rb * R) * 8, tile == 0);
            }
    });
}

// Dot step: SDOT, or (built with -DNODOT) the widening multiply-add path a core without SDOT must use.
#ifdef NODOT
#define DOT_NAME "nodot"
#else
#define DOT_NAME "sdot"
#endif

// ---------------------------------------------------------------- SDOT kernels
// R rows x NT tokens, K-loop, accumulators int32x4 (hsum at the end). PACK: 2-bit codes (w+1) unpacked in-register.
template <int R, int NT, bool PACK>
static inline void sdot_blk(const uint8_t* __restrict Wp, size_t ws, const int8_t* __restrict XT, size_t xs, int K,
                            const int32_t* S, int32_t* out, int ostride) {
    int32x4_t acc[R][NT];
    for (int r = 0; r < R; r++) for (int n = 0; n < NT; n++) acc[r][n] = vdupq_n_s32(0);
    const uint8x16_t m3 = vdupq_n_u8(3);
#ifdef NODOT
    int16x8_t a16[R][NT];  // 32 products of |x| <= 127 per int16 lane between flushes (every 256 K): no overflow
    for (int r = 0; r < R; r++) for (int n = 0; n < NT; n++) a16[r][n] = vdupq_n_s16(0);
#endif
    for (int k = 0; k < K; k += 64) {
        uint8x16_t p[R];
        if constexpr (PACK) { for (int r = 0; r < R; r++) p[r] = vld1q_u8(Wp + r * ws + k / 4); }
#pragma unroll
        for (int s = 0; s < 4; s++) {
            int8x16_t w[R];
#pragma unroll
            for (int r = 0; r < R; r++) {
                if constexpr (PACK) {
                    uint8x16_t q = (s == 0) ? vandq_u8(p[r], m3) : (s == 1) ? vandq_u8(vshrq_n_u8(p[r], 2), m3)
                                 : (s == 2) ? vandq_u8(vshrq_n_u8(p[r], 4), m3) : vshrq_n_u8(p[r], 6);
                    w[r] = vreinterpretq_s8_u8(q);
                } else w[r] = vld1q_s8((const int8_t*)(Wp + r * ws + k + 16 * s));
            }
#pragma unroll
            for (int n = 0; n < NT; n++) {
                int8x16_t a = vld1q_s8(XT + n * xs + k + 16 * s);
#pragma unroll
#ifdef NODOT
                for (int r = 0; r < R; r++) {  
                    int16x8_t p = vmull_s8(vget_low_s8(w[r]), vget_low_s8(a));
                    a16[r][n] = vaddq_s16(a16[r][n], vmlal_high_s8(p, w[r], a));
                }
#else
                for (int r = 0; r < R; r++) acc[r][n] = vdotq_s32(acc[r][n], w[r], a);
#endif
            }
        }
#ifdef NODOT
        if ((k & 255) == 192 || k + 64 >= K)
            for (int r = 0; r < R; r++) for (int n = 0; n < NT; n++) { acc[r][n] = vpadalq_s16(acc[r][n], a16[r][n]); a16[r][n] = vdupq_n_s16(0); }
#endif
    }
    for (int r = 0; r < R; r++)
        for (int n = 0; n < NT; n++) {
            int32_t v = vaddvq_s32(acc[r][n]);
            if constexpr (PACK) v -= S[n];
            out[(size_t)r * ostride + n] = v;
        }
}

template <int R, int NT, bool PACK>
static void sdot_run(Pool& pool, const Data& d, const int8_t* XT, size_t xs, const int32_t* S, int N, int32_t* out) {
    const int M = d.M, K = d.K, nth = pool.nt;
    const int rbs = M / R;
    pool.run([&](int t) {
        int rb0 = (int)((long)rbs * t / nth), rb1 = (int)((long)rbs * (t + 1) / nth);
        for (int tg = 0; tg < N; tg += NT)
            for (int rb = rb0; rb < rb1; rb++) {
                const uint8_t* wp = PACK ? d.W2p + (size_t)rb * R * d.W2S : (const uint8_t*)(d.W8p + (size_t)rb * R * d.WS);
                sdot_blk<R, NT, PACK>(wp, PACK ? d.W2S : d.WS, XT + (size_t)tg * xs, xs, K, S + tg,
                                      out + (size_t)rb * R * N + tg, N);
            }
    });
}

// SDOT peak: 16 independent accumulators, ns per vdotq
static double sdot_peak_ns() {
    int32x4_t a[16];
    for (int i = 0; i < 16; i++) a[i] = vdupq_n_s32(i);
    volatile int8_t seed = 3;
    int8x16_t x = vdupq_n_s8(seed), y = vdupq_n_s8(seed + 1);
    asm volatile("" : "+w"(x), "+w"(y));  // opaque to the optimiser, loop body is then only 16 SDOT
    const long iters = 20000000;
    double best = 1e9;
    for (int rep = 0; rep < 5; rep++) {
        double t0 = now_ns();
        for (long i = 0; i < iters; i++) {
#pragma unroll
            for (int j = 0; j < 16; j++) a[j] = vdotq_s32(a[j], x, y);
        }
        double dt = (now_ns() - t0) / (iters * 16.0);
        best = std::min(best, dt);
    }
    int32x4_t s = a[0];
    for (int j = 1; j < 16; j++) s = vaddq_s32(s, a[j]);
    if (vgetq_lane_s32(s, 0) == 12345) printf(" ");
    return best;
}

// ---------------------------------------------------------------- main
static void evict() {
    static size_t n = 96u << 20; static uint8_t* b = nullptr;
    if (!b) { b = (uint8_t*)amalloc(n); memset(b, 1, n); }
    for (size_t i = 0; i < n; i += 64) b[i]++;
    asm volatile("" ::: "memory");
}

struct Result { double med, mn; std::vector<double> all; };
static Result timeit(const std::function<void()>& f, int reps, bool cold) {
    for (int i = 0; i < 3; i++) f();
    std::vector<double> v;
    for (int i = 0; i < reps; i++) {
        if (cold) evict();
        double t0 = now_ns(); f(); v.push_back((now_ns() - t0) * 1e-6);
    }
    std::vector<double> s = v; std::sort(s.begin(), s.end());
    return {s[s.size() / 2], s[0], v};
}

int main(int argc, char** argv) {
    if (argc < 6) { fprintf(stderr, "usage: bench M K T warm|cold reps [session]\n"); return 1; }
    const int M = atoi(argv[1]), K = atoi(argv[2]), T = atoi(argv[3]);
    const bool cold = !strcmp(argv[4], "cold");
    const int reps = atoi(argv[5]);
    const int session = argc > 6 ? atoi(argv[6]) : 1;
    const int Ns[3] = {8, 16, 64};
    const int NMAX = 64;

    // weights
    Data d; d.M = M; d.K = K; d.WS = K + PADB; d.W2S = K / 4 + 16;
    d.W8 = (int8_t*)amalloc((size_t)M * K);
    d.W8p = (int8_t*)amalloc((size_t)M * d.WS);
    d.W2p = (uint8_t*)amalloc((size_t)M * d.W2S);
    memset(d.W8p, 0, (size_t)M * d.WS); memset(d.W2p, 0, (size_t)M * d.W2S);
    for (size_t i = 0; i < (size_t)M * K; i++) d.W8[i] = (int8_t)((int)(rnd() % 3) - 1);
    for (int m = 0; m < M; m++) {
        memcpy(d.W8p + (size_t)m * d.WS, d.W8 + (size_t)m * K, K);
        for (int c = 0; c < K / 64; c++)
            for (int j = 0; j < 16; j++) {
                uint8_t b = 0;
                for (int s = 0; s < 4; s++) b |= (uint8_t)((d.W8[(size_t)m * K + c * 64 + 16 * s + j] + 1) << (2 * s));
                d.W2p[(size_t)m * d.W2S + c * 16 + j] = b;
            }
    }
    // activations int8 [K][NMAX], values in [-127,127]
    std::vector<int8_t> Xk((size_t)K * NMAX);
    for (auto& x : Xk) x = (int8_t)((int)(rnd() % 255) - 127);

    // LUT index arrays for each (R, GT) used
    struct IdxKey { int R, GT; uint8_t* p; };
    std::vector<IdxKey> idxs;
    auto get_idx = [&](int R, int GT) -> const uint8_t* {
        for (auto& k : idxs) if (k.R == R && k.GT == GT) return k.p;
        uint8_t* p = (uint8_t*)amalloc((size_t)M * K / 4);
        const int rbs = M / R, ktiles = K / (4 * GT);
        for (int tile = 0; tile < ktiles; tile++)
            for (int rb = 0; rb < rbs; rb++)
                for (int g = 0; g < GT; g++)
                    for (int r = 0; r < R; r++) {
                        const int8_t* w = d.W8 + (size_t)(rb * R + r) * K + tile * 4 * GT + 4 * g;
                        p[((size_t)tile * rbs + rb) * GT * R + g * R + r] =
                            (uint8_t)((w[0] + 1) * 27 + (w[1] + 1) * 9 + (w[2] + 1) * 3 + (w[3] + 1));
                    }
        idxs.push_back({R, GT, p});
        return p;
    };

    Pool pool(T);
    const double peak_ns = sdot_peak_ns();  // 1T ns per SDOT
    printf("{\"type\":\"meta\",\"M\":%d,\"K\":%d,\"T\":%d,\"mode\":\"%s\",\"reps\":%d,\"session\":%d,\"sdot_peak_ns_1T\":%.5f}\n",
           M, K, T, argv[4], reps, session, peak_ns);

    for (int N : Ns) {
        // reference
        std::vector<int32_t> ref((size_t)M * N, 0);
        {
            std::vector<int8_t> Xr((size_t)N * K);
            for (int n = 0; n < N; n++) for (int k = 0; k < K; k++) Xr[(size_t)n * K + k] = Xk[(size_t)k * NMAX + n];
            for (int m = 0; m < M; m++) {
                const int8_t* w = d.W8 + (size_t)m * K;
                for (int n = 0; n < N; n++) {
                    const int8_t* x = &Xr[(size_t)n * K];
                    int32_t s = 0;
                    for (int k = 0; k < K; k++) s += (int)w[k] * (int)x[k];
                    ref[(size_t)m * N + n] = s;
                }
            }
        }
        const double macs = (double)M * K * N;
        auto emit = [&](const char* name, const Result& r, double loads, bool ok, bool sd, const char* extra) {
            const double c = loads > 0 ? r.med * 1e6 * T / loads : 0;
            const double gm = macs / (r.med * 1e6);  // GMAC/s (ns->: macs/ (ms*1e6 ns))
            const double frac = gm / (T * 16.0 / peak_ns);
            printf("{\"type\":\"cell\",\"kernel\":\"%s\",\"M\":%d,\"K\":%d,\"N\":%d,\"T\":%d,\"mode\":\"%s\",\"session\":%d,"
                   "\"ms_med\":%.5f,\"ms_min\":%.5f,\"c_ns_per_128bit_load\":%.4f,\"gmac_s_useful\":%.2f,\"frac_sdot_peak\":%.3f,"
                   "\"correct\":%s%s,\"ms_all\":[",
                   name, M, K, N, T, argv[4], session, r.med, r.mn, c, gm, frac, ok ? "true" : "false", extra);
            for (size_t i = 0; i < r.all.size(); i++) printf("%s%.5f", i ? "," : "", r.all[i]);
            printf("]}\n");
            (void)sd; fflush(stdout);
        };

        // ---- LUT variants
        std::vector<int16_t*> Tbufs; LutBuf buf;
        auto alloc_buf = [&](int NV, int GT, bool ksplit, int ntiles) {
            for (int t = 0; t < T; t++) buf.T[t] = (int16_t*)amalloc((size_t)GT * 81 * 8 * NV * 2);
            buf.ysz = (size_t)ntiles * M * 8 * NV;
            for (int t = 0; t < (ksplit ? T : 1); t++) buf.Y[t] = (int32_t*)amalloc(buf.ysz * 4);
        };
        auto free_buf = [&](bool ksplit) {
            for (int t = 0; t < T; t++) free(buf.T[t]);
            for (int t = 0; t < (ksplit ? T : 1); t++) free(buf.Y[t]);
        };
        auto run_lut = [&](const char* name, int NV, int R, int GT, bool ksplit, bool lookup, bool check) {
            if (ksplit && T == 1) return;
            const int tile_n = 8 * NV, ntiles = (N + tile_n - 1) / tile_n, NP = ntiles * tile_n;
            std::vector<int8_t> X((size_t)K * NP, 0);
            for (int k = 0; k < K; k++) for (int n = 0; n < N; n++) X[(size_t)k * NP + n] = Xk[(size_t)k * NMAX + n];
            const uint8_t* idx = get_idx(R, GT);
            alloc_buf(NV, GT, ksplit, ntiles);
            std::function<void()> f;
#define CASE(R_, NV_, GT_) if (R == R_ && NV == NV_ && GT == GT_) f = [&] { lut_run<R_, NV_, GT_>(pool, ksplit, lookup, idx, X.data(), NP, M, K, ntiles, buf); };
            CASE(8, 1, 32) CASE(4, 1, 32) CASE(4, 2, 32) CASE(8, 1, 16) CASE(8, 1, 64) CASE(8, 2, 16) CASE(4, 1, 64) CASE(4, 2, 64) CASE(8, 2, 32)
            f();
            bool ok = true;
            if (lookup) {
                const int32_t* Y = buf.Y[0];
                for (int m = 0; m < M && ok; m++)
                    for (int n = 0; n < N; n++) {
                        int32_t got = Y[((size_t)(n / tile_n) * M + m) * tile_n + (n % tile_n)];
                        if (got != ref[(size_t)m * N + n]) { ok = false; break; }
                    }
            }
            Result r = timeit(f, reps, cold);
            const double loads = lookup ? (double)M * (K / 4) * ntiles * NV : 0;
            char ex[128]; snprintf(ex, sizeof ex, ",\"lookup\":%s", lookup ? "true" : "false");
            emit(name, r, loads, lookup ? ok : true, false, ex);
            free_buf(ksplit);
            (void)check;
        };
        run_lut("lutA_g4_R8_G64", 1, 8, 64, false, true, true);
        auto run5 = [&](const char* name, int R, int GT, bool lookup, int PF = 0) {
            const int ntiles = (N + 7) / 8, NP = ntiles * 8, Kp = (K + 5 * GT - 1) / (5 * GT) * (5 * GT);
            std::vector<int8_t> X((size_t)Kp * NP, 0);
            for (int k = 0; k < K; k++) for (int n = 0; n < N; n++) X[(size_t)k * NP + n] = Xk[(size_t)k * NMAX + n];
            const int rbs = M / R, ktiles = Kp / (5 * GT);
            std::vector<uint8_t> id((size_t)M * Kp / 5);
            auto w = [&](int m, int k) { return k < K ? (int)d.W8[(size_t)m * K + k] + 1 : 1; };
            for (int tile = 0; tile < ktiles; tile++) for (int rb = 0; rb < rbs; rb++) for (int g = 0; g < GT; g++) for (int r = 0; r < R; r++) {
                int m = rb * R + r, k = tile * 5 * GT + 5 * g;
                id[((size_t)tile * rbs + rb) * GT * R + g * R + r] = (uint8_t)(((w(m,k) * 3 + w(m,k+1)) * 27) + (w(m,k+2) * 3 + w(m,k+3)) * 3 + w(m,k+4));
            }
            int16_t* T5 = (int16_t*)amalloc((size_t)GT * 243 * 16 * pool.nt);  // one table buffer per thread
            int32_t* Y = (int32_t*)amalloc((size_t)ntiles * M * 8 * 4);
            std::function<void()> f;
#define C5(R_, GT_) if (R == R_ && GT == GT_ && PF == 0) f = [&] { if (pool.nt > 1) lut5_run_mt<R_, GT_>(pool, lookup, id.data(), X.data(), NP, M, Kp, ntiles, T5, Y); else lut5_run<R_, GT_>(lookup, id.data(), X.data(), NP, M, Kp, ntiles, T5, Y); };
            C5(8, 16) C5(8, 24) C5(8, 32) C5(16, 16) C5(16, 24) C5(16, 32) C5(16, 48)
#define C5P(R_, GT_, PF_) if (R == R_ && GT == GT_ && PF == PF_) f = [&] { if (pool.nt > 1) lut5_run_mt<R_, GT_, PF_>(pool, lookup, id.data(), X.data(), NP, M, Kp, ntiles, T5, Y); else lut5_run<R_, GT_, PF_>(lookup, id.data(), X.data(), NP, M, Kp, ntiles, T5, Y); };
            C5P(16, 24, 256) C5P(16, 24, 1024) C5P(16, 48, 1024)
            f();
            bool ok = true;
            if (lookup) for (int m = 0; m < M && ok; m++) for (int n = 0; n < N; n++)
                if (Y[((size_t)(n / 8) * M + m) * 8 + (n % 8)] != ref[(size_t)m * N + n]) { ok = false; break; }
            Result r = timeit(f, reps, cold);
            const double loads = lookup ? (double)M * (Kp / 5) * ntiles : 0;
            char ex[128]; snprintf(ex, sizeof ex, ",\"lookup\":%s", lookup ? "true" : "false");
            emit(name, r, loads, ok, false, ex);
            free(T5); free(Y);
        };
        run5("lut5_R8_G16", 8, 16, true);  run5("lut5_R8_G24", 8, 24, true);  run5("lut5_R8_G32", 8, 32, true);
        run5("lut5_R16_G16", 16, 16, true); run5("lut5_R16_G24", 16, 24, true); run5("lut5_R16_G32", 16, 32, true);
        run5("lut5_R16_G48", 16, 48, true); run5("lut5_R16_G24_pf256", 16, 24, true, 256); run5("lut5_R16_G24_pf1024", 16, 24, true, 1024); run5("lut5_R16_G48_pf1024", 16, 48, true, 1024);
        run5("lut5_R16_G24_buildonly", 16, 24, false);

        // ---- SDOT variants. acts transposed XT[n][K], stride K+PADB; S[n] = sum_k x
        const size_t xs = K + PADB;
        int8_t* XT = (int8_t*)amalloc((size_t)N * xs);
        memset(XT, 0, (size_t)N * xs);
        std::vector<int32_t> S(N, 0);
        for (int n = 0; n < N; n++) for (int k = 0; k < K; k++) { XT[(size_t)n * xs + k] = Xk[(size_t)k * NMAX + n]; S[n] += Xk[(size_t)k * NMAX + n]; }
        std::vector<int32_t> out((size_t)M * N);
        auto run_sdot = [&](const char* name, int R, int NT, bool pack) {
            if (N % NT) return;
            std::function<void()> f;
#define SC(R_, NT_, P_) if (R == R_ && NT == NT_ && pack == P_) f = [&] { sdot_run<R_, NT_, P_>(pool, d, XT, xs, S.data(), N, out.data()); };
            SC(8, 1, false) SC(4, 2, false) SC(4, 4, false) SC(2, 8, false) SC(8, 1, true) SC(4, 2, true) SC(4, 4, true) SC(2, 8, true)
            SC(4, 1, false) SC(4, 1, true) SC(3, 4, false) SC(3, 4, true) SC(6, 2, false) SC(6, 2, true)
            if (!f) { fprintf(stderr, "no kernel %s\n", name); return; }
            f();
            bool ok = (out == ref);
            Result r = timeit(f, reps, cold);
            emit(name, r, 0, ok, true, "");
        };
        struct SD { int R, NT; };
        const SD cands[] = {{4, 2}, {3, 4}, {4, 4}, {2, 8}};
        for (auto c : cands)
            for (int pack = 0; pack < 2; pack++) {
                char nm[64]; snprintf(nm, sizeof nm, DOT_NAME "_%s_R%d_NT%d", pack ? "pk2" : "i8", c.R, c.NT);
                if ((c.R == 6 && M % 6) ) continue;
                if (M % c.R) continue;
                run_sdot(nm, c.R, c.NT, pack);
            }
        free(XT);
    }
    return 0;
}
