#!/bin/bash
# End-to-end forward latency, Falcon3-1B-1.58bit, llama-bench, configs interleaved. Usage: run_bench.sh THREADS REPS
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/../../third_party/vlut"
B=build-tools/bin; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; O="$HERE/raw/${OUT:-.}"; mkdir -p "$O"
T=${1:-1}; REPS=${2:-2}
for rep in $(seq 1 $REPS); do
  for cfg in "tq2 0 TQ2_0" "g5 1 TQ2_0" "vlut 0 I2_V" "sdot 2 TQ2_0"; do
    set -- $cfg
    G5_LUT=$2 $B/llama-bench -m $D/$3.gguf -p ${NS:-1,4,8,16} -n 0 -t $T -r 3 -o csv > "$O/t${T}_${1}_rep$rep.csv" 2>/dev/null
  done
done
