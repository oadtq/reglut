"""Summaries of the x86 runs beyond the 1B core run: Falcon3-3B/7B p512 (run_core.sh OUT=m3b/m7b), speculative decoding (spec.sh)
and package energy (energy.sh). Medians over reps then sessions; ratios per session, then median [min, max].
Usage: python3 summarize_extra.py [m3b m7b spec energy]  -> results/x86/<name>.json"""
import glob, json, os, re, sys, statistics as S
H = os.path.dirname(os.path.abspath(__file__)); RES = f"{H}/../../results/x86"
WSL = "i7-1265U under WSL2, 2 threads unpinned; package power and relative clock are Windows-side counters"

def host(d):
    rows = []
    for l in open(f"{d}/host.csv"):
        try: rows.append([float(x) for x in l.split(",")])
        except ValueError: pass
    return rows

def window(rows, a, b):  # mean package W, relative clock %, total CPU % over [a, b] ms
    w = [h for h in rows if a <= h[0] <= b]
    return {"pkg_W": round(S.mean(h[1] for h in w) / 1000, 2), "rel_clock": round(S.mean(h[3] for h in w)), "cpu_pct": round(S.mean(h[2] for h in w), 1), "n": len(w)} if w else None

def events(d):  # [(ms, kind, key)]
    return [(int(p[0]), p[1], " ".join(p[2:])) for p in (l.split() for l in open(f"{d}/events.txt"))]

def spans(d):
    start, out = {}, {}
    for ms, kind, key in events(d):
        if kind == "start": start[key] = ms
        else: out[key] = (start[key], ms)
    return out

def stat(v): return {"median": round(S.median(v), 3), "min": round(min(v), 3), "max": round(max(v), 3), "sessions": [round(x, 3) for x in v]}

def bench_cells(d):
    cell = {}
    for f in glob.glob(f"{d}/t2_*_N512_s*.json"):
        c, s = re.match(r"t2_(\w+?)_N512_s(\d+)\.json", os.path.basename(f)).groups()
        cell.setdefault(c, {})[int(s)] = S.median(json.load(open(f))[0]["samples_ts"])
    return cell

def prefill(name):
    d = f"{H}/raw/{name}"; cell = bench_cells(d); sp = spans(d); rows = host(d); ss = sorted(cell["rl8"]); rl = [c for c in cell if c.startswith("rl")]
    out = {"label": f"measured, {WSL}; prefill of 512 tokens, tokens/s; best reg-lut over {'/'.join(sorted(rl))}", "cells": {}, "ratios": {}}
    for c, v in cell.items():
        hw = [window(rows, *sp[f"t2 {c} N512 s{s}"]) for s in ss]
        out["cells"][c] = {**stat([v[s] for s in ss]), "pkg_W": round(S.mean(h["pkg_W"] for h in hw if h), 1), "rel_clock": round(S.mean(h["rel_clock"] for h in hw if h))}
    best = {s: max(cell[c][s] for c in rl) for s in ss}
    for c in ("tq2", "vlut4", "i2s", "q4_0"):
        out["ratios"][f"best_reglut_over_{c}"] = stat([best[s] / cell[c][s] for s in ss])
    out["ratios"]["best_reglut_over_best_published"] = stat([best[s] / max(cell[c][s] for c in ("tq2", "vlut4", "i2s", "q4_0")) for s in ss])
    return out

def spec():
    d = f"{H}/raw/spec"; out = {"label": f"measured, {WSL}; Falcon3-7B target + 1B draft, 128 new tokens, 3 prompts", "settings": {}, "plain_decode": {}}
    sp = spans(d); rows = host(d)
    hw = [window(rows, *v) for v in sp.values()]; hw = [h for h in hw if h]
    out["host"] = {k: [min(h[k] for h in hw), max(h[k] for h in hw)] for k in ("pkg_W", "rel_clock")}
    for c in ("tq2", "rl8"):
        per = {}
        for f in sorted(glob.glob(f"{d}/plain_{c}_s*.json")):
            per[int(f.split("_s")[-1][:-5])] = S.median(json.load(open(f))[0]["samples_ts"])
        out["plain_decode"][c] = stat([per[s] for s in sorted(per)])
    for tag in ("d3", "p75"):
        r = {}
        for c in ("tq2", "rl8"):
            runs = []
            for f in sorted(glob.glob(f"{d}/{tag}_{c}_s*_p*.err")):
                t = open(f).read(); g = lambda p: float(re.search(p, t).group(1))
                s, p = map(int, re.search(r"_s(\d+)_p(\d+)\.err", f).groups())
                runs.append({"s": s, "p": p, "tps": g(r"decoded +\d+ tokens in +[\d.]+ seconds, speed: +([\d.]+)"), "n_dec": g(r"decoded +(\d+) tokens"),
                             "sec": g(r"decoded +\d+ tokens in +([\d.]+) seconds"), "n_drafted": g(r"n_drafted += (\d+)"), "n_accept": g(r"n_accept += (\d+)"),
                             "text": open(f[:-4] + ".out").read()})
            ss = sorted({x["s"] for x in runs})
            pooled = [sum(x["n_dec"] for x in runs if x["s"] == s) / sum(x["sec"] for x in runs if x["s"] == s) for s in ss]
            r[c] = {"tps": stat(pooled), "accept_rate": round(sum(x["n_accept"] for x in runs) / sum(x["n_drafted"] for x in runs), 4),
                    "spec_over_plain": stat([a / out["plain_decode"][c]["sessions"][i] for i, a in enumerate(pooled)]), "runs": runs}
        r["rl8_over_tq2"] = stat([b / a for a, b in zip(r["tq2"]["tps"]["sessions"], r["rl8"]["tps"]["sessions"])])
        r["same_text_tq2_rl8"] = [a["text"] == b["text"] for a, b in zip(r["tq2"]["runs"], r["rl8"]["runs"])]
        for c in ("tq2", "rl8"):
            for x in r[c]["runs"]: del x["text"]
        out["settings"][tag] = r
    return out

def energy(name="energy"):
    d = f"{H}/raw/{name}"; cell = bench_cells(d); sp = spans(d); rows = host(d); ss = sorted(cell["rl8"])
    ends = sorted(b for a, b in sp.values())
    out = {"label": f"measured, {WSL}; Falcon3-1B p512; J/token = mean package W while the process ran (first 8 s and last 1 s dropped) / tokens/s", "cells": {}, "ratios": {}}
    idle = []
    for a, b in sp.values():  # 15 s before each start: the cooldown
        w = window(rows, a - 15000, a - 500)
        if w: idle.append(w["pkg_W"])
    out["idle_pkg_W"] = stat(idle)
    J = {}
    for c, v in cell.items():
        w = [window(rows, sp[f"t2 {c} N512 s{s}"][0] + 8000, sp[f"t2 {c} N512 s{s}"][1] - 1000) for s in ss]
        J[c] = [x["pkg_W"] / v[s] for x, s in zip(w, ss)]
        out["cells"][c] = {"J_per_token": stat(J[c]), "pkg_W": stat([x["pkg_W"] for x in w]), "tok_s": stat([v[s] for s in ss]),
                           "rel_clock": stat([x["rel_clock"] for x in w]), "power_samples": [x["n"] for x in w]}
    for r in [c for c in cell if c.startswith("rl")]:
        for c in ("tq2", "vlut4", "q4_0"):
            out["ratios"][f"{r}_over_{c}_J"] = stat([a / b for a, b in zip(J[r], J[c])])
    return out

for name in sys.argv[1:] or ["m3b", "m7b", "spec", "energy"]:
    o = prefill(name) if name.startswith(("m3b", "m7b")) else energy(name) if name.startswith("energy") else spec()
    json.dump(o, open(f"{RES}/{name}.json", "w"), indent=1)
    o = json.loads(json.dumps(o))
    for st in o.get("settings", {}).values():
        for c in ("tq2", "rl8"): del st[c]["runs"]
    print(name, json.dumps(o))
