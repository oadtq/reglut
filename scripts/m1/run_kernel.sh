#!/bin/bash
# M1 kernel-level suite (bench/ binaries from bench/build.sh and build_gsweep.sh), 3 interleaved sessions, unpinned (macOS has no pinning).
# Per session: kernel bench (1T, N = 8, warm/cold), two-build N = 8 (run_twobuild) and N = 8/16/64 (run_twobuild_N), probes,
# multithread kernel (1/2/4/6/8T, SDOT build), all-core read bandwidth (1/2/4/6/8T). Then the g sweep (3 sessions inside).
# Raw output under bench/raw/; load average is in each env file. Usage: scripts/m1/run_kernel.sh
set -e; R="$(cd "$(dirname "$0")/../.." && pwd)"; cd $R/bench
mkdir -p raw/probe raw/mt raw/stream; ./env.sh > raw/mt/env.txt; ./env.sh > raw/stream/env.txt
for s in 1 2 3; do
  ./run.sh $s
  ./run_twobuild.sh $s
  ./run_twobuild_N.sh $s
  ./probe_neon > raw/probe/probe_neon_s$s.jsonl
  for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp; for t in 1 2 4 6 8; do
    ./bench $1 $2 $t warm 11 $s > raw/mt/s${s}_T${t}_M$1_K$2_sdot.jsonl; done; done
  for t in 1 2 4 6 8; do ./stream_mt $t 7 512 >> raw/stream/stream_s$s.jsonl; done
  echo "kernel session $s done $(uptime)"
done
./run_gsweep.sh
echo KERNEL_DONE
