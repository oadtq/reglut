#!/bin/bash
# WikiText-2 test perplexity on Jetson Orin, same settings as the M1 (RESULTS 1.9): context 512, first 80 chunks, CPU only.
# Text: ${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw (wikitext-2-raw-v1, sha256 173c87a5...). Usage: scripts/orin/ppl.sh [THREADS]
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut/build-tools/bin; Q=$R/third_party/llamacpp_main/build/bin
D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw; O="$HERE/raw/ppl"; mkdir -p "$O"; T=${1:-6}
run(){ tag=$1; B=$2; model=$3; shift 3
  [ -f "$D/$model.gguf" ] && [ -x "$B/llama-perplexity" ] || { echo "skip $tag"; return; }
  env "$@" "$B/llama-perplexity" -m "$D/$model.gguf" -f "$TXT" -c 512 -b 512 --chunks 80 -t "$T" > "$O/wt2_$tag.log" 2>&1
  echo "$tag $(grep -h 'Final estimate' "$O/wt2_$tag.log")"; }
run tq2 $F TQ2_0 G5_LUT=0
run reg $F TQ2_0 G5_LUT=1 G5_SHARE=3
run sdot $F TQ2_0 G5_LUT=2
run vlut $F I2_V_4 G5_LUT=0
run q4 $Q Q4_0 X=0
