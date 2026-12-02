// Single-thread NEON throughput probes for the ARM throughput model (M1 Pro P-core).
// (0) clock from a dependent add chain; (a) L1 table lookup + int16 add (memory form as reg-lut uses: idx byte -> vld1q_s16 -> vaddq_s16),
// footprint sweep 4..64 KB, with and without an index stream; register TBL (vqtbl1/2/4q + add); (b) SDOT peak; (c) no-SDOT path.
// Output: JSON lines on stdout. Rates are per cycle using the clock measured immediately before each probe.
#include <arm_neon.h>
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
static double now_ns() { return std::chrono::duration<double, std::nano>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static uint64_t rs = 88172645463325252ULL;
static inline uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static void* amalloc(size_t n) { void* p = nullptr; if (posix_memalign(&p, 128, (n + 127) & ~size_t(127))) abort(); return p; }
static volatile uint64_t sink;

static double clock_ghz() {  // 8 dependent adds per loop iteration, 1 cycle latency each
    double best = 1e9; const long it = 50000000;
    for (int rep = 0; rep < 5; rep++) {
        uint64_t x = 1; double t0 = now_ns();
        for (long i = 0; i < it; i++) asm volatile("add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1" : "+r"(x));
        best = std::min(best, (now_ns() - t0) / (it * 8.0)); sink = x;
    }
    return 1.0 / best;  // GHz
}
template <class F> static double best_ns(F f, int reps, double units) {  // ns per unit, best of reps
    f(); double b = 1e30;
    for (int r = 0; r < reps; r++) { double t0 = now_ns(); f(); b = std::min(b, (now_ns() - t0) / units); }
    return b;
}
static void emit(const char* probe, const char* variant, double kb, double ghz, double ns_per_unit, const char* unit) {
    printf("{\"probe\":\"%s\",\"variant\":\"%s\",\"footprint_kb\":%.0f,\"clock_ghz\":%.4f,\"ns_per_%s\":%.5f,\"%s_per_cycle\":%.4f}\n",
           probe, variant, kb, ghz, unit, ns_per_unit, unit, 1.0 / (ns_per_unit * ghz));
    fflush(stdout);
}

// (a) memory-form lookup, mirrors lut5_rows<R=16,GT=nG>: per row block, nG groups x 16 rows; table = nG groups x 243 entries x 16 B;
// 16 independent int16x8 accumulators; index stream (32 KB, looped) read 16 bytes per group.
__attribute__((noinline)) static double lookup_idx(const int16_t* T, const uint8_t* idx, size_t nidx, int nG, long outer) {
    int16x8_t a[16]; for (int j = 0; j < 16; j++) a[j] = vdupq_n_s16(0);
    const char* Tb = (const char*)T; const size_t nblk = nidx / (16 * (size_t)nG);
    for (long o = 0; o < outer; o++)
        for (size_t blk = 0; blk < nblk; blk++)
            for (int g = 0; g < nG; g++) {
                const char* Tg = Tb + (size_t)g * 243 * 16; const uint8_t* ip = idx + (blk * nG + g) * 16;
                uint64_t v, u; __builtin_memcpy(&v, ip, 8); __builtin_memcpy(&u, ip + 8, 8);
#pragma unroll
                for (int r = 0; r < 8; r++) a[r] = vaddq_s16(a[r], vld1q_s16((const int16_t*)(Tg + (((v >> (8 * r)) & 0xff) << 4))));
#pragma unroll
                for (int r = 0; r < 8; r++) a[8 + r] = vaddq_s16(a[8 + r], vld1q_s16((const int16_t*)(Tg + (((u >> (8 * r)) & 0xff) << 4))));
            }
    int16x8_t s = a[0]; for (int j = 1; j < 16; j++) s = vaddq_s16(s, a[j]);
    sink = (uint16_t)vgetq_lane_s16(s, 0);
    return 0;
}
// same loads, no index stream: constant offsets from a base that advances by a scalar counter (2 scalar ops per 16 lookups)
__attribute__((noinline)) static double lookup_fix(const int16_t* T, long E, long iters) {
    int16x8_t a[16]; for (int j = 0; j < 16; j++) a[j] = vdupq_n_s16(0);
    const char* Tb = (const char*)T; long base = 0; const long lim = E - 16 * 13;  // offsets r*13 entries spread over the table
    for (long i = 0; i < iters; i++) {
        const char* p = Tb + (base << 4);
#pragma unroll
        for (int r = 0; r < 16; r++) a[r] = vaddq_s16(a[r], vld1q_s16((const int16_t*)(p + (size_t)r * 13 * 16)));
        base += 5; if (base >= lim) base -= lim;
    }
    int16x8_t s = a[0]; for (int j = 1; j < 16; j++) s = vaddq_s16(s, a[j]);
    sink = (uint16_t)vgetq_lane_s16(s, 0);
    return 0;
}
// register TBL + add, 16 independent accumulators; index vectors made opaque so nothing is hoisted
template <int NT> __attribute__((noinline)) static void tbl_probe(long iters) {
    uint8x16_t a[16], ix[16]; uint8x16x4_t t4; uint8x16x2_t t2; uint8x16_t t1;
    for (int j = 0; j < 4; j++) t4.val[j] = vdupq_n_u8(j * 17 + 1);
    t2.val[0] = t4.val[0]; t2.val[1] = t4.val[1]; t1 = t4.val[2];
    for (int j = 0; j < 16; j++) { a[j] = vdupq_n_u8(0); ix[j] = vdupq_n_u8((j * 7 + 3) & 31); }
    for (long i = 0; i < iters; i++) {
#pragma unroll
        for (int j = 0; j < 16; j++) {
            asm volatile("" : "+w"(ix[j]));
            uint8x16_t r = NT == 4 ? vqtbl4q_u8(t4, ix[j]) : NT == 2 ? vqtbl2q_u8(t2, ix[j]) : vqtbl1q_u8(t1, ix[j]);
            a[j] = vaddq_u8(a[j], r);
        }
    }
    uint8x16_t s = a[0]; for (int j = 1; j < 16; j++) s = vaddq_u8(s, a[j]);
    sink = vgetq_lane_u8(s, 0);
}
// (b) SDOT, NA independent accumulators
template <int NA> __attribute__((noinline)) static void sdot_probe(long iters) {
    int32x4_t a[NA]; for (int i = 0; i < NA; i++) a[i] = vdupq_n_s32(i);
    int8x16_t x = vdupq_n_s8(3), y = vdupq_n_s8(4); asm volatile("" : "+w"(x), "+w"(y));
    for (long i = 0; i < iters; i++) {
#pragma unroll
        for (int j = 0; j < NA; j++) a[j] = vdotq_s32(a[j], x, y);
    }
    int32x4_t s = a[0]; for (int j = 1; j < NA; j++) s = vaddq_s32(s, a[j]);
    sink = (uint32_t)vgetq_lane_s32(s, 0);
}
// (c) no-SDOT path: unit = smlal(lo)+smlal2(hi) into int16 (16 MACs); optional sadalp flush every 16 units (as the bench: every 256 K)
template <bool FLUSH> __attribute__((noinline)) static void nodot_probe(long iters) {
    int16x8_t a16[16]; int32x4_t a32[16];
    for (int i = 0; i < 16; i++) { a16[i] = vdupq_n_s16(0); a32[i] = vdupq_n_s32(0); }
    int8x16_t x = vdupq_n_s8(3), y = vdupq_n_s8(4); asm volatile("" : "+w"(x), "+w"(y));
    for (long i = 0; i < iters; i++) {
        asm volatile("" : "+w"(x), "+w"(y));  // keep the products loop-variant so the 16 chains are not merged
#pragma unroll
        for (int j = 0; j < 16; j++) {
            a16[j] = vmlal_s8(a16[j], vget_low_s8(x), vget_low_s8(y));
            asm volatile("" : "+w"(a16[j]));  // stops the compiler merging the 16 identical product chains
            a16[j] = vmlal_high_s8(a16[j], x, y);
        }
        if (FLUSH && (i & 15) == 15)
#pragma unroll
            for (int j = 0; j < 16; j++) { a32[j] = vpadalq_s16(a32[j], a16[j]); a16[j] = vdupq_n_s16(0); }
    }
    int32x4_t s = a32[0]; int16x8_t t = a16[0];
    for (int j = 1; j < 16; j++) { s = vaddq_s32(s, a32[j]); t = vaddq_s16(t, a16[j]); }
    sink = (uint32_t)vgetq_lane_s32(s, 0) + (uint16_t)vgetq_lane_s16(t, 0);
}
__attribute__((noinline)) static void sadalp_probe(long iters) {
    int16x8_t x = vdupq_n_s16(5); asm volatile("" : "+w"(x));
    int32x4_t a[16]; for (int i = 0; i < 16; i++) a[i] = vdupq_n_s32(0);
    for (long i = 0; i < iters; i++)
#pragma unroll
        for (int j = 0; j < 16; j++) a[j] = vpadalq_s16(a[j], x);
    int32x4_t s = a[0]; for (int j = 1; j < 16; j++) s = vaddq_s32(s, a[j]);
    sink = (uint32_t)vgetq_lane_s32(s, 0);
}

// (d) single-thread streaming read bandwidth (weights are streamed once per forward at N=8): 8 independent 128-bit loads/iteration
__attribute__((noinline)) static void stream_probe(const uint8_t* p, size_t n, int passes) {
    uint8x16_t a[8]; for (int j = 0; j < 8; j++) a[j] = vdupq_n_u8(j);
    for (int ps = 0; ps < passes; ps++)
        for (size_t i = 0; i < n; i += 128) {
#pragma unroll
            for (int j = 0; j < 8; j++) a[j] = veorq_u8(a[j], vld1q_u8(p + i + 16 * j));
        }
    uint8x16_t s = a[0]; for (int j = 1; j < 8; j++) s = veorq_u8(s, a[j]);
    sink = vgetq_lane_u8(s, 0);
}

int main(int argc, char** argv) {
    const int reps = argc > 1 ? atoi(argv[1]) : 7;
    double g0 = clock_ghz();
    printf("{\"probe\":\"clock\",\"variant\":\"dep_add_chain_start\",\"clock_ghz\":%.4f}\n", g0);
    const size_t NIDX = 32768;  // 32 KB index stream, looped (L1-resident; the real kernel streams it from L2/DRAM)
    uint8_t* idx = (uint8_t*)amalloc(NIDX);
    const int ngs[] = {1, 2, 4, 6, 8, 12, 16};  // groups per tile (GT); footprint = nG * 3.9 KB = 3.9 .. 62 KB
    for (int nG : ngs) {
        const long E = (long)nG * 243; const double kb = E * 16 / 1024.0;
        int16_t* T = (int16_t*)amalloc((size_t)E * 16);
        for (long i = 0; i < E * 8; i++) T[i] = (int16_t)(rnd() % 7 - 3);
        for (size_t i = 0; i < NIDX; i++) idx[i] = (uint8_t)(rnd() % 243);
        const size_t nblk = NIDX / (16 * (size_t)nG);
        const long outer = 40000000L / (long)(nblk * nG * 16) + 1;
        const double lk = (double)outer * nblk * nG * 16;
        double g = clock_ghz();
        double ns = best_ns([&] { lookup_idx(T, idx, NIDX, nG, outer); }, reps, lk);
        emit("lookup_idx", "mem_vld1q_s16+vaddq", kb, g, ns, "lookup");
        const long it = (long)(lk / 16);
        double ns2 = best_ns([&] { lookup_fix(T, E, it); }, reps, (double)it * 16);
        emit("lookup_noidx", "mem_vld1q_s16+vaddq", kb, g, ns2, "lookup");
        free(T);
    }
    double g = clock_ghz();
    { const long it = 20000000; double ns;
      ns = best_ns([&] { tbl_probe<4>(it); }, reps, (double)it * 16); emit("tbl", "vqtbl4q_u8+vaddq_u8", 0, g, ns, "lookup");
      ns = best_ns([&] { tbl_probe<2>(it); }, reps, (double)it * 16); emit("tbl", "vqtbl2q_u8+vaddq_u8", 0, g, ns, "lookup");
      ns = best_ns([&] { tbl_probe<1>(it); }, reps, (double)it * 16); emit("tbl", "vqtbl1q_u8+vaddq_u8", 0, g, ns, "lookup"); }
    { const long it = 20000000; double ns;
      ns = best_ns([&] { sdot_probe<16>(it); }, reps, (double)it * 16); emit("sdot", "vdotq_s32_16acc", 0, g, ns, "sdot");
      ns = best_ns([&] { sdot_probe<12>(it); }, reps, (double)it * 12); emit("sdot", "vdotq_s32_12acc", 0, g, ns, "sdot");
      ns = best_ns([&] { sdot_probe<8>(it); }, reps, (double)it * 8); emit("sdot", "vdotq_s32_8acc", 0, g, ns, "sdot");
      ns = best_ns([&] { sdot_probe<4>(it); }, reps, (double)it * 4); emit("sdot", "vdotq_s32_4acc", 0, g, ns, "sdot"); }
    { const long it = 20000000; double ns;
      ns = best_ns([&] { nodot_probe<false>(it); }, reps, (double)it * 16); emit("nodot", "smlal+smlal2_noflush_unit16MAC", 0, g, ns, "unit");
      ns = best_ns([&] { nodot_probe<true>(it); }, reps, (double)it * 16); emit("nodot", "smlal+smlal2_flush16_unit16MAC", 0, g, ns, "unit");
      ns = best_ns([&] { sadalp_probe(it); }, reps, (double)it * 16); emit("nodot", "sadalp", 0, g, ns, "inst"); }
    for (size_t mb : {2, 8, 128}) {
        const size_t n = mb << 20; uint8_t* p = (uint8_t*)amalloc(n); for (size_t i = 0; i < n; i++) p[i] = (uint8_t)i;
        const int passes = (int)std::max<size_t>(1, (512u << 20) / n);
        double ns = best_ns([&] { stream_probe(p, n, passes); }, reps, (double)n * passes);  // ns per byte
        printf("{\"probe\":\"stream\",\"variant\":\"read_1T_%zuMB\",\"footprint_kb\":%zu,\"gb_per_s\":%.3f}\n", mb, mb << 10, 1.0 / ns); fflush(stdout);
        free(p);
    }
    printf("{\"probe\":\"clock\",\"variant\":\"dep_add_chain_end\",\"clock_ghz\":%.4f}\n", clock_ghz());
    return 0;
}
