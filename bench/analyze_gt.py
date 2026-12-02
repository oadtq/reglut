#!/usr/bin/env python3
"""GT sweep (table tile size, F12) from the two-build kernel runs: every g = 5 LUT variant (R8/R16 x GT 16/24/32/48, prefetch variants)
is timed in each cell of raw/<dev>/twobuild_N (SDOT build; the LUT kernels are identical in both builds).
Time relative to the fastest variant per (shape, N), median over sessions. Usage: analyze_gt.py orin -> results/orin/gt_sweep.json"""
import glob, json, os, statistics as st, sys, collections
here = os.path.dirname(os.path.abspath(__file__)); DEV = sys.argv[1] if len(sys.argv) > 1 else 'orin'
RAW = os.path.join(here, 'raw', 'twobuild_N') if DEV == 'm1' else os.path.join(here, 'raw', DEV, 'twobuild_N')
cells = collections.defaultdict(list)  # (shape, N, kernel) -> [ms_med per session]
for f in sorted(glob.glob(os.path.join(RAW, 's*_sdot.jsonl'))):
    for l in open(f):
        if '"cell"' not in l: continue
        c = json.loads(l)
        if c['kernel'].startswith('lut5') and 'buildonly' not in c['kernel']:
            assert c['correct']; cells[(f"{c['M']}x{c['K']}", c['N'], c['kernel'])].append(c['ms_med'])
out = {'label': f'measured, {DEV}, 1 thread, warm, median over sessions of per-session medians; rel = time / fastest g=5 variant in the cell', 'cells': {}}
for shp, N in sorted({(s, n) for s, n, _ in cells}):
    ks = {k: st.median(v) for (s, n, k), v in cells.items() if s == shp and n == N}
    best = min(ks.values())
    out['cells'][f'{shp}|N{N}'] = {k: dict(ms=round(t, 3), rel=round(t / best, 3)) for k, t in sorted(ks.items(), key=lambda x: x[1])}
os.makedirs(os.path.join(here, '..', 'results', DEV), exist_ok=True)
json.dump(out, open(os.path.join(here, '..', 'results', DEV, 'gt_sweep.json'), 'w'), indent=1)
for key, v in out['cells'].items(): print(key, ' '.join(f"{k.replace('lut5_', '')} {x['rel']}" for k, x in v.items()))
