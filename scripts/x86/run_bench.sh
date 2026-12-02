#!/bin/bash
# End-to-end forward latency, Falcon3-1B-1.58bit, llama-bench, x86 (i7-1265U, WSL2), configs interleaved.
# Usage: [REP0=1] [OUT=run] [NS=1,8,...] [CFGS="tq2 reglut ..."] run_bench.sh THREADS REPS
# Configs (vlut.cpp tree unless noted):
#   tq2      stock llama.cpp TQ2_0
#   reglut   reg-lut, SSE rows (W = 8 tokens), GT = 24 (the M1 setting)
#   reglut16 reg-lut, AVX2 rows (W = 16), GT = $GT16 (default 5, fits the 48 KB L1d)
#   reglut8s reg-lut, SSE rows (W = 8), GT = $GT8 (default 10, fits the 48 KB L1d)
#   reglut8s_sh / reglut16_sh  same kernels with G5_SHARE=3 (shared quantization + shared tables), reglut8s_q / reglut8s_t: ablations (SHARE=1 / 2)
#   sdotA/B/C hand AVX-VNNI dot kernel, tilings 2x4 / 4x4 / 4x2
#   vlut4    Vec-LUT I2_V_4 with the absmax fix
#   i2s      bitnet.cpp I2_S (Microsoft's x86 kernel, third_party/bitnet)
#   tmac     T-MAC fork on TQ2_0 (third_party/tmac, kernels tuned for Falcon3 shapes on this CPU)
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../.."
VB="$ROOT/third_party/vlut/build-tools/bin/llama-bench"
BB="$ROOT/third_party/bitnet/build/bin/llama-bench"
TB="$ROOT/third_party/tmac/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench"
TK="$ROOT/third_party/tmac/kernels_falcon3/kcfg.ini"
D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; O="$HERE/raw/${OUT:-.}"; mkdir -p "$O"
T=${1:-1}; REPS=${2:-2}; NS=${NS:-1,8,16,32,64}
CFGS=${CFGS:-"tq2 reglut reglut8s reglut16 sdotA sdotB sdotC vlut4 i2s tmac"}
for rep in $(seq ${REP0:-1} $(( ${REP0:-1} + REPS - 1 ))); do
  for c in $CFGS; do
    out="$O/t${T}_${c}_rep$rep.csv"
    case $c in
      tq2)      G5_LUT=0 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut)   G5_LUT=1 G5_W=8 G5_GT=24 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut8s) G5_LUT=1 G5_W=8 G5_GT=${GT8:-10} $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut16) G5_LUT=1 G5_W=16 G5_GT=${GT16:-5} $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut8s_sh)  G5_LUT=1 G5_W=8 G5_GT=${GT8:-10} G5_SHARE=3 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut8s_q)   G5_LUT=1 G5_W=8 G5_GT=${GT8:-10} G5_SHARE=1 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut8s_t)   G5_LUT=1 G5_W=8 G5_GT=${GT8:-10} G5_SHARE=2 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      reglut16_sh)  G5_LUT=1 G5_W=16 G5_GT=${GT16:-5} G5_SHARE=3 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      sdotA)    G5_LUT=2 G5_SDOT_VAR=0 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      sdotB)    G5_LUT=2 G5_SDOT_VAR=1 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      sdotC)    G5_LUT=2 G5_SDOT_VAR=2 $VB -m $D/TQ2_0.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      vlut4)    $VB -m $D/I2_V_4.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      i2s)      $BB -m $D/I2_S.gguf -p $NS -n 0 -t $T -r 3 -o csv ;;
      tmac)     TMAC_KCFG_FILE=$TK $TB -m $D/TQ2_0.gguf -mmp 0 -p $NS -n 0 -t $T -r 3 -o csv ;;
    esac > "$out" 2> "$out.err" || echo "FAILED $c (see $out.err)"
  done
done
