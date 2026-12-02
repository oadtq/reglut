// Lookup rate vs table footprint in the reg-lut access pattern: for each row block, for each group g of GT, 16 random lookups
// into that group's 243 entries (16 B each on NEON); the whole GT x 243-entry table is re-swept every row block. Prints lookups/ns.
#include <arm_neon.h>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
using C = std::chrono::steady_clock;
int main() {
    for (int GT : {4, 8, 12, 16, 20, 24, 32, 48}) {
        std::vector<int16_t> tab((size_t)GT * 243 * 8, 1); const int RB = 512;
        std::vector<uint8_t> idx((size_t)RB * GT * 16); for (auto& v : idx) v = rand() % 243;
        std::vector<double> r;
        for (int rep = 0; rep < 7; rep++) {
            int16x8_t a[16]; for (auto& x : a) x = vdupq_n_s16(0); long n = 0; auto t = C::now();
            for (int it = 0; it < 40 * 48 / GT; it++) for (int rb = 0; rb < RB; rb++) for (int g = 0; g < GT; g++) {
                const uint8_t* ip = &idx[((size_t)rb * GT + g) * 16]; const int16_t* T = &tab[(size_t)g * 243 * 8];
                for (int k = 0; k < 16; k++) a[k] = vaddq_s16(a[k], vld1q_s16(T + ip[k] * 8)); n += 16; }
            double ns = std::chrono::duration<double, std::nano>(C::now() - t).count();
            int16x8_t s = a[0]; for (int k = 1; k < 16; k++) s = vaddq_s16(s, a[k]); volatile int z = vgetq_lane_s16(s, 0); (void)z;
            r.push_back(n / ns);
        }
        std::sort(r.begin(), r.end());
        printf("GT %d table_kb %.1f lookups_per_ns_median %.3f\n", GT, GT * 243 * 16 / 1024.0, r[3]);
    }
}
