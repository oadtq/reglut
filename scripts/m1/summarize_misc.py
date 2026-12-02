#!/usr/bin/env python3
"""New-M1 summaries that have no analyzer of their own (all measured, Apple M1 Pro new unit, 2026-11-27):
  results/m1/stream_mt.json  all-core read bandwidth (bench/raw/stream, stream_mt v3, 512 MB, 3 sessions; median and min-max over sessions)
  results/m1/footprint.json  max RSS, peak footprint, repack and wall time (scripts/evalrows/raw/foot, 1B, 4T, 3 reps; median)
  results/m1/quality.json    WikiText-2 PPL (ctx 512, 80 chunks, 4T) and HellaSwag 400 (scripts/m1/raw/quality)
  results/m1/probe/          copy of bench/raw/probe/probe_neon_s{1,2,3}.jsonl (a few KB; inputs of model/throughput_model_arm.py)
Usage: python3 scripts/m1/summarize_misc.py"""
import glob, json, os, re, shutil, statistics as S, collections
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, "..", ".."); O = os.path.join(R, "results", "m1")
lab = "measured, Apple M1 Pro (new unit), macOS 26.1, CPU only, 2026-11-27"
bw = collections.defaultdict(list)
for f in sorted(glob.glob(f"{R}/bench/raw/stream/stream_s*.jsonl")):
    for l in open(f):
        d = json.loads(l); bw[d["threads"]].append(d["gb_per_s"])
json.dump({"label": lab, "units": "GB/s read, 512 MB buffer", "threads": {t: {"median": S.median(v), "min": min(v), "max": max(v), "sessions": v} for t, v in sorted(bw.items())}},
          open(f"{O}/stream_mt.json", "w"), indent=1)
ft = json.load(open(f"{R}/scripts/evalrows/raw/foot/summary_raw.json")); fo = {}
for c, v in ft.items():
    med = lambda k: S.median(x[k] for x in v) if all(x[k] is not None for x in v) else None
    fo[c] = {"max_rss_mib": med("max_rss_bytes") / 2**20, "peak_footprint_mib": med("peak_footprint_bytes") / 2**20, "repack_s": med("repack_s"), "wall_s": med("wall_s"), "reps": len(v)}
json.dump({"label": lab + "; Falcon3-1B, llama-bench -p 8 -n 0 -r 1 -t 4, /usr/bin/time -l", "configs": fo}, open(f"{O}/footprint.json", "w"), indent=1)
q = {"wt2": {}, "hellaswag400": {}}
for f in sorted(glob.glob(f"{H}/raw/quality/wt2_*.log")):
    m, c = re.match(r"wt2_(\w+?)_(\w+)\.log", os.path.basename(f)).groups(); t = open(f).read()
    r = re.search(r"Final estimate: PPL = ([\d.]+) \+/- ([\d.]+)", t)
    if r: q["wt2"].setdefault(m, {})[c] = {"ppl": float(r.group(1)), "err": float(r.group(2))}
for f in sorted(glob.glob(f"{H}/raw/quality/hs_*.log")):
    m, c = re.match(r"hs_(\w+?)_(\w+)\.log", os.path.basename(f)).groups()
    r = re.search(r"^400\s+([\d.]+)", open(f).read(), re.M)
    if r: q["hellaswag400"].setdefault(m, {})[c] = float(r.group(1))
json.dump({"label": lab + "; WikiText-2 test (ggml-org/ci wikitext-2-raw-v1.zip, sha256 173c87a53759e020...), ctx 512, 80 chunks, 4T; HellaSwag klosax val_full, 400 tasks",
           "configs": "tq2 = TQ2_0 stock, rl = reg-lut shared, sdot = hand SDOT, vlut4 = Vec-LUT I2_V_4, q4_0 = upstream llama.cpp Q4_0", **q}, open(f"{O}/quality.json", "w"), indent=1)
os.makedirs(f"{O}/probe", exist_ok=True)
for f in glob.glob(f"{R}/bench/raw/probe/probe_neon_s*.jsonl"): shutil.copy(f, f"{O}/probe/")
print(json.dumps({t: round(S.median(v), 1) for t, v in sorted(bw.items())}), json.dumps({c: (round(v["max_rss_mib"]), v["repack_s"] and round(v["repack_s"], 2)) for c, v in fo.items()}))
print(json.dumps(q["wt2"])); print(json.dumps(q["hellaswag400"]))
