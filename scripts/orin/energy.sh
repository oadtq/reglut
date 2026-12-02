#!/bin/bash
# Energy per prefill token on Jetson Orin: tegrastats (200 ms) records the board rails while llama-bench -p 512 -r 20 runs.
# Rails: VDD_IN (whole module input), VDD_CPU_GPU_CV (CPU + GPU + CV shared rail; GPU idle in CPU-only runs), VDD_SOC.
# Usage: [P=512] [REPS=20] [CFGS=...] scripts/orin/energy.sh SESSIONS THREADS   (raw in raw/energy for P=512, else raw/energy_p$P)
# Configs: tq2, vlut, reg (GT24 build), reg16 (GT16), hyb (current hybrid-split kernel, build-hyb), q4. ETAG=name overrides the raw dir (raw/$ETAG). Summarize: [P=512] [REPS=20] [ETAG=...] python3 scripts/orin/summarize_energy.py
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut/build-tools/bin; Q=$R/third_party/llamacpp_main/build/bin
G=$R/third_party/vlut/build-gt16/bin; P=${P:-512}; REPS=${REPS:-20}
D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b; O="$HERE/raw/energy"; [ "$P" = 512 ] || O="$HERE/raw/energy_p$P"; [ -n "${ETAG:-}" ] && O="$HERE/raw/$ETAG"; mkdir -p "$O"; LOCK="python3 $R/scripts/benchlock.py"
S=${1:-2}; T=${2:-6}; W=$O/windows.tsv; : > "$W"; "$R/bench/env.sh" > "$O/env.txt"; echo "threads $T reps $REPS prompt $P" >> "$O/env.txt"
mark(){ printf '%s\t%s\t%s\n' "$1" "$2" "$(python3 -c 'import time;print(time.time())')" >> "$W"; }
tegrastats --interval 200 --logfile "$O/tegrastats.log" & TP=$!; trap 'kill $TP 2>/dev/null' EXIT; sleep 2
for s in $(seq 1 "$S"); do
  mark idle_s$s start; sleep 15; mark idle_s$s end
  for k in ${CFGS:-tq2 vlut reg q4}; do
    case $k in tq2) B=$F; M=TQ2_0; E="G5_LUT=0";; vlut) B=$F; M=I2_V_4; E="G5_LUT=0";;
      reg) B=$F; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; reg16) B=$G; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";;
      hyb) B=$R/third_party/vlut/build-hyb/bin; M=TQ2_0; E="G5_LUT=1 G5_SHARE=3";; q4) B=$Q; M=Q4_0; E="X=0";; esac
    [ -x "$B/llama-bench" ] && [ -f "$D/$M.gguf" ] || { echo "skip $k" >&2; continue; }
    mark ${k}_s$s start
    env $E $LOCK "$B/llama-bench" -m "$D/$M.gguf" -p "$P" -n 0 -t "$T" -r "$REPS" -o csv > "$O/${k}_s$s.csv" 2> "$O/${k}_s$s.err"
    mark ${k}_s$s end; sleep 8
  done
done
