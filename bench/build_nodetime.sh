#!/bin/bash
# Builds bench/nodetime.cpp against three trees' existing builds: nodetime_vlut (Vec-LUT fork: TQ2_0, RegLUT, Vec-LUT),
# nodetime_main (llama.cpp main without KleidiAI: Q4_0), nodetime_bitnet (bitnet.cpp: I2_S). Usage: bench/build_nodetime.sh
set -e; H="$(cd "$(dirname "$0")" && pwd)"; TP=$H/../third_party; F="-O2 -std=c++17"
V=$TP/vlut; c++ $F $H/nodetime.cpp -I$V/include -I$V/ggml/include -L$V/build-tools/src -L$V/build-tools/ggml/src \
  -lllama -lggml -lggml-base -Wl,-rpath,$V/build-tools/src -Wl,-rpath,$V/build-tools/ggml/src -o $H/nodetime_vlut
M=$TP/llamacpp_main; c++ $F $H/nodetime.cpp -I$M/include -I$M/ggml/include -L$M/build-nokai/bin \
  -lllama -lggml -lggml-base -Wl,-rpath,$M/build-nokai/bin -o $H/nodetime_main
B=$TP/bitnet/3rdparty/llama.cpp; BB=$TP/bitnet/build-i2s/3rdparty/llama.cpp
c++ $F $H/nodetime.cpp -I$B/include -I$B/ggml/include $BB/src/libllama.a $BB/ggml/src/libggml.a $BB/ggml/src/libggml-cpu.a \
  $BB/ggml/src/ggml-metal/libggml-metal.a $BB/ggml/src/libggml-base.a \
  -framework Accelerate -framework Metal -framework Foundation -framework MetalKit -o $H/nodetime_bitnet
echo built
