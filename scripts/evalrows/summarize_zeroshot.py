#!/usr/bin/env python3
"""Summarize results/{m1,orin}/raw_zeroshot/*.log (scripts/evalrows/zeroshot.sh) into results/{dev}/zeroshot.json: accuracy (%) and
std. error per task and kernel, Falcon3-1B, full validation sets. Measured. Usage: python3 scripts/evalrows/summarize_zeroshot.py m1|orin"""
import glob, json, os, re, sys
dev = sys.argv[1]; R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'results', dev)
acc = {}
for f in sorted(glob.glob(f'{R}/raw_zeroshot/*.log')):
    task, cfg = os.path.basename(f)[:-4].rsplit('_', 1) if not f.endswith('_q4_0.log') else (os.path.basename(f)[:-9], 'q4_0')
    m = re.search(r'Final (?:result|Winogrande score\(\d+ tasks\)): ([\d.]+) \+/- ([\d.]+)', open(f, errors='replace').read())
    if m: acc.setdefault(task, {})[cfg] = {'acc': float(m.group(1)), 'se': float(m.group(2))}
# HellaSwag (first 400 tasks) carried in from the earlier quality runs so Table 11 reads one file per device
R0 = os.path.join(R, '..', '..')
if dev == 'm1':
    hs = {c: {'acc': v} for c, v in json.load(open(f'{R}/quality.json'))['hellaswag400']['1b'].items()}
    lg = f'{R0}/scripts/m1/raw/quality/hs_1b_i2s.log'
    if os.path.exists(lg): hs['i2s'] = {'acc': float(re.search(r'^400\t([\d.]+)', open(lg).read(), re.M).group(1))}
else:
    o = json.load(open(f'{R}/hellaswag.json')); ren = {'reg16': 'rl', 'q4': 'q4_0', 'vlut': 'vlut4', 'tq2': 'tq2'}
    hs = {ren[c]: {'acc': v, 'se': o['se'][c]} for c, v in o['acc'].items()}
acc['hellaswag400'] = hs
extra = {}  # M1 HellaSwag 400 on 3B and 7B (Table 11 caption), from scripts/m1/raw/quality/hs_{3b,7b}_{cfg}.log
if dev == 'm1':
    for m in ('3b', '7b'):
        for c in ('tq2', 'rl', 'vlut4', 'q4_0'):
            lg = f'{R0}/scripts/m1/raw/quality/hs_{m}_{c}.log'
            if os.path.exists(lg): extra.setdefault(f'hellaswag400_{m}', {})[c] = float(re.search(r'^400\t([\d.]+)', open(lg).read(), re.M).group(1))
out = {'label': f'measured, {dev}, Falcon3-1B, llama-perplexity multiple-choice (ARC-Easy 570, ARC-Challenge 299, PIQA 1838) and WinoGrande (1267), full validation sets; data scripts/evalrows/get_zeroshot.py',
       'threads': {'m1': 4, 'orin': 6}[dev], 'acc': acc, 'hellaswag400_larger_models': extra,
       'rl_minus_tq2': {t: round(v['rl']['acc'] - v['tq2']['acc'], 2) for t, v in acc.items() if 'rl' in v and 'tq2' in v}}
json.dump(out, open(f'{R}/zeroshot.json', 'w'), indent=1)
for t, v in acc.items(): print(t, {c: x['acc'] for c, x in v.items()})
print('rl - tq2', out['rl_minus_tq2'])
