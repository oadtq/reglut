# Summarise scripts/models/raw/<tag>/ into one dict per model (used by results/m1/models.json). Times in ms = N / (t/s) * 1000.
import csv, glob, json, re, statistics as st, sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
def bench(tag):
    out = {}
    for cfg in ("tq2", "g5"):
        for f in sorted(glob.glob(f"{HERE}/raw/{tag}/bench_{cfg}_s*.csv")):
            for r in csv.DictReader(open(f)):
                if not r.get("model_filename"): continue
                n = int(r["n_prompt"])  # one value per session = mean over its 3 reps (llama-bench -r 3), ms per N-token pass
                out.setdefault(cfg, {}).setdefault(n, []).append(float(r["avg_ns"]) / 1e6)
    res = {}
    for n in (1, 8, 64):
        row = {}
        for cfg in ("tq2", "g5"):
            v = out.get(cfg, {}).get(n, [])
            if v: row[cfg] = {"n": len(v), "min_ms": min(v), "median_ms": st.median(v), "max_ms": max(v)}
        if "tq2" in row and "g5" in row:
            row["speedup_min"] = row["tq2"]["min_ms"] / row["g5"]["min_ms"]; row["speedup_median"] = row["tq2"]["median_ms"] / row["g5"]["median_ms"]
        res[n] = row
    return res
def ppl(tag):
    d = {}
    for cfg in ("tq2", "g5"):
        p = f"{HERE}/raw/{tag}/ppl_{cfg}.out"
        t = open(p).read() + open(p.replace(".out", ".err")).read() if os.path.exists(p) else ""
        m = re.search(r"Final estimate: PPL = ([\d.]+)", t)
        if m: d[cfg] = float(m.group(1))
    return d
if __name__ == "__main__":
    for tag in sys.argv[1:]:
        print(tag, json.dumps({"bench": bench(tag), "ppl": ppl(tag)}, indent=1))

def spec():
    out = {}
    for cfg in ("tq2", "g5"):
        rows = []
        for f in sorted(glob.glob(f"{HERE}/raw/spec/spec_{cfg}_s*_p*.err")):
            t = open(f).read()
            g = lambda pat: float(re.search(pat, t).group(1))
            rows.append({"file": os.path.basename(f), "tps": g(r"decoded +\d+ tokens in +[\d.]+ seconds, speed: +([\d.]+)"), "n_predict": g(r"n_predict = (\d+)"),
                         "n_drafted": g(r"n_drafted = (\d+)"), "n_accept": g(r"n_accept += (\d+)")})
        plain = []
        for f in sorted(glob.glob(f"{HERE}/raw/spec/plain_{cfg}_s*.csv")):
            plain += [float(r["avg_ts"]) for r in csv.DictReader(open(f)) if r.get("model_filename")]
        out[cfg] = {"runs": rows, "tps_median": st.median(r["tps"] for r in rows), "tps_min": min(r["tps"] for r in rows),
                    "accept_rate": sum(r["n_accept"] for r in rows) / sum(r["n_drafted"] for r in rows),
                    "tokens_per_target_step": 1 + 8 * sum(r["n_accept"] for r in rows) / sum(r["n_drafted"] for r in rows),
                    "plain_decode_tps_session_means": plain}
    return out
