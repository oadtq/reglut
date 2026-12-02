#!/bin/bash
# Speculative decoding: Falcon3-7B target + Falcon3-1B draft, draft length fixed at 8 (--draft-min 8 --draft-max 8 --draft-p-min 0),
# T=4 both, greedy, 128 new tokens, 3 prompts; TQ2_0 vs shared reg-lut, plus plain 7B decode (llama-bench -n 128).
# CFGS: list of name:G5_LUT:G5_SHARE:G5_MIN_N (default tq2 and g5 at the default 4); host load per run in raw/$TAG/host.txt
# Usage: [DMAX=8] [DMIN=$DMAX] [PMIN=0] [TAG=spec] spec.sh SESSIONS   (raw in raw/$TAG)
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; B=$R/third_party/vlut/build-tools/bin
LOCK=$(cd "$(dirname "$0")/.." && pwd)/benchlock.py
M7=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b/TQ2_0.gguf; M1=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf; DMAX=${DMAX:-8}; DMIN=${DMIN:-$DMAX}; PMIN=${PMIN:-0}; O=$HERE/raw/${TAG:-spec}; mkdir -p $O
P=("The history of the Roman Empire began when" "Write a short story about a robot who learns to paint." "Explain how a hash table works and why lookups are fast.")
"$R/bench/env.sh" > "$O/env.txt"; echo "draft_max $DMAX draft_min $DMIN p_min $PMIN threads 4" >> "$O/env.txt"
NS=${1:-2}; for s in $(seq 1 $NS); do
  for cfg in ${CFGS:-"tq2:0:3:4" "g5:1:3:4"}; do IFS=: read -r c lut sh mn <<< "$cfg"; set -- $c $lut $sh $mn
    for i in 0 1 2; do
      echo "$(date +%s) $1 s$s p$i load $(sysctl -n vm.loadavg)" >> $O/host.txt
      G5_MIN_N=$4 G5_LUT=$2 G5_SHARE=$3 python3 $LOCK $B/llama-speculative-simple -m $M7 -md $M1 -t 4 -td 4 --draft-max $DMAX --draft-min $DMIN --draft-p-min $PMIN -n 128 --temp 0 --top-k 1 --seed 1 -ngl 0 -ngld 0 --ignore-eos -p "${P[$i]}" > $O/spec_$1_s${s}_p$i.out 2> $O/spec_$1_s${s}_p$i.err
    done
    G5_MIN_N=$4 G5_LUT=$2 G5_SHARE=$3 python3 $LOCK $B/llama-bench -m $M7 -p 0 -n 128 -t 4 -r 3 -o csv > $O/plain_$1_s${s}.csv 2>/dev/null
  done
done
