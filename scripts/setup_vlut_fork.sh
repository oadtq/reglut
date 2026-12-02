#!/bin/bash
# Clone the Vec-LUT llama.cpp fork at the pinned commit, apply our fixes and the reg-lut hook, and build.
# Usage: scripts/setup_vlut_fork.sh neon|x86
set -e
ARCH=${1:?usage: setup_vlut_fork.sh neon|x86}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; D="$ROOT/third_party/vlut"
if [ ! -d "$D" ]; then  # fresh clone: check out the pin and apply the patches once (re-runs only rebuild)
  git clone https://github.com/OpenBitSys/vlut.cpp "$D"
  git -C "$D" checkout 7a813d9c2b6c73d1066eeff49b67794318f682bd
  # the x86 hook already contains the ggml-cpu.c part of vlut_local_fixes.patch
  EXCL=""; [ "$ARCH" = x86 ] && EXCL="--exclude=ggml/src/ggml-cpu/ggml-cpu.c"
  git -C "$D" apply $EXCL "$ROOT/patches/vlut_local_fixes.patch"
  git -C "$D" apply "$ROOT/patches/vlut_absmax_fix.patch"
  git -C "$D" apply "$ROOT/patches/vlut_bitnet2b4t.patch"  # BitNet b1.58 2B4T: BPE vocab, relu² FFN switch
  sed -i.bak 's/^#include <memory>/#include <cstdint>\n#include <memory>/' "$D/src/llama-mmap.h" && rm -f "$D/src/llama-mmap.h.bak"  # gcc >= 15 needs <cstdint>
  if [ "$ARCH" = neon ]; then git -C "$D" apply "$ROOT/patches/vlut_fork_neon_hook.diff"; else git -C "$D" apply "$ROOT/patches/vlut_fork_x86_hook.patch"; fi
fi
if [ "$ARCH" = neon ]; then
  cp "$ROOT/src/reglut_neon.cpp" "$D/ggml/src/ggml-cpu/g5-lut.cpp"
  # native: mcpu=native probes dotprod/i8mm/sve; gives FP16_VA=1 (the old -march=native+... build lacked it, ~15% slower)
  FLAGS="-DGGML_METAL=OFF -DGGML_BLAS=OFF -DGGML_NATIVE=ON"
else
  cp "$ROOT/src/reglut_x86.cpp" "$D/ggml/src/ggml-cpu/g5-lut.cpp"
  FLAGS="-DGGML_NATIVE=ON"
fi
# Optional: GT=16 scripts/setup_vlut_fork.sh neon  -> also builds third_party/vlut/build-gt16 with -DREGLUT_GT=16 (NEON table tile).
BUILD="$D/build-tools"; [ -n "${GT:-}" ] && { BUILD="$D/build-gt$GT"; FLAGS="$FLAGS -DCMAKE_CXX_FLAGS=-DREGLUT_GT=$GT"; }
cmake -S "$D" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release $FLAGS
cmake --build "$BUILD" -j --target llama-bench llama-perplexity llama-quantize llama-speculative-simple
