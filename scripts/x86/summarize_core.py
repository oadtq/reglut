# Summarize raw/core (run_core.sh): per cell the median over reps of tokens/s, then median and min/max over sessions.
# Ratios are per session (kernels interleaved within a session), then median over sessions. Writes results/x86/core_summary.json.
import json, glob, os, re, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, "raw", "core")
CFGS = ["tq2", "rl8", "rl16", "vlut4", "i2s", "tmac", "q4_0"]; PUB = ["tq2", "vlut4", "i2s", "tmac", "q4_0"]
cell = collections.defaultdict(dict)
for f in glob.glob(os.path.join(R, "t*_N*_s*.json")):
    t, c, n, s = re.match(r"t(\d+)_(\w+?)_N(\d+)_s(\d+)\.json", os.path.basename(f)).groups()
    cell[(int(t), int(n), c)][int(s)] = S.median(json.load(open(f))[0]["samples_ts"])
ev = {}
for l in open(os.path.join(R, "events.txt")):
    ms, kind, t, c, n, s = l.split(); ev[(t[1:], c, n[1:], s[1:], kind)] = int(ms)
host = []
for l in open(os.path.join(R, "host.csv")):
    try: host.append([float(x) for x in l.split(",")])
    except ValueError: pass
def hostmean(t, c, n, s):  # mean package W and relative clock % while the cell ran
    a, b = ev[(str(t), c, str(n), str(s), "start")], ev[(str(t), c, str(n), str(s), "end")]
    w = [h for h in host if a <= h[0] <= b + 1000]
    return (S.mean(h[1] for h in w) / 1000, S.mean(h[3] for h in w)) if w else (None, None)
out = {"units": "tokens/s; median over reps, then over sessions", "cells": {}, "ratios": {}}
for t in (1, 2):
    for n in (1, 8, 16, 32, 64, 512):
        for c in CFGS:
            v = cell[(t, n, c)]; hm = [x for x in (hostmean(t, c, n, s) for s in v) if x[0] is not None]
            out["cells"][f"t{t}|N{n}|{c}"] = {"median": S.median(v.values()), "min": min(v.values()), "max": max(v.values()),
                "spread": max(v.values()) / min(v.values()), "sessions": [round(v[s], 2) for s in sorted(v)],
                "pkg_W": S.mean(x[0] for x in hm) if hm else None, "rel_clock": S.mean(x[1] for x in hm) if hm else None}
        ss = sorted(cell[(t, n, "rl8")])
        def per(f):
            r = [f(s) for s in ss]; return {"median": S.median(r), "min": min(r), "max": max(r), "sessions": [round(x, 3) for x in r]}
        best = lambda s: max(cell[(t, n, "rl8")][s], cell[(t, n, "rl16")][s])
        bpub = lambda s: max(cell[(t, n, c)][s] for c in PUB)
        out["ratios"][f"t{t}|N{n}"] = {"best_reglut_over_best_published": per(lambda s: best(s) / bpub(s)),
            **{f"best_reglut_over_{c}": per(lambda s, c=c: best(s) / cell[(t, n, c)][s]) for c in PUB},
            "rl16_over_rl8": per(lambda s: cell[(t, n, "rl16")][s] / cell[(t, n, "rl8")][s]),
            "best_published_by_session": [max(PUB, key=lambda c: cell[(t, n, c)][s]) for s in ss]}
json.dump(out, open(os.path.join(H, "../../results/x86/core_summary.json"), "w"), indent=1)
for t in (1, 2):
    print(f"\n{t}T tok/s   " + "".join(f"{c:>8s}" for c in CFGS) + "  maxspread  best/bestpub [min,max]  bestpub")
    for n in (1, 8, 16, 32, 64, 512):
        cs = [out["cells"][f"t{t}|N{n}|{c}"] for c in CFGS]; r = out["ratios"][f"t{t}|N{n}"]; b = r["best_reglut_over_best_published"]
        print(f"N={n:4d}  " + "".join(f"{x['median']:8.1f}" for x in cs) + f"  {max(x['spread'] for x in cs):5.2f}  {b['median']:.2f} [{b['min']:.2f},{b['max']:.2f}]  {collections.Counter(r['best_published_by_session']).most_common()}")
    for k in ("q4_0", "vlut4", "i2s", "tq2"):
        print(f"  best reg-lut / {k}: " + ", ".join(f"N{n} {out['ratios'][f't{t}|N{n}'][f'best_reglut_over_{k}']['median']:.2f}" for n in (1, 8, 16, 32, 64, 512)))
c = out["cells"].values()
print("\npkg W range", round(min(x["pkg_W"] for x in c), 1), round(max(x["pkg_W"] for x in c), 1), "rel clock range", round(min(x["rel_clock"] for x in c)), round(max(x["rel_clock"] for x in c)))
