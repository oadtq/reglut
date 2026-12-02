#!/usr/bin/env python3
"""Multi-thread kernel bench (raw/<dev>/mt, SDOT build, 1/2/4/6 threads; LUT path multithreaded since 2026-11-25): best g = 5 LUT vs best SDOT dot kernel per (shape, N), median over sessions.
GOPS (calculated) = 2*M*K*N / time. Writes results/<dev>/kernel_mt.json. Usage: analyze_mt.py orin [subdir]"""
import glob, json, os, statistics as st, sys, collections
here = os.path.dirname(os.path.abspath(__file__)); DEV = sys.argv[1] if len(sys.argv) > 1 else 'orin'; SUB = sys.argv[2] if len(sys.argv) > 2 else 'mt'
cells = collections.defaultdict(lambda: collections.defaultdict(list))
for f in sorted(glob.glob(os.path.join(here, 'raw', DEV, SUB, 's*.jsonl'))):
    for l in open(f):
        if '"cell"' not in l: continue
        c = json.loads(l); assert c['correct'], f
        if 'buildonly' in c['kernel']: continue
        fam = 'lut' if c['kernel'].startswith('lut5') else 'dot' if c['kernel'].startswith('sdot') else None
        if fam: cells[(c['M'], c['K'], c['N'], c['T'])][(fam, c['kernel'])].append(c['ms_med'])
out = {'label': f'measured, {DEV}, {SUB}, warm, median over sessions; best kernel of each family per cell', 'cells': {}}
for (M, K, N, T), ks in sorted(cells.items()):
    med = {k: st.median(v) for k, v in ks.items()}
    lut = min((v, k[1]) for k, v in med.items() if k[0] == 'lut'); dot = min((v, k[1]) for k, v in med.items() if k[0] == 'dot')
    out['cells'][f'{M}x{K}|N{N}|T{T}'] = dict(lut_kernel=lut[1], lut_ms=round(lut[0], 3), lut_gops=round(2 * M * K * N / lut[0] / 1e6, 1),
                                               dot_kernel=dot[1], dot_ms=round(dot[0], 3), dot_gops=round(2 * M * K * N / dot[0] / 1e6, 1), dot_over_lut=round(dot[0] / lut[0], 3))
json.dump(out, open(os.path.join(here, '..', 'results', DEV, 'kernel_mt.json'), 'w'), indent=1)
for k, v in out['cells'].items(): print(k, v['lut_kernel'], v['lut_gops'], '|', v['dot_kernel'], v['dot_gops'], '| dot/lut', v['dot_over_lut'])
