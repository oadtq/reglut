#!/bin/bash
# M1 quality: WikiText-2 test perplexity (context 512, first 80 chunks, 4T) for every kernel on Falcon3-1B/3B/7B, and HellaSwag
# (first 400 validation tasks) on Falcon3-1B. Same settings as RESULTS 1.9 and the Orin (5.4, 5.8). Not timed.
# HS_ONLY=1: HellaSwag only, on every model in MODELS. CFGS: subset of tq2 rl sdot vlut4 q4_0 i2s (i2s = bitnet.cpp, 1B only).
# Usage: [MODELS="1b 3b 7b"] [HS_ONLY=1] [CFGS="..."] scripts/m1/run_quality.sh   -> scripts/m1/raw/quality/{wt2,hs}_<model>_<cfg>.log
HERE="$(cd "$(dirname "$0")" && pwd)"; TP="$HERE/../../third_party"; E=${REGLUT_MODELS:-$HOME/ternary_models}/eval; O="$HERE/raw/quality"; mkdir -p $O
VP=$TP/vlut/build-tools/bin/llama-perplexity; LP=$TP/llamacpp_main/build-nokai/bin/llama-perplexity
run(){ m=$1 c=$2; shift 2; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-$m
  case $c in tq2) cmd="env G5_LUT=0 $VP -m $D/TQ2_0.gguf";; rl) cmd="env G5_LUT=1 G5_SHARE=3 $VP -m $D/TQ2_0.gguf";;
    sdot) cmd="env G5_LUT=2 $VP -m $D/TQ2_0.gguf";; vlut4) cmd="env G5_LUT=0 $VP -m $D/I2_V_4.gguf";; q4_0) cmd="$LP -m $D/Q4_0.gguf";;
    i2s) cmd="$TP/bitnet/build-i2s/bin/llama-perplexity -m ${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-$m/i2_s.gguf";; esac
  [ -z "$HS_ONLY" ] && $cmd -f $E/wt2/wiki.test.raw -c 512 -b 512 --chunks 80 -t 4 "$@" > $O/wt2_${m}_$c.log 2>&1
  [ -z "$HS_ONLY" ] && echo "wt2 $m $c $(grep -h 'Final' $O/wt2_${m}_$c.log)"
  { [ $m = 1b ] || [ -n "$HS_ONLY" ]; } && { $cmd -f $E/hellaswag_val_full.txt --hellaswag --hellaswag-tasks 400 -t 4 > $O/hs_${m}_$c.log 2>&1; echo "hs $m $c $(grep -h '^400' $O/hs_${m}_$c.log)"; }
  return 0; }
for m in ${MODELS:-1b 3b 7b}; do
  for c in ${CFGS:-tq2 rl vlut4 q4_0 $([ $m = 1b ] && echo sdot)}; do run $m $c; done
done
echo QUALITY_DONE
