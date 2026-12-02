"""Orin BitNet b1.58 2B4T: perplexity, p512 prefill and memory -> results/orin/bitnet2b4t.json. All measured.
Inputs: raw/ppl_bitnet (ppl_bitnet.sh), raw/e2e_bitnet and raw/e2e_bitnet_sdot (run_e2e.sh), ../evalrows/raw/foot_orin_bitnet (footprint.py, BDIR=build-bal)."""
import csv, glob, json, os, re, statistics as st
H = os.path.dirname(os.path.abspath(__file__))
ppl = {}
for f in sorted(glob.glob(f"{H}/raw/ppl_bitnet/*.log")):
    t = open(f).read()
    chunks = [float(x) for x in re.findall(r"\[\d+\](\d+\.\d+)", t)]
    final = re.findall(r"^Final result: perplexity = ([\d.]+)(?: \+/- ([\d.]+))?", t, re.M)
    ppl[os.path.basename(f)[:-4]] = {"chunks": chunks, "final": float(final[-1][0]) if final else (chunks[-1] if chunks else None)}
e2e = {}
for f in sorted(glob.glob(f"{H}/raw/e2e_bitnet/*.csv")):
    k = os.path.basename(f)[:-4].split("_")[2]
    e2e.setdefault(k, []).extend(float(r["avg_ts"]) for r in csv.DictReader(open(f)))
med = {k: st.median(v) for k, v in e2e.items()}
sd = {}
for f in sorted(glob.glob(f"{H}/raw/e2e_bitnet_sdot/*.csv")):
    k = os.path.basename(f)[:-4].split("_")[-1]
    sd.setdefault(k, []).extend(float(r["avg_ts"]) for r in csv.DictReader(open(f)))
sdmed = {k: st.median(v) for k, v in sd.items()}
foot = json.load(open(f"{H}/../evalrows/raw/foot_orin_bitnet/summary_raw.json"))
mem = {k: {x: st.median(r[x] for r in v) if v[0][x] is not None else None for x in ("max_rss_bytes", "repack_s", "n_repack", "wall_s")} for k, v in foot.items()}
json.dump({"label": "measured, Jetson Orin Nano, 15 W, jetson_clocks, 6 threads unless named; BitNet b1.58 2B4T",
           "perplexity_c256_8chunks": ppl, "p512_tok_s_sessions": e2e, "p512_tok_s_median": med,
           "reglut_over": {k: med["regbal"] / v for k, v in med.items() if k != "regbal"}, "memory_median_3reps": mem,
           "sdot_run": {"p512_tok_s_sessions": sd, "p512_tok_s_median": sdmed, "reglut_over": {k: sdmed["regbal"] / v for k, v in sdmed.items() if k != "regbal"}}},
          open(f"{H}/../../results/orin/bitnet2b4t.json", "w"), indent=1)
for k, v in ppl.items(): print(k, v["final"], len(v["chunks"]), v["chunks"][-1:])
print(med); print(sdmed); print(mem)
