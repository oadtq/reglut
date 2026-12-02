"""Orin HellaSwag (400 tasks), memory footprint and all-core read bandwidth -> results/orin/{hellaswag,footprint,stream}.json. All measured."""
import glob, json, os, re, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); RO = f"{H}/../../results/orin"; R = f"{H}/../.."
hs = {}
for f in sorted(glob.glob(f"{H}/raw/hs/hs_*.log")):
    m = re.findall(r"^400\t([\d.]+)", open(f).read(), re.M); hs[os.path.basename(f)[3:-4]] = float(m[-1])
n = 400; se = {k: round(100 * (v / 100 * (1 - v / 100) / n) ** 0.5, 2) for k, v in hs.items()}
json.dump({"label": "measured, Jetson Orin Nano, Falcon3-1B, HellaSwag validation first 400 tasks, acc_norm %, 6 threads; se = binomial standard error", "acc": hs, "se": se}, open(f"{RO}/hellaswag.json", "w"), indent=1)
foot = json.load(open(f"{R}/scripts/evalrows/raw/foot_orin/summary_raw.json"))
json.dump({"label": "measured, Jetson Orin Nano, Falcon3-1B, GT16 build for reg/sdot, 6 threads, 3 reps; max RSS from GNU time -v; repack time from the kernel's own log", "raw": foot}, open(f"{RO}/footprint.json", "w"), indent=1)
bw = {}
for f in sorted(glob.glob(f"{R}/bench/raw/orin/stream/stream_s*.jsonl")):
    for l in open(f):
        d = json.loads(l); bw.setdefault(d["threads"], []).append(d)
json.dump({"label": "measured, Jetson Orin Nano, stream_mt read bandwidth, 512 MB buffer, 7 reps, 3 sessions", "by_threads": bw}, open(f"{RO}/stream.json", "w"), indent=1)
print(hs, se); print({k: [x["gb_per_s"] for x in v] for k, v in bw.items()})
