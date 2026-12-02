"""Summarize the Orin ablation ladder (scripts/orin/raw/ablation, run_e2e.sh OUT=ablation CFGS="s0 s1 s2 s3 s4 s5 l2").
Per (threads, config, N): session values (median of the 3 llama-bench reps is not in the CSV; avg_ts per session is used), median and min over sessions.
Step ratios use medians over sessions, plus the per-session ratio range. Writes results/orin/ablation.json."""
import csv, glob, json, os, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); R = f"{H}/raw/ablation"
DESC = {"s0": "stock TQ2_0 (build-tools, G5_LUT=0)", "s1": "reg-lut GT24 build-tools G5_LUT=1 G5_SHARE=0", "s2": "build-hyb GT16 G5_SHARE=0",
        "s3": "build-hyb G5_SHARE=1", "s4": "build-hyb G5_SHARE=3 (default kernel)", "s5": "build-hyb G5_SHARE=3 G5_BALANCE_X100=100", "l2": "build-hyb G5_SHARE=2"}
STEPS = [("s1", "s0"), ("s2", "s1"), ("s3", "s2"), ("s4", "s3"), ("s4", "s2"), ("s5", "s4"), ("l2", "s2")]
v = {}
for f in sorted(glob.glob(f"{R}/s*_t*_*.csv")):
    s, t, k = os.path.basename(f)[:-4].split("_", 2)
    for row in csv.DictReader(open(f)):
        v.setdefault(t[1:], {}).setdefault(k, {}).setdefault(row["n_prompt"], {})[int(s[1:])] = float(row["avg_ts"])
out = {"label": "measured, Jetson Orin Nano 8GB, 15 W, jetson_clocks, Falcon3-1B TQ2_0, llama-bench -n 0 -r 3, CPU only; value per session = llama-bench avg_ts over 3 reps; 3 interleaved sessions, order reversed in session 2",
       "configs": DESC, "env": open(f"{R}/env.txt").read().strip().splitlines(), "tok_s": {}, "steps": {}}
for t, d in v.items():
    out["tok_s"][t] = {k: {n: {"sessions": [round(x[s], 2) for s in sorted(x)], "median": round(st.median(x.values()), 2), "min": round(min(x.values()), 2)}
                           for n, x in sorted(e.items(), key=lambda z: int(z[0]))} for k, e in d.items()}
    for a, b in STEPS:
        if a in d and b in d:
            out["steps"].setdefault(t, {})[f"{a}/{b}"] = {n: {"median_ratio": round(st.median(d[a][n].values()) / st.median(d[b][n].values()), 3),
                "per_session": [round(d[a][n][s] / d[b][n][s], 3) for s in sorted(d[a][n]) if s in d[b][n]]} for n in d[a] if n in d[b]}
os.makedirs(f"{H}/../../results/orin", exist_ok=True)
json.dump(out, open(f"{H}/../../results/orin/ablation.json", "w"), indent=1)
for t in out["steps"]:
    print("threads", t)
    for k, x in out["tok_s"][t].items(): print(f"  {k}", {n: (c["median"], c["sessions"]) for n, c in x.items()})
    for k, x in out["steps"][t].items(): print(f"  {k}", {n: (c["median_ratio"], c["per_session"]) for n, c in x.items()})
