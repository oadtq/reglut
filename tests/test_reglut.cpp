// Standalone unit test for src/reglut_neon.cpp (and src/reglut_x86.cpp: same entry point).
// Calls ggml_g5_mul_mat from nth real threads (with a real barrier standing in for ggml_barrier) on random shapes and
// compares with a scalar reference: per-token absmax int8 quantisation, int32 ternary dot, float dequant in the same
// order as the kernel, so the float output must be bit-identical. A subset uses integer activations with amax = 127
// (xs = 1, inv = 1) and weight scale 1, so the float output equals the int32 accumulator exactly (int32 check).
// The kernel variant is picked by env: G5_SHARE (0..7, LUT path) or G5_LUT=2 (hand SDOT path). One variant per process.
#include <atomic>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <thread>
#include <vector>
#include "ggml.h"
#define GGML_COMMON_DECL_CPP
#include "ggml-common.h"

extern "C" {
int ggml_g5_enabled(void);
void ggml_g5_new_graph(void);
int ggml_g5_mul_mat(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N, float* dst,
                    size_t nb1, void* tp, const void* src1t);
}

// ---- ggml_barrier stand-in (sense-reversing spin barrier); tp points to a Barrier
struct Barrier { int n = 1; std::atomic<int> cnt{0}; std::atomic<int> gen{0}; };
extern "C" void ggml_barrier(struct ggml_threadpool* tp) {
    Barrier* b = (Barrier*)tp;
    const int g = b->gen.load(std::memory_order_acquire);
    if (b->cnt.fetch_add(1, std::memory_order_acq_rel) + 1 == b->n) { b->cnt.store(0, std::memory_order_relaxed); b->gen.fetch_add(1, std::memory_order_release); }
    else while (b->gen.load(std::memory_order_acquire) == g) std::this_thread::yield();
}

static uint64_t rs = 0x9E3779B97F4A7C15ULL;
static uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static int rint_(int lo, int hi) { return lo + (int)(rnd() % (uint32_t)(hi - lo + 1)); }
static float rf() { return ((rnd() & 0xFFFFFF) / 16777216.f) * 2.f - 1.f; }

struct Weights {
    int M, K;
    std::vector<block_tq2_0> blk;
    std::vector<int8_t> w;   // [M][K] ternary after scale-zero rule
    std::vector<float> sc;   // [M] effective row scale
};
static std::vector<Weights*> keep;  // never freed: the kernel caches repacked weights by pointer

static uint16_t half_bits_for(float v) {  // find fp16 whose value is v (v from a small exact set)
    for (uint32_t h = 0; h < 65536; h++) if (ggml_stub_half_to_float((uint16_t)h) == v) return (uint16_t)h;
    abort();
}
// mode: 0 normal, 1 unit scale (int check), 2 some zero-scale blocks, 3 non-uniform scale in a row (kernel must refuse)
static Weights* make_weights(int M, int K, int mode) {
    Weights* W = new Weights(); keep.push_back(W);
    W->M = M; W->K = K;
    const int nb = K / QK_K;
    W->blk.assign((size_t)std::max(M, 1) * std::max(nb, 1), block_tq2_0{});
    W->w.assign((size_t)M * K, 0); W->sc.assign(M, 0.f);
    const int dens = rint_(10, 100);
    const float scales[] = {0.0625f, 0.25f, 0.5f, 1.5f, 3.f, 0.0107421875f};
    for (int r = 0; r < M; r++) {
        const float s = mode == 1 ? 1.f : scales[rnd() % 6];
        W->sc[r] = s;
        for (int i = 0; i < nb; i++) {
            block_tq2_0& b = W->blk[(size_t)r * nb + i];
            const bool zero = mode == 2 && (rnd() % 3 == 0);
            float d = zero ? 0.f : s;
            if (mode == 3 && i == nb - 1 && nb > 1) d = s * 2.f;
            b.d = half_bits_for(d);
            memset(b.qs, 0, sizeof b.qs);
            for (int e = 0; e < QK_K; e++) {
                int q = (int)(rnd() % 100) < dens ? (int)(rnd() % 3) - 1 : 0;  // -1,0,1
                int j = (e / 128) * 32, rem = e % 128, l = rem / 32, m = rem % 32;
                b.qs[j + m] |= (uint8_t)((q + 1) << (2 * l));
                if (!zero) W->w[(size_t)r * K + i * QK_K + e] = (int8_t)q;
            }
        }
    }
    return W;
}

struct Case { int M, K, N, nth, mode, intx; };
static int fails = 0, ran = 0, refused = 0;

static void run_threads(int nth, Barrier& bar, const std::function<void(int)>& f);
#include <functional>
static void run_threads(int nth, Barrier& bar, const std::function<void(int)>& f) {
    bar.n = nth; bar.cnt = 0;
    std::vector<std::thread> th;
    for (int t = 1; t < nth; t++) th.emplace_back(f, t);
    f(0);
    for (auto& t : th) t.join();
}

static void one_case(const Case& c, int idx, bool reuse_w = false, Weights* wreuse = nullptr) {
    Weights* W = reuse_w ? wreuse : make_weights(c.M, c.K, c.mode);
    const int M = c.M, K = c.K, N = c.N;
    const size_t nb11 = (size_t)(K + rint_(0, 7) * 4) * 4;
    const size_t nb1 = (size_t)(M + rint_(0, 7) * 4) * 4;
    std::vector<uint8_t> xbuf(nb11 * N + 64, 0), dst(nb1 * N + 64, 0xA5), dst0;
    // activations
    for (int n = 0; n < N; n++) {
        float* x = (float*)(xbuf.data() + n * nb11);
        const int kind = c.intx ? 3 : (int)(rnd() % 5);
        for (int k = 0; k < K; k++) {
            float v;
            if (kind == 0) v = rf();
            else if (kind == 1) v = rf() * (float)(1 << (rnd() % 12)) * 0.01f;
            else if (kind == 2) v = (rnd() % 50 == 0) ? rf() * 40.f : rf() * 0.5f;
            else if (kind == 3) v = (float)(int)(rnd() % 255) - 127.f;
            else v = 0.f;  // all-zero token
            x[k] = v;
        }
        if (c.intx) x[rnd() % K] = (rnd() & 1) ? 127.f : -127.f;
    }
    dst0 = dst;
    // reference
    std::vector<int32_t> ref32((size_t)N * M);
    std::vector<float> refo((size_t)N * M);
    std::vector<int8_t> q(K);
    for (int n = 0; n < N; n++) {
        const float* x = (const float*)(xbuf.data() + n * nb11);
        float amax = 0.f;
        for (int k = 0; k < K; k++) amax = std::max(amax, std::fabs(x[k]));
        const float inv = amax > 0.f ? 127.f / amax : 0.f, xs = amax / 127.f;
        for (int k = 0; k < K; k++) q[k] = (int8_t)lrintf(x[k] * inv);
        for (int m = 0; m < M; m++) {
            int32_t s = 0;
            for (int k = 0; k < K; k++) s += (int32_t)W->w[(size_t)m * K + k] * q[k];
            ref32[(size_t)n * M + m] = s;
            refo[(size_t)n * M + m] = (float)s * W->sc[m] * xs;
        }
    }
    Barrier bar;
    ggml_g5_new_graph();
    std::vector<int> ret(c.nth, -1);
    run_threads(c.nth, bar, [&](int ith) {
        ret[ith] = ggml_g5_mul_mat(ith, c.nth, W->blk.data(), M, K, (const float*)xbuf.data(), nb11, N, (float*)dst.data(),
                                   nb1, &bar, xbuf.data());
    });
    ran++;
    auto fail = [&](const char* why, int n, int m) {
        fails++;
        printf("FAIL #%d %s M=%d K=%d N=%d nth=%d mode=%d intx=%d at n=%d m=%d  [share=%s lut=%d]\n", idx, why, M, K, N, c.nth,
               c.mode, c.intx, n, m, getenv("G5_SHARE") ? getenv("G5_SHARE") : "unset", ggml_g5_enabled());
    };
#if defined(__x86_64__)
    const int dot_rows = 4;  // the x86 hand dot kernel needs M % 4 == 0, the NEON one M % 2 == 0
#else
    const int dot_rows = 2;
#endif
    const bool expect_ok = (c.mode != 3) && (M % (ggml_g5_enabled() == 2 ? dot_rows : 16) == 0) && (K % QK_K == 0) && M > 0;
    for (int t = 1; t < c.nth; t++) if (ret[t] != ret[0]) { fail("threads disagree on return value", 0, 0); return; }
    if (!expect_ok) {
        refused++;
        if (ret[0] != 0) { fail("expected fallback (return 0)", 0, 0); return; }
        if (dst != dst0) { fail("fallback wrote to dst", 0, 0); return; }
        return;
    }
    if (ret[0] != 1) { fail("unexpected fallback", 0, 0); return; }
    for (int n = 0; n < N; n++) {
        const float* d = (const float*)(dst.data() + n * nb1);
        for (int m = 0; m < M; m++) {
            uint32_t a, b; memcpy(&a, &d[m], 4); memcpy(&b, &refo[(size_t)n * M + m], 4);
            if (a != b) { printf("  got %.9g want %.9g (int32 ref %d)\n", d[m], refo[(size_t)n * M + m], ref32[(size_t)n * M + m]); fail("float mismatch", n, m); return; }
            if (c.intx && c.mode == 1 && d[m] != (float)ref32[(size_t)n * M + m]) { fail("int32 mismatch", n, m); return; }
        }
        // bytes past the M outputs of each row (row padding) and the tail must be untouched
        const uint8_t* pad = dst.data() + n * nb1 + (size_t)M * 4;
        for (size_t i = 0; i < nb1 - (size_t)M * 4; i++) if (pad[i] != 0xA5) { fail("wrote past M in a dst row", n, (int)i); return; }
    }
    for (size_t i = nb1 * N; i < dst.size(); i++) if (dst[i] != 0xA5) { fail("wrote past dst end", N, (int)i); return; }
}

int main(int argc, char** argv) {
    int ncases = argc > 1 ? atoi(argv[1]) : 120;
    rs ^= (uint64_t)(argc > 2 ? atoll(argv[2]) : 1) * 0x2545F4914F6CDD1DULL;
    for (int i = 0; i < 5; i++) rnd();
    const int Ms[] = {16, 32, 48, 80, 96, 160, 256, 17, 33, 1, 31, 2, 6};      // last 5: not a multiple of 16 (6, 2 are even: SDOT path takes them)
    const int Ks[] = {256, 512, 768, 1024, 1280, 2560, 3840, 7680, 100, 320, 255};  // 3840 = 5*24*32 (ng multiple of GT); 100/320/255 not multiples of 256
    int idx = 0;
    // fixed corner cases first: N = 1..9 with nth up to 8, on one shape that gives 3 K tiles (K=2560: ng=512 -> 22 tiles)
    for (int N = 1; N <= 9; N++) for (int nth = 1; nth <= 8; nth += (nth < 3 ? 1 : 2)) one_case({48, 1280, N, nth, 0, 0}, idx++);
    one_case({16, 3840, 24, 8, 0, 0}, idx++);   // ng a multiple of GT, ntiles(3) < nth(8) -> split-K
    one_case({256, 256, 64, 8, 0, 0}, idx++);   // ntiles = 8 = nth -> token split
    one_case({256, 2560, 70, 3, 0, 1}, idx++);
    for (int i = 0; i < ncases; i++) {
        Case c;
        c.M = Ms[rnd() % (rnd() % 7 ? 7 : sizeof Ms / sizeof *Ms)]; c.K = Ks[rnd() % (rnd() % 7 ? 8 : sizeof Ks / sizeof *Ks)];  // ~85% valid shapes
        c.N = rint_(1, 70); c.nth = rint_(1, 8);
        const int r = rnd() % 10;
        c.mode = r < 6 ? 0 : r < 7 ? 1 : r < 9 ? 2 : 3;
        c.intx = c.mode == 1;
        if (c.mode == 3 && c.K < 512) c.K = 1024;
        one_case(c, idx++);
    }
    // stale-cache check: same buffers, new content, new graph -> new result; then the same weights reused across node calls
    {
        Weights* W = make_weights(64, 1024, 0);
        for (int rep = 0; rep < 4; rep++) {
            Case c{64, 1024, rint_(1, 40), rint_(1, 8), 0, 0};
            one_case(c, idx++, true, W);
        }
    }
    printf("%s: %d cases (%d expected-fallback), %d failures  [G5_SHARE=%s G5_LUT=%d]\n", fails ? "FAIL" : "PASS", ran, refused,
           fails, getenv("G5_SHARE") ? getenv("G5_SHARE") : "unset", ggml_g5_enabled());
    return fails ? 1 : 0;
}
