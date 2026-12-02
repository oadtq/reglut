"""Energy per prefill token from powermetrics + llama-bench windows. Writes results/m1/energy.json."""
import re, csv, json, statistics as st, datetime as dt, os, glob
H = os.path.dirname(os.path.abspath(__file__)); R = f"{H}/raw"
txt = open(os.path.expanduser("~/reglut_power.txt")).read()
samples = []  # (end_time, cpu_W, pkg_W)
for blk in txt.split("*** Sampled system activity")[1:]:
    m = re.match(r" \((.+?) \+\d{4}\) \(([\d.]+)ms elapsed\)", blk)
    t = dt.datetime.strptime(m.group(1), "%a %b %d %H:%M:%S %Y").timestamp()
    c = re.search(r"CPU Power: (\d+) mW", blk); p = re.search(r"Combined Power \(CPU \+ GPU \+ ANE\): (\d+) mW", blk)
    if c: samples.append((t, int(c.group(1))/1e3, int(p.group(1))/1e3 if p else None))
win = {}
for name, ev, t in csv.reader(open(f"{R}/windows.tsv"), delimiter="\t"):
    win.setdefault(name, {})[ev] = float(t)
def mean_power(a, b, i):  # 1-s timestamp resolution: trim 1 s each side
    v = [s[i] for s in samples if a + 1 <= s[0] <= b - 1]
    return st.mean(v), len(v)
out = {"label": "measured, steady state = last 70% of 20 timed reps (power: powermetrics cpu_power, 200 ms; time: llama-bench p512, 4 threads, Falcon3-1B)", "cells": {}}
idle = {k: mean_power(v["start"], v["end"], 1)[0] for k, v in win.items() if k.startswith("idle")}
for k in ["tq2", "vlut", "reg", "q4"]:
    rows = []
    for s in (1, 2):
        n = f"{k}_s{s}"
        if n not in win or "end" not in win[n]: continue
        row = next(csv.DictReader(open(f"{R}/{n}.csv")))
        tps = float(row["avg_ts"]); timed = 20 * float(row["avg_ns"]) / 1e9
        e = win[n]["end"]; pw, ns = mean_power(e - 0.7 * timed, e, 1)  # steady state: last 70% of timed reps
        rows.append({"session": s, "cpu_W": round(pw, 2), "n_samples": ns, "tok_s": round(tps, 1),
                     "mJ_per_tok": round(pw / tps * 1e3, 2), "mJ_per_tok_above_idle": round((pw - idle[f"idle_s{s}"]) / tps * 1e3, 2)})
    out["cells"][k] = rows
out["idle_cpu_W"] = {k: round(v, 2) for k, v in idle.items()}
med = {k: st.median(r["mJ_per_tok"] for r in v) for k, v in out["cells"].items() if v}
out["ratio_reg_over"] = {k: round(med["reg"] / med[k], 3) for k in med if k != "reg"}
json.dump(out, open(f"{H}/../../results/m1/energy.json", "w"), indent=1); print(json.dumps(out, indent=1))
