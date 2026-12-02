"""Summarize scripts/orin/raw/i2s16 (run_e2e.sh, OUT=i2s16 NS=16 CFGS="tq2 hyb i2s i2sm", 3 sessions, 6T, 2026-12-01) into
results/orin/i2s16.json: tokens/s at N = 16 per session, min / median, and GOPS = 2 x 1.1325e9 x tok/s / 1e9 (Table 6).
i2s = board build third_party/bitnet_main/build-i2s; i2sm = third_party/bitnet/build-i2s (bitnet 0b341e5 + our NEON I2_S patch, the
M1 tree); both run the same I2_S.gguf converted on the M1. Measured. Usage: python3 scripts/orin/summarize_i2s16.py"""
import csv, glob, json, os, re, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(H, 'raw', 'i2s16'); R = os.path.join(H, '..', '..', 'results', 'orin', 'i2s16.json')
d = {}
for f in sorted(glob.glob(f'{O}/s*_t6_*.csv')):
    s, k = re.match(r'.*/s(\d)_t6_(\w+)\.csv', f).groups()
    d.setdefault(k, []).append(float(next(csv.DictReader(open(f)))['avg_ts']))
out = {'label': 'measured, Jetson Orin Nano 8GB, 15 W, jetson_clocks, 6 threads, Falcon3-1B, llama-bench -p 16 -n 0 -r 3 (I2_S with -fa off), 3 interleaved sessions (order reversed in session 2); hyb = reg-lut current kernel (build-hyb), tq2 = stock TQ2_0',
       'tok_s': {k: {'sessions': v, 'min': min(v), 'median': st.median(v), 'gops_median': round(2 * 1.1325 * st.median(v), 1)} for k, v in d.items()}}
m = {k: out['tok_s'][k]['median'] for k in d}
out['ratios'] = {'hyb/i2s': round(m['hyb'] / m['i2s'], 3), 'tq2/i2s': round(m['tq2'] / m['i2s'], 3), 'i2sm/i2s': round(m['i2sm'] / m['i2s'], 3)}
json.dump(out, open(R, 'w'), indent=1); print(json.dumps(out['ratios']), {k: (v['median'], v['gops_median']) for k, v in out['tok_s'].items()})
