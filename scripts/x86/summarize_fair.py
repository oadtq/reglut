# Summarize raw/fair (run_core.sh with FA=off, CFGS="rl16 rl8 vlut4 i2s q4_0 q4_0nr", 2T, N = 8/64/512, 3 sessions).
# Per cell: median over reps, then over sessions. Ratios are per session, then median and range. Writes results/x86/fair_summary.json.
import json, glob, os, re, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, "raw", "fair")
c = collections.defaultdict(dict)
for f in glob.glob(os.path.join(R, "t2_*_N*_s*.json")):
    k, n, s = re.match(r"t2_(\w+?)_N(\d+)_s(\d+)\.json", os.path.basename(f)).groups()
    c[(int(n), k)][int(s)] = S.median(json.load(open(f))[0]["samples_ts"])
core = json.load(open(os.path.join(H, "../../results/x86/core_summary.json")))["cells"]
out = {"units": "tokens/s, 2T; median over reps, then over sessions", "cells": {}, "ratios": {}}
for n in (8, 64, 512):
    ss = sorted(c[(n, "rl8")])
    def per(f):
        r = [f(s) for s in ss]; return {"median": S.median(r), "min": min(r), "max": max(r)}
    best = lambda s: max(c[(n, "rl8")][s], c[(n, "rl16")][s])
    out["cells"][f"N{n}"] = {k: {"median": S.median(v.values()), "sessions": [round(v[s], 2) for s in sorted(v)]}
                            for (nn, k), v in c.items() if nn == n}
    med = lambda k: out["cells"][f"N{n}"][k]["median"]
    out["ratios"][f"N{n}"] = {
        "best_reglut_over_q4_0": per(lambda s: best(s) / c[(n, "q4_0")][s]),
        "best_reglut_over_best_published": per(lambda s: best(s) / max(c[(n, k)][s] for k in ("vlut4", "i2s", "q4_0"))),
        "q4_0_repack_off_over_on": per(lambda s: c[(n, "q4_0nr")][s] / c[(n, "q4_0")][s]),
        # Cross-run ratios: confounded by host power state, see RESULTS 2.7.
        "i2s_fa_off_over_core_auto": med("i2s") / core[f"t2|N{n}|i2s"]["median"],
        "q4_0_fa_off_over_core_auto": med("q4_0") / core[f"t2|N{n}|q4_0"]["median"]}
json.dump(out, open(os.path.join(H, "../../results/x86/fair_summary.json"), "w"), indent=1)
for n, r in out["ratios"].items():
    print(n, {k: round(v["median"], 2) if isinstance(v, dict) else round(v, 2) for k, v in r.items()})
