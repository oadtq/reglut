// Paired-load probe: are 128-bit table transfers from L1 per cycle higher when two adjacent q registers are
// loaded by one instruction (LDP q,q / LD1 x2) than with single LDR q? Same gather pattern as reg-lut's lookup
// (random byte index per row, 16 independent int16x8 accumulators, ~31 KB of tables in L1).
// Output: JSON lines, rates in 128-bit transfers per cycle (clock from a dependent add chain).
#include <arm_neon.h>
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
static double now_ns() { return std::chrono::duration<double, std::nano>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static uint64_t rs = 88172645463325252ULL;
static inline uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 11); }
static volatile uint64_t sink;
static double clock_ghz() {
    double best = 1e9; const long it = 50000000;
    for (int rep = 0; rep < 5; rep++) { uint64_t x = 1; double t0 = now_ns();
        for (long i = 0; i < it; i++) asm volatile("add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1\n add %0,%0,#1" : "+r"(x));
        best = std::min(best, (now_ns() - t0) / (it * 8.0)); sink = x; }
    return 1.0 / best;
}
template <class F> static double best_ns(F f, int reps, double units) { f(); double b = 1e30;
    for (int r = 0; r < reps; r++) { double t0 = now_ns(); f(); b = std::min(b, (now_ns() - t0) / units); } return b; }
// ES = entry size in bytes (16: single LDR q per lookup; 32: LDP q,q per lookup). ROWS lookups per group, 16 accumulators total.
template <int ES, int ROWS> __attribute__((noinline)) static void run(const char* Tb, const uint8_t* idx, size_t nidx, int nG, long outer) {
    int16x8_t a[16]; for (int j = 0; j < 16; j++) a[j] = vdupq_n_s16(0);
    const size_t nblk = nidx / (16 * (size_t)nG);
    for (long o = 0; o < outer; o++)
        for (size_t blk = 0; blk < nblk; blk++)
            for (int g = 0; g < nG; g++) {
                const char* Tg = Tb + (size_t)g * 243 * ES; const uint8_t* ip = idx + (blk * nG + g) * 16;
                uint64_t v, u; __builtin_memcpy(&v, ip, 8); __builtin_memcpy(&u, ip + 8, 8);
                if constexpr (ES == 16) {
#pragma unroll
                    for (int r = 0; r < 8; r++) a[r] = vaddq_s16(a[r], vld1q_s16((const int16_t*)(Tg + (((v >> (8 * r)) & 0xff) << 4))));
#pragma unroll
                    for (int r = 0; r < 8; r++) a[8 + r] = vaddq_s16(a[8 + r], vld1q_s16((const int16_t*)(Tg + (((u >> (8 * r)) & 0xff) << 4))));
                } else {
#pragma unroll
                    for (int r = 0; r < 8; r++) { const int16_t* p = (const int16_t*)(Tg + (((v >> (8 * r)) & 0xff) << 5));
                        int16x8x2_t e = vld1q_s16_x2(p); a[2 * r] = vaddq_s16(a[2 * r], e.val[0]); a[2 * r + 1] = vaddq_s16(a[2 * r + 1], e.val[1]); }
                }
            }
    int16x8_t s = a[0]; for (int j = 1; j < 16; j++) s = vaddq_s16(s, a[j]); sink = (uint16_t)vgetq_lane_s16(s, 0);
}
// Vec-LUT's lookup step (ADD_TABLE_ENTRIES_BLOCK4 shape): per row, 4 table entries of 32 int16 tokens added into
// an int16 partial-sum row kept in memory. Products per row step: 4 tables x 4 weights x 32 tokens = 512.
__attribute__((noinline)) static void vlut4(int nc, const uint8_t* __restrict xb, const int16_t* __restrict t0, const int16_t* __restrict t1,
    const int16_t* __restrict t2, const int16_t* __restrict t3, int16_t* __restrict sum) {
    for (int c = 0; c < nc; c++) {
        const int16_t* r0 = t0 + xb[c * 4 + 0] * 32; const int16_t* r1 = t1 + xb[c * 4 + 1] * 32;
        const int16_t* r2 = t2 + xb[c * 4 + 2] * 32; const int16_t* r3 = t3 + xb[c * 4 + 3] * 32;
        int16_t* rs = sum + c * 32;
        for (int r = 0; r < 32; r++) rs[r] += r0[r] + r1[r] + r2[r] + r3[r];
    }
}
int main(int argc, char** argv) {
    const int reps = argc > 1 ? atoi(argv[1]) : 7;
    const size_t NIDX = 32768; uint8_t* idx = (uint8_t*)aligned_alloc(128, NIDX);
    for (size_t i = 0; i < NIDX; i++) idx[i] = (uint8_t)(rnd() % 243);
    // Vec-LUT loop at several per-thread row counts: the int16 partial-sum buffer is nc x 32 tokens x 2 B (8 KB at nc = 128,
    // 128 KB at 2048, 512 KB at 8192). The real kernel runs nc = M / threads rows per call (Falcon3-1B: 1024-8192 at 1T).
    // Work per call is held near 51M products by repeating calls; the index stream cycles through 64 KB as before.
    for (int nc : {128, 1024, 2048, 8192}) {
      int16_t* T = (int16_t*)aligned_alloc(128, 4 * 81 * 64); for (int i = 0; i < 4 * 81 * 32; i++) T[i] = (int16_t)(rnd() % 7 - 3);
      int16_t* sum = (int16_t*)aligned_alloc(128, (size_t)nc * 64); for (int i = 0; i < nc * 32; i++) sum[i] = 0;
      const size_t xbn = std::max<size_t>(1 << 16, (size_t)nc * 4);
      uint8_t* xb = (uint8_t*)aligned_alloc(128, xbn); for (size_t i = 0; i < xbn; i++) xb[i] = (uint8_t)(rnd() % 81);
      const long calls = 400000L * 128 / nc; const int nx = (int)(xbn / ((size_t)nc * 4));
      auto f = [&] { for (long k = 0; k < calls; k++) { const uint8_t* x = xb + (k % nx) * nc * 4;
          const int16_t* tb = T; vlut4(nc, x, tb, tb + 81 * 32, tb + 2 * 81 * 32, tb + 3 * 81 * 32, sum); } };
      double g = clock_ghz(); double ns = best_ns(f, reps, (double)calls * nc * 512);
      printf("{\"form\":\"vlut_block4_mem_partials\",\"nc\":%d,\"partials_kb\":%.0f,\"clock_ghz\":%.4f,\"products_per_cycle\":%.3f}\n",
             nc, nc * 64 / 1024.0, g, 1.0 / (ns * g)); fflush(stdout);
      sink = sum[0]; free(T); free(sum); free(xb); }
    for (int ES : {16, 32}) for (int nG : {4, 8}) {
        if (ES == 32 && nG == 8) continue;  // keep footprint equal: 8x243x16 = 4x243x32 = 31 KB; also 4x16 = 15.6 KB
        const size_t bytes = (size_t)nG * 243 * ES; char* T = (char*)aligned_alloc(128, (bytes + 127) & ~size_t(127));
        for (size_t i = 0; i < bytes; i++) T[i] = (char)(rnd() % 7);
        const size_t nblk = NIDX / (16 * (size_t)nG); const long outer = 40000000L / (long)(nblk * nG * 16) + 1;
        const double xfers = (double)outer * nblk * nG * 16;  // 16 transfers of 128 bits per group in both forms
        double g = clock_ghz(); double ns;
        if (ES == 16) ns = best_ns([&] { run<16, 16>(T, idx, NIDX, nG, outer); }, reps, xfers);
        else ns = best_ns([&] { run<32, 8>(T, idx, NIDX, nG, outer); }, reps, xfers);
        printf("{\"form\":\"%s\",\"footprint_kb\":%.1f,\"clock_ghz\":%.4f,\"xfer128_per_cycle\":%.4f,\"lookup_instr_per_cycle\":%.4f,\"products_per_cycle_g5\":%.3f}\n",
               ES == 16 ? "reglut_ldr_q_W8" : "reglut_ld1x2_W16", bytes / 1024.0, g, 1.0 / (ns * g), (ES == 16 ? 1.0 : 0.5) / (ns * g), 40.0 / (ns * g));
        fflush(stdout); free(T);
    }
}
