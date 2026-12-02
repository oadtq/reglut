#!/usr/bin/env python3
"""Summarise raw/bench/*.csv -> results/m1/neonshare_summary.json (measured ms per prefill pass; min and median over sessions x reps).
Each llama-bench row gives avg_ns over r=3 reps (a mean), so min/median are over sessions of those means."""
import csv, glob, json, os, re, statistics as st, collections
H = os.path.dirname(os.path.abspath(__file__))
data = collections.defaultdict(list)  # (name,T,N) -> [ms]
for f in sorted(glob.glob(H + '/raw/bench/*.csv')):
    m = re.match(r'(\w+?)_t(\d+)_s(\d+)\.csv', os.path.basename(f))
    if not m or os.path.getsize(f) == 0: continue
    name, T = m.group(1), int(m.group(2))
    for r in csv.DictReader(open(f)):
        data[(name, T, int(r['n_prompt']))].append(float(r['avg_ns']) / 1e6)
pred = {1: (1.0, 1.0, 1.0), 2: (1.02, 1.05, 1.08), 4: (1.10, 1.17, 1.24), 8: (1.24, 1.40, 1.55)}
def stat(k): v = data.get(k, []); return {'n': len(v), 'min': min(v), 'median': st.median(v)} if v else None
out = {'label': 'measured (llama-bench -p N -n 0, falcon3-1b TQ2_0, CPU only, M1 Pro); gain = G5_SHARE=0 / G5_SHARE=3', 'cells': {}, 'context_T4': {}}
for T in (1, 2, 4, 8):
    for i, N in enumerate((8, 16, 64)):
        a, b = stat(('s0', T, N)), stat(('s3', T, N))
        if a and b:
            out['cells'][f'T{T}_N{N}'] = {'s0': a, 's3': b, 'gain_min': a['min'] / b['min'], 'gain_median': a['median'] / b['median'], 'predicted': pred[T][i]}
for name in ('tq2', 'vlut', 's0', 's1', 's2', 's3', 's4', 'sdot'):
    for N in (8, 16, 64):
        s = stat((name, 4, N))
        if s: out['context_T4'][f'{name}_N{N}'] = s
json.dump(out, open(os.path.join(H, '../../results/m1/neonshare_summary.json'), 'w'), indent=1)
print('T  N   s0min  s3min  gain(min) gain(med) pred   n')
for k, c in out['cells'].items():
    print(f"{k:8s} {c['s0']['min']:7.1f} {c['s3']['min']:7.1f} {c['gain_min']:.3f} {c['gain_median']:.3f} {c['predicted']:.2f} {c['s0']['n']}/{c['s3']['n']}")
print('T=4 context (min ms):')
for k, s in out['context_T4'].items(): print(f"  {k:10s} min {s['min']:7.1f} med {s['median']:7.1f} n={s['n']}")
