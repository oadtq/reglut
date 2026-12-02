#!/usr/bin/env python3
"""Convert PIQA dev (ai2-mosaic physicaliqa-train-dev.zip, sha256 54d32a04...) to llama-perplexity's
--multiple-choice binary format (same layout as ikawrakow/validation-datasets-for-llama.cpp arc-*.bin):
uint32 n_task, uint32 offset[n_task], then per task: str question, mc1 {uint32 n, n str, n int32 label}, mc2 {0}.
Prompt text follows lm-eval-harness PIQA: "Question: <goal>\nAnswer:".
Usage: make_piqa_bin.py dev.jsonl dev-labels.lst out.bin"""
import json, struct, sys
src, lab, out = sys.argv[1:4]
goals = [json.loads(l) for l in open(src)]
labels = [int(x) for x in open(lab).read().split()]
assert len(goals) == len(labels)
def s(x): b = x.encode(); return struct.pack('<I', len(b)) + b
blobs = []
for g, y in zip(goals, labels):
    t = s(f"Question: {g['goal']}\nAnswer:") + struct.pack('<I', 2) + s(g['sol1']) + s(g['sol2'])
    t += struct.pack('<2i', int(y == 0), int(y == 1)) + struct.pack('<I', 0)
    blobs.append(t)
n = len(blobs); off = 4 + 4 * n; pos = []
for t in blobs: pos.append(off); off += len(t)
open(out, 'wb').write(struct.pack('<I', n) + struct.pack(f'<{n}I', *pos) + b''.join(blobs))
print(n, 'tasks ->', out)
