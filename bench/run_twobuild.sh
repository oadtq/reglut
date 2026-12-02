#!/bin/sh
# usage: ./run_twobuild.sh <session>; 1T, N = 8, three shapes, warm, 21 reps; the two builds interleaved per shape.
set -e; cd "$(dirname "$0")"; s=$1; mkdir -p raw/twobuild
./env.sh > raw/twobuild/env_s$s.txt
for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
  ./bench $1 $2 1 warm 21 $s > raw/twobuild/s${s}_M$1_K$2_sdot.jsonl
  ./bench_nodot $1 $2 1 warm 21 $s > raw/twobuild/s${s}_M$1_K$2_nodot.jsonl
done
