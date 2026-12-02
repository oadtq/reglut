#!/bin/bash
# Small-N crossover for the x86 G5_MIN_N default (template: scripts/m1/run_decode_diag.sh OUT=xover). i7-1265U WSL2, 2 threads.
# llama-batched-bench (npp 8, ntg 32, npl 2-8: each decode step is an N = npl batch) and llama-bench -p N (N = 2-8), Falcon3-1B and 7B,
# stock TQ2_0 vs reg-lut forced on (G5_MIN_N=1) at W = 8 and W = 16, 2 sessions, order reversed in session 2, 10 s cool-down.
# Usage: scripts/x86/xover.sh -> raw/xover/, then python3 scripts/x86/summarize_xover.py
H="$(cd "$(dirname "$0")" && pwd)"; FB=$H/../../third_party/vlut/build-tools/bin; O=$H/raw/xover; mkdir -p $O; . $H/guard.sh
CF=("tq2:G5_LUT=0" "rl8:G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3 G5_MIN_N=1" "rl16:G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3 G5_MIN_N=1")
n=${#CF[@]}; fwd=$(seq 0 $((n-1)) | xargs); rev=$(seq $((n-1)) -1 0 | xargs)
for s in 1 2; do idx=$fwd; [ $s = 2 ] && idx=$rev
  for m in falcon3-1b falcon3-7b; do for i in $idx; do c=${CF[$i]%%:*}; e=${CF[$i]#*:}; M=${REGLUT_MODELS:-$HOME/ternary_models}/$m/TQ2_0.gguf
    sleep 10; GUARD_MEMHIGH=7G guard env $e $FB/llama-batched-bench -m $M -c 2048 -b 2048 -ub 512 -npp 8 -ntg 32 -npl 2,3,4,5,6,7,8 -t 2 > $O/bb_s${s}_${m}_$c.txt 2> $O/bb_s${s}_${m}_$c.err
    sleep 10; GUARD_MEMHIGH=7G guard env $e $FB/llama-bench -fa off -m $M -p 2,3,4,5,6,7,8 -n 0 -r 5 -t 2 -o json > $O/lb_s${s}_${m}_$c.json 2> $O/lb_s${s}_${m}_$c.err
  done; done; done
