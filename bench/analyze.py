# Summarise raw/s*_*.jsonl: best g5 LUT, kernel A and best SDOT per (session, shape, mode); ratio = SDOT / LUT.
import glob, json, os
here = os.path.dirname(os.path.abspath(__file__)); out = {}
for f in sorted(glob.glob(os.path.join(here, 'raw', 's*_T1_*.jsonl'))):
    cells = [json.loads(l) for l in open(f) if '"cell"' in l]
    assert all(c['correct'] for c in cells), f
    pick = lambda p: min((c for c in cells if c['kernel'].startswith(p) and 'buildonly' not in c['kernel']), key=lambda c: c['ms_med'])
    l5, a, sd = pick('lut5'), pick('lutA'), pick('sdot')
    b = [c for c in cells if 'buildonly' in c['kernel']][0]
    out[os.path.basename(f)[:-6]] = dict(lut5=l5['kernel'], lut5_ms=l5['ms_med'], lut5_c=l5['c_ns_per_128bit_load'], A_ms=a['ms_med'],
        sdot=sd['kernel'], sdot_ms=sd['ms_med'], g5_over_sdot=round(sd['ms_med'] / l5['ms_med'], 3),
        g5_over_A=round(a['ms_med'] / l5['ms_med'], 3), build_frac=round(b['ms_med'] / l5['ms_med'], 3))
json.dump(out, open(os.path.join(here, 'raw', 'summary.json'), 'w'), indent=1)
for k, v in out.items(): print(k, v['lut5'], v['lut5_ms'], v['sdot'], v['sdot_ms'], 'x', v['g5_over_sdot'], 'vsA', v['g5_over_A'], 'build', v['build_frac'])
