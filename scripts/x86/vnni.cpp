// x86 dot rate r_D: 256-bit VNNI vpdpbusd instructions per core cycle, one thread. 12 independent accumulators (latency 4-5, 2 ports);
// the clock is measured in the same process with a chain of dependent 1-cycle adds. g++ -O2 -mavxvnni vnni.cpp -o vnni && taskset -c 0 ./vnni
#include <immintrin.h>
#include <chrono>
#include <cstdio>
static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
int main() {
  const long N = 100000000;
  for (int rep = 0; rep < 5; rep++) {
    long x = 0, y = 1; double t = now();
    for (long i = 0; i < N; i++) asm volatile("add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0\n add %1,%0" : "+r"(x) : "r"(y));
    double ghz = 8.0 * N / (now() - t) / 1e9;
    t = now(); long it = N;
    asm volatile(
      "vpxor %%ymm14,%%ymm14,%%ymm14\n vpxor %%ymm15,%%ymm15,%%ymm15\n"
      ".irp r,0,1,2,3,4,5,6,7,8,9,10,11\n vpxor %%ymm\\r,%%ymm\\r,%%ymm\\r\n .endr\n"
      "1:\n .irp r,0,1,2,3,4,5,6,7,8,9,10,11\n %{vex%} vpdpbusd %%ymm14,%%ymm15,%%ymm\\r\n .endr\n dec %0\n jnz 1b\n vzeroupper"
      : "+r"(it) :: "xmm0","xmm1","xmm2","xmm3","xmm4","xmm5","xmm6","xmm7","xmm8","xmm9","xmm10","xmm11","xmm14","xmm15","cc");
    double per_s = 12.0 * N / (now() - t);
    printf("clock_GHz %.3f vpdpbusd_per_s %.4g per_cycle %.3f\n", ghz, per_s, per_s / (ghz * 1e9));
  }
}
