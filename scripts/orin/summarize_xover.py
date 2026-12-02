"""Summarize scripts/orin/raw/xover (scripts/orin/xover.sh): batched decode S_TG tokens/s per npl and llama-bench prefill tokens/s per N,
Falcon3-1B and 3B, 4 threads, configs tq2 / rl (G5_MIN_N=1) / rldef (default). Measured; median over 2 sessions. Writes results/orin/xover.json."""
import csv, glob, json, os, re, statistics as st, collections
H = os.path.dirname(os.path.abspath(__file__)); O = f"{H}/raw/xover"
bb = collections.defaultdict(lambda: collections.defaultdict(list)); pp = collections.defaultdict(lambda: collections.defaultdict(list))
for f in glob.glob(f"{O}/bb_s*_*.txt"):
    m, c = re.match(r"bb_s\d+_(falcon3-\w+)_(\w+)\.txt", os.path.basename(f)).groups()
    for l in open(f):
        p = [x.strip() for x in l.split("|")[1:-1]]
        if len(p) == 10 and p[0].isdigit(): bb[f"{m}:{c}"][int(p[2])].append(float(p[7]))
for f in glob.glob(f"{O}/pp_s*_*.csv"):
    m, c = re.match(r"pp_s\d+_(falcon3-\w+)_(\w+)\.csv", os.path.basename(f)).groups()
    for r in csv.DictReader(open(f)): pp[f"{m}:{c}"][int(r["n_prompt"])].append(float(r["avg_ts"]))
med = lambda d: {k: {n: {"median": round(st.median(v), 2), "sessions": v} for n, v in sorted(x.items())} for k, x in sorted(d.items())}
out = {"label": "measured, Jetson Orin Nano 15 W, jetson_clocks, 4 threads, hybrid GT16 build; batched = llama-batched-bench npp 8 ntg 32 S_TG tok/s; prefill = llama-bench -p N tok/s",
       "env": open(f"{O}/env.txt").read().strip().splitlines(), "batched": med(bb), "prefill": med(pp), "ratio_rl_over_tq2": {}}
for kind, d in (("batched", out["batched"]), ("prefill", out["prefill"])):
    for m in ("falcon3-1b", "falcon3-3b"):
        for c in ("rl", "rldef"):
            a, b = d.get(f"{m}:{c}"), d.get(f"{m}:tq2")
            if a and b: out["ratio_rl_over_tq2"][f"{kind}:{m}:{c}"] = {n: round(a[n]["median"] / b[n]["median"], 3) for n in a if n in b}
json.dump(out, open(f"{H}/../../results/orin/xover.json", "w"), indent=1)
for k, v in out["ratio_rl_over_tq2"].items(): print(k, v)
