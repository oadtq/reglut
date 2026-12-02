#!/usr/bin/env python3
"""Summarise raw/gsweep/*.jsonl -> ../results/m1/gsweep_summary.json. Ratios vs g=5 (g5_R16_GT24), median of all session-medians; min also reported."""
import json, glob, statistics as st, collections, os, sys
here = os.path.dirname(os.path.abspath(__file__))
# usage: analyze_gsweep.py [m1|orin] [REF_KERNEL] [SUBDIR]; m1 reads raw/gsweep, others raw/<dev>/<SUBDIR> (default gsweep) -> results/<dev>/<SUBDIR>_summary.json; REF default g5_R16_GT24
DEV = sys.argv[1] if len(sys.argv) > 1 else 'm1'; REF = sys.argv[2] if len(sys.argv) > 2 else 'g5_R16_GT24'
SUB = sys.argv[3] if len(sys.argv) > 3 else 'gsweep'
RAW = f'{here}/raw/gsweep' if DEV == 'm1' else f'{here}/raw/{DEV}/{SUB}'
cells = collections.defaultdict(list)  # (shape, mode, kernel) -> list of (session, med, min, all)
meta = {}
for f in sorted(glob.glob(f'{RAW}/s[0-9]_*.jsonl')):
    for l in open(f):
        d = json.loads(l)
        if d['type'] != 'cell': continue
        cells[(f"{d['M']}x{d['K']}", d['mode'], d['kernel'])].append(d)
        meta[d['kernel']] = (d['g'], d['half'], d['lookup'], d['table_bytes'], d['idx_bytes'])
        assert d['correct']
out = {'label': 'measured', 'machine': {'m1': 'Apple M1 Pro P-core 1T, N=8, int8 act x ternary w -> int32, clang -O3 -mcpu=apple-m1', 'orin': 'Jetson Orin Nano A78AE core 3, 1T, N=8, g++ 11.4 -O3 -mcpu=native, 1.51 GHz'}.get(DEV, DEV), 'reference': REF, 'sessions': 3, 'reps': 21, 'results': {}}
def pred(g, M, cb=1.0):  # instruction-count model (calculated): K/g lookups + K/g*3^g/M build stores per output (K cancels in ratios)
    return (1 / g) * (1 + cb * 3 ** g / M)
for shp in sorted({k[0] for k in cells}):
    M, K = map(int, shp.split('x'))
    for mode in ('warm', 'cold'):
        rows = {}
        for (s, m, k), ds in cells.items():
            if s != shp or m != mode: continue
            meds = [d['ms_med'] for d in ds]; mins = [d['ms_min'] for d in ds]
            rows[k] = dict(g=meta[k][0], half=meta[k][1], lookup=meta[k][2], table_kb=meta[k][3] / 1024, idx_mb=meta[k][4] / 1e6,
                           ns_per_out_med=st.median(meds) * 1e6 / (M * 8), ns_per_out_min=min(mins) * 1e6 / (M * 8),
                           session_meds_ms=meds, spread_pct=100 * (max(meds) - min(meds)) / st.median(meds))
        ref = rows[REF]['ns_per_out_med']; refm = rows[REF]['ns_per_out_min']
        for k, r in rows.items(): r['rel_g5_med'] = r['ns_per_out_med'] / ref; r['rel_g5_min'] = r['ns_per_out_min'] / refm
        model = {f'g{g}': pred(g, M) / pred(5, M) for g in (3, 4, 5, 6)}
        out['results'][f'{shp}_{mode}'] = {'kernels': rows, 'model_instr_count_rel_g5': model}
json.dump(out, open(f'{here}/../results/{DEV}/{SUB}_summary.json', 'w'), indent=1)
for key, v in out['results'].items():
    print(key, 'model:', {k: round(x, 2) for k, x in v['model_instr_count_rel_g5'].items()})
    for k, r in sorted(v['kernels'].items(), key=lambda kr: (kr[1]['g'], kr[1]['half'], not kr[1]['lookup'])):
        print(f"  {k:22s} {r['ns_per_out_med']:7.2f} ns/out  rel_g5 {r['rel_g5_med']:.3f} (min {r['rel_g5_min']:.3f})  tbl {r['table_kb']:.0f}KB  spread {r['spread_pct']:.1f}%")
