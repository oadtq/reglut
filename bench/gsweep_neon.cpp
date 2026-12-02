// g-sweep: ternary LUT GEMM with g = 3,4,5,6 trits per table index on M1 NEON. Y[M][N=8] int32 = W[M][K] (ternary) * X[K][N] (int8).
// Independent of kernel_bench_neon.cpp (code copied/generalised). Every kernel is checked bit-exact vs a scalar int32 reference.
//
// Encodings (code = sum_j (w_j+1) * 3^(g-1-j), first trit most significant; table entry T[c] = sum_j w_j x_j, 8 int16 lanes = 8 tokens):
//   g=3: 27 entries,  uint8 index.   g=4: 81 entries, uint8.   g=5: 243 entries, uint8.
//   g=6: 3^6 = 729 > 256. Two encodings:
//     "full" : 729-entry table (11.7 KB per group), uint16 index (2 B per 6 weights = 2.67 bit/weight).
//     "half" : sign-symmetric table. T[728-c] = -T[c], so only c<=364 is stored (365 entries, 5.8 KB per group). The index stream
//              is a uint16 half-index h (= c or 728-c) plus an int16 sign array (+1/-1, 4 B per 6 weights); lookup is acc += T[h]*sign
//              via vmlaq_s16 with the sign loaded by LD1R. More instructions per lookup, half the table footprint.
// int16 accumulators flush to int32 once per tile of GT groups; g*GT <= 258 keeps |sum| <= 127*258 < 32768.
// Tail tile (K/g not a multiple of GT) runs with a runtime group count, so no padding beyond the last partial group (<= g-1 zeros).
#include <arm_neon.h>
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <memory>
#include <string>
#include <vector>

static double now_ns() { return std::chrono::duration<double, std::nano>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static uint64_t rs = 88172645463325252ULL;  // seed fixed
static inline uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static void* amalloc(size_t n) { void* p = nullptr; if (posix_memalign(&p, 128, (n + 127) & ~size_t(127))) abort(); return p; }

constexpr int pow3(int n) { return n == 0 ? 1 : 3 * pow3(n - 1); }
template <int G, bool HALF> constexpr int NENT() { return HALF ? (pow3(G) + 1) / 2 : pow3(G); }
template <int G> using idx_t = std::conditional_t<(G >= 6), uint16_t, uint8_t>;

// ---------------------------------------------------------------- table build
template <int G, bool HALF>
static inline __attribute__((always_inline)) void build(int16_t* T, const int8_t* X, int NP, int k0, int nt, int gt) {
    constexpr int ha = G / 2, hb = G - ha, NA = pow3(ha), NB = pow3(hb);
    constexpr int NE = NENT<G, HALF>();
    for (int g = 0; g < gt; g++) {
        const int k = k0 + g * G;
        int16_t* Tg = T + (size_t)g * NE * 8;
        int16x8_t x[G];
        for (int j = 0; j < G; j++) x[j] = vmovl_s8(vld1_s8(X + (size_t)(k + j) * NP + nt * 8));
        int16x8_t A[NA], B[NB];
        A[0] = vdupq_n_s16(0); B[0] = vdupq_n_s16(0);
        int na = 1;
        for (int j = 0; j < ha; j++) { for (int i = na - 1; i >= 0; i--) { int16x8_t v = A[i]; A[3 * i] = vsubq_s16(v, x[j]); A[3 * i + 1] = v; A[3 * i + 2] = vaddq_s16(v, x[j]); } na *= 3; }
        int nb = 1;
        for (int j = 0; j < hb; j++) { for (int i = nb - 1; i >= 0; i--) { int16x8_t v = B[i]; B[3 * i] = vsubq_s16(v, x[ha + j]); B[3 * i + 1] = v; B[3 * i + 2] = vaddq_s16(v, x[ha + j]); } nb *= 3; }
        for (int a = 0; a < NA; a++)
            for (int b = 0; b < NB; b++) {
                const int c = a * NB + b;
                if (HALF && c >= NE) continue;
                vst1q_s16(Tg + (size_t)c * 8, vaddq_s16(A[a], B[b]));
            }
    }
}

// ---------------------------------------------------------------- lookup: R rows x 8 tokens over gt groups
template <int G, int R, bool HALF>
static inline __attribute__((always_inline)) void rows(const idx_t<G>* __restrict idx, const int16_t* __restrict sg, const int16_t* __restrict T,
                                                       int32_t* __restrict y, bool first, int gt) {
    constexpr int NE = NENT<G, HALF>();
    constexpr int PER = 8 / sizeof(idx_t<G>);  // indices per u64
    constexpr int NW = R / PER;
    int16x8_t a[R];
    for (int r = 0; r < R; r++) a[r] = vdupq_n_s16(0);
    for (int g = 0; g < gt; g++) {
        const char* Tg = (const char*)(T + (size_t)g * NE * 8);
        uint64_t v[NW];
        for (int w = 0; w < NW; w++) memcpy(&v[w], idx + (size_t)g * R + w * PER, 8);
#pragma unroll
        for (int r = 0; r < R; r++) {
            const unsigned i = (unsigned)((v[r / PER] >> (8 * sizeof(idx_t<G>) * (r % PER))) & (sizeof(idx_t<G>) == 1 ? 0xffu : 0xffffu));
            const int16x8_t t = vld1q_s16((const int16_t*)(Tg + ((size_t)i << 4)));
            if constexpr (HALF) a[r] = vmlaq_s16(a[r], t, vld1q_dup_s16(sg + (size_t)g * R + r));
            else a[r] = vaddq_s16(a[r], t);
        }
    }
    for (int r = 0; r < R; r++) {
        int32_t* yp = y + r * 8;
        int32x4_t lo = vmovl_s16(vget_low_s16(a[r])), hi = vmovl_high_s16(a[r]);
        if (!first) { lo = vaddq_s32(lo, vld1q_s32(yp)); hi = vaddq_s32(hi, vld1q_s32(yp + 4)); }
        vst1q_s32(yp, lo); vst1q_s32(yp + 4, hi);
    }
}

template <int G, int R, int GT, bool HALF>
__attribute__((noinline)) static void run(bool lookup, const idx_t<G>* idx, const int16_t* sg, const int8_t* X, int NP, int M, int ngroups, int ntiles,
                                          int16_t* T, int32_t* Y) {
    const int rbs = M / R, kt = (ngroups + GT - 1) / GT;
    for (int tile = 0; tile < kt; tile++) {
        const int g0 = tile * GT, gt = std::min(GT, ngroups - g0);
        for (int nt = 0; nt < ntiles; nt++) {
            if (gt == GT) build<G, HALF>(T, X, NP, g0 * G, nt, GT); else build<G, HALF>(T, X, NP, g0 * G, nt, gt);
            if (!lookup) continue;
            for (int rb = 0; rb < rbs; rb++) {
                const size_t o = (size_t)g0 * rbs * R + (size_t)rb * gt * R;
                int32_t* yp = Y + ((size_t)nt * M + (size_t)rb * R) * 8;
                if (gt == GT) rows<G, R, HALF>(idx + o, sg + (HALF ? o : 0), T, yp, tile == 0, GT);
                else rows<G, R, HALF>(idx + o, sg + (HALF ? o : 0), T, yp, tile == 0, gt);
            }
        }
    }
}

// ---------------------------------------------------------------- harness
struct Kern { std::string name; int G, R, GT; bool half, lookup; std::function<void()> f; std::shared_ptr<void> keep; bool ok = true; size_t tbl_bytes = 0, idx_bytes = 0; };
struct Env { int M, K, N; std::vector<int8_t> W; std::vector<int8_t> Xk; std::vector<int32_t> ref; };

template <int G, int R, int GT, bool HALF>
static Kern make(const Env& e, bool lookup) {
    static_assert(G * GT <= 258, "int16 accumulator overflow");
    constexpr int NE = NENT<G, HALF>();
    const int M = e.M, K = e.K, N = e.N;
    const int ngroups = (K + G - 1) / G, Kp = ngroups * G, ntiles = (N + 7) / 8, NP = ntiles * 8, rbs = M / R;
    struct Buf { std::vector<int8_t> X; idx_t<G>* idx; int16_t* sg; int16_t* T; int32_t* Y; };
    auto b = std::shared_ptr<Buf>(new Buf{std::vector<int8_t>((size_t)Kp * NP, 0), nullptr, nullptr, nullptr, nullptr}, [](Buf* p) { free(p->idx); free(p->sg); free(p->T); free(p->Y); delete p; });
    for (int k = 0; k < K; k++) for (int n = 0; n < N; n++) b->X[(size_t)k * NP + n] = e.Xk[(size_t)k * 32 + n];
    b->idx = (idx_t<G>*)amalloc((size_t)M * ngroups * sizeof(idx_t<G>));
    b->sg = (int16_t*)amalloc((HALF ? (size_t)M * ngroups : 1) * 2);
    b->T = (int16_t*)amalloc((size_t)GT * NE * 16);
    b->Y = (int32_t*)amalloc((size_t)ntiles * M * 8 * 4);
    const int kt = (ngroups + GT - 1) / GT;
    for (int tile = 0; tile < kt; tile++) {
        const int g0 = tile * GT, gt = std::min(GT, ngroups - g0);
        for (int rb = 0; rb < rbs; rb++) for (int g = 0; g < gt; g++) for (int r = 0; r < R; r++) {
            const int m = rb * R + r, k = (g0 + g) * G;
            int c = 0;
            for (int j = 0; j < G; j++) c = c * 3 + (k + j < K ? e.W[(size_t)m * K + k + j] : 0) + 1;
            const size_t o = (size_t)g0 * rbs * R + (size_t)rb * gt * R + (size_t)g * R + r;
            if (HALF) { const bool neg = c > (pow3(G) - 1) / 2; b->idx[o] = (idx_t<G>)(neg ? pow3(G) - 1 - c : c); b->sg[o] = neg ? -1 : 1; }
            else b->idx[o] = (idx_t<G>)c;
        }
    }
    Kern k;
    char nm[64]; snprintf(nm, sizeof nm, "g%d%s_R%d_GT%d%s", G, HALF ? "h" : "", R, GT, lookup ? "" : "_build");
    k.name = nm; k.G = G; k.R = R; k.GT = GT; k.half = HALF; k.lookup = lookup;
    Buf* p = b.get();
    k.f = [=] { run<G, R, GT, HALF>(lookup, p->idx, p->sg, p->X.data(), NP, M, ngroups, ntiles, p->T, p->Y); };
    k.keep = b;
    k.tbl_bytes = (size_t)GT * NE * 16; k.idx_bytes = (size_t)M * ngroups * (sizeof(idx_t<G>) + (HALF ? 2 : 0));
    if (lookup) {
        k.f();
        for (int m = 0; m < M && k.ok; m++) for (int n = 0; n < N; n++)
            if (p->Y[((size_t)(n / 8) * M + m) * 8 + (n % 8)] != e.ref[(size_t)m * N + n]) { k.ok = false; break; }
    }
    return k;
}

static bool dispatch(const Env& e, int G, int R, int GT, bool H, bool lookup, Kern& out) {
#define CASE(G_, R_, GT_, H_) if (G == G_ && R == R_ && GT == GT_ && H == H_) { out = make<G_, R_, GT_, H_>(e, lookup); return true; }
    CASE(3, 16, 48, 0) CASE(3, 16, 64, 0) CASE(3, 16, 80, 0) CASE(3, 8, 64, 0) CASE(3, 8, 80, 0)
    CASE(4, 16, 32, 0) CASE(4, 16, 48, 0) CASE(4, 16, 64, 0) CASE(4, 8, 48, 0) CASE(4, 8, 64, 0)
    CASE(5, 16, 8, 0) CASE(5, 16, 12, 0) CASE(5, 16, 16, 0) CASE(5, 16, 24, 0) CASE(5, 16, 32, 0) CASE(5, 16, 48, 0) CASE(5, 8, 24, 0) CASE(5, 8, 32, 0)
    CASE(6, 16, 3, 0) CASE(6, 16, 4, 0) CASE(6, 16, 6, 0) CASE(6, 8, 3, 0) CASE(6, 8, 4, 0) CASE(6, 8, 6, 0) CASE(6, 8, 8, 0)
    CASE(6, 8, 10, 0) CASE(6, 8, 12, 0) CASE(6, 8, 14, 0) CASE(6, 16, 8, 0) CASE(6, 16, 10, 0) CASE(6, 16, 12, 0)
    CASE(6, 16, 6, 1) CASE(6, 16, 8, 1) CASE(6, 16, 12, 1) CASE(6, 16, 16, 1) CASE(6, 8, 8, 1) CASE(6, 8, 12, 1) CASE(6, 8, 16, 1) CASE(6, 8, 20, 1)
    return false;
}

static void evict() {
    static size_t n = 96u << 20; static uint8_t* b = nullptr;
    if (!b) { b = (uint8_t*)amalloc(n); memset(b, 1, n); }
    for (size_t i = 0; i < n; i += 64) b[i]++;
    asm volatile("" ::: "memory");
}

int main(int argc, char** argv) {
    if (argc < 7) { fprintf(stderr, "usage: gsweep M K warm|cold reps session cfg...   cfg = g:R:GT[:h]  e.g. 5:16:24 6:16:8:h\n"); return 1; }
    Env e; e.M = atoi(argv[1]); e.K = atoi(argv[2]); e.N = 8;
    const bool cold = !strcmp(argv[3], "cold"); const int reps = atoi(argv[4]), session = atoi(argv[5]);
    const int M = e.M, K = e.K, N = e.N;
    e.W.resize((size_t)M * K); for (auto& w : e.W) w = (int8_t)((int)(rnd() % 3) - 1);
    e.Xk.resize((size_t)K * 32); for (auto& x : e.Xk) x = (int8_t)((int)(rnd() % 255) - 127);
    e.ref.assign((size_t)M * N, 0);
    for (int m = 0; m < M; m++) for (int k = 0; k < K; k++) { const int w = e.W[(size_t)m * K + k]; if (w) for (int n = 0; n < N; n++) e.ref[(size_t)m * N + n] += w * e.Xk[(size_t)k * 32 + n]; }
    std::vector<Kern> ks;
    for (int a = 6; a < argc; a++) {
        int g, R, GT, h = 0;
        if (sscanf(argv[a], "%d:%d:%d:%d", &g, &R, &GT, &h) < 3 && 0) {}
        char hc = 0; sscanf(argv[a], "%d:%d:%d:%c", &g, &R, &GT, &hc); h = hc == 'h';
        Kern k;
        if (!dispatch(e, g, R, GT, h, true, k)) { fprintf(stderr, "no kernel %s\n", argv[a]); return 1; }
        Kern kb; dispatch(e, g, R, GT, h, false, kb);
        ks.push_back(std::move(k)); ks.push_back(std::move(kb));
    }
    printf("{\"type\":\"meta\",\"M\":%d,\"K\":%d,\"N\":%d,\"T\":1,\"mode\":\"%s\",\"reps\":%d,\"session\":%d}\n", M, K, N, argv[3], reps, session);
    for (auto& k : ks) { for (int i = 0; i < 3; i++) k.f(); if (k.lookup && !k.ok) fprintf(stderr, "INCORRECT %s\n", k.name.c_str()); }
    std::vector<std::vector<double>> tm(ks.size());
    for (int rep = 0; rep < reps; rep++)  // interleaved across kernels
        for (size_t i = 0; i < ks.size(); i++) {
            if (cold) evict();
            double t0 = now_ns(); ks[i].f(); tm[i].push_back((now_ns() - t0) * 1e-6);
        }
    for (size_t i = 0; i < ks.size(); i++) {
        auto s = tm[i]; std::sort(s.begin(), s.end());
        printf("{\"type\":\"cell\",\"kernel\":\"%s\",\"g\":%d,\"R\":%d,\"GT\":%d,\"half\":%s,\"lookup\":%s,\"M\":%d,\"K\":%d,\"N\":%d,\"mode\":\"%s\",\"session\":%d,"
               "\"correct\":%s,\"table_bytes\":%zu,\"idx_bytes\":%zu,\"ms_med\":%.5f,\"ms_min\":%.5f,\"ns_per_output_med\":%.4f,\"ms_all\":[",
               ks[i].name.c_str(), ks[i].G, ks[i].R, ks[i].GT, ks[i].half ? "true" : "false", ks[i].lookup ? "true" : "false", M, K, N, argv[3], session,
               ks[i].ok ? "true" : "false", ks[i].tbl_bytes, ks[i].idx_bytes, s[s.size() / 2], s[0], s[s.size() / 2] * 1e6 / ((double)M * N));
        for (size_t j = 0; j < tm[i].size(); j++) printf("%s%.5f", j ? "," : "", tm[i][j]);
        printf("]}\n");
    }
    return 0;
}
