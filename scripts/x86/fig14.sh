#!/bin/bash
# Figure 14 (x86): per-node forward-pass breakdown, Falcon3-1B, N = 8 (llama-bench -p 8), 2T, reg-lut W = 8 without (G5_SHARE=0)
# and with (G5_SHARE=3) sharing, fork built with the opt-in G5_NODEPROF timer. 3 runs of each, alternating. -> raw/fig14/, then
# python3 scripts/x86/fig14.py
H="$(cd "$(dirname "$0")" && pwd)"; B=$H/../../third_party/vlut/build-tools/bin/llama-bench; O=$H/raw/fig14; mkdir -p $O
for s in 1 2 3; do for sh in 0 3; do sleep 15
  env G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=$sh G5_NODEPROF=1 $B -fa off -m ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf -p 8 -n 0 -r 20 -t 2 -o json > $O/sh${sh}_s$s.json 2> $O/sh${sh}_s$s.err
done; done
