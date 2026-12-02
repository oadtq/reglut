#!/bin/bash
# Energy per prefill token on M1 Pro; powermetrics must be recording to ~/reglut_power.txt.
H="$(cd "$(dirname "$0")" && pwd)"; cd "$H"; O=raw; mkdir -p $O; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
LOCK="python3 $H/../benchlock.py"
pgrep -q powermetrics || { echo "start powermetrics first (see header)"; exit 1; }
caffeinate -ims -w $$ &
F=../../third_party/vlut/build-tools/bin; Q=../../third_party/llamacpp_main/build-nokai/bin
W=$O/windows.tsv; : > $W
mark(){ echo -e "$1\t$2\t$(python3 -c 'import time;print(time.time())')" >> $W; }
for s in 1 2; do
  mark idle_s$s start; sleep 15; mark idle_s$s end
  for k in tq2 vlut reg q4; do
    case $k in tq2) B=$F; M=TQ2_0; E="G5_LUT=0";; vlut) B=$F; M=I2_V_4; E="G5_LUT=0";;
      reg) B=$F; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; q4) B=$Q; M=Q4_0; E="X=0";; esac
    mark ${k}_s$s start
    env $E $LOCK $B/llama-bench -m $D/$M.gguf -p 512 -n 0 -t 4 -r 20 -ngl 0 -o csv > $O/${k}_s$s.csv 2>$O/${k}_s$s.err
    mark ${k}_s$s end; sleep 8
  done
done
