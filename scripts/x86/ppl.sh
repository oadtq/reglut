#!/bin/bash
# WikiText-2 test perplexity on x86, same settings as the M1 and Orin: context 512, first 80 chunks. Usage: scripts/x86/ppl.sh "1b 7b" [THREADS]
HERE="$(cd "$(dirname "$0")" && pwd)"; B="$HERE/../../third_party/vlut/build-tools/bin"; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw
O="$HERE/raw/ppl"; mkdir -p "$O"; T=${2:-8}
for m in ${1:-1b 7b}; do
  for c in "tq2 G5_LUT=0" "rl8 G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3"; do read -r tag envs <<< "$c"
    env $envs "$B/llama-perplexity" -m ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-$m/TQ2_0.gguf -f "$TXT" -c 512 -b 512 --chunks 80 -t $T > "$O/wt2_${m}_$tag.log" 2>&1
    echo "$m $tag $(grep -h 'Final estimate' -A1 "$O/wt2_${m}_$tag.log" | tr '\n' ' ')"
  done
done
