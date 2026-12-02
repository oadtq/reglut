#!/bin/bash
# Controlled M1 core run (same protocol as scripts/x86/run_core.sh): one process per (threads, N, config) so each cell starts cool,
# config order reversed on even sessions, cooldown before each process, host load and top process logged every 2 s.
# Configs: tq2 (llama.cpp TQ2_0 in the fork), rl (reg-lut shared, G5_SHARE=3), vlut4 (Vec-LUT I2_V_4), q4_0 (upstream llama.cpp,
# no KleidiAI), tl1 / tmac (bitnet.cpp TL1, T-MAC; Falcon3-1B only), q4kai (Q4_0 with KleidiAI), shK (reg-lut with G5_SHARE=K, e.g. sh0 = no sharing), sdot (hand SDOT kernel; model calibration only, not a baseline).
# Usage: [D=model dir, default falcon3-1b] [OUT=core] [CFGS="..."] [THREADS="1 4"] [NS="..."] [COOL=10] [START_DELAY=0] run_core.sh FIRST_SESSION LAST_SESSION
# Output: raw/$OUT/t{T}_{cfg}_N{N}_s{S}.json, events.txt (ms start/end), host.csv (ms, load1, top non-bench process, its %CPU).
HERE="$(cd "$(dirname "$0")" && pwd)"; TP="$HERE/../../third_party"
D=${D:-${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b}
VB=$TP/vlut/build-tools/bin/llama-bench; LB=$TP/llamacpp_main/build-nokai/bin/llama-bench; KB=$TP/llamacpp_main/build-kai/bin/llama-bench
BN=$TP/bitnet; BD=${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b
O="$HERE/raw/${OUT:-core}"; mkdir -p "$O"
CFGS=${CFGS:-"tq2 rl vlut4 q4_0 sdot"}; COOL=${COOL:-10}
{ sysctl -n machdep.cpu.brand_string hw.perflevel0.physicalcpu hw.perflevel1.physicalcpu; sw_vers -productVersion; clang --version | head -1
  git -C "$TP/vlut" rev-parse --short HEAD; git -C "$TP/llamacpp_main" rev-parse --short HEAD; git -C "$HERE/../.." rev-parse --short HEAD
  echo "model dir $D"; pmset -g batt | head -1; pmset -g | grep lowpowermode; } > "$O/machine.txt" 2>&1
( while :; do
    echo "$(python3 -c 'import time;print(int(time.time()*1000))'),$(sysctl -n vm.loadavg | awk '{print $2}'),$(ps -Ao pcpu=,comm= -r | grep -v llama-bench | head -1 | awk '{p=$1; $1=""; gsub(/^ +|,/, ""); n=split($0,a,"/"); print a[n] "," p}')"
    sleep 2
  done >> "$O/host.csv" ) & MON=$!
trap 'kill $MON 2>/dev/null' EXIT
bench() {  # cfg args...
  local c=$1; shift
  case $c in
    tq2)   G5_LUT=0 $VB -m $D/TQ2_0.gguf "$@" ;;
    rl)    G5_LUT=1 G5_SHARE=3 $VB -m $D/TQ2_0.gguf "$@" ;;
    rlold) G5_LUT=1 G5_SHARE=3 $TP/vlut_old/build-tools/bin/llama-bench -m $D/TQ2_0.gguf "$@" ;;  # kernel before the balanced token split (src at 4d539f6), built in third_party/vlut_old
    sh[0-7]) G5_LUT=1 G5_SHARE=${c#sh} $VB -m $D/TQ2_0.gguf "$@" ;;
    sdot)  G5_LUT=2 $VB -m $D/TQ2_0.gguf "$@" ;;
    sdots) G5_LUT=2 G5_SHARE=1 $VB -m $D/TQ2_0.gguf "$@" ;;  # hand SDOT with shared quantization
    rlfa1) G5_LUT=1 G5_SHARE=3 $VB -m $D/TQ2_0.gguf -fa 1 "$@" ;;   # reg-lut with flash-attn on (fairness check vs upstream auto = on)
    vlut4) G5_LUT=0 $VB -m $D/I2_V_4.gguf "$@" ;;
    q4_0)  $LB -m $D/Q4_0.gguf "$@" ;;
    q4kai) $KB -m $D/Q4_0.gguf "$@" ;;
    q4fa0) $LB -m $D/Q4_0.gguf -fa off "$@" ;;        # Q4_0 with flash-attn forced off (the fork runs it off; upstream default is auto)
    q4fa1) $LB -m $D/Q4_0.gguf -fa on "$@" ;;
    i2s)   $BN/build-i2s/bin/llama-bench -m $BD/i2_s.gguf "$@" ;;          # bitnet.cpp 0b341e5 + our NEON I2_S patch (patches/bitnet_tmac_m1)
    tl1)   $BN/build-tl1/bin/llama-bench -m $BD/tl1.gguf -b 1 -ub 1 "$@" ;; # TL1 has no N > 1 path; file from the converter with the writer offset fix (patches/bitnet_tmac_m1)
    tmacfa1) TMAC_KCFG_FILE=$HERE/../../patches/bitnet_tmac_m1/tmac_kernels/kcfg.ini $TP/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench -m $D/TQ2_0.gguf -mmp 0 -fa 1 "$@" ;;  # T-MAC with flash-attn on (fairness check)
    tmac)  TMAC_KCFG_FILE=$HERE/../../patches/bitnet_tmac_m1/tmac_kernels/kcfg.ini $TP/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench -m $D/TQ2_0.gguf -mmp 0 "$@" ;;  # T-MAC 7042f8f, no-TVM build (scripts/m1/setup_tmac.sh)
  esac
}
sleep ${START_DELAY:-0}
for s in $(seq $1 $2); do
  order=$CFGS; [ $((s % 2)) = 0 ] && order=$(echo $CFGS | tr ' ' '\n' | tail -r | tr '\n' ' ')
  for t in ${THREADS:-1 4}; do for n in ${NS:-1 8 16 32 64 128 512}; do for c in $order; do
    case $n in 512) r=3 ;; 64|128) r=5 ;; *) r=10 ;; esac
    f="$O/t${t}_${c}_N${n}_s$s"
    sleep $COOL; echo "$(python3 -c 'import time;print(int(time.time()*1000))') start t$t $c N$n s$s" >> "$O/events.txt"
    bench $c -p $n -r $r -n 0 -t $t -o json > "$f.json" 2> "$f.err" || echo "FAILED $f"
    echo "$(python3 -c 'import time;print(int(time.time()*1000))') end t$t $c N$n s$s" >> "$O/events.txt"
  done; done; done
done
echo DONE >> "$O/events.txt"
