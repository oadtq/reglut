#!/bin/bash
# Two diagnostics (2026-11-25): (1) bandwidth by core: topology, 1 thread on each core, core pairs, 6 threads with per-thread times;
# (2) reg-lut 6-thread step: end to end over N = 40-192 at 6 and 4 threads (GT16, shared). Logs to ~/queue_why.log.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; L=~/queue_why.log; LOCK="python3 $R/scripts/benchlock.py"
log(){ echo "$(date '+%F %T') $*" >> $L; }
sudo -n jetson_clocks; log "start load=$(cut -d' ' -f1 /proc/loadavg)"
cd $R/bench && c++ -O2 -std=c++17 -pthread stream_mt.cpp -o stream_mt; O=raw/orin/stream_v3; mkdir -p $O; ./env.sh > $O/env.txt
{ lscpu; for c in /sys/devices/system/cpu/cpu[0-9]*; do echo "$c $(cat $c/cpufreq/scaling_cur_freq) $(cat $c/topology/cluster_id 2>/dev/null) $(cat $c/topology/core_cpus_list 2>/dev/null)"; done; } > $O/topology.txt 2>&1
for s in 1 2 3; do
  for c in 0 1 2 3 4 5; do $LOCK ./stream_mt 1 7 512 $c >> $O/s$s.jsonl; done
  for cs in 0,1 2,3 4,5 0,4 0,1,2,3 2,3,4,5 0,1,2,3,4,5; do t=$(echo $cs | tr ',' '\n' | wc -l); $LOCK ./stream_mt $t 7 512 $cs >> $O/s$s.jsonl; done
done; log "stream v3 done"
cd $R; OUT=e2e_nsweep NS=40,48,56,64,72,96,120,128,144,192 CFGS="reg16 vlut q4" $HERE/run_e2e.sh 2 "6 4" 2>> $L; log "nsweep done"
log "all done"
