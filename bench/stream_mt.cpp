// All-core DRAM read bandwidth for the roofline (F10). Portable C++17 (macOS, Linux aarch64, x86_64).
// T threads (the main thread is thread 0) are spawned once and, on Linux, pinned to the given cores (default 0..T-1). Each rep
// they meet at a barrier, sum their own slice of the buffer (8-byte loads, 4 accumulators) and meet again; time = barrier to
// barrier, best of reps. v3: optional core list and per-thread slice weights; also reports each thread's own read time
// (median over reps) and rate. Usage: ./stream_mt THREADS [reps] [MB] [CORES e.g. 0,1,4,5] [WEIGHTS e.g. 1,1,1,1,0.7,0.7]
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <thread>
#include <vector>
#ifdef __linux__
#include <pthread.h>
#include <sched.h>
#ifdef __ANDROID__
static void pin(int c) { cpu_set_t s; CPU_ZERO(&s); CPU_SET(c, &s); sched_setaffinity(0, sizeof(s), &s); }
#else
static void pin(int c) { cpu_set_t s; CPU_ZERO(&s); CPU_SET(c, &s); pthread_setaffinity_np(pthread_self(), sizeof(s), &s); }
#endif
static const char* PINNED = "true";
#else
static void pin(int) {}
static const char* PINNED = "false";
#endif
static double now_s() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
struct Barrier {  // sense-reversing spin barrier
    std::atomic<int> n{0}; std::atomic<int> gen{0}; int T;
    void wait() { int g = gen.load(); if (n.fetch_add(1) + 1 == T) { n = 0; gen++; } else while (gen.load() == g) {} }
};
static std::vector<double> parse(const char* s) { std::vector<double> v; char* q = (char*)s; while (*q) { v.push_back(strtod(q, &q)); if (*q == ',') q++; else break; } return v; }
int main(int argc, char** argv) {
    const int T = argc > 1 ? atoi(argv[1]) : 1, reps = argc > 2 ? atoi(argv[2]) : 7;
    const size_t MB = argc > 3 ? atol(argv[3]) : 512, n = MB * (1 << 20) / 8;
    std::vector<int> cores(T); std::vector<double> w(T, 1.0);
    for (int t = 0; t < T; t++) cores[t] = t;
    if (argc > 4) { auto v = parse(argv[4]); for (int t = 0; t < T && t < (int)v.size(); t++) cores[t] = (int)v[t]; }
    if (argc > 5) { auto v = parse(argv[5]); for (int t = 0; t < T && t < (int)v.size(); t++) w[t] = v[t]; }
    std::vector<size_t> lo(T + 1, 0);
    { double W = 0, c = 0; for (double x : w) W += x; for (int t = 0; t < T; t++) { c += w[t]; lo[t + 1] = (size_t)(n * (c / W)) & ~(size_t)7; } lo[T] = n; }
    std::vector<uint64_t> a(n);
    for (size_t i = 0; i < n; i++) a[i] = i * 2654435761u;  // touch every page
    std::vector<uint64_t> sums(T * 8);
    std::vector<std::vector<double>> tt(T);
    Barrier bar; bar.T = T; double best = 1e30;
    auto work = [&](int t) {
        pin(cores[t]);
        const size_t b = lo[t], e = lo[t + 1];
        for (int r = 0; r < reps; r++) {
            bar.wait(); double t0 = now_s();
            uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0; size_t i = b;
            for (; i + 3 < e; i += 4) { s0 += a[i]; s1 += a[i + 1]; s2 += a[i + 2]; s3 += a[i + 3]; }
            for (; i < e; i++) s0 += a[i];
            sums[t * 8] += s0 + s1 + s2 + s3; tt[t].push_back(now_s() - t0);
            bar.wait();
            if (t == 0) best = std::min(best, now_s() - t0);
        }
    };
    std::vector<std::thread> th;
    for (int t = 1; t < T; t++) th.emplace_back(work, t);
    work(0);
    for (auto& x : th) x.join();
    uint64_t chk = 0; for (int t = 0; t < T; t++) chk += sums[t * 8];
    std::string per;
    for (int t = 0; t < T; t++) {
        auto v = tt[t]; std::sort(v.begin(), v.end()); const double m = v[v.size() / 2]; char b[160];
        snprintf(b, sizeof b, "%s{\"core\":%d,\"w\":%.3f,\"ms\":%.3f,\"gb_per_s\":%.3f}", t ? "," : "", cores[t], w[t], m * 1e3, (lo[t + 1] - lo[t]) * 8 / m / 1e9);
        per += b;
    }
    printf("{\"probe\":\"stream_mt\",\"version\":3,\"pinned\":%s,\"threads\":%d,\"mb\":%zu,\"gb_per_s\":%.3f,\"chk\":%llu,\"per_thread\":[%s]}\n",
           PINNED, T, MB, n * 8 / best / 1e9, (unsigned long long)(chk & 0xff), per.c_str());
}
