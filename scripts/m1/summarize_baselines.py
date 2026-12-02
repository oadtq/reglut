# Summarize raw/run1/t*_rep*.csv -> summary.json and a table next to the early prototype end-to-end numbers.
# ms per forward of N tokens, min over (2 sessions x 3 reps). Prototype columns come from results/m1/prototype_e2e_summary.json.
import csv, glob, json, os, collections
H = os.path.dirname(os.path.abspath(__file__))
d = collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(H, "raw", "run1", "t*_rep*.csv"))):
    t, cfg = os.path.basename(f).split("_")[:2]
    for r in csv.DictReader(open(f)):
        d[(t, cfg, int(r["n_prompt"]))].append(float(r["avg_ns"]) / 1e6)
ex = json.load(open(os.path.join(H, "..", "..", "results", "m1", "prototype_e2e_summary.json")))
out = {f"{t}|{c}|N{n}": {"ms_min": min(v), "ms_mean": sum(v)/len(v), "reps": v} for (t, c, n), v in sorted(d.items())}
for k, v in ex.items():
    out["prototype:" + k] = {"ms_min": v["ms_min"]}
json.dump(out, open(os.path.join(H, "summary.json"), "w"), indent=1)
cfgs = ["tq2", "i2s", "tl1", "tmac"]; extra = ["sdot", "g5", "vlut"]
lines = []
for t in sorted({k[0] for k in d}):
    lines.append(f"threads={t[1:]} (ms/forward, min; tq2 = same-session control; sdot/g5/vlut from the prototype run)")
    lines.append("   N |  tq2(ctl) | bitnet-I2S | bitnet-TL1(ub1) | T-MAC | tq2(proto) | sdot | g5 | vlut")
    for n in sorted({k[2] for k in d if k[0] == t}):
        g = lambda c: min(d[(t, c, n)]) if (t, c, n) in d else float("nan")
        e = lambda c: ex.get(f"{t}|{c}|N{n}", {}).get("ms_min", float("nan"))
        lines.append(f"{n:4d} | " + " | ".join(f"{g(c):8.1f}" for c in cfgs) + " | " + " | ".join(f"{e(c):7.1f}" for c in ["tq2"] + extra))
open(os.path.join(H, "summary_table.txt"), "w").write("\n".join(lines) + "\n")
print("\n".join(lines))
