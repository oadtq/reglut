#!/bin/bash
# G5_SHARE on/off sweep, M1 Pro CPU only. Usage: scripts/neonshare/run.sh SESSIONS
# Each call is wrapped in the shared-machine lock (BENCHLOCK env = path to benchlock.py). Configs are interleaved
# (order flips every session). Raw CSV per call under raw/bench/.
HERE="$(cd "$(dirname "$0")" && pwd)"; B="$HERE/../../third_party/vlut/build-tools/bin"; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
O="$HERE/raw/bench"; mkdir -p "$O"
LOCK="python3 ${BENCHLOCK:?set BENCHLOCK to benchlock.py}"
S=${1:-3}
call(){ # name T env... -- model
  name=$1; T=$2; model=$3; shift 3
  env "$@" $LOCK $B/llama-bench -m $D/$model.gguf -p ${NS:-8,16,64} -n 0 -t $T -r 3 -ngl 0 -o csv > "$O/${name}_t${T}_s${SESS}.csv" 2>"$O/${name}_t${T}_s${SESS}.err"
}
for SESS in $(seq 1 $S); do
  for T in 1 2 4 8; do
    if [ $((SESS % 2)) = 1 ]; then ORDER="s0 s3"; else ORDER="s3 s0"; fi
    for c in $ORDER; do
      case $c in s0) call s0 $T TQ2_0 G5_LUT=1 G5_SHARE=0;; s3) call s3 $T TQ2_0 G5_LUT=1 G5_SHARE=3;; esac
    done
  done
  # context + decomposition at T=4
  call tq2 4 TQ2_0 G5_LUT=0
  call vlut 4 I2_V_4 G5_LUT=0
  call s1 4 TQ2_0 G5_LUT=1 G5_SHARE=1
  call s2 4 TQ2_0 G5_LUT=1 G5_SHARE=2
  call s4 4 TQ2_0 G5_LUT=1 G5_SHARE=4
  call sdot 4 TQ2_0 G5_LUT=2
done
