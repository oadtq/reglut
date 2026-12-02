#!/bin/bash
# Follow-up Orin runs, started after queue_paper.sh: rebuild the kernel bench (multithreaded g = 5 LUT path), then
# (1) kernel thread scaling 1/2/4/6 threads, both families, 2 sessions; (2) fair g sweep (each g at its largest L1-fitting tile) and GT 8/12/16.
# The first 6-thread kernel run (raw/orin/mt6) timed a 1-thread LUT kernel against a 6-thread dot kernel and is discarded.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; L=~/queue_paper.log; LOCK="python3 $R/scripts/benchlock.py"
log(){ echo "$(date '+%F %T') $*" >> $L; }
while pgrep -f queue_paper.sh > /dev/null; do sleep 60; done
sudo -n jetson_clocks; log "followup start"
cd $R/bench && [ -d raw/orin/mt6 ] && mv raw/orin/mt6 raw/orin/mt6_invalid_lut1thread
./build.sh > /dev/null 2>&1 && g++ -O3 -std=c++17 -mcpu=native -o gsweep gsweep_neon.cpp; log "bench rebuilt rc=$?"
mkdir -p raw/orin/mt; ./env.sh > raw/orin/mt/env.txt
for s in 1 2; do for t in 1 2 4 6; do for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
  $LOCK ./bench $1 $2 $t warm 11 $s > raw/orin/mt/s${s}_T${t}_M$1_K$2_sdot.jsonl; done; done; done; log "kernel mt done"
OUT=raw/orin/gsweep_fair KERNELS="3:16:80 4:16:48 5:16:8 5:16:12 5:16:16 6:8:5 6:16:10:h" PREFIX="taskset -c 3 $R/scripts/benchlock.py" ./run_gsweep.sh; log "gsweep fair done"
log "followup all done"
