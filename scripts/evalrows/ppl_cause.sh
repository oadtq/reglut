#!/bin/bash
# PPL gap diagnosis: same text/GGUF/command as the early prototype run, new build vs scratch build with +fp16. BENCHLOCK, BFP16 env required.
HERE="$(cd "$(dirname "$0")" && pwd)"; O="$HERE/raw/ppl"; mkdir -p "$O"
BN="$HERE/../../third_party/vlut/build-tools/bin"; BF="${BFP16:?}"; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/text.txt
for b in new fp16; do
  B=$BN; [ $b = fp16 ] && B=$BF
  for cfg in "0 0" "1 0" "1 3" "2 0"; do set -- $cfg
    env G5_LUT=$1 G5_SHARE=$2 python3 $BENCHLOCK $B/llama-perplexity -m $D/TQ2_0.gguf -f $TXT -c 256 -b 256 --chunks 8 -t 4 -ngl 0 > "$O/cause_${b}_lut$1_sh$2.log" 2>&1
    echo "$b lut=$1 share=$2 $(grep -h 'Final' $O/cause_${b}_lut$1_sh$2.log) $(grep -o 'FP16_VA = 1' $O/cause_${b}_lut$1_sh$2.log)"
  done
done
