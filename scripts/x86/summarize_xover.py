#!/usr/bin/env python3
"""Summarize scripts/x86/raw/xover/ into results/x86/xover.json: per model and config, decode tokens/s (S_TG, llama-batched-bench)
per npl and prefill tokens/s (llama-bench -p N) per N, median over sessions, and the crossover N* (smallest N from which the best
reg-lut config beats TQ2_0 at every larger N tested). Usage: python3 scripts/x86/summarize_xover.py"""
import glob, json, os, re, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(H, "raw", "xover")
bb = collections.defaultdict(lambda: collections.defaultdict(list)); lb = collections.defaultdict(lambda: collections.defaultdict(list))
for f in glob.glob(f"{O}/bb_s*_*.txt"):
    m, c = re.match(r"bb_s\d+_(falcon3-\w+)_(\w+)\.txt", os.path.basename(f)).groups()
    for l in open(f):
        p = [x.strip() for x in l.split("|")[1:-1]]
        if len(p) == 10 and p[0].isdigit(): bb[(m, c)][int(p[2])].append(float(p[7]))
for f in glob.glob(f"{O}/lb_s*_*.json"):
    m, c = re.match(r"lb_s\d+_(falcon3-\w+)_(\w+)\.json", os.path.basename(f)).groups()
    for r in json.load(open(f)): lb[(m, c)][r["n_prompt"]].append(S.median(r["samples_ts"]))
def xover(d, m):
    ns = sorted(d[(m, "tq2")]); med = lambda c, n: S.median(d[(m, c)][n]) if d[(m, c)].get(n) else 0
    win = [max(med("rl8", n), med("rl16", n)) > med("tq2", n) for n in ns]
    return next((ns[i] for i in range(len(ns)) if all(win[i:])), None)
res = {"label": "measured, i7-1265U WSL2, 2T, TQ2_0 files; decode = llama-batched-bench npp 8 ntg 32 S_TG t/s over all sequences, "
                "prefill = llama-bench -p N -r 5 median samples_ts; median over 2 sessions; reg-lut forced on (G5_MIN_N=1)"}
for name, d in (("decode", bb), ("prefill", lb)):
    res[name] = {f"{m}:{c}": {n: {"median": round(S.median(v), 2), "sessions": v} for n, v in sorted(x.items())} for (m, c), x in sorted(d.items())}
    res[name + "_xover"] = {m: xover(d, m) for m in ("falcon3-1b", "falcon3-7b") if (m, "tq2") in d}
MD = os.path.join(H, "raw", "mindef")  # check at the new default (run_core.sh OUT=mindef, no G5_MIN_N): rl8 / tq2 per session
if os.path.isdir(MD):
    md = lambda c, n, s: S.median(json.load(open(os.path.join(MD, f"t2_{c}_N{n}_s{s}.json")))[0]["samples_ts"])
    res["at_default"] = {"label": "measured, Falcon3-1B 2T, llama-bench -p N -r 10, rl8 at the default G5_MIN_N = 6 over tq2, per session (2 sessions reversed)",
                         **{str(n): [round(md("rl8", n, s) / md("tq2", n, s), 3) for s in (1, 2)] for n in (4, 5, 6, 8)}}
json.dump(res, open(os.path.join(H, "..", "..", "results", "x86", "xover.json"), "w"), indent=1)
print(json.dumps({k: v for k, v in res.items() if k.endswith("xover")}))
