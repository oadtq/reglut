#!/bin/sh
# Phase ablation for the end-to-end gap (RESULTS "Where the gain over Vec-LUT comes from"). Falcon3-1B, llama-bench -p 512.
# Each phase is removed in turn and the time it saves is its cost. Outputs are wrong under any skip: timing only.
#   Vec-LUT (I2_V_4): VLUT_ABL bit0 table build, bit1 lookup, bit2 int16->int32 flush, bit4 activation quantization.
#   reg-lut (TQ2_0, G5_LUT=1 G5_SHARE=3): G5_ABL bit0 table build, bit1 lookup (profiling build only).
# Usage: phase_abl.sh REG_BIN VLUT_BIN MODEL_DIR OUT_DIR SESSIONS "THREADS" [PIN]
# PIN is a command prefix (e.g. "taskset -c 2" for 1 thread on Linux). Order is reversed on even sessions.
set -u
RB=$1; VB=$2; D=$3; O=$4; S=$5; TS=$6; PIN=${7:-}
mkdir -p "$O"
CFGS="v0 v1 v2 v4 v16 r0 r1 r2"
for s in $(seq 1 "$S"); do ORD=$CFGS; [ $((s % 2)) = 0 ] && ORD=$(echo $CFGS | tr ' ' '\n' | sed '1!G;h;$!d' | xargs)
  for t in $TS; do for k in $ORD; do
    case $k in v*) B=$VB; M=I2_V_4; E="G5_LUT=0 VLUT_ABL=${k#v}";; r*) B=$RB; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3 G5_ABL=${k#r}";; esac
    P=""; [ "$t" = 1 ] && P=$PIN
    env $E $P "$B/llama-bench" -m "$D/$M.gguf" -p 512 -n 0 -t "$t" -r 3 -o csv > "$O/s${s}_t${t}_$k.csv" 2> "$O/s${s}_t${t}_$k.err"
  done; done
done
