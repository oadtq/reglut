# Summarise raw/twobuild_N (N = 8, 16, 64; both builds): best LUT (g = 5) and best dot kernel per (session, shape, build, N); ratio = dot / LUT time.
# Usage: analyze_twobuild_N.py [m1|orin]: reads raw/twobuild_N (m1) or raw/<dev>/twobuild_N, writes results/<dev>/twobuild_N_summary.json. Requires every cell bit-exact (correct == true).
import glob, json, os, sys, statistics as st
here = os.path.dirname(os.path.abspath(__file__)); rows = {}
DEV = sys.argv[1] if len(sys.argv) > 1 else 'm1'; RAW = os.path.join(here, 'raw', 'twobuild_N') if DEV == 'm1' else os.path.join(here, 'raw', DEV, 'twobuild_N')
for f in sorted(glob.glob(os.path.join(RAW, 's*.jsonl'))):
    cells = [json.loads(l) for l in open(f) if '"cell"' in l]
    assert cells and all(c['correct'] for c in cells), f
    s, M, K, b = os.path.basename(f)[:-6].split('_')
    for N in sorted({c['N'] for c in cells}):
        cn = [c for c in cells if c['N'] == N]
        lut = min((c for c in cn if c['kernel'].startswith('lut5') and 'buildonly' not in c['kernel']), key=lambda c: c['ms_med'])
        dot = min((c for c in cn if c['kernel'].startswith(b)), key=lambda c: c['ms_med'])
        rows.setdefault(f'{M}x{K}', {}).setdefault(b, {}).setdefault(str(N), []).append(dict(session=s, lut=lut['kernel'], lut_ms=lut['ms_med'], dot=dot['kernel'], dot_ms=dot['ms_med'], ratio=round(dot['ms_med'] / lut['ms_med'], 4)))
out = {}
for shp, d in rows.items():
    out[shp] = {b: {N: dict(runs=v, ratio_median=round(st.median(r['ratio'] for r in v), 4), lut_ms_median=st.median(r['lut_ms'] for r in v), dot_ms_median=st.median(r['dot_ms'] for r in v),
                            ratio_range=[min(r['ratio'] for r in v), max(r['ratio'] for r in v)]) for N, v in nd.items()} for b, nd in d.items()}
json.dump(out, open(os.path.join(here, '..', 'results', DEV, 'twobuild_N_summary.json'), 'w'), indent=1)
for shp, d in out.items():
    for N in d['sdot']:
        print(shp, 'N', N, 'SDOT', d['sdot'][N]['ratio_median'], d['sdot'][N]['ratio_range'], '| no-SDOT', d['nodot'][N]['ratio_median'], d['nodot'][N]['ratio_range'])
