# Summarize raw/<run>/t*_rep*.csv -> summary[_run].json and a table (ms per forward of N tokens; min over reps).
# Usage: python3 summarize.py [run]   (run = "" for the first session, "v2" for the four-config session)
import csv, glob, json, os, sys, collections
H = os.path.dirname(os.path.abspath(__file__))
run = sys.argv[1] if len(sys.argv) > 1 else ""
d = collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(H, "raw", run, "t*_rep*.csv"))):
    t, cfg = os.path.basename(f).split("_")[:2]
    for r in csv.DictReader(open(f)):
        d[(t, cfg, int(r["n_prompt"]))].append(float(r["avg_ns"]) / 1e6)
out = {f"{t}|{c}|N{n}": {"ms_mean": sum(v)/len(v), "ms_min": min(v), "reps": v} for (t, c, n), v in sorted(d.items())}
json.dump(out, open(os.path.join(H, f"summary{'_' + run if run else ''}.json"), "w"), indent=1)
cfgs = [c for c in ("tq2", "sdot", "g5", "vlut") if any(k[1] == c for k in d)]
for t in sorted({k[0] for k in d}):
    print(f"threads={t[1:]}    N | " + " | ".join(f"{c:>7s}" for c in cfgs) + " | tq2/g5 | sdot/g5")
    for n in sorted({k[2] for k in d if k[0] == t}):
        g = lambda c: min(d[(t, c, n)]) if (t, c, n) in d else float("nan")
        print(f"         {n:4d} | " + " | ".join(f"{g(c):7.1f}" for c in cfgs) +
              f" | {g('tq2')/g('g5'):5.2f}x | " + (f"{g('sdot')/g('g5'):5.2f}x" if "sdot" in cfgs else "-"))
