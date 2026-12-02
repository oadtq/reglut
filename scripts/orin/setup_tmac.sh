#!/bin/bash
# Build T-MAC (7042f8f, llama.cpp fork eb07ecf0) on the Jetson Orin (gcc; the M1-tuned kernels, not re-tuned for the A78AE) without building TVM, and make its Falcon3-1B model.
# T-MAC's no-TVM path compiles the TVM-generated C kernels (kernels.cc) straight into ggml; TVM is needed only for its
# runtime headers (checked out shallowly, not built). The kernels and kcfg.ini in patches/bitnet_tmac_m1/tmac_kernels
# were TVM-tuned on the old M1 Pro (same SKU) for Falcon3-1B shapes at 1 thread, N = 1, as T-MAC publishes them.
# Needs: third_party/tmac cloned at 7042f8f, the converter venv third_party/.venv, ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf.
# Usage: scripts/m1/setup_tmac.sh -> third_party/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench,
set -e
[ -d "$(dirname "$0")/../../third_party/tmac" ] || git clone https://github.com/microsoft/T-MAC "$(dirname "$0")/../../third_party/tmac"
git -C "$(dirname "$0")/../../third_party/tmac" checkout -q 7042f8f
git -C "$(dirname "$0")/../../third_party/tmac" submodule update --init --depth 50 3rdparty/llama.cpp
R="$(cd "$(dirname "$0")/../.." && pwd)"; T=$R/third_party/tmac; L=$T/3rdparty/llama.cpp; K=$R/patches/bitnet_tmac_m1/tmac_kernels
git -C $T submodule update --init --depth 1 3rdparty/tvm
git -C $T/3rdparty/tvm submodule update --init --depth 1 3rdparty/dlpack 3rdparty/dmlc-core
git -C $L apply --check $R/patches/bitnet_tmac_m1/tmac_fork_falcon3_pretok.diff 2>/dev/null && git -C $L apply $R/patches/bitnet_tmac_m1/tmac_fork_falcon3_pretok.diff
# hand-made install prefix in the layout TMACConfig.cmake expects (what T-MAC's own install step would produce)
P=$T/install-notvm; rm -rf $P; mkdir -p $P/lib/cmake/t-mac $P/include/t-mac
cp $K/kcfg.ini $P/lib/
# TVM logging without libtvm_runtime: TVM_LOG_CUSTOMIZE=1 plus the two hooks it asks for, appended to the kernel source
{ cat $K/kernels.cc; cat <<'SHIM'
#include <tvm/runtime/logging.h>
#include <cstdio>
#include <cstdlib>
namespace tvm { namespace runtime { namespace detail {
[[noreturn]] void LogFatalImpl(const std::string& f, int l, const std::string& m) { fprintf(stderr, "%s:%d: %s\n", f.c_str(), l, m.c_str()); abort(); }
void LogMessageImpl(const std::string& f, int l, int lv, const std::string& m) { fprintf(stderr, "%s:%d: %s\n", f.c_str(), l, m.c_str()); }
}}}
SHIM
} > $P/lib/kernels.cc; cp $K/kernels.h $T/include/t-mac/*.h $P/include/t-mac/
cp -R $T/3rdparty/tvm/include/tvm $T/3rdparty/tvm/3rdparty/dlpack/include/dlpack $T/3rdparty/tvm/3rdparty/dmlc-core/include/dmlc $P/include/
cat > $P/lib/cmake/t-mac/TMACConfig.cmake <<EOF
set(TMAC_LIB_DIR "$P/lib")
set(TMAC_INCLUDE_DIRS "$P/include")
add_library(t_mac_no_tvm INTERFACE)
set_target_properties(t_mac_no_tvm PROPERTIES INTERFACE_INCLUDE_DIRECTORIES "$P/include"
  INTERFACE_COMPILE_DEFINITIONS "TMAC_KCFG_FILE=$P/lib/kcfg.ini;DMLC_USE_LOGGING_LIBRARY=<tvm/runtime/logging.h>;TVM_LOG_CUSTOMIZE=1"
  INTERFACE_COMPILE_FEATURES cxx_std_17 POSITION_INDEPENDENT_CODE ON)
set(TMAC_KERNELS_SOURCE "$P/lib/kernels.cc")
set(TMAC_FOUND TRUE)
EOF
cmake -S $L -B $L/build-falcon3 -DCMAKE_BUILD_TYPE=Release -DGGML_TMAC=ON -DTMAC_DIR=$P/lib/cmake/t-mac \
  -DGGML_METAL=OFF -DGGML_BLAS=OFF -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++
cmake --build $L/build-falcon3 -j --target llama-bench llama-perplexity
# model: the TQ2_0.gguf from setup_models.sh loads directly (no separate .scale tensors). fold_scale.py is only for older
# TQ2_0 files with per-tensor .scale tensors.
