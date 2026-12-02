"""Speculative decoding on Jetson Orin (scripts/orin/spec.sh): Falcon3-7B target + 1B draft, draft 8, greedy, 128 tokens, 3 prompts x sessions.
Writes results/orin/spec.json. Measured; tps = llama-speculative-simple 'decoded ... speed'; plain = llama-bench -n 128 tg tok/s per session."""
import csv, glob, json, os, re, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); TAG = os.environ.get("TAG", "spec"); R = f"{H}/raw/{TAG}"; out = {"label": "measured, Jetson Orin Nano 8GB, 6 threads, 15 W, jetson_clocks", "env": open(f"{R}/env.txt").read().strip().splitlines()}
for cfg in ("tq2", "reg16"):
    rows = []
    for f in sorted(glob.glob(f"{R}/spec_{cfg}_s*_p*.err")):
        t = open(f).read(); g = lambda p: float(re.search(p, t).group(1))
        rows.append({"file": os.path.basename(f), "tps": g(r"decoded +\d+ tokens in +[\d.]+ seconds, speed: +([\d.]+)"), "n_dec": g(r"decoded +(\d+) tokens"), "sec": g(r"decoded +\d+ tokens in +([\d.]+) seconds"),
                     "n_drafted": g(r"n_drafted += (\d+)"), "n_accept": g(r"n_accept += (\d+)")})
    plain = [float(r["avg_ts"]) for f in sorted(glob.glob(f"{R}/plain_{cfg}_s*.csv")) for r in csv.DictReader(open(f)) if r.get("model_filename")]
    out[cfg] = {"runs": rows, "spec_tps_pooled": sum(r["n_dec"] for r in rows) / sum(r["sec"] for r in rows), "spec_tps_min": min(r["tps"] for r in rows), "spec_tps_max": max(r["tps"] for r in rows),
                "accept_rate": round(sum(r["n_accept"] for r in rows) / sum(r["n_drafted"] for r in rows), 4), "plain_decode_tps": plain}
    out[cfg]["spec_over_plain"] = round(out[cfg]["spec_tps_pooled"] / st.median(plain), 3)
out["reg16_over_tq2_spec"] = round(out["reg16"]["spec_tps_pooled"] / out["tq2"]["spec_tps_pooled"], 3)
json.dump(out, open(f"{H}/../../results/orin/{TAG}.json", "w"), indent=1)
for c in ("tq2", "reg16"): print(c, {k: v for k, v in out[c].items() if k != "runs"})
print("reg16/tq2 spec", out["reg16_over_tq2_spec"])
