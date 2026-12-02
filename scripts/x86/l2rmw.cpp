// L2 read-modify-write probe: y[i] += x over a buffer of B bytes with 256-bit loads/stores, the reg-lut accumulator flush
// pattern. Prints bytes moved (read + write) per cycle, clock measured in-process with a dependent add chain.
#include <immintrin.h>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
using C = std::chrono::steady_clock;
static double ghz() { auto t = C::now(); volatile long x = 0; long a = 0;
    for (long i = 0; i < 400000000; i++) asm volatile("add $1, %0" : "+r"(a)); x = a;
    return 4e8 / std::chrono::duration<double, std::nano>(C::now() - t).count(); }
int main(int c, char** v) {
    double f = ghz();
    for (int kb : {32, 96, 196, 392, 590}) {
        size_t n = (size_t)kb * 1024 / 32; std::vector<__m256i> y(n, _mm256_set1_epi32(1)); __m256i x = _mm256_set1_epi32(3);
        std::vector<double> r;
        for (int rep = 0; rep < 7; rep++) {
            long it = std::max<long>(1, 400000000L / (kb * 1024)); auto t = C::now();
            for (long k = 0; k < it; k++) for (size_t i = 0; i < n; i++) _mm256_store_si256(&y[i], _mm256_add_epi32(_mm256_load_si256(&y[i]), x));
            double ns = std::chrono::duration<double, std::nano>(C::now() - t).count();
            r.push_back(2.0 * 32 * n * it / (ns * f));
        }
        std::sort(r.begin(), r.end()); volatile int s = _mm256_extract_epi32(y[0], 0);
        printf("ghz %.3f buf_kb %d rmw_bytes_per_cycle_median %.2f min %.2f max %.2f\n", f, kb, r[3], r[0], r[6]);
    }
}
