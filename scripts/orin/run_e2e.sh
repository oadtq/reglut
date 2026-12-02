#!/bin/bash
# End-to-end forward latency on Jetson Orin (Linux aarch64), Falcon3-1B-1.58bit, llama-bench, CPU only, configs interleaved per session.
# Usage: scripts/orin/run_e2e.sh SESSIONS "THREADS..."     e.g. run_e2e.sh 3 "1 6"
# Before a session set: sudo jetson_clocks (pins the CPU clock); the script records nvpmodel and clocks in raw/env.txt.
# Configs: tq2 = stock TQ2_0; reg = reg-lut shared (G5_LUT=1 G5_SHARE=3); sdot = hand SDOT kernel (G5_LUT=2, model calibration only);
#          vlut = Vec-LUT I2_V_4; q4 = Q4_0 from upstream llama.cpp (only if third_party/llamacpp_main/build/bin/llama-bench exists);
#          reg16 = reg-lut shared from the GT=16 build (GT=16 scripts/setup_vlut_fork.sh neon); reg16s0 = same, sharing off (G5_SHARE=0).
#          regbal = GT=16 build with the balanced token split, in third_party/vlut/build-bal.
#          sdotbal = hand SDOT from the balanced build;
#          Ablation ladder (Falcon3-1B, RESULTS 5.21): s0 = stock TQ2_0; s1 = GT24 build (build-tools) G5_LUT=1 G5_SHARE=0; s2 = build-hyb G5_SHARE=0;
#          s3 = build-hyb G5_SHARE=1; s4 = build-hyb G5_SHARE=3 (default kernel); s5 = s4 + G5_BALANCE_X100=100; l2 = build-hyb G5_SHARE=2.
#          hyb = current kernel (balanced split only when whole-tile imbalance > 1.1), GT16, third_party/vlut/build-hyb; hybbal = same with G5_BALANCE_X100=100;
#          q4f = Q4_0 on the patched fork (BitNet 2B4T: upstream llama.cpp builds BitNet with SiLU, not relu^2);
#          i2s = bitnet.cpp I2_S (third_party/bitnet_main/build-i2s, NEON port patches/bitnet_tmac_m1/bitnet_llamacpp_submodule.diff,
#          2B4T needs patches/bitnet_i2s_2b4t_relu2.patch); run with -fa off.
# Config order is reversed on even sessions. Env: MODEL (default falcon3-1b), OUT (raw subdir), NS (llama-bench -p list), CFGS.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut/build-tools/bin; Q=$R/third_party/llamacpp_main/build/bin
G=$R/third_party/vlut/build-gt16/bin; H2=$R/third_party/vlut/build-hyb/bin; I=$R/third_party/bitnet_main/build-i2s/bin; D=${REGLUT_MODELS:-$HOME/ternary_models}/${MODEL:-falcon3-1b}; O="$HERE/raw/${OUT:-e2e}"; mkdir -p "$O"; LOCK="python3 $R/scripts/benchlock.py"
S=${1:-3}; TS=${2:-"1 6"}; NS=${NS:-1,8,16,64,512}
"$R/bench/env.sh" > "$O/env.txt"
CFGS=${CFGS:-"tq2 reg sdot vlut q4"}
for s in $(seq 1 "$S"); do ORD=$CFGS; [ $((s % 2)) = 0 ] && ORD=$(echo $CFGS | tr ' ' '\n' | tac | xargs)  # reversed on even sessions
  for t in $TS; do for k in $ORD; do
  A=""
  case $k in tq2) B=$F; M=TQ2_0; E="G5_LUT=0";; reg) B=$F; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; sdot) B=$F; M=TQ2_0; E="G5_LUT=2";;
    vlut) B=$F; M=I2_V_4; E="G5_LUT=0";; q4) B=$Q; M=Q4_0; E="X=0";;
    reg16) B=$G; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; reg16s0) B=$G; M=TQ2_0; E="G5_LUT=1 G5_SHARE=0";;
    regbal) B=$R/third_party/vlut/build-bal/bin; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";;
    sdotbal) B=$R/third_party/vlut/build-bal/bin; M=TQ2_0; E="G5_LUT=2";;
    hyb) B=$R/third_party/vlut/build-hyb/bin; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";;
    drop) B=$R/third_party/vlut/build-drop/bin; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3 G5_DROP=1 G5_MIN_N=1";;  # TQ2_0 pages released after repack, every N through reg-lut
    tmac) B=$R/third_party/tmac/3rdparty/llama.cpp/build-falcon3/bin; M=TQ2_0; E="X=0";;  # T-MAC no-TVM build, M1-tuned kernels (scripts/orin/setup_tmac.sh)
    hybbal) B=$R/third_party/vlut/build-hyb/bin; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3 G5_BALANCE_X100=100";;
    s0) B=$F; M=TQ2_0; E="G5_LUT=0";; s1) B=$F; M=TQ2_0; E="G5_LUT=1 G5_SHARE=0";;
    s2) B=$H2; M=TQ2_0; E="G5_LUT=1 G5_SHARE=0";; s3) B=$H2; M=TQ2_0; E="G5_LUT=1 G5_SHARE=1";;
    s4) B=$H2; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; s5) B=$H2; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3 G5_BALANCE_X100=100";;
    l2) B=$H2; M=TQ2_0; E="G5_LUT=1 G5_SHARE=2";;
    q4f) B=$F; M=Q4_0; E="G5_LUT=0";; i2s) B=$I; M=ggml-model-i2_s; E="X=0"; A="-fa off";;
    i2sm) B=$R/third_party/bitnet/build-i2s/bin; M=ggml-model-i2_s; E="X=0"; A="-fa off";;  # M1 tree (bitnet 0b341e5 + our NEON I2_S patch)
  esac
  [ -x "$B/llama-bench" ] && [ -f "$D/$M.gguf" ] || { echo "skip $k (missing binary or $M.gguf)" >&2; continue; }
  env $E $LOCK "$B/llama-bench" -m "$D/$M.gguf" -p "$NS" ${NGEN:--n 0} -t "$t" -r 3 -o csv $A > "$O/s${s}_t${t}_$k.csv" 2> "$O/s${s}_t${t}_$k.err"
  echo "session $s threads $t $k rc=$?" >&2
done; done; done
