# Kill metric on pooled data: min over v5 (3 reps) and v6 (5 reps) = 8 reps, and per-run min/median reps. Variant clock_l1.
import sys, json, statistics as st
sys.argv = ['x', 'clock_l1']
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import throughput_model_x86 as m
v5 = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'x86', 'summary_v5.json'))); v6 = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'x86', 'summary_v6.json')))
def reps(c, N): return v5[f't2|{c}|N{N}']['reps'] + v6[f't2|{c}|N{N}']['reps']
for stat, fn in (('min', min), ('median', st.median)):
    out = []
    for N in (8, 16, 32, 64):
        rl = fn(reps('reglut8s_sh', N)) if N <= 8 else min(fn(reps('reglut8s_sh', N)), fn(reps('reglut16_sh', N)))
        rl = min(fn(reps('reglut8s_sh', N)), fn(reps('reglut16_sh', N)))
        vn = fn(reps('sdotA', N))
        pr = (m.T('vnni', N) + m.R(N)) / (min(m.T('reglut8s_sh', N), m.T('reglut16_sh', N)) + m.R(N))
        out.append((N, vn / rl, pr, pr / (vn / rl) - 1))
    print(stat, ' '.join(f'N{n}: meas {a:.2f} pred {b:.2f} err {e:+.0%}' for n, a, b, e in out), '| max', f'{max(abs(e) for *_, e in out):.0%}')
