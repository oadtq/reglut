#!/bin/bash
# Usage: scripts/models/run.sh MODEL_TAG GGUF [SESSIONS]
# llama-bench -p 1,8,64 -n 0 -t 4 -r 3, TQ2_0 (G5_LUT=0) vs shared reg-lut (G5_LUT=1 G5_SHARE=3) interleaved over sessions,
# then perplexity (-c 256 --chunks 8) for both. Every timed run holds the machine lock. CPU only (llama-bench default, no -ngl).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; B=$R/third_party/vlut/build-tools/bin
LOCK=${BENCHLOCK:-$(cd "$(dirname "$0")/.." && pwd)/benchlock.py}
TAG=$1; M=$2; S=${3:-2}; O=$HERE/raw/$TAG; mkdir -p $O
for s in $(seq 1 $S); do
  for cfg in "tq2 0 0" "g5 1 3"; do set -- $cfg
    G5_LUT=$2 G5_SHARE=$3 python3 $LOCK $B/llama-bench -m $M -p 1,8,64 -n 0 -t 4 -r 3 -o csv > $O/bench_$1_s$s.csv 2> $O/bench_$1_s$s.err
    echo "$TAG $1 session $s rc=$?" >&2
  done
done
for cfg in "tq2 0 0" "g5 1 3"; do set -- $cfg
  G5_LUT=$2 G5_SHARE=$3 python3 $LOCK $B/llama-perplexity -m $M -f ${REGLUT_MODELS:-$HOME/ternary_models}/eval/text.txt -c 256 --chunks 8 -t 4 > $O/ppl_$1.out 2> $O/ppl_$1.err
  echo "$TAG ppl $1 rc=$?" >&2
done
