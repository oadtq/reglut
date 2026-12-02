#!/bin/bash
# Core x86 evaluation under WSL2 (i7-1265U, unpinned): one process per (config, N) so each cell starts cool, reversed order on even sessions, cooldown between processes.
# FA=off|on|auto passes -fa to bitnet.cpp and llama.cpp (Q4_0), whose default is auto; the Vec-LUT fork already defaults to off.
# Another model: D=<model dir> Q4=<its Q4_0 gguf>. REPS=<n> overrides the repetitions per process.
# Usage: [OUT=core] [FA=off] [CFGS="..."] [THREADS="2 1"] [COOL=20] run_core.sh FIRST_SESSION LAST_SESSION
# Host load, package power and relative clock are logged to raw/$OUT/host.csv; process start/end times to events.txt.
HERE="$(cd "$(dirname "$0")" && pwd)"; TP="$HERE/../../third_party"
D=${D:-${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b}; Q4=${Q4:-${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/Q4_0.gguf}
VB=$TP/vlut/build-tools/bin/llama-bench; BB=$TP/bitnet/build/bin/llama-bench; LB=$TP/llama.cpp/build/bin/llama-bench
TB=$TP/tmac/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench; export TMAC_KCFG_FILE=$TP/tmac/kernels_falcon3/kcfg.ini
O="$HERE/raw/${OUT:-core}"; mkdir -p "$O"
CFGS=${CFGS:-"tq2 rl8 rl16 vlut4 i2s tmac q4_0"}; COOL=${COOL:-20}
PS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
[ -x $PS ] && { $PS -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$HERE/host_monitor.ps1")" | tr -d '\r' >> "$O/host.csv" 2> "$O/host.err" & MON=$!; trap 'kill $MON 2>/dev/null' EXIT; }
bench() {  # cfg args...
  local c=$1; shift
  case $c in
    tq2)  G5_LUT=0 $VB -m $D/TQ2_0.gguf "$@" ;;
    rl8)  G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3 $VB -m $D/TQ2_0.gguf "$@" ;;
    rl16) G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3 $VB -m $D/TQ2_0.gguf "$@" ;;
    rl16c) G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3 G5_RC=2048 $VB -m $D/TQ2_0.gguf "$@" ;;  # rows chunked so the accumulator fits L2 (RESULTS 2.9)
    vlut4) G5_LUT=0 $VB -m $D/I2_V_4.gguf "$@" ;;
    i2s)  $BB ${FA:+-fa $FA} -m $D/I2_S.gguf "$@" ;;
    tmac) $TB -m $D/TQ2_0.gguf -mmp 0 "$@" ;;
    q4_0) $LB ${FA:+-fa $FA} -m $Q4 "$@" ;;
    q4_0nr) $LB ${FA:+-fa $FA} -m $Q4 --repack 0 "$@" ;;  # Q4_0 with weight repacking off, to check the repack path is active
  esac
}
for s in $(seq $1 $2); do
  order=$CFGS; [ $((s % 2)) = 0 ] && order=$(echo $CFGS | tr ' ' '\n' | tac | tr '\n' ' ')
  for t in ${THREADS:-2 1}; do for n in ${NS:-1 8 16 32 64 512}; do for c in $order; do
    case $n in 512) r=3 ;; 32|64) r=10 ;; *) r=20 ;; esac; r=${REPS:-$r}
    f="$O/t${t}_${c}_N${n}_s$s"
    sleep $COOL; echo "$(date +%s%3N) start t$t $c N$n s$s" >> "$O/events.txt"
    bench $c -p $n -r $r -n 0 -t $t -o json > "$f.json" 2> "$f.err" || echo "FAILED $f"
    echo "$(date +%s%3N) end t$t $c N$n s$s" >> "$O/events.txt"
  done; done; done
done
