#!/usr/bin/env python3
"""x86 BitNet b1.58 2B4T p512 prefill and perplexity (scripts/x86/bitnet2b4t.sh) -> results/x86/<OUT>.json.
Value per session = median of llama-bench samples_ts; ratios are per session, then median [min, max]; best reg-lut = best rl* config
in each session. Usage: python3 summarize_bitnet2b4t.py [OUT]   (default bitnet2b4t_rc; raw files in scripts/x86/raw/<OUT>/)"""
import glob, json, os, re, sys, statistics as S
H = os.path.dirname(os.path.abspath(__file__)); name = (sys.argv[1:] or ["bitnet2b4t_rc"])[0]; d = f"{H}/raw/{name}"
per = {}
for f in glob.glob(f"{d}/p512_*_s*.json"):
    c, s = re.match(r"p512_(\w+?)_s(\d+)\.json", os.path.basename(f)).groups()
    per.setdefault(c, {})[int(s)] = S.median(json.load(open(f))[0]["samples_ts"])
ss = sorted(set.intersection(*(set(v) for v in per.values())))
stat = lambda v: {"median": round(S.median(v), 3), "min": round(min(v), 3), "max": round(max(v), 3), "sessions": [round(x, 3) for x in v]}
cells = {}
for c, v in per.items():
    cells[c] = {"p512_sessions": [round(v[s], 3) for s in ss], "p512_median": round(S.median(v[s] for s in ss), 3), "p512_min": round(min(v[s] for s in ss), 3)}
    for g in (f"{d}/ppl_{c}.log", f"{H}/raw/bitnet2b4t/ppl_{c}.log"):  # perplexity is not timed: reuse the first run's log if this run has none
        m = os.path.exists(g) and re.search(r"Final estimate: PPL = ([\d.]+)", open(g, errors="replace").read())
        if m: cells[c]["ppl_c256_8chunks"] = float(m.group(1)); break
rl = [c for c in per if c.startswith("rl")]
best = {s: max(per[c][s] for c in rl) for s in ss}
out = {"label": f"measured, i7-1265U under WSL2, 2 threads unpinned; BitNet b1.58 2B4T rev 276681394656; p512 llama-bench -fa off -r 3, value per session = median of samples_ts, {len(ss)} interleaved sessions; perplexity WikiText-2 c256 8 chunks 2T; i2s = bitnet.cpp build-relu2 with --override-kv tokenizer.ggml.pre=str:llama-bpe; q4_0 = patched vlut fork; scripts/x86/bitnet2b4t.sh OUT={name}; best reg-lut over {'/'.join(sorted(rl))}",
       "cells": cells, "best_reglut_over": {c: stat([best[s] / per[c][s] for s in ss]) for c in per if c not in rl},
       "notes": ["token_embd q4_K in TQ2_0 (also used by reg-lut); q6_K output in TQ2_0, I2_V_4, Q4_0 (RESULTS 2.10)"]}
json.dump(out, open(f"{H}/../../results/x86/{name}.json", "w"), indent=1); print(json.dumps(out, indent=1))
