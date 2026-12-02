// x86 no-VNNI dot rate: one u8 x s8 -> s32 step done as vpmaddubsw + vpmaddwd + vpaddd (AVX2), steps per core cycle, one thread.
// 8 independent chains; clock measured in-process as in vnni.cpp. g++ -O2 -mavx2 nvprobe.cpp -o nvprobe && taskset -c 0 ./nvprobe
#include <chrono>
#include <cstdio>
static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
int main() {
  const long N = 50000000;
  for (int rep = 0; rep < 5; rep++) {
    long x = 0, y = 1; double t = now();
    for (long i = 0; i < 2 * N; i++) asm volatile("add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0" : "+r"(x) : "r"(y));
    double ghz = 16.0 * N / (now() - t) / 1e9;
    t = now(); long it = N;
    asm volatile(
      "vpxor %%ymm14,%%ymm14,%%ymm14\n vpxor %%ymm15,%%ymm15,%%ymm15\n vpcmpeqw %%ymm13,%%ymm13,%%ymm13\n"
      ".irp r,0,1,2,3,4,5,6,7\n vpxor %%ymm\\r,%%ymm\\r,%%ymm\\r\n .endr\n"
      "1:\n .irp r,0,1,2,3,4,5,6,7\n vpmaddubsw %%ymm14,%%ymm15,%%ymm8\n vpmaddwd %%ymm13,%%ymm8,%%ymm8\n vpaddd %%ymm8,%%ymm\\r,%%ymm\\r\n .endr\n dec %0\n jnz 1b\n vzeroupper"
      : "+r"(it) :: "xmm0","xmm1","xmm2","xmm3","xmm4","xmm5","xmm6","xmm7","xmm8","xmm13","xmm14","xmm15","cc");
    double per_s = 8.0 * N / (now() - t);
    printf("clock_GHz %.3f nvstep_per_s %.4g per_cycle %.3f\n", ghz, per_s, per_s / (ghz * 1e9));
  }
}
