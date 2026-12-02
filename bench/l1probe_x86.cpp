// L1-resident random 256-bit table-load + int16 add rate, and sustained clock, at 1 and 2 threads.
// Kernels (per "lookup" = one idx load, one 256-bit table load at a random 32 B slot, one vpaddw):
//   ind  : 8 independent accumulators (reg-lut / Vec-LUT style lookup-add)
//   dep  : 1 accumulator chain (table loads independent, adds dependent, 1 cycle latency each)
//   chase: next index depends on the loaded table value (L1 load-to-use latency)
//   ind0 : like ind but the index stream is replaced by a fixed stride walk (no random index load; isolates the random-address cost)
// Clock: dependent scalar add chain (1 cycle/op) and dependent vpaddw chain (1 cycle/op), 2 x 4096-op unrolled via asm.
// Usage: l1probe REPS  -> CSV lines: rep,threads,kernel,table_kb,thread,ns_per_lookup,lookups_per_ns
#include <immintrin.h>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <thread>
#include <vector>
#include <atomic>
#include <random>
using clk = std::chrono::steady_clock;
static double secs(clk::time_point a, clk::time_point b) { return std::chrono::duration<double>(b - a).count(); }

static const int NIDX = 1024;
struct Ctx {
    alignas(64) uint8_t* tab; int nent; std::vector<uint16_t> idx; long sink;
};
static const int ITERS = 30000; // 30.7M lookups per call (about 10-40 ms)

static long k_ind(Ctx& c) {
    __m256i a0 = _mm256_setzero_si256(), a1 = a0, a2 = a0, a3 = a0, a4 = a0, a5 = a0, a6 = a0, a7 = a0;
    const uint8_t* T = c.tab; const uint16_t* I = c.idx.data();
    for (int it = 0; it < ITERS; it++)
        for (int i = 0; i < NIDX; i += 8) {
            a0 = _mm256_add_epi16(a0, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i] << 5))));
            a1 = _mm256_add_epi16(a1, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 1] << 5))));
            a2 = _mm256_add_epi16(a2, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 2] << 5))));
            a3 = _mm256_add_epi16(a3, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 3] << 5))));
            a4 = _mm256_add_epi16(a4, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 4] << 5))));
            a5 = _mm256_add_epi16(a5, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 5] << 5))));
            a6 = _mm256_add_epi16(a6, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 6] << 5))));
            a7 = _mm256_add_epi16(a7, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + 7] << 5))));
        }
    a0 = _mm256_add_epi16(_mm256_add_epi16(a0, a1), _mm256_add_epi16(_mm256_add_epi16(a2, a3), _mm256_add_epi16(_mm256_add_epi16(a4, a5), _mm256_add_epi16(a6, a7))));
    return _mm256_extract_epi16(a0, 3);
}
static long k_ind0(Ctx& c) { // stride walk, same instruction count minus the index load
    __m256i a0 = _mm256_setzero_si256(), a1 = a0, a2 = a0, a3 = a0, a4 = a0, a5 = a0, a6 = a0, a7 = a0;
    const uint8_t* T = c.tab; size_t mask = (size_t)c.nent * 32 - 1; // nent is a power of two
    size_t p = 0;
    for (int it = 0; it < ITERS; it++)
        for (int i = 0; i < NIDX; i += 8) {
            a0 = _mm256_add_epi16(a0, _mm256_load_si256((const __m256i*)(T + ((p + 0 * 96) & mask))));
            a1 = _mm256_add_epi16(a1, _mm256_load_si256((const __m256i*)(T + ((p + 1 * 96) & mask))));
            a2 = _mm256_add_epi16(a2, _mm256_load_si256((const __m256i*)(T + ((p + 2 * 96) & mask))));
            a3 = _mm256_add_epi16(a3, _mm256_load_si256((const __m256i*)(T + ((p + 3 * 96) & mask))));
            a4 = _mm256_add_epi16(a4, _mm256_load_si256((const __m256i*)(T + ((p + 4 * 96) & mask))));
            a5 = _mm256_add_epi16(a5, _mm256_load_si256((const __m256i*)(T + ((p + 5 * 96) & mask))));
            a6 = _mm256_add_epi16(a6, _mm256_load_si256((const __m256i*)(T + ((p + 6 * 96) & mask))));
            a7 = _mm256_add_epi16(a7, _mm256_load_si256((const __m256i*)(T + ((p + 7 * 96) & mask))));
            p += 8 * 96;
        }
    a0 = _mm256_add_epi16(_mm256_add_epi16(a0, a1), _mm256_add_epi16(_mm256_add_epi16(a2, a3), _mm256_add_epi16(_mm256_add_epi16(a4, a5), _mm256_add_epi16(a6, a7))));
    return _mm256_extract_epi16(a0, 3);
}
static long k_dep(Ctx& c) {
    __m256i a = _mm256_setzero_si256();
    const uint8_t* T = c.tab; const uint16_t* I = c.idx.data();
    for (int it = 0; it < ITERS; it++)
        for (int i = 0; i < NIDX; i += 8) {
            for (int j = 0; j < 8; j++) a = _mm256_add_epi16(a, _mm256_load_si256((const __m256i*)(T + ((size_t)I[i + j] << 5))));
        }
    return _mm256_extract_epi16(a, 3);
}
static long k_chase(Ctx& c) { // table entries hold the next slot number in the first 4 bytes
    const uint8_t* T = c.tab; uint32_t p = 0; long s = 0;
    for (int it = 0; it < ITERS / 4; it++)
        for (int i = 0; i < NIDX; i++) { p = *(const uint32_t*)(T + ((size_t)p << 5)); s += p; }
    return s;
}

// hand-scheduled kernels: tight code (no register copies), 8 independent accumulators, 8 lookups per pass
static long k_asm_idx(Ctx& c) { // uint16 idx load, shl 5, vpaddw with memory operand
    const uint8_t* T = c.tab; const uint16_t* I = c.idx.data();
    __m256i r0 = _mm256_setzero_si256();
    for (int it = 0; it < ITERS; it++) {
        const uint16_t* p = I; const uint16_t* e = I + NIDX;
        asm volatile(
            "vpxor %%ymm0,%%ymm0,%%ymm0\n\tvpxor %%ymm1,%%ymm1,%%ymm1\n\tvpxor %%ymm2,%%ymm2,%%ymm2\n\tvpxor %%ymm3,%%ymm3,%%ymm3\n\t"
            "vpxor %%ymm4,%%ymm4,%%ymm4\n\tvpxor %%ymm5,%%ymm5,%%ymm5\n\tvpxor %%ymm6,%%ymm6,%%ymm6\n\tvpxor %%ymm7,%%ymm7,%%ymm7\n"
            "1:\n\t"
            "movzwl 0(%[p]),%%eax\n\tmovzwl 2(%[p]),%%ecx\n\tmovzwl 4(%[p]),%%edx\n\tmovzwl 6(%[p]),%%esi\n\t"
            "shl $5,%%rax\n\tshl $5,%%rcx\n\tshl $5,%%rdx\n\tshl $5,%%rsi\n\t"
            "vpaddw (%[T],%%rax),%%ymm0,%%ymm0\n\tvpaddw (%[T],%%rcx),%%ymm1,%%ymm1\n\tvpaddw (%[T],%%rdx),%%ymm2,%%ymm2\n\tvpaddw (%[T],%%rsi),%%ymm3,%%ymm3\n\t"
            "movzwl 8(%[p]),%%eax\n\tmovzwl 10(%[p]),%%ecx\n\tmovzwl 12(%[p]),%%edx\n\tmovzwl 14(%[p]),%%esi\n\t"
            "shl $5,%%rax\n\tshl $5,%%rcx\n\tshl $5,%%rdx\n\tshl $5,%%rsi\n\t"
            "vpaddw (%[T],%%rax),%%ymm4,%%ymm4\n\tvpaddw (%[T],%%rcx),%%ymm5,%%ymm5\n\tvpaddw (%[T],%%rdx),%%ymm6,%%ymm6\n\tvpaddw (%[T],%%rsi),%%ymm7,%%ymm7\n\t"
            "add $16,%[p]\n\tcmp %[e],%[p]\n\tjne 1b\n\t"
            "vpaddw %%ymm1,%%ymm0,%%ymm0\n\tvpaddw %%ymm3,%%ymm2,%%ymm2\n\tvpaddw %%ymm5,%%ymm4,%%ymm4\n\tvpaddw %%ymm7,%%ymm6,%%ymm6\n\t"
            "vpaddw %%ymm2,%%ymm0,%%ymm0\n\tvpaddw %%ymm6,%%ymm4,%%ymm4\n\tvpaddw %%ymm4,%%ymm0,%%ymm0\n\t"
            "vmovdqa %%ymm0,%[r]\n"
            : [p] "+r"(p), [r] "=m"(r0) : [T] "r"(T), [e] "r"(e)
            : "rax", "rcx", "rdx", "rsi", "ymm0", "ymm1", "ymm2", "ymm3", "ymm4", "ymm5", "ymm6", "ymm7", "cc", "memory");
    }
    return _mm256_extract_epi16(r0, 3);
}
static long k_asm_fix(Ctx& c) { // fixed addresses (no index stream): hardware peak of load + vpaddw (mem operand), 8 accumulators
    const uint8_t* T = c.tab; __m256i r0 = _mm256_setzero_si256(); long n = (long)ITERS * NIDX / 8;
    asm volatile(
        "vpxor %%ymm0,%%ymm0,%%ymm0\n\tvpxor %%ymm1,%%ymm1,%%ymm1\n\tvpxor %%ymm2,%%ymm2,%%ymm2\n\tvpxor %%ymm3,%%ymm3,%%ymm3\n\t"
        "vpxor %%ymm4,%%ymm4,%%ymm4\n\tvpxor %%ymm5,%%ymm5,%%ymm5\n\tvpxor %%ymm6,%%ymm6,%%ymm6\n\tvpxor %%ymm7,%%ymm7,%%ymm7\n"
        "1:\n\t"
        "vpaddw 0(%[T]),%%ymm0,%%ymm0\n\tvpaddw 64(%[T]),%%ymm1,%%ymm1\n\tvpaddw 128(%[T]),%%ymm2,%%ymm2\n\tvpaddw 192(%[T]),%%ymm3,%%ymm3\n\t"
        "vpaddw 256(%[T]),%%ymm4,%%ymm4\n\tvpaddw 320(%[T]),%%ymm5,%%ymm5\n\tvpaddw 384(%[T]),%%ymm6,%%ymm6\n\tvpaddw 448(%[T]),%%ymm7,%%ymm7\n\t"
        "dec %[n]\n\tjnz 1b\n\t"
        "vpaddw %%ymm1,%%ymm0,%%ymm0\n\tvpaddw %%ymm3,%%ymm2,%%ymm2\n\tvpaddw %%ymm2,%%ymm0,%%ymm0\n\tvmovdqa %%ymm0,%[r]\n"
        : [n] "+r"(n), [r] "=m"(r0) : [T] "r"(T)
        : "ymm0", "ymm1", "ymm2", "ymm3", "ymm4", "ymm5", "ymm6", "ymm7", "cc", "memory");
    return _mm256_extract_epi16(r0, 3);
}

static double mix_clock_ghz(Ctx& c) { // 8 table loads + vpaddw per iteration (about 1 lookup/cycle) next to a dependent 8-add scalar chain
    const uint8_t* T = c.tab; uint64_t x = 1, one = 1; long n = 4000000; __m256i r0;
    auto t0 = clk::now();
    asm volatile(
        "vpxor %%ymm0,%%ymm0,%%ymm0\n\tvpxor %%ymm1,%%ymm1,%%ymm1\n\tvpxor %%ymm2,%%ymm2,%%ymm2\n\tvpxor %%ymm3,%%ymm3,%%ymm3\n\t"
        "vpxor %%ymm4,%%ymm4,%%ymm4\n\tvpxor %%ymm5,%%ymm5,%%ymm5\n\tvpxor %%ymm6,%%ymm6,%%ymm6\n\tvpxor %%ymm7,%%ymm7,%%ymm7\n"
        "1:\n\t"
        "vpaddw 0(%[T]),%%ymm0,%%ymm0\n\tadd %[one],%[x]\n\tvpaddw 64(%[T]),%%ymm1,%%ymm1\n\tadd %[one],%[x]\n\t"
        "vpaddw 128(%[T]),%%ymm2,%%ymm2\n\tadd %[one],%[x]\n\tvpaddw 192(%[T]),%%ymm3,%%ymm3\n\tadd %[one],%[x]\n\t"
        "vpaddw 256(%[T]),%%ymm4,%%ymm4\n\tadd %[one],%[x]\n\tvpaddw 320(%[T]),%%ymm5,%%ymm5\n\tadd %[one],%[x]\n\t"
        "vpaddw 384(%[T]),%%ymm6,%%ymm6\n\tadd %[one],%[x]\n\tvpaddw 448(%[T]),%%ymm7,%%ymm7\n\tadd %[one],%[x]\n\t"
        "dec %[n]\n\tjnz 1b\n\tvpaddw %%ymm1,%%ymm0,%%ymm0\n\tvmovdqa %%ymm0,%[r]\n"
        : [n] "+r"(n), [x] "+r"(x), [r] "=m"(r0) : [T] "r"(T), [one] "r"(one)
        : "ymm0", "ymm1", "ymm2", "ymm3", "ymm4", "ymm5", "ymm6", "ymm7", "cc", "memory");
    double sec = secs(t0, clk::now());
    return 4000000.0 * 8 / sec / 1e9;
}
static void setup(Ctx& c, int kb, uint32_t seed) {
    c.nent = kb * 1024 / 32;
    c.tab = (uint8_t*)aligned_alloc(64, (size_t)c.nent * 32);
    std::mt19937 rng(seed);
    for (int e = 0; e < c.nent; e++) { for (int b = 0; b < 32; b++) c.tab[e * 32 + b] = (uint8_t)rng(); }
    c.idx.resize(NIDX);
    for (auto& v : c.idx) v = (uint16_t)(rng() % c.nent);
    // chase: random cyclic permutation (Sattolo) stored in the first 4 bytes of each slot
    std::vector<uint32_t> perm(c.nent); for (int i = 0; i < c.nent; i++) perm[i] = i;
    for (int i = c.nent - 1; i > 0; i--) { int j = rng() % i; std::swap(perm[i], perm[j]); }
    for (int e = 0; e < c.nent; e++) *(uint32_t*)(c.tab + e * 32) = perm[e];
}
static double scalar_clock_ghz() { // dependent add chain: 4096 ops per pass, 1 cycle each
    uint64_t x = 1, one = 1; long N = 200000; auto t0 = clk::now();
    for (long i = 0; i < N; i++) {
#define A8 asm volatile("add %1, %0\n\tadd %1, %0\n\tadd %1, %0\n\tadd %1, %0\n\tadd %1, %0\n\tadd %1, %0\n\tadd %1, %0\n\tadd %1, %0" : "+r"(x) : "r"(one));
        A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8 A8
    }
    double s = secs(t0, clk::now()); if (x == 7) puts("");
    return (double)N * 128 / s / 1e9;
}
static double vec_clock_ghz() { // dependent vpaddw chain, 1 cycle latency on Golden Cove
    __m256i a = _mm256_set1_epi16(1), b = _mm256_set1_epi16(1); long N = 200000; auto t0 = clk::now();
    for (long i = 0; i < N; i++) {
#define V8 asm volatile("vpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0\n\tvpaddw %1,%0,%0" : "+x"(a) : "x"(b));
        V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8 V8
    }
    double s = secs(t0, clk::now()); if (_mm256_extract_epi16(a, 0) == 7) puts("");
    return (double)N * 128 / s / 1e9;
}

int main(int argc, char** argv) {
    int reps = argc > 1 ? atoi(argv[1]) : 5;
    int sizes[4] = {4, 8, 16, 32};
    const char* names[6] = {"ind", "ind0", "dep", "chase", "asm_idx", "asm_fix"};
    printf("rep,threads,kernel,table_kb,thread,ns_per_op,ops_per_ns\n");
    for (int rep = 1; rep <= reps; rep++)
        for (int T = 1; T <= 2; T++) {
            // clocks, measured under the same thread count
            for (int kind = 0; kind < 2; kind++) {
                std::vector<std::thread> th; std::vector<double> r(T);
                for (int t = 0; t < T; t++) th.emplace_back([&, t] { r[t] = kind == 0 ? scalar_clock_ghz() : vec_clock_ghz(); });
                for (auto& x : th) x.join();
                for (int t = 0; t < T; t++) printf("%d,%d,%s,0,%d,0,%.4f\n", rep, T, kind == 0 ? "clk_scalar_ghz" : "clk_vpaddw_ghz", t, r[t]);
            }
            { // clock under a load+add mix
                std::vector<std::thread> th; std::vector<double> r(T); std::vector<Ctx> cs(T);
                for (int t = 0; t < T; t++) setup(cs[t], 4, 1 + t);
                for (int t = 0; t < T; t++) th.emplace_back([&, t] { double a = 0; for (int q = 0; q < 5; q++) a = mix_clock_ghz(cs[t]); r[t] = a; });
                for (auto& x : th) x.join();
                for (int t = 0; t < T; t++) { printf("%d,%d,clk_mix_ghz,0,%d,0,%.4f\n", rep, T, t, r[t]); free(cs[t].tab); }
            }
            for (int s = 0; s < 4; s++)
                for (int k = 0; k < 6; k++) {
                    std::vector<std::thread> th; std::vector<double> r(T); std::vector<Ctx> cs(T);
                    for (int t = 0; t < T; t++) setup(cs[t], sizes[s], 1 + t);
                    std::atomic<int> go{0}, rdy{0};
                    for (int t = 0; t < T; t++) th.emplace_back([&, t] {
                        rdy++; while (!go) {}
                        auto t0 = clk::now();
                        long v = k == 0 ? k_ind(cs[t]) : k == 1 ? k_ind0(cs[t]) : k == 2 ? k_dep(cs[t]) : k == 3 ? k_chase(cs[t]) : k == 4 ? k_asm_idx(cs[t]) : k_asm_fix(cs[t]);
                        double sec = secs(t0, clk::now());
                        long n = (k == 3) ? (long)ITERS / 4 * NIDX : (long)ITERS * NIDX;
                        r[t] = sec / n * 1e9; cs[t].sink = v;
                    });
                    while (rdy < T) {} go = 1;
                    for (auto& x : th) x.join();
                    for (int t = 0; t < T; t++) { printf("%d,%d,%s,%d,%d,%.4f,%.4f\n", rep, T, names[k], sizes[s], t, r[t], 1.0 / r[t]); free(cs[t].tab); }
                }
            fflush(stdout);
        }
}
