// Lookup rate vs table footprint in the reg-lut access pattern: for each row block, for each group g of GT, 16 random lookups
// into that group's 243 entries (32 B each, W16, AVX2); the whole GT x 243-entry table is re-swept every row block. Prints lookups/ns.
#include <immintrin.h>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
using C = std::chrono::steady_clock;
int main() {
    for (int GT : {2, 3, 4, 5, 6, 8, 10, 12, 16}) {
        std::vector<int16_t> tab((size_t)GT * 243 * 16, 1); const int RB = 512;
        std::vector<uint8_t> idx((size_t)RB * GT * 16); for (auto& v : idx) v = rand() % 243;
        std::vector<double> r;
        for (int rep = 0; rep < 7; rep++) {
            __m256i a[16]; for (auto& x : a) x = _mm256_setzero_si256(); long n = 0; auto t = C::now();
            for (int it = 0; it < 40 * 48 / GT; it++) for (int rb = 0; rb < RB; rb++) for (int g = 0; g < GT; g++) {
                const uint8_t* ip = &idx[((size_t)rb * GT + g) * 16]; const int16_t* T = &tab[(size_t)g * 243 * 16];
                for (int k = 0; k < 16; k++) a[k] = _mm256_add_epi16(a[k], _mm256_loadu_si256((const __m256i*)(T + ip[k] * 16))); n += 16; }
            double ns = std::chrono::duration<double, std::nano>(C::now() - t).count();
            __m256i s = a[0]; for (int k = 1; k < 16; k++) s = _mm256_add_epi16(s, a[k]); volatile int z = _mm256_extract_epi16(s, 0); (void)z;
            r.push_back(n / ns);
        }
        std::sort(r.begin(), r.end());
        printf("GT %d table_kb %.1f lookups_per_ns_median %.3f\n", GT, GT * 243 * 32 / 1024.0, r[3]);
    }
}
