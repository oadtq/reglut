#!/bin/sh
# usage: ./run_twobuild_N.sh <session>; 1T, N = 8,16,64 (compiled into bench), three shapes, warm, 11 reps; both builds interleaved per shape; each run under the bench lock.
set -e; cd "$(dirname "$0")"; s=$1; mkdir -p raw/twobuild_N
./env.sh > raw/twobuild_N/env_s$s.txt
for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
  $PREFIX ./bench $1 $2 1 warm 11 $s > raw/twobuild_N/s${s}_M$1_K$2_sdot.jsonl
  $PREFIX ./bench_nodot $1 $2 1 warm 11 $s > raw/twobuild_N/s${s}_M$1_K$2_nodot.jsonl
done
