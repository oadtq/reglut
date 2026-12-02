#!/bin/bash
# WikiText-2 test PPL (ctx 512, first 80 chunks of 512 tokens, T=4) and HellaSwag (first 400 tasks) per method. BENCHLOCK required.
HERE="$(cd "$(dirname "$0")" && pwd)"; O="$HERE/raw/ppl"; B="$HERE/../../third_party/vlut/build-tools/bin"; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; E=${REGLUT_MODELS:-$HOME/ternary_models}/eval
LOCK="python3 ${BENCHLOCK:?}"
run(){ tag=$1; model=$2; shift 2
  env "$@" $LOCK $B/llama-perplexity -m $D/$model.gguf -f $E/wt2/wiki.test.raw -c 512 -b 512 --chunks 80 -t 4 -ngl 0 > "$O/wt2_${tag}.log" 2>&1
  env "$@" $LOCK $B/llama-perplexity -m $D/$model.gguf -f $E/hellaswag_val_full.txt --hellaswag --hellaswag-tasks 400 -t 4 -ngl 0 > "$O/hs_${tag}.log" 2>&1
  echo "$tag $(grep -h 'Final' $O/wt2_${tag}.log) | $(grep -h '^400' $O/hs_${tag}.log)"; }
run tq2 TQ2_0 G5_LUT=0
run reg TQ2_0 G5_LUT=1 G5_SHARE=3
run vlut I2_V_4 G5_LUT=0
