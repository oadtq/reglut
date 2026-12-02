#!/bin/bash
# Zero-shot accuracy (ARC-Easy, ARC-Challenge, PIQA, WinoGrande; full validation sets) per kernel on Falcon3-1B with llama-perplexity.
# Data: scripts/evalrows/get_zeroshot.py. Usage: DEV=m1|orin scripts/evalrows/zeroshot.sh   -> results/$DEV/raw_zeroshot/{task}_{cfg}.log
H="$(cd "$(dirname "$0")" && pwd)"; R=$H/../..; TP=$R/third_party; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; E=${REGLUT_MODELS:-$HOME/ternary_models}/eval; LOCK="python3 $R/scripts/benchlock.py"
case ${DEV:?DEV=m1|orin} in
  m1)   F=$TP/vlut/build-tools/bin/llama-perplexity; Q=$TP/llamacpp_main/build-nokai/bin/llama-perplexity; T=4 ;;
  orin) F=$TP/vlut/build-hyb/bin/llama-perplexity; Q=$TP/llamacpp_main/build/bin/llama-perplexity; T=6 ;;
esac
O=$R/results/$DEV/raw_zeroshot; mkdir -p $O
for c in ${CFGS:-tq2 rl vlut4 q4_0}; do NP=""; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
  case $c in tq2) B=$F; M=TQ2_0; E1="G5_LUT=0";; rl) B=$F; M=TQ2_0; E1="G5_LUT=1 G5_SHARE=3";; vlut4) B=$F; M=I2_V_4; E1="G5_LUT=0";; q4_0) B=$Q; M=Q4_0; E1="X=0"; NP="-np 8";;
    i2s) B=$TP/bitnet/build-i2s/bin/llama-perplexity; D=${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b; M=i2_s; E1="X=0"; NP="-np 8";; esac  # bitnet.cpp I2_S, M1 only (our NEON port)  # upstream llama.cpp needs --parallel >= answers per task (ARC up to 5); scoring is unchanged
  for t in arc-easy-validation arc-challenge-validation piqa-validation; do
    env $E1 $LOCK $B -m $D/$M.gguf -bf $E/$t.bin --multiple-choice $NP -t $T -ngl 0 > $O/${t%%-validation}_$c.log 2>&1; echo "$c $t $(grep -h 'Final result' $O/${t%%-validation}_$c.log)"
  done
  env $E1 $LOCK $B -m $D/$M.gguf -f $E/winogrande-debiased-eval.csv --winogrande $NP -t $T -ngl 0 > $O/winogrande_$c.log 2>&1; echo "$c winogrande $(grep -h 'Final Winogrande' $O/winogrande_$c.log)"
done
