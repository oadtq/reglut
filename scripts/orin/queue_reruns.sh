#!/bin/bash
# Orin reruns after the critic (2026-11-25): pinned bandwidth probe, p512 energy with the GT16 build, speculative decoding with
# a short fixed draft and with a confidence cutoff. Logs to ~/queue_reruns.log.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; L=~/queue_reruns.log; LOCK="python3 $R/scripts/benchlock.py"
log(){ echo "$(date '+%F %T') $*" >> $L; }
sudo -n jetson_clocks; log "start load=$(cut -d' ' -f1 /proc/loadavg)"
cd $R/bench && c++ -O2 -std=c++17 -pthread stream_mt.cpp -o stream_mt && mkdir -p raw/orin/stream_v2 && ./env.sh > raw/orin/stream_v2/env.txt
for s in 1 2 3; do for t in 1 2 4 6; do $LOCK ./stream_mt $t 7 512 >> raw/orin/stream_v2/stream_s$s.jsonl; done; done; log "stream v2 done"
P=512 REPS=20 ETAG=energy_gt16 CFGS="tq2 vlut reg16 q4" $HERE/energy.sh 2 6; log "energy p512 gt16 done"
DMAX=3 TAG=spec_d3 $HERE/spec.sh 2 6; log "spec d3 done"
DMAX=8 DMIN=0 PMIN=0.75 TAG=spec_p75 $HERE/spec.sh 2 6; log "spec p75 done"
log "all done"
