#!/bin/bash
# A/B of the hybrid default (hyb) against the fully balanced split (hybbal, G5_BALANCE_X100=100), Falcon3-1B, 6T, N = 64 and 512,
# 4 sessions alternating order, 20 s cool-down before each process. Output raw/hyb_ab/ (same CSV names as run_e2e.sh).
H="$(cd "$(dirname "$0")" && pwd)"; R=$H/../..; B=$R/third_party/vlut/build-hyb/bin; O=$H/raw/hyb_ab; mkdir -p $O; LOCK="python3 $R/scripts/benchlock.py"
"$R/bench/env.sh" > "$O/env.txt"; F=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf
for s in 1 2 3 4; do ord="hyb hybbal"; [ $((s % 2)) = 0 ] && ord="hybbal hyb"
  for k in $ord; do E="G5_LUT=1 G5_SHARE=3"; [ $k = hybbal ] && E="$E G5_BALANCE_X100=100"; sleep 20
    env $E $LOCK $B/llama-bench -m $F -p 64,512 -n 0 -t 6 -r 5 -o csv > $O/s${s}_t6_$k.csv 2> $O/s${s}_t6_$k.err; echo "ab s$s $k rc=$?"
  done; done
