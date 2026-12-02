// NEON L2 read-modify-write probe: y[i] += x over a buffer of B bytes with 128-bit loads/stores (the reg-lut accumulator
// flush pattern), on T threads each with its own buffer, pinned to cores given on the command line. Also a 2-thread
// scaling probe: an L1 table-lookup loop (vld1q_s16 at random 16-byte-aligned offsets + vaddq) on 1 and T threads.
// Prints bytes per cycle per thread for RMW, and lookups per ns per thread; clock measured with a dependent add chain.
// usage: ./l2rmw_neon cpu0 [cpu1]
#include <arm_neon.h>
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
    for (long i = 0; i < 300000000; i++) asm volatile("add %0, %0, #1" : "+r"(a));
    return 3e8 / std::chrono::duration<double, std::nano>(C::now() - t).count(); }
static double rmw(int kb) { size_t n = (size_t)kb * 1024 / 16; std::vector<int32x4_t> y(n, vdupq_n_s32(1)); int32x4_t x = vdupq_n_s32(3);
    long it = std::max<long>(1, 200000000L / (kb * 1024)); auto t = C::now();
    for (long k = 0; k < it; k++) for (size_t i = 0; i < n; i++) y[i] = vaddq_s32(y[i], x);
    double ns = std::chrono::duration<double, std::nano>(C::now() - t).count(); volatile int s = vgetq_lane_s32(y[0], 0); (void)s;
    return 2.0 * 16 * n * it / ns; }  // bytes per ns
static double look() { std::vector<int16_t> tab(243 * 8, 1); std::vector<uint8_t> idx(4096); for (auto& v : idx) v = rand() % 243;
    int16x8_t a0 = vdupq_n_s16(0), a1 = a0, a2 = a0, a3 = a0; const long it = 20000; auto t = C::now();
    for (long k = 0; k < it; k++) for (int i = 0; i < 4096; i += 4) {
        a0 = vaddq_s16(a0, vld1q_s16(&tab[idx[i] * 8])); a1 = vaddq_s16(a1, vld1q_s16(&tab[idx[i + 1] * 8]));
        a2 = vaddq_s16(a2, vld1q_s16(&tab[idx[i + 2] * 8])); a3 = vaddq_s16(a3, vld1q_s16(&tab[idx[i + 3] * 8])); }
    double ns = std::chrono::duration<double, std::nano>(C::now() - t).count();
    volatile int s = vgetq_lane_s16(vaddq_s16(vaddq_s16(a0, a1), vaddq_s16(a2, a3)), 0); (void)s; return 4096.0 * it / ns; }
template <class F> static std::vector<double> par(std::vector<int> cpus, F f) { std::vector<double> r(cpus.size()); std::vector<std::thread> th;
    for (size_t i = 0; i < cpus.size(); i++) th.emplace_back([&, i] { pin(cpus[i]); r[i] = f(); }); for (auto& t : th) t.join(); return r; }
int main(int c, char** v) {
    std::vector<int> one{atoi(v[1])}, two = one; if (c > 2) two.push_back(atoi(v[2]));
    pin(one[0]); double f = ghz();
    auto med = [](std::vector<double> r) { std::sort(r.begin(), r.end()); return r[r.size() / 2]; };
    for (int kb : {32, 128, 512, 1024}) for (auto& cp : {one, two}) { std::vector<double> r;
        for (int rep = 0; rep < 5; rep++) { auto x = par(cp, [&] { return rmw(kb); }); r.push_back(*std::min_element(x.begin(), x.end())); }
        printf("ghz %.3f probe rmw threads %zu buf_kb %d bytes_per_cycle_per_thread_median %.2f\n", f, cp.size(), kb, med(r) / f); }
    for (auto& cp : {one, two}) { std::vector<double> r;
        for (int rep = 0; rep < 5; rep++) { auto x = par(cp, look); r.push_back(*std::min_element(x.begin(), x.end())); }
        printf("ghz %.3f probe lookup threads %zu lookups_per_ns_per_thread_median %.3f\n", f, cp.size(), med(r)); }
}
