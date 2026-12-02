"""Energy re-run with the hybrid-split kernel (RESULTS 5.22): runs summarize_energy.py for raw/energy_hyb_p{8,64,512},
then merges them into results/orin/energy_hyb.json with per-session values, median and min over the 2 sessions, and idle power."""
import json, os, statistics as st, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); RO = f"{H}/../../results/orin"; out = {"by_N": {}}
KEYS = ["tok_s", "VDD_IN_W", "VDD_CPU_GPU_CV_W", "mJ_per_tok_VDD_IN", "mJ_per_tok_VDD_IN_above_idle", "mJ_per_tok_CPU_GPU_CV"]
for P, REPS in [("8", "300"), ("64", "60"), ("512", "20")]:
    tag = f"energy_hyb_p{P}"
    subprocess.run([sys.executable, f"{H}/summarize_energy.py"], env={**os.environ, "P": P, "REPS": REPS, "ETAG": tag}, check=True, stdout=subprocess.DEVNULL)
    d = json.load(open(f"{RO}/{tag}.json")); os.remove(f"{RO}/{tag}.json")
    out["label"] = d["label"]; out.setdefault("env", d["env"])
    cells = {k: {key: {"sessions": [r[key] for r in sorted(rows, key=lambda r: r["session"])], "median": round(st.median(r[key] for r in rows), 3),
                       "min": round(min(r[key] for r in rows), 3)} for key in KEYS} for k, rows in d["cells"].items()}
    med = {k: c["mJ_per_tok_VDD_IN"]["median"] for k, c in cells.items()}; ai = {k: c["mJ_per_tok_VDD_IN_above_idle"]["median"] for k, c in cells.items()}
    cpu = {k: c["mJ_per_tok_CPU_GPU_CV"]["median"] for k, c in cells.items()}
    out["by_N"][P] = {"reps": int(REPS), "idle_W": d["idle_W"], "cells": cells,
                      "hyb_over": {k: {"board": round(med["hyb"] / med[k], 3), "above_idle": round(ai["hyb"] / ai[k], 3), "cpu_rail": round(cpu["hyb"] / cpu[k], 3)} for k in med if k != "hyb"}}
json.dump(out, open(f"{RO}/energy_hyb.json", "w"), indent=1)
for P, x in out["by_N"].items():
    print("N", P, "idle", x["idle_W"])
    for k, c in x["cells"].items(): print(f"  {k}", {key: (c[key]["median"], c[key]["sessions"]) for key in KEYS})
    print("  hyb/", x["hyb_over"])
