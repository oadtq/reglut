#!/bin/bash
# Small-N crossover on the Orin (TODO B, template scripts/m1/run_decode_diag.sh OUT=xover): llama-batched-bench npp 8, ntg 32, npl 2-8,
# and llama-bench -p 2..8, Falcon3-1B and 3B, 4 threads, hybrid GT16 build. Configs: tq2 (stock), rl (reg-lut forced on, G5_MIN_N=1),
# rldef (reg-lut at the default G5_MIN_N, llama-bench only). 2 sessions, order reversed in session 2. Output raw/xover/.
H="$(cd "$(dirname "$0")" && pwd)"; R=$H/../..; B=$R/third_party/vlut/build-hyb/bin; O=$H/raw/xover; mkdir -p $O; LOCK="python3 $R/scripts/benchlock.py"
"$R/bench/env.sh" > "$O/env.txt"
CF=("tq2:G5_LUT=0" "rl:G5_LUT=1 G5_SHARE=3 G5_MIN_N=1" "rldef:G5_LUT=1 G5_SHARE=3")
for s in 1 2; do idx="0 1 2"; [ $s = 2 ] && idx="2 1 0"
  for m in falcon3-1b falcon3-3b; do for i in $idx; do c=${CF[$i]%%:*}; e=${CF[$i]#*:}; F=${REGLUT_MODELS:-$HOME/ternary_models}/$m/TQ2_0.gguf
    [ $c != rldef ] && { sleep 10; env $e $LOCK $B/llama-batched-bench -m $F -c 2048 -b 2048 -ub 512 -npp 8 -ntg 32 -npl 2,3,4,5,6,7,8 -t 4 > $O/bb_s${s}_${m}_$c.txt 2> $O/bb_s${s}_${m}_$c.err; }
    sleep 10; env $e $LOCK $B/llama-bench -m $F -p 2,3,4,5,6,8 -n 0 -t 4 -r 5 -o csv > $O/pp_s${s}_${m}_$c.csv 2> $O/pp_s${s}_${m}_$c.err
    echo "xover s$s $m $c done" >&2
  done; done
done
