#!/usr/bin/env python3
"""Figure 11, Orin panel: whole-forward GOPS against N on Falcon3-1B (calculated from measured tok/s).
GOPS = 2 x 1.1325e9 ternary weights x tokens/s / 1e9 (as scripts/m1/gops_vs_n.py and scripts/x86/gops_vs_n.py).
Reads scripts/orin/raw/gops/s{s}_t{t}_{cfg}.csv (OUT=gops NS=1,2,4,8,16,32,64,128,256,512 CFGS="tq2 hyb vlut q4"
run_e2e.sh 3 "1 6", llama-bench -n 0 -r 3 -o csv); per cell avg_ts per session, median over sessions.
Writes results/orin/gops_vs_n.json. Usage: python3 scripts/orin/gops_vs_n.py"""
import csv, glob, json, os, re, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); D = os.path.join(H, "raw", "gops"); W = 1.1325e9
NAME = {"hyb": "reg-lut", "vlut": "Vec-LUT", "q4": "Q4_0", "tq2": "TQ2_0"}
tps = collections.defaultdict(list)
for f in sorted(glob.glob(f"{D}/s*_t*_*.csv")):
    s, t, c = re.match(r"s(\d+)_t(\d+)_(\w+)\.csv", os.path.basename(f)).groups()
    for r in csv.DictReader(open(f)):
        if int(r["n_gen"]) == 0: tps[(int(t), c, int(r["n_prompt"]))].append(round(float(r["avg_ts"]), 2))
out = {"label": "calculated from measured tok/s (Jetson Orin Nano 8GB, 15 W, jetson_clocks, Falcon3-1B, whole forward pass, "
                "llama-bench -n 0 -p N -r 3, 3 interleaved sessions, median over sessions); GOPS = 2 x 1.1325e9 x tok/s / 1e9; "
                "reg-lut = build-hyb G5_LUT=1 G5_SHARE=3 (default G5_MIN_N=4, so N < 4 runs the TQ2_0 path); TQ2_0 = build-tools G5_LUT=0; "
                "Vec-LUT = I2_V_4; Q4_0 = upstream llama.cpp", "tok_s": {}, "gops": {}, "spread": {}}
for (t, c, n), v in sorted(tps.items()):
    k = f"t{t}"; m = S.median(v)
    out["tok_s"].setdefault(k, {}).setdefault(NAME[c], []).append([n, round(m, 2), v])
    out["gops"].setdefault(k, {}).setdefault(NAME[c], []).append([n, round(2 * W * m / 1e9, 1)])
    out["spread"][f"{k}|N{n}|{NAME[c]}"] = round(max(v) / min(v) - 1, 3)
out["max_spread"] = max(out["spread"].items(), key=lambda x: x[1])
out["best_by_n"] = {k: {n: max(((nm, dict((a, b) for a, b in p)[n]) for nm, p in g.items()), key=lambda x: x[1])[0]
                        for n, _ in g["reg-lut"]} for k, g in out["gops"].items()}
json.dump(out, open(os.path.join(H, "..", "..", "results", "orin", "gops_vs_n.json"), "w"), indent=1)
for k, g in out["gops"].items():
    print(k, "N:", [n for n, _ in g["reg-lut"]])
    for nm, p in g.items(): print(f"  {nm:8s}", [x[1] for x in p])
    print("  best", out["best_by_n"][k])
print("max spread", out["max_spread"])
