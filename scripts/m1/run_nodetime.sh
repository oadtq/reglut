#!/bin/bash
# Per-weight-matrix prefill time on M1 (bench/nodetime.cpp, built by bench/build_nodetime.sh), Falcon3-1B, 4T.
# One process per (session, config), config order reversed on even sessions, cool-down before each.
# Usage: [N=512] [REPS=3] [COOL=20] scripts/m1/run_nodetime.sh FIRST LAST  -> scripts/m1/raw/nodetime/{cfg}_N{N}_s{S}.jsonl
HERE="$(cd "$(dirname "$0")" && pwd)"; B=$HERE/../../bench; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
O=$HERE/raw/nodetime; mkdir -p $O; N=${N:-512}; R=${REPS:-3}
CFGS="tq2 rl vlut4 q4_0 i2s"
run() { case $1 in
  tq2)   G5_LUT=0 $B/nodetime_vlut $D/TQ2_0.gguf $N 4 $R ;;
  rl)    G5_LUT=1 G5_SHARE=3 $B/nodetime_vlut $D/TQ2_0.gguf $N 4 $R ;;
  vlut4) G5_LUT=0 $B/nodetime_vlut $D/I2_V_4.gguf $N 4 $R ;;
  q4_0)  $B/nodetime_main $D/Q4_0.gguf $N 4 $R ;;
  i2s)   $B/nodetime_bitnet ${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b/i2_s.gguf $N 4 $R ;;
esac; }
for s in $(seq $1 $2); do
  order=$CFGS; [ $((s % 2)) = 0 ] && order=$(echo $CFGS | tr ' ' '\n' | tail -r | tr '\n' ' ')
  for c in $order; do sleep ${COOL:-20}; echo "$(date +%s) s$s $c load $(sysctl -n vm.loadavg)" >> $O/events.txt
    run $c > $O/${c}_N${N}_s$s.jsonl 2> $O/${c}_N${N}_s$s.err || echo FAILED $c $s; done
done; echo DONE >> $O/events.txt
