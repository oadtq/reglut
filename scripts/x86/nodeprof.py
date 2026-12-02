#!/usr/bin/env python3
"""Summarize per-node profiles (fork built with the opt-in G5_NODEPROF timer) from scripts/x86/raw/nodeprof/<model>_<cfg>.err.
Groups nodes into matmul classes and 'other', prints ms per class and the ratio of each reg-lut config to Vec-LUT.
Usage: python3 scripts/x86/nodeprof.py [models...]   (default: 7b 3b). Writes results/x86/nodeprof.json."""
import json, os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); RAW = os.path.join(H, "raw", "nodeprof")
# Vec-LUT leaves ffn_down and Q/K/V matmuls unnamed (node_N), so those are compared together as "down+qkv".
CLS = {"ffn_up": "ffn_up+gate", "ffn_gate": "ffn_up+gate", "ffn_out": "down+qkv", "Qcur": "down+qkv", "Kcur": "down+qkv",
       "Vcur": "down+qkv", "kqv_out": "attn_out_proj", "kq": "attention", "kqv": "attention"}


def load(path):
    out = {}
    for line in open(path, errors="replace"):
        m = re.match(r"g5np (\S+)\s+([\d.]+) ms", line)
        if not m:
            continue
        op, name = m.group(1).split("|", 1)
        c = CLS.get(name, "down+qkv" if name.startswith("node_") else "other_matmul") if op == "MUL_MAT" else "non_matmul"
        out[c] = out.get(c, 0.0) + float(m.group(2))
    out["total"] = sum(out.values())
    return out


res = {}
for mdl in sys.argv[1:] or ["7b", "3b"]:
    cf = {c: load(os.path.join(RAW, f"{mdl}_{c}.err")) for c in ["rl16", "rl8", "vlut4"] if os.path.exists(os.path.join(RAW, f"{mdl}_{c}.err"))}
    res[mdl] = {c: {k: round(v, 1) for k, v in d.items()} for c, d in cf.items()}
    if "vlut4" in cf:
        for c in ("rl16", "rl8"):
            if c in cf:
                res[mdl][f"{c}_over_vlut4"] = {k: round(cf[c][k] / cf["vlut4"][k], 3) for k in cf[c] if cf["vlut4"].get(k)}
import statistics as st
sh = {}
for c in ["rl16s", "vlut4", "rl16", "rl8"]:
    sh[c] = [round(st.median(json.load(open(os.path.join(RAW, f"sh7b_{c}_s{i}.json")))[0]["samples_ts"]), 2) for i in (1, 2)
             if os.path.exists(os.path.join(RAW, f"sh7b_{c}_s{i}.json"))]
if sh.get("vlut4"):
    res["share7b"] = {"median_ts_per_session": sh, "over_vlut4": {c: [round(a / b, 3) for a, b in zip(v, sh["vlut4"])] for c, v in sh.items()},
                      "label": "measured, 7B p512 2T, llama-bench -r 3, median samples_ts per session, 2 interleaved sessions; rl16s = G5_W=16 G5_GT=5 G5_SHARE=3"}
qp = {}
for c in ("rl16", "rl8"):
    f = os.path.join(RAW, f"qp7b_{c}.err")
    if os.path.exists(f):
        rows = [re.match(r"g5qp M=(\d+) K=(\d+) quant ([\d.]+) ms total ([\d.]+) ms", l) for l in open(f)]
        rows = [r for r in rows if r]
        qp[c] = {f"{r[1]}x{r[2]}": round(float(r[3]) / float(r[4]), 3) for r in rows}
        qp[c]["all"] = round(sum(float(r[3]) for r in rows) / sum(float(r[4]) for r in rows), 3)
if qp:
    res["quant_share_7b"] = dict(qp, label="measured, G5_QPROF, 7B p512 2T, one run: activation-quantization time / reg-lut matmul time, per MxK shape")
for tag, cfgs in (("rc7b", ["rl16c", "vlut4", "rl16s", "rl8c"]), ("cf7b", ["rl16c", "rl16s", "vlut4"]), ("sw7b", ["rl16x", "rl16c", "vlut4"]), ("lc7b", ["rl16c", "vlut4", "rl16s"])):
    d = {c: [round(st.median(json.load(open(f))[0]["samples_ts"]), 2) for f in sorted(os.path.join(RAW, x) for x in os.listdir(RAW) if x.startswith(f"{tag}_{c}_s") and x.endswith(".json"))] for c in cfgs}
    if d.get("vlut4"):
        res[tag] = {"median_ts_per_session": d, "over_vlut4": {c: [round(a / b, 3) for a, b in zip(v, d["vlut4"])] for c, v in d.items()},
                    "label": "measured, 7B p512 2T, llama-bench -r 3, median samples_ts per session; rl16c = G5_SHARE=3 G5_RC=2048, rl16x = G5_SHARE=3 G5_RSB=1048576, rl8c = rl8 + G5_RC=2048"}
res["label"] = "measured, i7-1265U WSL2, 2T, p512, one llama-bench run, last graph only (one 512-token rep, no warmup or repack), thread-0 wall time per node incl. barrier; diagnostic only"
json.dump(res, open(os.path.join(H, "..", "..", "results", "x86", "nodeprof.json"), "w"), indent=1)
print(json.dumps(res, indent=1))
