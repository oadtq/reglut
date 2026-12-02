#!/bin/bash
# Speculative decoding under WSL2 (i7-1265U): Falcon3-7B target + 1B draft, greedy, 128 new tokens, 3 prompts, TQ2_0 vs reg-lut, plus plain 7B decode.
# Settings as on the Orin: d3 = fixed draft length 3; p75 = draft length up to 8 with a 0.75 confidence cutoff.
# Usage: scripts/x86/spec.sh SESSIONS   (env THREADS=2 COOL=20 OUT=spec)
HERE="$(cd "$(dirname "$0")" && pwd)"; OUT=${OUT:-spec}; . "$HERE/common.sh"
B="$HERE/../../third_party/vlut/build-tools/bin"; M7=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-7b/TQ2_0.gguf; M1=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf
T=${THREADS:-2}; COOL=${COOL:-20}
P=("The history of the Roman Empire began when" "Write a short story about a robot who learns to paint." "Explain how a hash table works and why lookups are fast.")
envof() { case $1 in tq2) echo G5_LUT=0 ;; rl8) echo G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3 ;; esac; }
for s in $(seq 1 "${1:-2}"); do
  order="tq2 rl8"; [ $((s % 2)) = 0 ] && order="rl8 tq2"
  for set in "d3 3 3 0" "p75 8 0 0.75"; do read -r tag dmax dmin pmin <<< "$set"
    for i in 0 1 2; do for c in $order; do
      sleep $COOL; mark start spec_$tag $c p$i s$s
      env $(envof $c) $B/llama-speculative-simple -m $M7 -md $M1 -t $T -td $T --draft-max $dmax --draft-min $dmin --draft-p-min $pmin -n 128 --temp 0 --top-k 1 --seed 1 -ngl 0 -ngld 0 --ignore-eos -p "${P[$i]}" > "$O/${tag}_${c}_s${s}_p$i.out" 2> "$O/${tag}_${c}_s${s}_p$i.err" || echo "FAILED $tag $c p$i s$s"
      mark end spec_$tag $c p$i s$s
    done; done
  done
  for c in $order; do
    sleep $COOL; mark start plain $c - s$s
    env $(envof $c) $B/llama-bench -m $M7 -p 0 -n 128 -t $T -r 3 -o json > "$O/plain_${c}_s$s.json" 2> "$O/plain_${c}_s$s.err" || echo "FAILED plain $c s$s"
    mark end plain $c - s$s
  done
done
