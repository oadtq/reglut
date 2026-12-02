// Standalone timing of the x86 reg-lut kernel (src/reglut_x86.cpp) on model shapes: ns per table lookup.
// One lookup = one W-token table row added for one weight row and one group of 5 weights: M * ceil(K/5) * N / W lookups.
// Usage: G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3 ./kernel_bench_x86 M K N threads reps
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <thread>
#include <vector>
#include "ggml.h"
#define GGML_COMMON_DECL_CPP
#include "ggml-common.h"
extern "C" {
void ggml_g5_new_graph(void);
int ggml_g5_mul_mat(int ith, int nth, const void* w, int M, int K, const float* src1, size_t nb11, int N, float* dst,
                    size_t nb1, void* tp, const void* src1t);
}
struct Barrier { int n = 1; std::atomic<int> cnt{0}; std::atomic<int> gen{0}; };
extern "C" void ggml_barrier(struct ggml_threadpool* tp) {
    Barrier* b = (Barrier*)tp;
    const int g = b->gen.load(std::memory_order_acquire);
    if (b->cnt.fetch_add(1, std::memory_order_acq_rel) + 1 == b->n) { b->cnt.store(0, std::memory_order_relaxed); b->gen.fetch_add(1, std::memory_order_release); }
    else while (b->gen.load(std::memory_order_acquire) == g) std::this_thread::yield();
}
static uint64_t rs = 0x9E3779B97F4A7C15ULL;
static uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static uint16_t half_one() { for (uint32_t h = 0; h < 65536; h++) if (ggml_stub_half_to_float((uint16_t)h) == 1.f) return (uint16_t)h; abort(); }
int main(int argc, char** argv) {
    if (argc < 6) { fprintf(stderr, "usage: M K N threads reps\n"); return 2; }
    const int M = atoi(argv[1]), K = atoi(argv[2]), N = atoi(argv[3]), T = atoi(argv[4]), reps = atoi(argv[5]);
    const int W = getenv("G5_W") && atoi(getenv("G5_W")) == 16 ? 16 : 8;
    std::vector<block_tq2_0> blk((size_t)M * (K / QK_K));
    const uint16_t one = half_one();
    for (auto& b : blk) { b.d = one; for (auto& q : b.qs) { uint8_t v = 0; for (int l = 0; l < 4; l++) v |= (uint8_t)((rnd() % 3) << (2 * l)); q = v; } }
    std::vector<float> x((size_t)N * K), dst((size_t)N * M);
    for (auto& v : x) v = ((rnd() & 0xFFFF) / 32768.f) - 1.f;
    Barrier bar; bar.n = T;
    auto call = [&]() {
        ggml_g5_new_graph(); bar.cnt = 0;
        std::vector<std::thread> th;
        auto f = [&](int i) { if (!ggml_g5_mul_mat(i, T, blk.data(), M, K, x.data(), K * 4, N, dst.data(), M * 4, &bar, x.data())) { fprintf(stderr, "kernel refused\n"); exit(1); } };
        for (int i = 1; i < T; i++) th.emplace_back(f, i);
        f(0); for (auto& t : th) t.join();
    };
    call();  // repack + warm-up
    const double lookups = (double)M * ((K + 4) / 5) * ((N + W - 1) / W * W) / W;
    for (int r = 0; r < reps; r++) {
        auto t0 = std::chrono::steady_clock::now(); call();
        const double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
        printf("M=%d K=%d N=%d T=%d W=%d ms=%.1f ns_per_lookup_per_thread=%.3f GMAC/s=%.1f\n", M, K, N, T, W, s * 1e3, s * 1e9 * T / lookups, 2.0 * M * K * N / s / 1e9 / 2);
    }
}
