#!/bin/bash
# Full M1 suite after the core run (scripts/m1/run_core.sh 1 3). Display off, nothing else running, AC power.
# Order: setup (untimed) -> kernel suite -> end-to-end grids (sharing ablation, KleidiAI, 3B, 7B) -> footprint -> speculative decoding -> quality.
# A failed stage is logged and the queue goes on. Log: scripts/m1/raw/queue.log. Usage: [STAGES="..."] scripts/m1/queue_full.sh
# Guards (added 2026-11-27 after a queue slept through a stage; this Mac's system sleep is 1 minute):
#  - the queue holds its own sleep assertion (caffeinate -s -i -w on this shell), so it never depends on an outside caffeinate;
#  - a heartbeat writes raw/heartbeat every 5 s; a gap > 30 s (sleep or freeze) is logged as "GAP" with the stage name, and that
#    stage's end line says INVALID, so its numbers are not used. raw/queue.state holds the current stage for watchers.
H="$(cd "$(dirname "$0")" && pwd)"; R="$H/../.."; L=$H/raw/queue.log; mkdir -p $H/raw
caffeinate -s -i -w $$ & CAF=$!
log(){ echo "$(date '+%F %T') load $(sysctl -n vm.loadavg | awk '{print $2}') $*" >> $L; }
log "queue start pid $$ stages: ${STAGES:-all}; pmset sleep $(pmset -g | awk '$1=="sleep"{print $2}') min; sleep assertion pid $CAF"
echo idle > $H/raw/queue.state; rm -f $H/raw/gaps.txt
( p=$(date +%s); while :; do sleep 5; n=$(date +%s)
    if [ $((n - p)) -gt 30 ]; then s=$(cat $H/raw/queue.state); echo "$p $n $s" >> $H/raw/gaps.txt; log "GAP $((n - p)) s during stage $s (sleep or freeze)"; fi
    echo $n > $H/raw/heartbeat; p=$n; done ) & HB=$!
trap 'kill $HB $CAF 2>/dev/null' EXIT
has(){ case " ${STAGES:-setup kernel share share2 kai m3b m7b foot spec quality bitnet fa fa2 smalln} " in *" $1 "*) return 0;; esac; return 1; }
st(){ name=$1; shift; has $name || return 0; echo $name > $H/raw/queue.state; log "start $name"
  "$@" > $H/raw/stage_$name.log 2>&1; rc=$?
  g=$(grep -c " $name\$" $H/raw/gaps.txt 2>/dev/null); log "end $name rc=$rc$([ "${g:-0}" -gt 0 ] && echo " INVALID ($g gaps)")"; echo idle > $H/raw/queue.state; }
st setup   $H/setup_models.sh 1b 3b 7b
st kernel  $H/run_kernel.sh
st share   env OUT=share CFGS="sh0 sh1 sh2 rl" THREADS="1 2 4 6 8" NS="8 16 64 512" $H/run_core.sh 1 3
st share2  env OUT=share CFGS="sh0 sh1 sh2 rl" THREADS="4 6 8" NS="8 16" $H/run_core.sh 4 6   # extra sessions for the noisy small-N, many-thread cells
st kai     env OUT=kai CFGS="q4_0 q4kai" THREADS="1 4" NS="1 8 16 64 512" $H/run_core.sh 1 3
st m3b     env OUT=m3b D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-3b CFGS="tq2 rl vlut4 q4_0" THREADS="4" NS="1 8 64 512" $H/run_core.sh 1 3
st m7b     env OUT=m7b D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b CFGS="tq2 rl vlut4 q4_0" THREADS="4" NS="1 8 64 512" $H/run_core.sh 1 3
st foot    python3 $R/scripts/evalrows/footprint.py 3
st spec    bash -c "TAG=spec_d8 $R/scripts/models/spec.sh 2 && DMAX=3 TAG=spec_d3 $R/scripts/models/spec.sh 2 && DMAX=8 DMIN=0 PMIN=0.75 TAG=spec_p75 $R/scripts/models/spec.sh 2"
st quality $H/run_quality.sh
st bitnet  env OUT=bitnet CFGS="tq2 i2s" THREADS="1 4" NS="1 8 16 64" $H/run_core.sh 1 3
st fa      env OUT=fa CFGS="q4_0 q4fa0 q4fa1 rl" THREADS="1 4" NS="8 64 512" $H/run_core.sh 1 2   # flash-attn fairness check for Q4_0
st fa2     env OUT=fa2 CFGS="q4_0 rl rlfa1" THREADS="1 4" NS="8 64 512" $H/run_core.sh 1 2   # reg-lut with flash-attn on
st smalln  bash -c "OUT=smalln CFGS='tq2 rl' THREADS=4 NS='2 3 4 5 6 7 8' $H/run_core.sh 1 2 && OUT=smalln7 D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b CFGS='tq2 rl' THREADS=4 NS='2 3 4 5 6 7 8' $H/run_core.sh 1 2"   # small-N crossover (after spec)
log QUEUE_DONE
