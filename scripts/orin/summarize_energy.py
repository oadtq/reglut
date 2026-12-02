"""Energy per prefill token on Jetson Orin from tegrastats + llama-bench windows. Writes results/orin/energy.json.
Power is averaged over the last 70% of the 20 timed reps (steady state), as on the M1 (scripts/energy/summarize.py).
tegrastats timestamps have 1 s resolution, so 1 s is trimmed at each window edge."""
import csv, datetime as dt, json, os, re, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); P = os.environ.get("P", "512"); REPS = int(os.environ.get("REPS", "20"))
TAG = os.environ.get("ETAG") or ("energy" if P == "512" else f"energy_p{P}"); R = f"{H}/raw/{TAG}"
RAILS = ["VDD_IN", "VDD_CPU_GPU_CV", "VDD_SOC"]
samples = []  # (t, {rail: W})
for line in open(f"{R}/tegrastats.log"):
    m = re.match(r"(\d\d-\d\d-\d{4} \d\d:\d\d:\d\d)", line)
    if not m: continue
    t = dt.datetime.strptime(m.group(1), "%m-%d-%Y %H:%M:%S").timestamp()
    samples.append((t, {r: int(re.search(rf"{r} (\d+)mW", line).group(1)) / 1e3 for r in RAILS}))
win = {}
for name, ev, t in csv.reader(open(f"{R}/windows.tsv"), delimiter="\t"):
    win.setdefault(name, {})[ev] = float(t)
def mean_power(a, b):
    v = [p for t, p in samples if a + 1 <= t <= b - 1]
    return {r: st.mean(x[r] for x in v) for r in RAILS}, len(v)
idle = {k: mean_power(v["start"], v["end"])[0] for k, v in win.items() if k.startswith("idle")}
out = {"label": "measured, Jetson Orin Nano 8GB, steady state = last 70% of the timed reps; power: tegrastats 200 ms (VDD_IN board input, VDD_CPU_GPU_CV shared CPU+GPU rail); time: llama-bench, Falcon3-1B", "prompt_tokens": int(P), "reps": REPS,
       "env": open(f"{R}/env.txt").read().strip().splitlines(), "idle_W": {k: {r: round(x, 3) for r, x in v.items()} for k, v in idle.items()}, "cells": {}}
for k in ["tq2", "vlut", "reg", "reg16", "hyb", "q4"]:
    rows = []
    for n in sorted(x for x in win if x.startswith(k + "_s")):
        if "end" not in win[n]: continue
        s = n.split("_s")[1]; row = next(csv.DictReader(open(f"{R}/{n}.csv")))
        tps = float(row["avg_ts"]); timed = REPS * float(row["avg_ns"]) / 1e9; e = win[n]["end"]
        pw, ns = mean_power(e - 0.7 * timed, e); il = idle[f"idle_s{s}"]
        rows.append({"session": int(s), "tok_s": round(tps, 2), "n_samples": ns, **{f"{r}_W": round(pw[r], 3) for r in RAILS},
                     "mJ_per_tok_VDD_IN": round(pw["VDD_IN"] / tps * 1e3, 2), "mJ_per_tok_CPU_GPU_CV": round(pw["VDD_CPU_GPU_CV"] / tps * 1e3, 2),
                     "mJ_per_tok_VDD_IN_above_idle": round((pw["VDD_IN"] - il["VDD_IN"]) / tps * 1e3, 2)})
    if rows: out["cells"][k] = rows
for key in ["mJ_per_tok_VDD_IN", "mJ_per_tok_CPU_GPU_CV", "mJ_per_tok_VDD_IN_above_idle"]:
    med = {k: st.median(r[key] for r in v) for k, v in out["cells"].items()}
    for ref in [x for x in ("reg", "reg16", "hyb") if x in med]: out[f"ratio_{ref}_over__{key}"] = {k: round(med[ref] / med[k], 3) for k in med if k != ref}
os.makedirs(f"{H}/../../results/orin", exist_ok=True)
json.dump(out, open(f"{H}/../../results/orin/{TAG}.json", "w"), indent=1); print(json.dumps(out, indent=1))
