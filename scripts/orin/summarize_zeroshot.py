#!/usr/bin/env python3
"""Summarize results/orin/raw_zeroshot/{task}_{cfg}.log (scripts/evalrows/zeroshot.sh, DEV=orin, 6 threads, build-hyb
llama-perplexity, full validation sets, run 2026-11-29) into results/orin/zeroshot.json: accuracy % +/- SE as printed by
llama-perplexity. Usage: python3 scripts/orin/summarize_zeroshot.py"""
import glob, json, os, re
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, "..", "..", "results", "orin"); D = os.path.join(R, "raw_zeroshot")
out = {"label": "measured, Jetson Orin Nano 8GB, 15 W, 6 threads, Falcon3-1B, llama-perplexity (vlut 7a813d9c build-hyb), "
                "accuracy % +/- standard error; tq2 = TQ2_0 G5_LUT=0, rl = reg-lut (G5_LUT=1 G5_SHARE=3), vlut4 = I2_V_4, q4_0 = Q4_0 file",
       "acc": {}, "n_tasks": {}}
for f in sorted(glob.glob(f"{D}/*.log")):
    task, cfg = re.match(r"(.+)_(tq2|rl|vlut4|q4_0)\.log", os.path.basename(f)).groups(); t = open(f).read()
    m = re.findall(r"Final (?:result|Winogrande score\(\d+ tasks\)): ([\d.]+) \+/- ([\d.]+)", t)
    n = re.findall(r"there are (\d+) tasks|score\((\d+) tasks\)", t)
    out["acc"].setdefault(task, {})[cfg] = [float(m[-1][0]), float(m[-1][1])] if m else None
    if n: out["n_tasks"][task] = int(n[-1][0] or n[-1][1])
out["rl_minus_tq2_pp"] = {k: round(v["rl"][0] - v["tq2"][0], 2) for k, v in out["acc"].items()}
json.dump(out, open(os.path.join(R, "zeroshot.json"), "w"), indent=1); print(json.dumps(out, indent=0))
