#!/bin/bash
# Cross-compile every kernel for Android arm64 (Snapdragon 8 Elite, Oryon) with the NDK.
# Builds: vlut fork + reg-lut (GT24, GT16) -> llama-bench/perplexity; llama.cpp main (Q4_0 baseline, i8mm repack); the NEON probes.
# Usage: NDK=/path/to/ndk scripts/android/build.sh      Output: scripts/android/out/{bin-gt24,bin-gt16,bin-main,bench}
set -e
R="$(cd "$(dirname "$0")/../.." && pwd)"; NDK=${NDK:-/opt/homebrew/share/android-ndk}; O=$R/scripts/android/out; mkdir -p $O
ARCH=${ARCH:-armv8.6-a+dotprod+i8mm+fp16}; API=31
TC="-DCMAKE_TOOLCHAIN_FILE=$NDK/build/cmake/android.toolchain.cmake -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-$API"
COMMON="$TC -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=OFF -DGGML_CPU_ARM_ARCH=$ARCH -DGGML_OPENMP=OFF -DGGML_METAL=OFF -DGGML_BLAS=OFF -DLLAMA_CURL=OFF -DBUILD_SHARED_LIBS=OFF -G Ninja"
V=$R/third_party/vlut; cp $R/src/reglut_neon.cpp $V/ggml/src/ggml-cpu/g5-lut.cpp
for GT in ${GTS:-24 16 20}; do B=$V/build-android-gt$GT
  cmake -S $V -B $B $COMMON -DCMAKE_CXX_FLAGS=-DREGLUT_GT=$GT > $B.cfg.log 2>&1 || { tail -30 $B.cfg.log; exit 1; }
  cmake --build $B --target llama-bench llama-perplexity llama-quantize > $B.log 2>&1 || { grep -m20 -B2 -A5 error: $B.log; exit 1; }
  mkdir -p $O/bin-gt$GT; cp $B/bin/llama-bench $B/bin/llama-perplexity $B/bin/llama-quantize $O/bin-gt$GT/; done
L=$R/third_party/llamacpp_main; B=$L/build-android
cmake -S $L -B $B $COMMON -DLLAMA_BUILD_SERVER=OFF > $B.cfg.log 2>&1 || { tail -30 $B.cfg.log; exit 1; }
cmake --build $B --target llama-bench llama-perplexity llama-quantize > $B.log 2>&1 || { grep -m20 -B2 -A5 error: $B.log; exit 1; }
mkdir -p $O/bin-main; cp $B/bin/llama-bench $B/bin/llama-perplexity $O/bin-main/
CXX="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/bin/aarch64-linux-android$API-clang++ -march=$ARCH -static-libstdc++"
mkdir -p $O/bench; cd $R/bench
$CXX -O3 -std=c++17 -o $O/bench/bench kernel_bench_neon.cpp
$CXX -O3 -std=c++17 -DNODOT -o $O/bench/bench_nodot kernel_bench_neon.cpp
$CXX -O3 -std=c++17 -o $O/bench/probe_neon probe_neon.cpp
$CXX -O3 -std=c++17 -o $O/bench/ldp_probe ldp_probe_neon.cpp
$CXX -O3 -std=c++17 -o $O/bench/stream_mt stream_mt.cpp
file $O/*/* | sed "s|$O/||"
