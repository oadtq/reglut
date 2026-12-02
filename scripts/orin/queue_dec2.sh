#!/bin/bash
# 2026-12-02 queue: T-MAC on the board, drop-the-TQ2_0-copy variant (speed, decode, memory, perplexity). One job at a time.
H="$(cd "$(dirname "$0")" && pwd)"; cd "$H"
OUT=tmac CFGS="tq2 hyb tmac drop" NS=1,8,64,512 ./run_e2e.sh 2 "1 6"
OUT=dec CFGS="tq2 hyb tmac drop" NS=0 NGEN="-n 32" ./run_e2e.sh 2 "6"
for m in falcon3-1b falcon3-7b; do
  MODEL=$m BDIR=build-hyb THREADS=6 CFGS="tq2 reg" OUT=foot_drop_$m python3 ../evalrows/footprint.py 3
  MODEL=$m BDIR=build-drop THREADS=6 CFGS="drop" OUT=foot_drop2_$m python3 ../evalrows/footprint.py 3
done
D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw; O=raw/ppl_dec2; mkdir -p $O
env G5_LUT=1 G5_SHARE=3 G5_DROP=1 G5_MIN_N=1 ../../third_party/vlut/build-drop/bin/llama-perplexity -m $D/TQ2_0.gguf -f $TXT -c 512 -b 512 --chunks 80 -t 6 > $O/wt2_drop.log 2>&1
env G5_LUT=1 G5_SHARE=3 ../../third_party/vlut/build-hyb/bin/llama-perplexity -m $D/TQ2_0.gguf -f $TXT -c 512 -b 512 --chunks 80 -t 6 > $O/wt2_hyb.log 2>&1
../../third_party/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-perplexity -m $D/TQ2_0.gguf -f $TXT -c 512 -b 512 --chunks 80 -t 6 > $O/wt2_tmac.log 2>&1
echo QUEUE_DONE
