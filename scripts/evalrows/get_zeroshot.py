#!/usr/bin/env python3
"""Fetch pinned zero-shot eval data for llama-perplexity into ~/ternary_models/eval and print sha256s.
ARC-Easy / ARC-Challenge validation (llama.cpp multiple-choice .bin) and WinoGrande debiased eval (csv) from ikawrakow's
HF datasets; PIQA validation (jsonl + labels) from the authors' repo, converted here to the llama.cpp multiple-choice format
(uint32 n_task, uint32 byte offsets, then per task: question, single-correct answers + int labels, empty multiple-correct set).
PIQA prompt: "Question: {goal}\\nAnswer:" with answers " {sol}" (the lm-eval-harness form). Usage: python3 scripts/evalrows/get_zeroshot.py"""
import hashlib, io, json, os, struct, urllib.request
E = os.path.expanduser('~/ternary_models/eval'); os.makedirs(E, exist_ok=True)
V = 'https://huggingface.co/datasets/ikawrakow/validation-datasets-for-llama.cpp/resolve/37884b81b4957f1950a53b6ff48d77c8dd5e430c/'
W = 'https://huggingface.co/datasets/ikawrakow/winogrande-eval-for-llama.cpp/resolve/93f7fb0697ca6cd2c7e5727dcba3b7200fa4014c/'
P = 'https://raw.githubusercontent.com/ybisk/ybisk.github.io/21edab439af693b961be2f069e8690a88d3b4e37/piqa/data/'
get = lambda u: urllib.request.urlopen(u).read()
for name, url in (('arc-easy-validation.bin', V), ('arc-challenge-validation.bin', V), ('winogrande-debiased-eval.csv', W)):
    if not os.path.exists(f'{E}/{name}'): open(f'{E}/{name}', 'wb').write(get(url + name))
if not os.path.exists(f'{E}/piqa-validation.bin'):
    rows = [json.loads(l) for l in get(P + 'valid.jsonl').decode().splitlines() if l.strip()]
    labels = [int(x) for x in get(P + 'valid-labels.lst').decode().split()]
    assert len(rows) == len(labels) == 1838
    s = lambda t: struct.pack('<I', len(t.encode())) + t.encode()
    tasks = []
    for r, y in zip(rows, labels):
        a = [' ' + r['sol1'], ' ' + r['sol2']]
        tasks.append(s(f"Question: {r['goal']}\nAnswer:") + struct.pack('<I', 2) + s(a[0]) + s(a[1]) + struct.pack('<2i', int(y == 0), int(y == 1)) + struct.pack('<I', 0))
    head = 4 + 4 * len(tasks); pos, off = [], head
    for t in tasks: pos.append(off); off += len(t)
    open(f'{E}/piqa-validation.bin', 'wb').write(struct.pack('<I', len(tasks)) + struct.pack(f'<{len(tasks)}I', *pos) + b''.join(tasks))
for f in sorted(os.listdir(E)):
    if f.endswith(('.bin', '.csv')): print(hashlib.sha256(open(f'{E}/{f}', 'rb').read()).hexdigest(), f)
