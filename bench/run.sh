#!/bin/sh
# usage: ./run.sh <session>; 1T, N = 8, 4096x4096 and FFN shapes, warm and cold, 21 reps
set -e; cd "$(dirname "$0")"; s=$1
./env.sh > raw/env_s$s.txt
for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
  for mode in warm cold; do ./bench $1 $2 1 $mode 21 $s > raw/s${s}_M$1_K$2_T1_$mode.jsonl; done; done
