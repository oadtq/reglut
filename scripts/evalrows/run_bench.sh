#!/bin/bash
# Usage: BENCHLOCK=path/benchlock.py run_bench.sh {prefill|gops|ablate} SESSIONS
# prefill: p512, T=1,4, 3 methods. gops: -p 1,8,16,32,64,128 at T=4. ablate: -p 64, T=4, G5_SHARE 0..4 + tq2 + hand SDOT.
# Methods: tq2 = TQ2_0 G5_LUT=0; vlut = I2_V_4 G5_LUT=0; reg = TQ2_0 G5_LUT=1 G5_SHARE=3. Order flips every session. Raw CSV in raw/bench/.
HERE="$(cd "$(dirname "$0")" && pwd)"; B="$HERE/../../third_party/vlut/build-tools/bin"; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
O="$HERE/raw/bench"; mkdir -p "$O"; LOCK="python3 ${BENCHLOCK:?}"
what=$1; S=${2:-2}
call(){ tag=$1; T=$2; ps=$3; model=$4; shift 4
  env "$@" $LOCK $B/llama-bench -m $D/$model.gguf -p $ps -n 0 -t $T -r 3 -ngl 0 -o csv > "$O/${what}_${tag}_t${T}_s${SESS}.csv" 2> "$O/${what}_${tag}_t${T}_s${SESS}.err"; }
for SESS in $(seq ${3:-1} $S); do
  case $what in
    prefill|gops)
      if [ $what = prefill ]; then TS="1 4"; PS=512; else TS="4"; PS=1,8,16,32,64,128; fi
      for T in $TS; do
        if [ $((SESS % 2)) = 1 ]; then ORDER="tq2 vlut reg"; else ORDER="reg vlut tq2"; fi
        for m in $ORDER; do
          case $m in tq2) call tq2 $T $PS TQ2_0 G5_LUT=0;; vlut) call vlut $T $PS I2_V_4 G5_LUT=0;; reg) call reg $T $PS TQ2_0 G5_LUT=1 G5_SHARE=3;; esac
        done
      done;;
    ablate)
      if [ $((SESS % 2)) = 1 ]; then ORDER="tq2 sh0 sh1 sh2 sh3 sh4 sdot"; else ORDER="sdot sh4 sh3 sh2 sh1 sh0 tq2"; fi
      for m in $ORDER; do
        case $m in tq2) call tq2 4 64 TQ2_0 G5_LUT=0;; sdot) call sdot 4 64 TQ2_0 G5_LUT=2;; sh?) call $m 4 64 TQ2_0 G5_LUT=1 G5_SHARE=${m#sh};; esac
      done;;
  esac
done
