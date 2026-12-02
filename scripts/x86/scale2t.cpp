// x86 AVX2 L2 read-modify-write probe: y[i] += x over a buffer of B bytes with 128-bit loads/stores (256-bit; the reg-lut accumulator
// flush pattern), on T threads each with its own buffer, pinned to cores given on the command line. Also a 2-thread
// scaling probe: an L1 table-lookup loop (32-byte row loads + vpaddw, W16) on 1 and T threads.
// Prints bytes per cycle per thread for RMW, and lookups per ns per thread; clock measured with a dependent add chain.
// usage: ./l2rmw_neon cpu0 [cpu1]
#include <immintrin.h>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <thread>
#include <algorithm>
#include <pthread.h>
#include <sched.h>
using C = std::chrono::steady_clock;
static void pin(int c) { cpu_set_t s; CPU_ZERO(&s); CPU_SET(c, &s); pthread_setaffinity_np(pthread_self(), sizeof s, &s); }
static double ghz() { auto t = C::now(); long a = 0;
    for (long i = 0; i < 300000000; i++) asm volatile("add $1, %0" : "+r"(a));
    return 3e8 / std::chrono::duration<double, std::nano>(C::now() - t).count(); }
static double rmw(int kb) { size_t n = (size_t)kb * 1024 / 32; std::vector<__m256i> y(n, _mm256_set1_epi32(1)); __m256i x = _mm256_set1_epi32(3);
    long it = std::max<long>(1, 200000000L / (kb * 1024)); auto t = C::now();
    for (long k = 0; k < it; k++) for (size_t i = 0; i < n; i++) _mm256_store_si256(&y[i], _mm256_add_epi32(_mm256_load_si256(&y[i]), x));
    double ns = std::chrono::duration<double, std::nano>(C::now() - t).count(); volatile int s = _mm256_extract_epi32(y[0], 0); (void)s;
    return 2.0 * 32 * n * it / ns; }  // bytes per ns
static double look() { std::vector<int16_t> tab(243 * 16, 1); std::vector<uint8_t> idx(4096); for (auto& v : idx) v = rand() % 243;
    __m256i a0 = _mm256_setzero_si256(), a1 = a0, a2 = a0, a3 = a0; const long it = 20000; auto t = C::now();
    for (long k = 0; k < it; k++) for (int i = 0; i < 4096; i += 4) {
        a0 = _mm256_add_epi16(a0, _mm256_loadu_si256((const __m256i*)&tab[idx[i] * 16])); a1 = _mm256_add_epi16(a1, _mm256_loadu_si256((const __m256i*)&tab[idx[i + 1] * 16]));
        a2 = _mm256_add_epi16(a2, _mm256_loadu_si256((const __m256i*)&tab[idx[i + 2] * 16])); a3 = _mm256_add_epi16(a3, _mm256_loadu_si256((const __m256i*)&tab[idx[i + 3] * 16])); }
    double ns = std::chrono::duration<double, std::nano>(C::now() - t).count();
    volatile int s = _mm256_extract_epi16(_mm256_add_epi16(_mm256_add_epi16(a0, a1), _mm256_add_epi16(a2, a3)), 0); (void)s; return 4096.0 * it / ns; }
template <class F> static std::vector<double> par(std::vector<int> cpus, F f) { std::vector<double> r(cpus.size()); std::vector<std::thread> th;
    for (size_t i = 0; i < cpus.size(); i++) th.emplace_back([&, i] { pin(cpus[i]); r[i] = f(); }); for (auto& t : th) t.join(); return r; }
int main(int c, char** v) {
    std::vector<int> one{atoi(v[1])}, two = one; if (c > 2) two.push_back(atoi(v[2]));
    pin(one[0]); double f = ghz();
    auto med = [](std::vector<double> r) { std::sort(r.begin(), r.end()); return r[r.size() / 2]; };
    for (int kb : {32, 196, 590, 2048}) for (auto& cp : {one, two}) { std::vector<double> r;
        for (int rep = 0; rep < 5; rep++) { auto x = par(cp, [&] { return rmw(kb); }); r.push_back(*std::min_element(x.begin(), x.end())); }
        printf("ghz %.3f probe rmw threads %zu buf_kb %d bytes_per_cycle_per_thread_median %.2f\n", f, cp.size(), kb, med(r) / f); }
    for (auto& cp : {one, two}) { std::vector<double> r;
        for (int rep = 0; rep < 5; rep++) { auto x = par(cp, look); r.push_back(*std::min_element(x.begin(), x.end())); }
        printf("ghz %.3f probe lookup threads %zu lookups_per_ns_per_thread_median %.3f\n", f, cp.size(), med(r)); }
}
