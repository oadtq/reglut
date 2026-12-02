#!/usr/bin/env python3
"""Figure 14 (x86) data from scripts/x86/raw/fig14/: share of thread-0 node time per class (ternary matmuls incl. their activation
quantization and table build, LM head, attention, other), without and with sharing; median over 3 runs. -> results/x86/fig14.json
Usage: python3 fig14.py [--svg]   (--svg prints the draft panel instead)"""
import json, os, re, sys, statistics as S
H = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(H, "raw", "fig14")
TERN = ("ffn_up", "ffn_gate", "ffn_out", "Qcur", "Kcur", "Vcur", "kqv_out")
def load(p):
    c = {}
    for l in open(p, errors="replace"):
        m = re.match(r"g5np (\S+)\s+([\d.]+) ms", l)
        if not m: continue
        op, name = m.group(1).split("|", 1)
        k = ("ternary" if name.startswith(TERN) or name.startswith("node_") else "lm_head" if name.startswith("result_output")
             else "attention" if name.startswith(("kq", "kqv")) else "other_matmul") if op == "MUL_MAT" else "other"
        c[k] = c.get(k, 0) + float(m.group(2))
    t = sum(c.values()); return {k: v / t for k, v in c.items()}, t
def svg(r):
    """Figure 14 x86 panel: one bar per setting, width proportional to total node time (same scale for both)."""
    cols = [("ternary", "ternary GEMM", "--c1"), ("lm_head", "LM head (Q6_K)", "--c2"), ("attention", "attention", "--c3"), ("other", "other", "--c4")]
    big = max(r[k]["total_ms"] for k in ("share0", "share3")); out = ['<svg viewBox="0 0 720 230" width="100%" role="img" aria-label="Forward pass breakdown">']
    for y, k, title in ((50, "share0", "without sharing"), (150, "share3", "with sharing")):
        d = r[k]; x = 70.0; tot = sum(d[c] for c, _, _ in cols)
        out.append(f'<text x="70" y="{y - 10}" font-size="12">i7-1265U, 2 threads, reg-lut 8-wide tile {title}: {d["total_ms"]:.1f} ms, {d["tps"]:.1f} tokens/s (measured)</text>')
        for i, (c, lab, col) in enumerate(cols):
            w = 620 * d["total_ms"] / big * d[c] / tot
            out.append(f'<rect x="{x:.1f}" y="{y}" width="{w:.1f}" height="36" fill="var({col})" opacity=".6"/>')
            if d[c] >= 0.1: out.append(f'<text x="{x + 4:.1f}" y="{y + 52}" font-size="11">{lab} {100 * d[c]:.0f}%</text>')
            x += w
        small = ", ".join(f"{lab} {100 * d[c]:.1f}%" for c, lab, _ in cols if d[c] < 0.1)
        out.append(f'<text x="690" y="{y + 66}" font-size="10" text-anchor="end">{small}</text>')
    return "\n".join(out + ["</svg>"])


if "--svg" in sys.argv:  # print the draft SVG from the committed summary
    print(svg(json.load(open(os.path.join(H, "..", "..", "results", "x86", "fig14.json")))))
else:
    res = {"label": "measured, i7-1265U WSL2, 2T, Falcon3-1B, llama-bench -p 8 -r 20, G5_NODEPROF (last graph only, thread-0 wall time per node incl. barrier), fraction of node time; median of 3 runs; reg-lut G5_W=8 G5_GT=10"}
    for sh in (0, 3):
        runs = [load(os.path.join(O, f"sh{sh}_s{s}.err")) for s in (1, 2, 3)]
        keys = sorted({k for r, _ in runs for k in r})
        res[f"share{sh}"] = {k: round(S.median(r.get(k, 0) for r, _ in runs), 3) for k in keys}
        res[f"share{sh}"]["total_ms"] = round(S.median(t for _, t in runs), 2)
        res[f"share{sh}"]["tps"] = round(S.median(S.median(json.load(open(os.path.join(O, f"sh{sh}_s{s}.json")))[0]["samples_ts"]) for s in (1, 2, 3)), 1)
    json.dump(res, open(os.path.join(H, "..", "..", "results", "x86", "fig14.json"), "w"), indent=1)
    print(json.dumps(res, indent=1))

