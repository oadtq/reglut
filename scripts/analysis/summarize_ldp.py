"""Summarize bench/ldp_probe_neon.cpp runs (measured, 1 thread): products per cycle of each lookup inner loop
in isolation, tables in L1; the Vec-LUT loop also at real per-thread row counts (nc), whose partial sums may leave L1. Writes results/{dev}/ldp_probe.json with min/median/max over sessions."""
import json, pathlib, statistics as st
R = pathlib.Path(__file__).resolve().parents[2] / "results"
for dev in ["m1", "orin"]:
    rows = {}
    for f in sorted((R / dev / "raw_ldp").glob("s*.jsonl")) + sorted((R / dev / "raw_ldp_nc").glob("s*.jsonl")):
        for l in open(f):
            j = json.loads(l); k = j["form"] + (f"_{j['footprint_kb']:.0f}KB" if "footprint_kb" in j else "") + (f"_nc{j['nc']}" if "nc" in j else "")
            rows.setdefault(k, []).append(j.get("products_per_cycle", j.get("products_per_cycle_g5")))
    out = {"label": "measured, 1 thread, bench/ldp_probe_neon.cpp, best of 5 reps per session",
           "products_per_cycle": {k: {"min": min(v), "median": st.median(v), "max": max(v), "sessions": len(v)} for k, v in rows.items()}}
    json.dump(out, open(R / dev / "ldp_probe.json", "w"), indent=1)
    print(dev, {k: round(v["median"], 1) for k, v in out["products_per_cycle"].items()})
