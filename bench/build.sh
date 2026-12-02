#!/bin/sh
# bench: dot kernel uses SDOT. bench_nodot: dot kernel uses the widening multiply-add path (no SDOT); LUT kernels identical.
# Works on Apple Silicon (clang, -mcpu=apple-m1) and Linux aarch64 (g++, -mcpu=native); override with CXX=.
set -e; cd "$(dirname "$0")"; set -- $(./cxxflags.sh); C="$*"
$C -O3 -std=c++17 -o bench kernel_bench_neon.cpp -lpthread
$C -O3 -std=c++17 -DNODOT -o bench_nodot kernel_bench_neon.cpp -lpthread
$C -O3 -std=c++17 -o probe_neon probe_neon.cpp
$1 --version | head -1
$C -O3 -std=c++17 -o stream_mt stream_mt.cpp -lpthread
