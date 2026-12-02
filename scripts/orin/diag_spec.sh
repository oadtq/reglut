#!/bin/bash
# Diagnostic: 7B prefill at verify-step sizes N = 4, 9 (+ 16), 6T, old build-gt16 vs build-hyb, G5_MIN_N=1, 3 sessions alternating. raw/diag_spec/.
H="$(cd "$(dirname "$0")" && pwd)"; R=$H/../..; O=$H/raw/diag_spec; mkdir -p $O; LOCK="python3 $R/scripts/benchlock.py"; F=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b/TQ2_0.gguf
"$R/bench/env.sh" > "$O/env.txt"
for s in 1 2 3; do ord="gt16 hyb"; [ $((s % 2)) = 0 ] && ord="hyb gt16"
  for b in $ord; do sleep 20; G5_LUT=1 G5_SHARE=3 G5_MIN_N=1 $LOCK $R/third_party/vlut/build-$b/bin/llama-bench -m $F -p 4,9,16 -n 0 -t 6 -r 5 -o csv > $O/s${s}_t6_$b.csv 2> $O/s${s}_t6_$b.err; echo "diag s$s $b rc=$?"; done; done
