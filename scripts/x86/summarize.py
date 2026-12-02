# Summarize raw/<run>/t*_rep*.csv -> summary[_run].json and a table (ms per forward of N tokens; min over reps).
# Usage: python3 summarize.py [run]. Same method as the Mac summarizer; bestVNNI = min over the 3 AVX-VNNI tilings.
import csv, glob, json, os, sys, collections
H = os.path.dirname(os.path.abspath(__file__))
run = sys.argv[1] if len(sys.argv) > 1 else ""
d = collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(H, "raw", run, "t*_rep*.csv"))):
    b = os.path.basename(f); t = b.split("_")[0]; cfg = b[len(t) + 1:b.rindex("_rep")]  # config names may contain "_"
    for r in csv.DictReader(open(f)):
        d[(t, cfg, int(r["n_prompt"]))].append(float(r["avg_ns"]) / 1e6)
out = {f"{t}|{c}|N{n}": {"ms_mean": sum(v)/len(v), "ms_min": min(v), "reps": v} for (t, c, n), v in sorted(d.items())}
json.dump(out, open(os.path.join(H, f"summary{'_' + run if run else ''}.json"), "w"), indent=1)
cfgs = [c for c in ("tq2", "sdotA", "sdotB", "sdotC", "reglut", "reglut8s", "reglut16", "reglut8s_q", "reglut8s_t", "reglut8s_sh", "reglut16_sh", "vlut", "vlut4", "i2s", "tmac") if any(k[1] == c for k in d)]
nan = float("nan")
for t in sorted({k[0] for k in d}):
    print(f"threads={t[1:]}    N | " + " | ".join(f"{c:>8s}" for c in cfgs) + " | bestRL | bestShared | old/shared | bestVNNI/bestRL | bestVNNI/bestShared | bestOther/bestShared")
    for n in sorted({k[2] for k in d if k[0] == t}):
        g = lambda c: min(d[(t, c, n)]) if (t, c, n) in d else nan
        best = lambda cs: min([g(c) for c in cs if g(c) == g(c)] or [nan])
        rl = best([c for c in cfgs if c.startswith("reglut") and "_" not in c])  # old reg-lut (no sharing)
        sh = best([c for c in cfgs if c.endswith("_sh")])
        sd = best([c for c in cfgs if c.startswith("sdot")])
        oth = best([c for c in cfgs if c in ("tq2", "vlut4", "i2s", "tmac")])
        print(f"         {n:4d} | " + " | ".join(f"{g(c):8.1f}" for c in cfgs) + f" | {rl:6.1f} | {sh:6.1f} | {rl/sh:5.2f}x | {sd/rl:5.2f}x | {sd/sh:5.2f}x | {oth/sh:5.2f}x")
