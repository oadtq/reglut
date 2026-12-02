#!/usr/bin/env python3
"""Summarize a run_core.sh output dir: per cell the median over reps of tokens/s per session, then median / min / max over sessions.
Ratios are per session (configs interleaved within a session), then median over sessions. Host load and top process are averaged
over each cell's run window. Usage: summarize_core.py OUT [REF=rl] [PUBLISHED=tq2,vlut4,q4_0]  -> results/m1/<OUT>_summary.json"""
import json, glob, os, re, sys, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1]; R = os.path.join(H, "raw", OUT)
REF = sys.argv[2] if len(sys.argv) > 2 else "rl"
PUB = (sys.argv[3] if len(sys.argv) > 3 else "tq2,vlut4,q4_0").split(",")
cell = collections.defaultdict(dict); bad = []
for f in glob.glob(os.path.join(R, "t*_N*_s*.json")):
    t, c, n, s = re.match(r"t(\d+)_(\w+?)_N(\d+)_s(\d+)\.json", os.path.basename(f)).groups()
    try: cell[(int(t), int(n), c)][int(s)] = S.median(json.load(open(f))[0]["samples_ts"])
    except Exception: bad.append(os.path.basename(f))
ev = {}
for l in open(os.path.join(R, "events.txt")):
    p = l.split()
    if len(p) == 6: ev[(p[2][1:], p[3], p[4][1:], p[5][1:], p[1])] = int(p[0])
host = []
for l in open(os.path.join(R, "host.csv")):
    p = l.strip().split(",")
    try: host.append((int(p[0]), float(p[1]), p[2], float(p[3])))
    except (ValueError, IndexError): pass
def window(t, c, n, s):
    a, b = ev.get((str(t), c, str(n), str(s), "start")), ev.get((str(t), c, str(n), str(s), "end"))
    return [h for h in host if a and b and a <= h[0] <= b + 2000]
TS = sorted({k[0] for k in cell}); NS = sorted({k[1] for k in cell}); CF = sorted({k[2] for k in cell})
out = {"label": "measured, Apple M1 Pro (new unit), macOS, CPU only", "units": "tokens/s; median over reps, then over sessions",
       "machine": open(os.path.join(R, "machine.txt")).read().split("\n"), "unparsed_files": bad, "cells": {}, "ratios": {}}
for t in TS:
    for n in NS:
        for c in CF:
            v = cell.get((t, n, c))
            if not v: continue
            w = [h for s in v for h in window(t, c, n, s)]
            tops = collections.Counter(h[2] for h in w if h[3] > 20)
            out["cells"][f"t{t}|N{n}|{c}"] = {"median": S.median(v.values()), "min": min(v.values()), "max": max(v.values()),
                "spread": max(v.values()) / min(v.values()), "sessions": [round(v[s], 2) for s in sorted(v)],
                "load1_mean": round(S.mean(h[1] for h in w), 2) if w else None,
                "top_other_process_over_20pct": dict(tops.most_common(3))}
        if (t, n, REF) not in cell: continue
        ss = sorted(cell[(t, n, REF)])
        def per(f):
            r = [f(s) for s in ss if f(s) is not None]
            return {"median": S.median(r), "min": min(r), "max": max(r), "sessions": [round(x, 3) for x in r]} if r else None
        pub = [c for c in PUB if (t, n, c) in cell]
        rat = {f"{REF}_over_{c}": per(lambda s, c=c: cell[(t, n, REF)][s] / cell[(t, n, c)][s] if s in cell[(t, n, c)] else None)
               for c in CF if c != REF}
        if pub:
            bp = lambda s: max(cell[(t, n, c)][s] for c in pub if s in cell[(t, n, c)])
            rat[f"{REF}_over_best_published"] = per(lambda s: cell[(t, n, REF)][s] / bp(s))
            rat["best_published_by_session"] = [max(pub, key=lambda c: cell[(t, n, c)].get(s, 0)) for s in ss]
        out["ratios"][f"t{t}|N{n}"] = rat
os.makedirs(os.path.join(H, "../../results/m1"), exist_ok=True)
json.dump(out, open(os.path.join(H, f"../../results/m1/{OUT}_summary.json"), "w"), indent=1)
for t in TS:
    print(f"\n{t}T tok/s (median over sessions; max spread)\n{'N':>5}" + "".join(f"{c:>9s}" for c in CF) + "   spread  " + f"{REF}/best_pub [min,max]  best_pub")
    for n in NS:
        row = [out["cells"].get(f"t{t}|N{n}|{c}") for c in CF]
        r = out["ratios"].get(f"t{t}|N{n}", {}); b = r.get(f"{REF}_over_best_published")
        print(f"{n:>5}" + "".join(f"{x['median']:9.1f}" if x else f"{'-':>9s}" for x in row)
              + f"   {max(x['spread'] for x in row if x):.3f}  "
              + (f"{b['median']:.3f} [{b['min']:.3f},{b['max']:.3f}]  {','.join(r['best_published_by_session'])}" if b else ""))
if bad: print("UNPARSED:", bad)
