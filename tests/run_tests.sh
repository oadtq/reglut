#!/bin/sh
# Builds and runs the bit-exact kernel unit test for the native arch (arm64: src/reglut_neon.cpp, x86_64: src/reglut_x86.cpp).
# Usage: [TEST_DEFS=-DREGLUT_GT=16] tests/run_tests.sh [ncases] [seed]      One process per kernel variant (G5_SHARE is read once at start-up).
set -e; cd "$(dirname "$0")"
NC=${1:-120}; SEED=${2:-1}
case "$(uname -m)" in
  arm64|aarch64) SRC=../src/reglut_neon.cpp; ARCH="-mcpu=apple-m1"; [ "$(uname -s)" = Linux ] && ARCH="-march=armv8.2-a+dotprod"; VARS="0 1 2 3 4 5 6 7"; SDOT=1 ;;
  x86_64) SRC=../src/reglut_x86.cpp; ARCH="-march=native"; VARS="0 1 2 3"; SDOT=0
          grep -qs avx_vnni /proc/cpuinfo && SDOT=1 ;;  # x86 SDOT variant needs AVX-VNNI at run time
  *) echo "unsupported arch"; exit 2 ;;
esac
CXX=${CXX:-c++}
mkdir -p build
$CXX -O2 -std=c++17 -ffp-contract=off $ARCH ${TEST_DEFS:-} -Istub -o build/test_reglut test_reglut.cpp $SRC -lpthread
rc=0
run() { ./build/test_reglut "$NC" "$SEED" > build/out.txt; st=$?; tail -n 4 build/out.txt; return $st; }  # keep the test's own exit status
for v in $VARS; do (export G5_LUT=1 G5_SHARE=$v; run) || rc=1; done
[ "$SDOT" = 1 ] && { (export G5_LUT=2; run) || rc=1; }
[ "$(uname -m)" = x86_64 ] && [ "$SDOT" = 1 ] && { (export G5_LUT=2 G5_SDOT_NV=1; run) || rc=1; }  # same dot kernel without VNNI
case "$(uname -m)" in arm64|aarch64) (export G5_LUT=2 G5_SHARE=1; run) || rc=1 ;; esac  # NEON SDOT with shared quantization
[ $rc = 0 ] && echo "ALL PASS" || echo "SOME FAILED"
exit $rc
