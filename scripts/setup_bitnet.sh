#!/bin/bash
# Clone bitnet.cpp at 0b341e5, apply our patches (NEON I2_S port, TL1 runtime/converter/writer fixes, Falcon3-1B TL1
# kernel config), and build the I2_S and TL1 binaries used as baselines on Apple Silicon.
# Usage: scripts/setup_bitnet.sh -> third_party/bitnet/build-{i2s,tl1}/bin/llama-bench
# Stock (unpatched) bitnet.cpp for the scalar I2_S column goes in third_party/bitnet_main (same commit, no patches).
set -e
R="$(cd "$(dirname "$0")/.." && pwd)"; T=$R/third_party/bitnet; P=$R/patches/bitnet_tmac_m1
[ -d $T ] || git clone --recursive https://github.com/microsoft/BitNet "$T"
git -C $T checkout 0b341e5 && git -C $T submodule update --init --recursive
git -C $T apply --check $P/bitnet_upstream.diff 2>/dev/null && git -C $T apply $P/bitnet_upstream.diff
git -C $T/3rdparty/llama.cpp apply --check $P/bitnet_llamacpp_submodule.diff 2>/dev/null && git -C $T/3rdparty/llama.cpp apply $P/bitnet_llamacpp_submodule.diff
cp $P/bitnet-lut-kernels_falcon3_1b_tl1_generated.h $T/include/bitnet-lut-kernels.h   # utils/codegen_tl1.py output for Falcon3-1B
cp $P/kernel_config_falcon3_1b_tl1.ini $T/include/kernel_config.ini
# Accelerate BLAS crashes on I2_S at N >= 32, so BLAS is off.
COMMON="-DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=ON -DGGML_BLAS=OFF -DGGML_METAL=OFF -DBUILD_SHARED_LIBS=OFF -DLLAMA_BUILD_TOOLS=ON -DLLAMA_BUILD_COMMON=ON"
cmake -S $T -B $T/build-i2s $COMMON -DBITNET_ARM_TL1=OFF && cmake --build $T/build-i2s -j --target llama-bench llama-perplexity
cmake -S $T -B $T/build-tl1 $COMMON -DBITNET_ARM_TL1=ON  && cmake --build $T/build-tl1 -j --target llama-bench llama-perplexity
