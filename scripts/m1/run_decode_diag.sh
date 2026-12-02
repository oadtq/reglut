#!/bin/bash
# Batched decode diagnostic (added 2026-11-27 after reg-lut was slower per step in speculative decoding at draft 3 / p-min 0.75):
# llama-batched-bench, 4T, prompt 8, 32 decode steps with npl parallel sequences (so each step is an N = npl batch with logits
# for every token, like a verify step). 2 sessions, config order reversed in session 2, own sleep assertion.
# Default (OUT=decode_diag): Falcon3-7B, npl 1/2/4/8, configs stock / reg-lut shared / G5_MIN_N=5 / unshared / hand SDOT.
# OUT=xover: decode-shape crossover for the G5_MIN_N default: 1B and 7B, npl 2-8, stock vs reg-lut shared (G5_MIN_N=1).
# Usage: [OUT=xover] scripts/m1/run_decode_diag.sh -> raw/$OUT/s{S}_{model}_{cfg}.txt and results/m1/$OUT.json
H="$(cd "$(dirname "$0")" && pwd)"; B=$H/../../third_party/vlut/build-tools/bin/llama-batched-bench
OUT=${OUT:-decode_diag}; O=$H/raw/$OUT; mkdir -p $O; caffeinate -s -i -w $$ &
if [ $OUT = xover ]; then MODELS="falcon3-1b falcon3-7b"; NPL=2,3,4,5,6,7,8; CF=("tq2:G5_LUT=0" "rl:G5_LUT=1 G5_SHARE=3 G5_MIN_N=1")
else MODELS="falcon3-7b"; NPL=1,2,4,8
  CF=("tq2:G5_LUT=0" "rl:G5_LUT=1 G5_SHARE=3 G5_MIN_N=2" "rl_min5:G5_LUT=1 G5_SHARE=3 G5_MIN_N=5" "sh0:G5_LUT=1 G5_SHARE=0 G5_MIN_N=2" "sdot:G5_LUT=2 G5_MIN_N=2"); fi
n=${#CF[@]}; fwd=$(seq 0 $((n-1)) | xargs); rev=$(seq $((n-1)) -1 0 | xargs)
for s in 1 2; do
  idx=$fwd; [ $s = 2 ] && idx=$rev
  for m in $MODELS; do for i in $idx; do c=${CF[$i]%%:*}; e=${CF[$i]#*:}; sleep 10
    env $e $B -m ${REGLUT_MODELS:-$HOME/ternary_models}/$m/TQ2_0.gguf -c 2048 -b 2048 -ub 512 -npp 8 -ntg 32 -npl $NPL -t 4 > $O/s${s}_${m}_$c.txt 2> $O/s${s}_${m}_$c.err
  done; done
done
python3 - "$O" "$H/../../results/m1/$OUT.json" <<'PY'
import sys, glob, os, re, json, statistics as S, collections
O, out = sys.argv[1], sys.argv[2]; d = collections.defaultdict(lambda: collections.defaultdict(list))
for f in sorted(glob.glob(f"{O}/s*_*.txt")):
    m = re.match(r"s\d+_(falcon3-\w+)_(\w+)\.txt", os.path.basename(f)) or re.match(r"s\d+_()(\w+)\.txt", os.path.basename(f))
    key = (m.group(1) + ":" if m.group(1) else "") + m.group(2)
    for l in open(f):
        p = [x.strip() for x in l.split("|")[1:-1]]
        if len(p) == 10 and p[0].isdigit(): d[key][int(p[2])].append(float(p[7]))  # S_TG t/s
res = {c: {n: {"median": S.median(v), "sessions": v} for n, v in sorted(x.items())} for c, x in sorted(d.items())}
json.dump({"label": "measured, Apple M1 Pro (new unit), llama-batched-bench, TQ2_0 files, 4T, npp 8, ntg 32; decode tokens/s over all sequences (S_TG)", "configs": res}, open(out, "w"), indent=1)
for c, v in res.items(): print(c, " ".join(f"N{n}:{x['median']:.1f}" for n, x in v.items()))
PY
