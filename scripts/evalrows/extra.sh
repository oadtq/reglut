#!/bin/bash
# Extra: ablate sessions 3-4 (sessions 1-2 hit external load on SHARE 2/3/4 cells), and fp16-flag build check at T=4 p512 / p64.
H="$(cd "$(dirname "$0")" && pwd)"; cd $H
./run_bench.sh ablate 4 3
BF=${BFP16:?}; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; O=raw/bench
for S in 1 2; do
  env G5_LUT=0 python3 $BENCHLOCK $BF/llama-bench -m $D/TQ2_0.gguf -p 64,512 -n 0 -t 4 -r 3 -ngl 0 -o csv > $O/fp16build_tq2_t4_s$S.csv 2>/dev/null
  env G5_LUT=1 G5_SHARE=3 python3 $BENCHLOCK $BF/llama-bench -m $D/TQ2_0.gguf -p 64,512 -n 0 -t 4 -r 3 -ngl 0 -o csv > $O/fp16build_reg_t4_s$S.csv 2>/dev/null
done
echo EXTRADONE
