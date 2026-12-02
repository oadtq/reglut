"""Summarize scripts/orin/raw/e2e: tokens/s per (threads, config, N), min-time (= max tokens/s) and median over sessions.
Writes results/orin/e2e.json. GOPS (calculated) = 2 x 1.1325e9 ternary parameters x tokens/s / 1e9, as on the M1 (RESULTS 1.7)."""
import csv, glob, json, os, statistics as st
PARAMS = {"falcon3-1b": 1.1325e9}.get(os.environ.get("MODEL", "falcon3-1b"), float("nan"))  # ternary params (GOPS only for 1B)
H = os.path.dirname(os.path.abspath(__file__)); R = f"{H}/raw/{os.environ.get('OUT', 'e2e')}"
cells = {}
for f in sorted(glob.glob(f"{R}/s*_t*_*.csv")):
    s, t, k = os.path.basename(f)[:-4].split("_", 2)
    for row in csv.DictReader(open(f)):
        cells.setdefault(t[1:], {}).setdefault(k, {}).setdefault(row["n_prompt"], []).append(float(row["avg_ts"]))
out = {"label": "measured, Jetson Orin Nano 8GB, llama-bench -n 0 -r 3, CPU only; best = max tokens/s over sessions; model " + os.environ.get("MODEL", "falcon3-1b"),
       "env": open(f"{R}/env.txt").read().strip().splitlines(), "tok_s": {}, "ratios_best": {}}
for t, d in cells.items():
    out["tok_s"][t] = {k: {n: dict(best=round(max(v), 2), median=round(st.median(v), 2), n_sessions=len(v)) for n, v in sorted(x.items(), key=lambda z: int(z[0]))} for k, x in d.items()}
    for ref in [x for x in ("reg", "reg16", "regbal", "hyb") if x in d]:
        out["ratios_best"].setdefault(t, {}).update({f"{ref}/{k}": {n: round(max(d[ref][n]) / max(d[k][n]), 3) for n in d[ref] if n in d[k]} for k in d if k != ref})
        out.setdefault("ratios_median", {}).setdefault(t, {}).update({f"{ref}/{k}": {n: round(st.median(d[ref][n]) / st.median(d[k][n]), 3) for n in d[ref] if n in d[k]} for k in d if k != ref})
    out.setdefault("gops_best", {})[t] = {k: {n: round(2 * PARAMS * max(v) / 1e9, 1) for n, v in x.items()} for k, x in d.items()}
os.makedirs(f"{H}/../../results/orin", exist_ok=True)
json.dump(out, open(f"{H}/../../results/orin/{os.environ.get('OUT', 'e2e')}.json", "w"), indent=1)
for t in out["tok_s"]:
    print(f"threads {t}")
    for k, v in out["tok_s"][t].items(): print(f"  {k:5s}", {n: (c['best'], c['median']) for n, c in v.items()})
    for k, v in out["ratios_best"].get(t, {}).items(): print(f"  {k}", v)
