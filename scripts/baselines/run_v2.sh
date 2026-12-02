#!/bin/bash
# Baselines v2: llama.cpp main (+/- KleidiAI) Q4_0 and TQ2_0; bitnet.cpp stock I2_S (scalar on ARM), NEON-patched I2_S, TL1. Falcon3-1B, CPU, -ngl 0.
# Every timed run goes through the machine lock. Configs are interleaved inside each session.
# Usage: run_v2.sh SESSIONS   (env OUT=name, REPS=3)
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."
SP=$(cd "$(dirname "$0")/.." && pwd)
LK="python3 $SP/benchlock.py"
LM=$R/third_party/llamacpp_main; BM=$R/third_party/bitnet_main; BO=$R/third_party/bitnet  # BM = stock bitnet.cpp, BO = bitnet.cpp with patches/bitnet_tmac_m1 (scripts/setup_bitnet.sh)
MD=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; BD=${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b
O="$HERE/raw/${OUT:-v2}"; mkdir -p "$O"; REPS=${REPS:-3}; NS=1,8,16,64
for s in $(seq 1 ${1:-3}); do for T in 1 4; do
  for c in kai_q4 nokai_q4 kai_tq2 nokai_tq2 bn_i2s_patched bn_tl1 bn_i2s_stock; do
    out="$O/t${T}_${c}_s$s.csv"; r=$REPS
    case $c in
      kai_q4)   cmd="$LM/build-kai/bin/llama-bench -m $MD/Q4_0.gguf" ;;
      nokai_q4) cmd="$LM/build-nokai/bin/llama-bench -m $MD/Q4_0.gguf" ;;
      kai_tq2)  cmd="$LM/build-kai/bin/llama-bench -m $MD/TQ2_0.gguf" ;;
      nokai_tq2) cmd="$LM/build-nokai/bin/llama-bench -m $MD/TQ2_0.gguf" ;;
      bn_i2s_patched) cmd="$BO/build-i2s/bin/llama-bench -m $BD/i2_s.gguf" ;;
      bn_tl1)   cmd="$BO/build-tl1/bin/llama-bench -m $BD/tl1.gguf -b 1 -ub 1" ;;
      bn_i2s_stock) cmd="$BM/build-i2s/bin/llama-bench -m $BD/i2_s.gguf"; r=1; [ $s -gt 2 ] && continue ;;
    esac
    $LK $cmd -p $NS -n 0 -t $T -r $r -ngl 0 -o csv > "$out" 2> "$out.err"
    echo "t=$T $c s$s rc=$?" >&2
  done
done; done
