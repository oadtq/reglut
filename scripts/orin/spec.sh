#!/bin/bash
# Speculative decoding on Jetson Orin: Falcon3-7B target + Falcon3-1B draft, draft length 8 (fixed), greedy, 128 new tokens, 3 prompts,
# TQ2_0 vs reg-lut (GT16 build, shared), plus plain 7B decode (llama-bench -n 128). Same protocol as scripts/models/spec.sh on the M1.
# RBUILD=build-hyb uses the current kernel (G5_MIN_N default 4). Usage: [RBUILD=build-gt16] [DMAX=8] [DMIN=$DMAX] [PMIN=0] [TAG=spec] scripts/orin/spec.sh SESSIONS [THREADS]   (raw in raw/$TAG)
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; LOCK="python3 $R/scripts/benchlock.py"
M7=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b/TQ2_0.gguf; M1=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf; DMAX=${DMAX:-8}; DMIN=${DMIN:-$DMAX}; PMIN=${PMIN:-0}; O=$HERE/raw/${TAG:-spec}; mkdir -p $O; T=${2:-6}
P=("The history of the Roman Empire began when" "Write a short story about a robot who learns to paint." "Explain how a hash table works and why lookups are fast.")
"$R/bench/env.sh" > "$O/env.txt"; echo "draft_max $DMAX draft_min $DMIN p_min $PMIN threads $T" >> "$O/env.txt"
for s in $(seq 1 "${1:-2}"); do
  for cfg in "tq2 build-tools 0 0" "reg16 ${RBUILD:-build-gt16} 1 3"; do set -- $cfg; B=$R/third_party/vlut/$2/bin
    for i in 0 1 2; do
      G5_LUT=$3 G5_SHARE=$4 $LOCK $B/llama-speculative-simple -m $M7 -md $M1 -t $T -td $T --draft-max $DMAX --draft-min $DMIN --draft-p-min $PMIN -n 128 --temp 0 --top-k 1 --seed 1 -ngl 0 -ngld 0 --ignore-eos -p "${P[$i]}" > $O/spec_$1_s${s}_p$i.out 2> $O/spec_$1_s${s}_p$i.err
    done
    G5_LUT=$3 G5_SHARE=$4 $LOCK $B/llama-bench -m $M7 -p 0 -n 128 -t $T -r 3 -o csv > $O/plain_$1_s${s}.csv 2>/dev/null
  done
done
