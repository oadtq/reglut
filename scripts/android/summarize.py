#!/usr/bin/env python3
"""Summarize the Snapdragon 8 Elite (QDC) llama-bench runs into results/8elite/phone_summary.json.

Sessions: raw/s3/*_s1.csv, *_s2.csv (QDC session 3) and raw/s4/*_s3.csv (QDC session 4), same matrix; raw/s5 and raw/s6 (sessions 5, 6) kept separately.
Each cell keeps every repetition-average tok/s per session, the per-session values, their median and min.
All values are measured (llama-bench avg_ts); ratios computed later are calculated.
Usage: python3 scripts/android/summarize.py   (from the reglut repo root)"""
import csv, glob, json, os, re, statistics as st
from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW, OUT = HERE / 'raw', HERE.parent.parent / 'results' / '8elite' / 'phone_summary.json'


def rows(f):
    with open(f) as fh:
        return [r for r in csv.DictReader(fh)]


cells = {}
for f in sorted(glob.glob(str(RAW / 's3' / '*_t*_s[12].csv')) + glob.glob(str(RAW / 's4' / '*_t*_s3.csv'))):
    m = re.match(r'(\w+?)_t(\d)_s(\d)\.csv', os.path.basename(f))
    if not m: continue
    kern, t, s = m.group(1), int(m.group(2)), int(m.group(3))
    for r in rows(f):
        n_p, n_g = int(r['n_prompt']), int(r['n_gen'])
        key = f't{t}|N{n_p}|{kern}' if n_p else f't{t}|tg{n_g}|{kern}'
        cells.setdefault(key, {})[f's{s}'] = float(r['avg_ts'])
for k, v in cells.items():
    xs = list(v.values())
    v['median'] = round(st.median(xs), 2); v['min'] = round(min(xs), 2); v['max'] = round(max(xs), 2); v['n_sessions'] = len(xs)

# T8 N=8 repeats in session 4 (reg-lut vs Q4_0, alternating)
rep = {}
for f in sorted(glob.glob(str(RAW / 's4' / '*_t8_sr*.csv'))):
    kern = os.path.basename(f).split('_')[0]
    for r in rows(f):
        rep.setdefault(kern, []).append(round(float(r['avg_ts']), 2))

# phase ablation (session 3): abl0 full, abl1 skip table build, abl2 skip lookup; p512
abl = {}
for f in sorted(glob.glob(str(RAW / 's3' / 'abl*_t*_sp.csv'))):
    m = re.match(r'abl(\d)_t(\d)_sp\.csv', os.path.basename(f))
    for r in rows(f):
        if int(r['n_prompt']) == 512:
            abl[f't{m.group(2)}|abl{m.group(1)}'] = round(float(r['avg_ts']), 2)


# session 5 (QDC, 2 interleaved sessions): Q4_0 with/without i8mm vs reg-lut, Falcon3-1B; session 6: BitNet b1.58 2B4T p512 T6
def cells_of(pat):
    c = {}
    for f in sorted(glob.glob(str(pat))):
        m = re.match(r'(\w+?)_t(\d)_s(\d)\.csv', os.path.basename(f))
        for r in rows(f):
            c.setdefault(f't{m.group(2)}|N{r["n_prompt"]}|{m.group(1)}', {})[f's{m.group(3)}'] = float(r['avg_ts'])
    for v in c.values():
        xs = list(v.values()); v['median'] = round(st.median(xs), 2); v['min'] = round(min(xs), 2); v['max'] = round(max(xs), 2)
    return dict(sorted(c.items()))
s5, s6 = cells_of(RAW / 's5' / '*_t*_s*.csv'), cells_of(RAW / 's6' / '*_t*_s*.csv')
s7 = cells_of(RAW / 's7' / '*_t*_s*.csv')  # session 7: Falcon3-3B (f3*) and 7B (f7*), p512 T6
s8 = {re.sub(r'_N\d+$', '', k): v for k, v in cells_of(RAW / 's8' / '*_N*_t*_s*.csv').items()}  # session 8: 1B, N = 1-128, T6


def ppl(f):
    if not os.path.exists(f): return None
    m = re.search(r'Final estimate: PPL = ([\d.]+) \+/- ([\d.]+)', open(f).read())
    return {'ppl': float(m.group(1)), 'pm': float(m.group(2))} if m else None


out = {
    'device': 'Snapdragon 8 Elite reference phone (QRD8750, Android 16), Qualcomm Device Cloud; '
              'cpu0-5 3.53 GHz, cpu6-7 4.32 GHz; clocks not pinned (no root)',
    'model': 'Falcon3-1B-1.58bit', 'tool': 'llama-bench -r 3, taskset masks T1=80 T2=c0 T6=3f T8=ff, 10 s cooldown',
    'kernels': {'tq2': 'llama.cpp TQ2_0 (Vec-LUT fork 7a813d9c)', 'vlut': 'Vec-LUT I2_V_4',
                'reg': 'RegLUT GT16, G5_SHARE=3, G5_DYN=1 (decode falls back to TQ2_0)',
                'q4': 'llama.cpp Q4_0 main 56eea9e (repacked, i8mm)'},
    'label': 'measured tok/s; median over sessions',
    'cells': dict(sorted(cells.items())),
    't8_N8_repeats_s4': rep,
    'ablation_p512_s3': abl,
    'session5_falcon1b': {'kernels': {'q4': 'Q4_0 main 56eea9e, i8mm build', 'q4n': 'Q4_0 main 56eea9e, armv8.2-a+dotprod+fp16 (no i8mm)',
                                      'reg': 'RegLUT GT16 G5_SHARE=3 G5_DYN=1', 'tq2': 'TQ2_0 (fork)', 'vlut': 'Vec-LUT I2_V_4'}, 'cells': s5},
    'session6_bitnet2b4t': {'kernels': 'all from the patched fork 7a813d9c (b2q4 = Q4_0 with G5_LUT=0)', 'cells': s6},
    'session7_falcon3b7b': {'kernels': 'same as session 5; f3 = Falcon3-3B, f7 = Falcon3-7B; Q4_0 and I2_V_4 requantized on the phone from TQ2_0 (sha256 matches the Mac files)', 'cells': s7},
    'session8_falcon1b_smallN': {'kernels': 'same as session 5, plus regf = reg with G5_MIN_N=1 (lookup forced at N = 1, 2); same 1B files as sessions 1-5', 'cells': s8},
    'ppl_wikitext2_10chunks_c512': {'tq2_t4': ppl(RAW / 'dyn' / 'ppl_tq2.log'), 'reg_t8': ppl(RAW / 's3' / 'ppl_reg_t8.log'),
                                    'q4_t8': ppl(RAW / 's4' / 'ppl_q4_t8.log')},
}
OUT.parent.mkdir(parents=True, exist_ok=True)
json.dump(out, open(OUT, 'w'), indent=1)
print(OUT, len(cells), 'cells')
