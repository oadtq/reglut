#!/usr/bin/env python3
"""Summarize the phase ablation (scripts/analysis/phase_abl.sh) into results/{dev}/phase.json.

Per session and thread count: ms per token of each config (llama-bench avg_ts, p512). The cost of a phase is the time saved
when it is skipped (base minus skipped). Reports the min and median over sessions. Calculated from measured times."""
import csv, glob, json, os, re, statistics, sys

dev = sys.argv[1]
raw = f"results/{dev}/raw_phase"
ms = {}  # (t, cfg) -> [ms/token per session]
for f in sorted(glob.glob(f"{raw}/s*_t*_*.csv")):
    s, t, k = re.match(r".*/s(\d+)_t(\d+)_(\w+)\.csv", f).groups()
    rows = [r for r in csv.DictReader(open(f)) if r.get("n_prompt") == "512"]
    if rows: ms.setdefault((int(t), k), []).append(1000.0 / float(rows[0]["avg_ts"]))
phases = {"v1": "vlut_build", "v2": "vlut_lookup", "v4": "vlut_flush", "v16": "vlut_quant", "r1": "reg_build", "r2": "reg_lookup"}
out = {"what": "Falcon3-1B p512 llama-bench, each phase skipped in turn (outputs wrong, timing only); cost = base - skipped, "
               "ms per prompt token; min/median over sessions (calculated from measured)", "threads": {}}
for t in sorted({t for t, _ in ms}):
    d = {}
    for side, base in (("vlut", "v0"), ("reg", "r0")):
        b = ms.get((t, base))
        if not b: continue
        d[f"{side}_total_ms"] = {"min": min(b), "median": statistics.median(b), "n": len(b)}
        for k, name in phases.items():
            if name.startswith(side) and (t, k) in ms:
                c = [bb - x for bb, x in zip(b, ms[(t, k)])]
                d[name] = {"ms_median": statistics.median(c), "ms_min": min(c), "ms_max": max(c),
                           "share_median": statistics.median([ci / bb for ci, bb in zip(c, b)])}
    if "vlut_total_ms" in d and "reg_total_ms" in d:
        v, r = ms[(t, "v0")], ms[(t, "r0")]
        d["speedup"] = {"min": min(a / b for a, b in zip(v, r)), "median": statistics.median([a / b for a, b in zip(v, r)])}
        gap = statistics.median([a - b for a, b in zip(v, r)])
        d["gap_ms_median"] = gap
        for p in ("build", "lookup"):
            if f"vlut_{p}" in d and f"reg_{p}" in d:
                d[f"gap_from_{p}"] = (d[f"vlut_{p}"]["ms_median"] - d[f"reg_{p}"]["ms_median"]) / gap
        d["gap_from_vlut_flush_quant"] = sum(d[k]["ms_median"] for k in ("vlut_flush", "vlut_quant") if k in d) / gap
    out["threads"][str(t)] = d
json.dump(out, open(f"results/{dev}/phase.json", "w"), indent=1)
print(json.dumps(out, indent=1))
