"""Summarize scripts/orin/raw/ppl/wt2_*.log into results/orin/ppl.json (WikiText-2 test, ctx 512, 80 chunks)."""
import glob, json, os, re
H = os.path.dirname(os.path.abspath(__file__)); out = {"label": "measured, Jetson Orin Nano 8GB, llama-perplexity -c 512 -b 512 --chunks 80, wikitext-2-raw-v1 test", "ppl": {}}
for f in sorted(glob.glob(f"{H}/raw/ppl/wt2_*.log")):
    m = re.search(r"Final estimate: PPL = ([\d.]+) \+/- ([\d.]+)", open(f).read())
    if m: out["ppl"][os.path.basename(f)[4:-4]] = {"ppl": float(m.group(1)), "err": float(m.group(2))}
p = out["ppl"]
if "tq2" in p: out["rel_to_tq2"] = {k: round(v["ppl"] / p["tq2"]["ppl"] - 1, 5) for k, v in p.items()}
os.makedirs(f"{H}/../../results/orin", exist_ok=True); json.dump(out, open(f"{H}/../../results/orin/ppl.json", "w"), indent=1); print(json.dumps(out, indent=1))
