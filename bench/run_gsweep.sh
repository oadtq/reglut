#!/bin/bash
# usage: [OUT=raw/orin/gsweep] [KERNELS="g:R:GT[:h] ..."] PREFIX="python3 benchlock.py" ./run_gsweep.sh  ; 3 sessions x 21 reps, 1T N=8, warm+cold, interleaved kernels within a session
set -e; cd "$(dirname "$0")"; O=${OUT:-raw/gsweep}; mkdir -p $O
./env.sh > $O/env.txt
for s in 1 2 3; do for shp in "4096 4096" "14336 4096" "4096 14336"; do read -r M K <<< "$shp"; for mode in warm cold; do
  $PREFIX ./gsweep $M $K $mode 21 $s ${KERNELS:-3:16:80 4:16:64 5:16:24 6:8:8 6:16:12:h} > $O/s${s}_M${M}_K${K}_$mode.jsonl 2>>$O/final.err
done; done; done
