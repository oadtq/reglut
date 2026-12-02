#!/bin/bash
# bitnet.cpp (I2_S NEON-patched, TL1) and T-MAC vs TQ2_0 (same-session control), Falcon3-1B-1.58bit.
# Same method as scripts/m1/run_bench.sh: llama-bench -p N -n 0 -r 3, configs interleaved, sessions repeated.
# Usage: run_bench.sh THREADS "N list" SESSIONS [cfg ...]   (cfg in tq2 i2s tl1 tmac; default all)
# Aborts a run if free+inactive RAM < 4 GB.
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."
TQ=$R/third_party/vlut/build-tools/bin/llama-bench
BN=$R/third_party/bitnet
TM=$R/third_party/tmac/3rdparty/llama.cpp/build-falcon3/bin/llama-bench
TQM=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/TQ2_0.gguf
O="$HERE/raw/${OUT:-run1}"; mkdir -p "$O"
T=${1:-1}; NS=${2:-1,8,16,64}; S=${3:-2}; shift 3 || true
CFGS=${@:-tq2 i2s tl1 tmac}
freegb() { vm_stat | awk '/page size/{ps=$8} /Pages free/{f=$3} /Pages inactive/{i=$3} END{printf "%d", (f+i)*ps/1e9}'; }
for s in $(seq 1 $S); do
  for c in $CFGS; do
    if [ "$(freegb)" -lt 4 ]; then echo "STOP: low RAM" >&2; exit 2; fi
    out="$O/t${T}_${c}_rep$s.csv"
    case $c in
      tq2)  $TQ -m $TQM -p $NS -n 0 -t $T -r 3 -o csv > "$out" 2> "$out.err" ;;
      i2s)  $BN/build-i2s/bin/llama-bench -m ${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b/i2_s.gguf -p $NS -n 0 -t $T -r 3 -o csv > "$out" 2> "$out.err" ;;
      tl1)  $BN/build-tl1/bin/llama-bench -m ${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b/tl1.gguf -b 1 -ub 1 -p $NS -n 0 -t $T -r 3 -o csv > "$out" 2> "$out.err" ;;
      tmac) TMAC_KCFG_FILE=$R/patches/bitnet_tmac_m1/tmac_kernels/kcfg.ini $TM -m ${REGLUT_BITNET_MODELS:-$HOME/bitnet_models}/falcon3-1b/tq2_folded.gguf -mmp 0 -p $NS -n 0 -t $T -r 3 -o csv > "$out" 2> "$out.err" ;;
    esac
    echo "t=$T $c session $s rc=$?" >&2
  done
done
