#!/usr/bin/env python3
"""raw/bench/*.csv, raw/ppl/*.log, raw/foot/summary_raw.json -> results/m1/evalrows.json (+ printed tables).
Each llama-bench row = mean over r=3 reps of one session (csv has mean and stddev only); min/median are over the session means (n=2 sessions)."""
import csv, glob, json, os, re, statistics as st, collections
H = os.path.dirname(os.path.abspath(__file__)); R = H + '/../../results/m1/evalrows.json'
TERN = 18 * (2048*2048 + 2*2048*1024 + 2048*2048 + 3*2048*8192)  # ternary linear weights, Falcon3-1B: 18 layers x (q,k,v,o,gate,up,down) = 1.1325e9; LM head (Q6_K) and embedding excluded
d = collections.defaultdict(list)
for f in sorted(glob.glob(H + '/raw/bench/*.csv')):
    m = re.match(r'(\w+?)_(\w+?)_t(\d+)_s(\d+)\.csv', os.path.basename(f))
    if not m or not os.path.getsize(f): continue
    what, tag, T = m.group(1), m.group(2), int(m.group(3))
    for r in csv.DictReader(open(f)): d[(what, tag, T, int(r['n_prompt']))].append((float(r['avg_ns']) / 1e6, float(r['stddev_ns']) / 1e6))
def stat(k):
    v = [x[0] for x in d.get(k, [])]
    return {'n_sessions': len(v), 'min_ms': min(v), 'median_ms': st.median(v), 'session_means_ms': v} if v else None
out = {'label': 'measured: llama-bench -n 0 -ngl 0, falcon3-1b, M1 Pro, fork build-tools (no FP16_VA); ms per forward; GOPS = calculated', 'ternary_params': TERN}
out['prefill_p512'] = {f'{tag}_T{T}': (lambda s: dict(s, tok_s_min=512 / s['min_ms'] * 1e3, tok_s_median=512 / s['median_ms'] * 1e3) if s else None)(stat(('prefill', tag, T, 512))) for T in (1, 4) for tag in ('tq2', 'vlut', 'reg')}
out['gops_T4'] = {}
for tag in ('tq2', 'vlut', 'reg'):
    for N in (1, 8, 16, 32, 64, 128):
        s = stat(('gops', tag, 4, N))
        if s: out['gops_T4'][f'{tag}_N{N}'] = dict(s, gops_best=2 * TERN * N / (s['min_ms'] * 1e-3) / 1e9, gops_median=2 * TERN * N / (s['median_ms'] * 1e-3) / 1e9)
out['fp16build_T4'] = {f'{tag}_N{N}': stat(('fp16build', tag, 4, N)) for tag in ('tq2', 'reg') for N in (64, 512)}
out['ablate_T4_N64'] = {tag: stat(('ablate', tag, 4, 64)) for tag in ('tq2', 'sdot', 'sh0', 'sh1', 'sh2', 'sh3', 'sh4')}
ab = out['ablate_T4_N64']
for k in ab:
    if ab[k] and ab['sh0']: ab[k]['speedup_vs_sh0_min'] = ab['sh0']['min_ms'] / ab[k]['min_ms']; ab[k]['speedup_vs_tq2_min'] = ab['tq2']['min_ms'] / ab[k]['min_ms']
out['ablate_T4_N64_clean_sessions_3_4'] = {}
for tag in ab:
    v = ab[tag]['session_means_ms'][2:4]  # sessions 1-2 of sdot/sh2/sh3/sh4 hit external load (up to 2-3x outliers); 3-4 are clean
    out['ablate_T4_N64_clean_sessions_3_4'][tag] = {'min_ms': min(v), 'median_ms': st.median(v), 'speedup_vs_tq2_min': min(ab['tq2']['session_means_ms'][2:4]) / min(v), 'speedup_vs_sh0_min': min(ab['sh0']['session_means_ms'][2:4]) / min(v)}
def last(p, pat):
    try: return re.findall(pat, open(p).read(), re.M)[-1]
    except Exception: return None
out['ppl'] = {}
for tag in ('tq2', 'reg', 'vlut'):
    w = last(f'{H}/raw/ppl/wt2_{tag}.log', r'Final estimate: PPL = ([\d.]+) \+/- ([\d.]+)')
    hs = last(f'{H}/raw/ppl/hs_{tag}.log', r'^400\t([\d.]+)')
    out['ppl'][tag] = {'wikitext2_ctx512_80chunks': w, 'hellaswag_400': hs}
try: out['footprint'] = json.load(open(H + '/raw/foot/summary_raw.json'))
except Exception: pass
os.makedirs(os.path.dirname(R), exist_ok=True); json.dump(out, open(R, 'w'), indent=1)
print('prefill p512 tok/s (min / median of session means):')
for k, v in out['prefill_p512'].items(): print(f"  {k:8s}", v and f"{v['tok_s_min']:.1f} / {v['tok_s_median']:.1f} n={v['n_sessions']}")
print('GOPS T4 (best / median):')
for k, v in out['gops_T4'].items(): print(f"  {k:10s} {v['min_ms']:8.1f} ms {v['gops_best']:6.1f} / {v['gops_median']:6.1f}")
print('ablate T4 N64 ms (min/median), speedup vs sh0:')
for k, v in ab.items(): print(f"  {k:5s}", v and f"{v['min_ms']:.1f} / {v['median_ms']:.1f}  x{v['speedup_vs_sh0_min']:.3f}  vs tq2 x{v['speedup_vs_tq2_min']:.3f}")
print('ablate clean s3-4:', {k:(round(v['min_ms'],1), round(v['speedup_vs_tq2_min'],2), round(v['speedup_vs_sh0_min'],3)) for k,v in out['ablate_T4_N64_clean_sessions_3_4'].items()})
print('fp16 build T4:', {k: (v and round(v['min_ms'],1)) for k,v in out['fp16build_T4'].items()})
print('ppl:', json.dumps(out['ppl']))
