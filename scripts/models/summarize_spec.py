#!/usr/bin/env python3
"""Speculative decoding summary for spec.sh output: raw/<TAG>/spec_{tq2,g5}_s*_p*.err and plain_*.csv.
Target steps = n_predict - n_accept (each verify step emits its accepted drafts plus one target token). Per-step time = decode time / steps.
Usage: summarize_spec.py TAG [TAG ...] -> results/m1/spec_summary.json (one entry per tag)"""
import csv, glob, json, os, re, statistics as st, sys
H = os.path.dirname(os.path.abspath(__file__)); res = {}
for tag in sys.argv[1:]:
    D = f"{H}/raw/{tag}"; out = {"env": open(f"{D}/env.txt").read().strip().split("\n")[-1]}
    for cfg in sorted({os.path.basename(f).split("_")[1] for f in glob.glob(f"{D}/spec_*_s*_p*.err")}):
        rows = []
        for f in sorted(glob.glob(f"{D}/spec_{cfg}_s*_p*.err")):
            t = open(f).read(); g = lambda p: float(re.search(p, t).group(1))
            n, sec = re.search(r"decoded +(\d+) tokens in +([\d.]+) seconds", t).groups()
            pred, acc, dr = g(r"n_predict = (\d+)"), g(r"n_accept += (\d+)"), g(r"n_drafted = (\d+)")
            rows.append({"file": os.path.basename(f), "tps": int(n) / float(sec), "accept": acc / dr if dr else 0,
                         "steps": pred - acc, "s_per_step": float(sec) / (pred - acc)})
        plain = [float(r["avg_ts"]) for f in sorted(glob.glob(f"{D}/plain_{cfg}_s*.csv")) for r in csv.DictReader(open(f)) if r.get("model_filename")]
        out[cfg] = {"runs": rows, "tps_median": st.median(r["tps"] for r in rows), "tps_min": min(r["tps"] for r in rows),
                    "accept_rate": st.median(r["accept"] for r in rows), "s_per_step_median": st.median(r["s_per_step"] for r in rows),
                    "plain_decode_tps": plain, "plain_decode_tps_median": st.median(plain) if plain else None}
    cf = [k for k in out if isinstance(out[k], dict)]
    for c in cf:
        if c == "tq2": continue
        out[f"{c}_over_tq2_per_step"] = out["tq2"]["s_per_step_median"] / out[c]["s_per_step_median"]
        out[f"{c}_over_tq2_tps"] = out[c]["tps_median"] / out["tq2"]["tps_median"]
    for c in cf: out[f"{c}_spec_over_plain"] = out[c]["tps_median"] / out[c]["plain_decode_tps_median"]
    res[tag] = out
    print(f"{tag} [{out['env']}]: tps tq2 {out['tq2']['tps_median']:.2f} g5 {out['g5']['tps_median']:.2f} (x{out['g5_over_tq2_tps']:.3f}); "
          f"accept tq2 {out['tq2']['accept_rate']:.3f} g5 {out['g5']['accept_rate']:.3f}; per step tq2 {out['tq2']['s_per_step_median']:.3f} s g5 "
          f"{out['g5']['s_per_step_median']:.3f} s (x{out['g5_over_tq2_per_step']:.3f}); plain tq2 {out['tq2']['plain_decode_tps_median']:.2f} "
          f"g5 {out['g5']['plain_decode_tps_median']:.2f}; spec/plain tq2 {out['tq2_spec_over_plain']:.2f} g5 {out['g5_spec_over_plain']:.2f}")
json.dump({"label": "measured, Apple M1 Pro (new unit), 7B target + 1B draft, 4T, greedy, 128 tokens, 3 prompts x 2 sessions", "tags": res},
          open(f"{H}/../../results/m1/spec_summary.json", "w"), indent=1)
