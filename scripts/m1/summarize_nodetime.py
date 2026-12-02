#!/usr/bin/env python3
"""Summarize scripts/m1/raw/nodetime/{cfg}_N{N}_s{S}.jsonl (bench/nodetime.cpp) into results/m1/nodetime_1b.json.
Per config and weight shape: time summed over the 18 layers and the matrices of that shape, median over reps in a session,
then median and min over sessions; GOPS = 2*M*K*N*layers*matrices / time. Usage: python3 scripts/m1/summarize_nodetime.py [N]"""
import json, os, statistics as st, sys
H = os.path.dirname(os.path.abspath(__file__)); RAW = os.path.join(H, 'raw', 'nodetime')
N = int(sys.argv[1]) if len(sys.argv) > 1 else 512
L, D, F, KV = 18, 2048, 8192, 1024  # Falcon3-1B: layers, hidden, FFN, KV width (4 heads x 256)
SHAPES = {'Q, O 2048x2048': (['attn_q', 'attn_output'], D, D), 'K, V 1024x2048': (['attn_k', 'attn_v'], KV, D),
          'up, gate 8192x2048': (['ffn_up', 'ffn_gate'], F, D), 'down 2048x8192': (['ffn_down'], D, F)}
CFGS = ['tq2', 'i2s', 'q4_0', 'vlut4', 'rl']
out = {'label': f'measured, Apple M1 Pro (new unit), macOS, CPU only, Falcon3-1B, prefill N = {N}, 4 threads; '
                'bench/nodetime.cpp (stock eval callback, each node its own graph); per session median of reps, then median / min over sessions',
       'n': N, 'cells': {}}
for c in CFGS:
    sess = [os.path.join(RAW, f) for f in sorted(os.listdir(RAW)) if f.startswith(f'{c}_N{N}_s') and f.endswith('.jsonl')]
    rows = [[json.loads(l) for l in open(f) if l.startswith('{')] for f in sess]
    rows = [r for r in rows if r]
    if not rows:
        continue
    cell = {'sessions': len(rows)}
    for sh, (names, M, K) in SHAPES.items():
        per = [st.median(sum(r['w'][n] for n in names) for r in rs) for rs in rows]
        ops = 2 * M * K * N * L * len(names)
        cell[sh] = {'ms_median': round(st.median(per), 2), 'ms_min': round(min(per), 2), 'ms_sessions': [round(x, 2) for x in per],
                    'gops_median': round(ops / st.median(per) / 1e6, 1)}
    tot = [st.median(r['total_ms'] for r in rs) for rs in rows]; pl = [st.median(r['plain_ms'] for r in rs) for rs in rows]
    mm = [st.median(sum(r['w'].values()) for r in rs) for rs in rows]
    cell['total_ms_median'] = round(st.median(tot), 1); cell['plain_ms_median'] = round(st.median(pl), 1)
    cell['instrumented_over_plain'] = round(st.median(tot) / st.median(pl), 3)
    cell['matmul_share'] = round(st.median(mm) / st.median(tot), 3)
    out['cells'][c] = cell
if 'rl' in out['cells']:
    out['time_over_reglut'] = {c: {sh: round(v[sh]['ms_median'] / out['cells']['rl'][sh]['ms_median'], 3) for sh in SHAPES}
                               for c, v in out['cells'].items() if c != 'rl'}
p = os.path.join(H, '..', '..', 'results', 'm1', f'nodetime_1b{"" if N == 512 else f"_N{N}"}.json')
json.dump(out, open(p, 'w'), indent=1)
print(json.dumps(out, indent=1))
