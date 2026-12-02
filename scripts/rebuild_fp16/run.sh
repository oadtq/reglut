#!/bin/bash
# Old (no FP16_VA, build-nofp16) vs new (FP16_VA=1, build-tools), interleaved per session. CPU only, T=4 unless noted.
# Usage: BENCHLOCK=path/benchlock.py run.sh SESSIONS   Raw CSV in raw/bench/<build>_<tag>_<cell>_s<N>.csv
HERE="$(cd "$(dirname "$0")" && pwd)"; V="$HERE/../../third_party/vlut"; D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b
O="$HERE/raw/bench"; mkdir -p "$O"; LOCK="python3 ${BENCHLOCK:?}"
call(){ b=$1; tag=$2; cell=$3; T=$4; ps=$5; model=$6; shift 6
  bin=$V/build-tools/bin; [ $b = old ] && bin=$V/build-nofp16/bin
  env "$@" $LOCK $bin/llama-bench -m $D/$model.gguf -p $ps -n 0 -t $T -r 3 -ngl 0 -o csv > "$O/${b}_${tag}_${cell}_s${SESS}.csv" 2>"$O/${b}_${tag}_${cell}_s${SESS}.err"
  echo "load $(uptime | sed 's/.*averages: //') $b $tag $cell s$SESS" >> "$O/load.log"; }
for SESS in $(seq 1 ${1:-3}); do
  if [ $((SESS % 2)) = 1 ]; then BS="old new"; else BS="new old"; fi
  for b in $BS; do
    for m in $([ -n "${SKIPCTX:-}" ] || echo tq2 vlut sh0 sh1 sh2 sh3 sh4 sdot); do
      case $m in tq2) call $b tq2 ctx 4 8,16,64 TQ2_0 G5_LUT=0;; vlut) call $b vlut ctx 4 8,16,64 I2_V_4 G5_LUT=0;;
        sdot) call $b sdot ctx 4 8,16,64 TQ2_0 G5_LUT=2;; sh?) call $b $m ctx 4 8,16,64 TQ2_0 G5_LUT=1 G5_SHARE=${m#sh};; esac
    done
    for T in ${TS:-1 4}; do
      call $b tq2 p512t$T $T 512 TQ2_0 G5_LUT=0; call $b vlut p512t$T $T 512 I2_V_4 G5_LUT=0; call $b reg p512t$T $T 512 TQ2_0 G5_LUT=1 G5_SHARE=3
    done
  done
done
[ -n "${SKIPPPL:-}" ] && { echo DONE; exit; }
# perplexity, old 8x256 setup (same text/command as ppl_cause.sh)
P="$HERE/raw/ppl"; mkdir -p "$P"
for b in new old; do bin=$V/build-tools/bin; [ $b = old ] && bin=$V/build-nofp16/bin
  for cfg in "tq2 0 0" "reg 1 3"; do set -- $cfg
    env G5_LUT=$2 G5_SHARE=$3 $LOCK $bin/llama-perplexity -m $D/TQ2_0.gguf -f ${REGLUT_MODELS:-$HOME/ternary_models}/eval/text.txt -c 256 -b 256 --chunks 8 -t 4 -ngl 0 > "$P/${b}_$1.log" 2>&1
  done; done
echo DONE
