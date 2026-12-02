# Summarise raw/twobuild: best LUT (g = 5) and best dot kernel per (session, shape, build); ratio = dot / LUT time.
import glob, json, os, statistics as st
here = os.path.dirname(os.path.abspath(__file__)); rows = {}
for f in sorted(glob.glob(os.path.join(here, 'raw', 'twobuild', 's*.jsonl'))):
    cells = [json.loads(l) for l in open(f) if '"cell"' in l]
    assert all(c['correct'] for c in cells), f
    s, M, K, b = os.path.basename(f)[:-6].split('_')
    lut = min((c for c in cells if c['kernel'].startswith('lut5') and 'buildonly' not in c['kernel']), key=lambda c: c['ms_med'])
    dot = min((c for c in cells if c['kernel'].startswith(b)), key=lambda c: c['ms_med'])
    rows.setdefault(f'{M}x{K}', {}).setdefault(b, []).append(dict(session=s, lut=lut['kernel'], lut_ms=lut['ms_med'], dot=dot['kernel'], dot_ms=dot['ms_med'], ratio=round(dot['ms_med'] / lut['ms_med'], 3)))
out = {}
for shp, d in rows.items():
    out[shp] = {b: dict(runs=v, ratio_median=round(st.median(r['ratio'] for r in v), 3), ratio_range=[min(r['ratio'] for r in v), max(r['ratio'] for r in v)]) for b, v in d.items()}
    out[shp]['nodot_over_sdot_ratio'] = round(out[shp]['nodot']['ratio_median'] / out[shp]['sdot']['ratio_median'], 3)
os.makedirs(os.path.join(here, '..', 'results', 'm1'), exist_ok=True)
json.dump(out, open(os.path.join(here, '..', 'results', 'm1', 'twobuild_summary.json'), 'w'), indent=1)
for shp, d in out.items():
    print(shp, 'SDOT', d['sdot']['ratio_median'], d['sdot']['ratio_range'], '| no-SDOT', d['nodot']['ratio_median'], d['nodot']['ratio_range'], '| x', d['nodot_over_sdot_ratio'],
          '| best dot', d['sdot']['runs'][0]['dot'], d['nodot']['runs'][0]['dot'])
