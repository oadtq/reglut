#!/usr/bin/env python3
"""Summarize M1 zero-shot (run_zeroshot.sh), HellaSwag 3B/7B and I2_S 1B perplexity (run_quality.sh) logs
into results/m1/zeroshot.json. Accuracy and SE are recomputed from the per-task running-accuracy lines
(SE = sqrt(p(1-p)/(n-1)), llama.cpp's formula) and checked against the 'Final result' line where present."""
import json, math, re, hashlib, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'raw'); Z = os.path.join(os.environ.get('REGLUT_MODELS', os.path.expanduser('~/ternary_models')), 'eval', 'zs')
def acc(path):
    rows = [l.split('\t') for l in open(path, errors='replace') if re.match(r'^\d+\t', l)]
    n = int(rows[-1][0]); p = float(rows[-1][1].rstrip('%')) / 100
    k = round(p * n); p = k / n; se = math.sqrt(p * (1 - p) / (n - 1))
    m = re.search(r'Final result: ([\d.]+) \+/- ([\d.]+)', open(path, errors='replace').read())
    if m: assert abs(float(m.group(1)) - 100 * p) < 0.01, path
    return {'n': n, 'correct': k, 'acc': round(100 * p, 2), 'se': round(100 * se, 2)}
out = {'label': 'measured, Apple M1 Pro (new unit), CPU only (GGML_METAL=OFF builds, -ngl 0), 4 threads, 2026-12-01; '
                 'fork llama-perplexity (third_party/vlut/build-tools), tq2 = G5_LUT=0, rl = G5_LUT=1 G5_SHARE=3; accuracy in %, SE = sqrt(p(1-p)/(n-1))',
       'data': {f: hashlib.sha256(open(os.path.join(Z, f), 'rb').read()).hexdigest() for f in
                ['arc-easy-validation.bin', 'arc-challenge-validation.bin', 'piqa-validation.bin', 'winogrande-debiased-eval.csv']},
       'tasks': {'arce': 'ARC-Easy validation, 400 of 570 (mt19937(1) draw)', 'arcc': 'ARC-Challenge validation, all 299',
                 'piqa': 'PIQA dev, 400 of 1838', 'wino': 'WinoGrande debiased eval, 400 of 1267', 'hellaswag400': 'klosax hellaswag_val_full, 400 tasks, llama.cpp task order (run_quality.sh HS_ONLY=1)'},
       'zeroshot': {}, 'hellaswag400': {}, 'i2s_1b': {}}
for t in ['arce', 'arcc', 'piqa', 'wino']:
    for m in ['1b', '3b', '7b']:
        c = {k: acc(f'{R}/zeroshot/{t}_{m}_{k}.log') for k in ['tq2', 'rl']}
        c['rl_minus_tq2'] = round(100 * (c['rl']['correct'] - c['tq2']['correct']) / c['tq2']['n'], 2)
        out['zeroshot'].setdefault(t, {})[m] = c
for m in ['3b', '7b']:
    h = out['hellaswag400'][m] = {k: acc(f'{R}/quality/hs_{m}_{k}.log') for k in ['tq2', 'rl']}
    h['rl_minus_tq2'] = round(100 * (h['rl']['correct'] - h['tq2']['correct']) / 400, 2)
w = open(f'{R}/quality/wt2_1b_i2s.log', errors='replace').read()
f = re.search(r'Final estimate: PPL = ([\d.]+) \+/- ([\d.]+)', w)
out['i2s_1b']['wt2_ppl'] = {'ppl': float(f.group(1)), 'err': float(f.group(2)), 'settings': 'ctx 512, 80 chunks, 4T, bitnet.cpp build-i2s'}
h = f'{R}/quality/hs_1b_i2s.log'
if os.path.exists(h) and acc(h)['n'] == 400: out['i2s_1b']['hellaswag400'] = acc(h)  # skip partial runs
dst = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../results/m1/zeroshot.json')
json.dump(out, open(dst, 'w'), indent=1); print(json.dumps(out, indent=1))
