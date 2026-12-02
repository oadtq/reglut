#!/bin/bash
# M1 zero-shot accuracy (CPU only: the fork build has GGML_METAL=OFF), 4T, Falcon3 TQ2_0 vs reg-lut, llama-perplexity.
# Data in ${REGLUT_MODELS:-$HOME/ternary_models}/eval/zs (sha256 in results/m1/zeroshot.json):
#   arc-{easy,challenge}-validation.bin  ikawrakow/validation-datasets-for-llama.cpp rev 37884b8
#   winogrande-debiased-eval.csv         ikawrakow/winogrande-eval-for-llama.cpp rev 93f7fb0
#   piqa-validation.bin                  scripts/m1/make_piqa_bin.py over ai2 physicaliqa-train-dev.zip (dev split)
# Task subsets: llama-perplexity draws them with std::mt19937(1), so tq2 and rl see the same tasks.
# Usage: [MODELS="1b 3b 7b"] [CFGS="tq2 rl"] [TASKS="arce arcc piqa wino"] [NT=400] scripts/m1/run_zeroshot.sh
#   -> scripts/m1/raw/zeroshot/<task>_<model>_<cfg>.log
HERE="$(cd "$(dirname "$0")" && pwd)"; TP="$HERE/../../third_party"; Z=${REGLUT_MODELS:-$HOME/ternary_models}/eval/zs; O="$HERE/raw/zeroshot"; mkdir -p $O
VP=$TP/vlut/build-tools/bin/llama-perplexity; NT=${NT:-400}
for m in ${MODELS:-1b 3b 7b}; do for t in ${TASKS:-arce arcc piqa wino}; do for c in ${CFGS:-tq2 rl}; do
  case $c in tq2) env="G5_LUT=0";; rl) env="G5_LUT=1 G5_SHARE=3";; esac
  case $t in arce) a="--multiple-choice --multiple-choice-tasks $NT -f $Z/arc-easy-validation.bin";;
    arcc) a="--multiple-choice --multiple-choice-tasks $NT -f $Z/arc-challenge-validation.bin";;
    piqa) a="--multiple-choice --multiple-choice-tasks $NT -f $Z/piqa-validation.bin";;
    wino) a="--winogrande --winogrande-tasks $NT -f $Z/winogrande-debiased-eval.csv";; esac
  s=$(date +%s); env $env $VP -m ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-$m/TQ2_0.gguf $a -t 4 -ngl 0 > $O/${t}_${m}_$c.log 2>&1
  echo "$t $m $c $(( $(date +%s)-s ))s $(grep -h 'Final' $O/${t}_${m}_$c.log)"
done; done; done
echo ZS_DONE
