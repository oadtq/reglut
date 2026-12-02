#!/bin/bash
# Every Orin experiment for the paper, in order, one timed run at a time. Logs progress to ~/queue_paper.log.
# Phases: convert 3B/7B, kernel (bandwidth, g sweep, 6-thread kernel), end to end (1B full grid, 3B/7B), quality (perplexity, HellaSwag),
# memory, speculative decoding, energy vs N. Needs: setup_vlut_fork.sh neon and GT=16 setup_vlut_fork.sh neon, upstream llama.cpp build,
# ~/convenv (converter Python), models under ${REGLUT_MODELS:-$HOME/ternary_models}, wikitext-2 and HellaSwag text under ${REGLUT_MODELS:-$HOME/ternary_models}/eval.
# Usage: scripts/orin/queue_paper.sh [PHASES]   (default: all; e.g. "kernel e2e1b")
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; L=~/queue_paper.log; LOCK="python3 $R/scripts/benchlock.py"
V=$R/third_party/vlut; F=$V/build-tools/bin; G=$V/build-gt16/bin; Q=$R/third_party/llamacpp_main/build/bin; E=${REGLUT_MODELS:-$HOME/ternary_models}/eval
log(){ echo "$(date '+%F %T') $*" >> $L; }
PH=${1:-"convert kernel e2e1b e2emodels quality memory spec energy"}
sudo -n jetson_clocks; log "start: $PH"
has(){ case " $PH " in *" $1 "*) return 0;; esac; return 1; }

if has convert; then for m in falcon3-3b falcon3-7b; do D=${REGLUT_MODELS:-$HOME/ternary_models}/$m
  [ -f $D/TQ2_0.gguf ] && [ -f $D/Q4_0.gguf ] && continue
  ( cd $V && ~/convenv/bin/python $R/scripts/x86/unpack_bitnet.py $D/hf $D/hf_bf16 && ~/convenv/bin/python convert_hf_to_gguf.py $D/hf_bf16 --outtype f16 --outfile $D/F16.gguf &&
    $F/llama-quantize --output-tensor-type q6_K --token-embedding-type q4_K $D/F16.gguf $D/TQ2_0.gguf TQ2_0 && $Q/llama-quantize $D/F16.gguf $D/Q4_0.gguf Q4_0 ) > $D/convert.log 2>&1
  log "convert $m rc=$? $(ls -l $D/TQ2_0.gguf $D/Q4_0.gguf 2>&1 | awk '{print $5}' | tr '\n' ' ')"
done; fi

if has kernel; then cd $R/bench; mkdir -p raw/orin/stream raw/orin/mt6
  ./env.sh > raw/orin/stream/env.txt
  for s in 1 2 3; do for t in 1 2 4 6; do $LOCK ./stream_mt $t 7 512 >> raw/orin/stream/stream_s$s.jsonl; done; done; log "stream done"
  OUT=raw/orin/gsweep KERNELS="3:16:80 4:16:64 5:16:16 5:16:24 6:8:8 6:16:12:h" PREFIX="taskset -c 3 $R/scripts/benchlock.py" ./run_gsweep.sh; log "gsweep done"
  ./env.sh > raw/orin/mt6/env.txt
  for s in 1 2; do for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
    $LOCK ./bench $1 $2 6 warm 11 $s > raw/orin/mt6/s${s}_M$1_K$2_sdot.jsonl; done; done; log "mt6 done"
fi

if has e2e1b; then
  OUT=e2e_full NS=1,2,4,8,16,32,64,128,512 CFGS="tq2 reg reg16 reg16s0 sdot vlut q4" $HERE/run_e2e.sh 2 "1 2 4 6" 2>> $L; log "e2e1b done"
fi

if has e2emodels; then for m in falcon3-3b falcon3-7b; do
  MODEL=$m OUT=e2e_${m#falcon3-} NS=1,8,64,512 CFGS="tq2 reg16 q4" $HERE/run_e2e.sh 2 "6" 2>> $L; log "e2e $m done"
done; fi

if has quality; then mkdir -p $HERE/raw/ppl $HERE/raw/hs
  ppl(){ tag=$1; B=$2; D=$3; M=$4; C=$5; shift 5
    env "$@" $LOCK $B/llama-perplexity -m $D/$M.gguf -f $E/wt2/wiki.test.raw -c 512 -b 512 --chunks $C -t 6 > $HERE/raw/ppl/wt2_$tag.log 2>&1
    log "ppl $tag $(grep -h 'Final estimate' $HERE/raw/ppl/wt2_$tag.log)"; }
  ppl reg16 $G ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b TQ2_0 80 G5_LUT=1 G5_SHARE=3
  for m in 3b 7b; do D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-$m
    ppl ${m}_tq2 $F $D TQ2_0 20 G5_LUT=0; ppl ${m}_reg16 $G $D TQ2_0 20 G5_LUT=1 G5_SHARE=3; ppl ${m}_q4 $Q $D Q4_0 20 X=0; done
  hs(){ tag=$1; B=$2; M=$3; shift 3
    env "$@" $LOCK $B/llama-perplexity -m ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-1b/$M.gguf -f $E/hellaswag_val_full.txt --hellaswag --hellaswag-tasks 400 -t 6 > $HERE/raw/hs/hs_$tag.log 2>&1
    log "hs $tag $(grep -hE '^400' $HERE/raw/hs/hs_$tag.log)"; }
  hs tq2 $F TQ2_0 G5_LUT=0; hs reg16 $G TQ2_0 G5_LUT=1 G5_SHARE=3; hs vlut $F I2_V_4 G5_LUT=0; hs q4 $Q Q4_0 X=0
fi

if has memory; then GT16=1 THREADS=6 OUT=foot_orin python3 $R/scripts/evalrows/footprint.py 3 > $HERE/raw/foot_orin.txt 2>&1; log "memory done"; fi
if has spec; then $HERE/spec.sh 2 6; log "spec done"; fi
if has energy; then
  P=8 REPS=300 CFGS="tq2 vlut reg16 q4" $HERE/energy.sh 2 6; log "energy p8 done"
  P=64 REPS=60 CFGS="tq2 vlut reg16 q4" $HERE/energy.sh 2 6; log "energy p64 done"
fi
log "all done"
