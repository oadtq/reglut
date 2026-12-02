#!/usr/bin/env python3
"""Litespark-Inference 1.0.3 (torchless NEON backend, int4 embedding) prefill speed on BitNet b1.58 2B4T, N = 8 / 64 / 512.
Same N values as scripts/m1/bitnet2b4t.sh so the numbers sit beside the llama.cpp kernels. Litespark loads
microsoft/bitnet-b1.58-2B-4T-bf16 (its default repo) and repacks it itself.
Usage: OMP_NUM_THREADS=4 third_party/.venv-litespark/bin/python scripts/m1/litespark_bench.py SESSION [REPS]
  -> scripts/m1/raw/litespark/s<SESSION>.json  {N: [tokens/s per rep]}. One warm-up prefill per N, then REPS timed prefills.
"""
import json, os, sys, time
from litespark_inference.torchless import load_bitnet_2b, load_tokenizer
from litespark_inference.torchless.runtime import forward_prefill, init_state

s = sys.argv[1]; reps = int(sys.argv[2]) if len(sys.argv) > 2 else 5
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'raw', 'litespark'); os.makedirs(O, exist_ok=True)
model = load_bitnet_2b(embed_dtype='int4', mode='neon'); tok = load_tokenizer()
ids = tok.encode("The quick brown fox jumps over the lazy dog. " * 120)
out = {'threads': os.environ.get('OMP_NUM_THREADS'), 'version': '1.0.3', 'backend': 'torchless neon, embed int4'}
order = [8, 64, 512] if int(s) % 2 else [512, 64, 8]
for n in order:
    x = list(ids[:n]); assert len(x) == n
    forward_prefill(model, init_state(model, t_max=n + 4), x)  # warm-up
    ts = []
    for _ in range(reps):
        st = init_state(model, t_max=n + 4); t0 = time.perf_counter(); forward_prefill(model, st, x); ts.append(n / (time.perf_counter() - t0))
    out[str(n)] = ts; print(n, [round(t, 1) for t in ts], flush=True)
json.dump(out, open(f'{O}/s{s}.json', 'w'), indent=1)
