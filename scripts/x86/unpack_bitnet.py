"""Unpack the packed 2-bit BitNet checkpoint (U8 + weight_scale) to sharded bf16 safetensors, one tensor at a time.
Same math as convert_hf_to_gguf_vlut.py: w = ((q >> 2i) & 3) - 1, row-block i, divided by the (inverted) scale."""
import json, os, shutil, sys
import torch
from safetensors import safe_open
from safetensors.torch import save_file

src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
for f in os.listdir(src):
    if f.endswith(".json") or f.endswith(".model") or f.startswith("tokenizer"):
        shutil.copy(os.path.join(src, f), dst)
cfg = json.load(open(os.path.join(dst, "config.json")))
cfg.pop("quantization_config", None)
json.dump(cfg, open(os.path.join(dst, "config.json"), "w"), indent=2)
f = safe_open(os.path.join(src, "model.safetensors"), "pt")
keys = [k for k in f.keys() if not k.endswith("_scale")]
shards, weight_map, cur, n = [], {}, {}, 0
def flush():
    global cur, n
    if not cur: return
    name = f"model-{n:05d}.safetensors"
    save_file(cur, os.path.join(dst, name), metadata={"format": "pt"})
    for k in cur: weight_map[k] = name
    cur, n = {}, n + 1
for k in keys:
    t = f.get_tensor(k)
    if k + "_scale" in f.keys():
        s = f.get_tensor(k + "_scale").float()
        q = torch.cat([((t >> (2 * i)) & 3) for i in range(4)], dim=0).float() - 1
        t = (q / s).to(torch.bfloat16)
    cur[k] = t
    if sum(v.numel() for v in cur.values()) > 200_000_000: flush()
flush()
json.dump({"metadata": {}, "weight_map": weight_map}, open(os.path.join(dst, "model.safetensors.index.json"), "w"))
print("shards", n)
