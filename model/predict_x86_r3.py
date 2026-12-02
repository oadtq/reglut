# x86 model revision 3 (pre-registered 2026-12-02): revision 2 (predict_x86_l2.py) with two inputs replaced by probe measurements:
# (1) clock: the median 1-thread dependent-add clock from results/x86/scale2t.txt (about 4.6 GHz) instead of F_MIX;
# (2) 2-thread scaling: per-thread L1 table-lookup rate at 2T over 1T (same file, cpus 0 and 2) divides the 2T compute term,
#     and the L2 flush term at 2T uses the 2-thread RMW rate (196-590 KB rows, same file).
# Applies to reg-lut and to the dot kernel's compute term alike. Nothing fitted to kernel timings.
# Usage: python3 predict_x86_r3.py -> results/x86/r3_pred.json ; python3 predict_x86_r3.py score FILE
import json, os, statistics as st, sys
import predict_x86_l2 as Q
P, X, R = Q.P, Q.X, Q.R
L = [l.split() for l in open(os.path.join(R, 'scale2t.txt')) if 'probe' in l]
F = st.median(float(x[2]) for x in L) * 1e9
def look(T): return st.median(float(x[-1]) for x in L if x[4] == 'lookup' and int(x[6]) == T)
SCALE2 = look(2) / look(1)
def l2_bns(T): return st.median(float(x[-1]) * float(x[2]) for x in L if x[4] == 'rmw' and int(x[6]) == T and int(x[8]) in (196, 590))
def lut_ms(M, K, N, T, W, GT):
    X.cores = T; s = SCALE2 if T == 2 else 1.0
    c = X.lut(N, W, 5, GT, 1, Mrows=M) / X.Wt * (M * K)
    ms = max(c / T / s / F, M * K / 5 / P.BW[T]) * 1e3
    if (M / T) * W * 4 > Q.L1: ms += M * (K / 5 / GT) * P.ceil(N, W) / W * 2 * W * 4 / l2_bns(T) / T * 1e-6
    return ms
def dot_ms(M, K, N, T):
    s = SCALE2 if T == 2 else 1.0
    RR, NT = 2, 4; steps = (M / RR) * (P.ceil(N, 8) / NT) * (K / 32)
    cyc = max(RR * NT / P.R_VNNI, (2 * RR + RR * NT) / P.VP) / 0.8
    return max(steps * cyc / T / s / F, M * K / 4 / P.BW[T]) * 1e3
CELLS = [(M, K, N, T, W, GT) for M, K in [(2560, 6400), (6400, 2560), (5120, 5120)] for N in [32, 128] for T in [1, 2] for W, GT in [(16, 3), (16, 8), (8, 5)]]
key = lambda c: '{}x{}|N{}|T{}|W{}|GT{}'.format(*c)
if __name__ == '__main__':
    pred = {key(c): dict(r3=lut_ms(*c), r2=Q.lut_ms(*c), dot_r3=dot_ms(*c[:4]), dot_r2=P.dot_ms(*c[:4], 0)) for c in CELLS}
    if len(sys.argv) > 2 and sys.argv[1] == 'score':
        Mz = json.load(open(sys.argv[2])); E = {n: [] for n in ('r3', 'r2', 'ratio_r3', 'ratio_r2', 'ratio_null')}
        for k, p in pred.items():
            if k not in Mz: continue
            m = Mz[k]; mr = m['dot'] / m['lut']
            E['r3'].append(abs(p['r3'] / m['lut'] - 1)); E['r2'].append(abs(p['r2'] / m['lut'] - 1))
            E['ratio_r3'].append(abs(p['dot_r3'] / p['r3'] / mr - 1)); E['ratio_r2'].append(abs(p['dot_r2'] / p['r2'] / mr - 1)); E['ratio_null'].append(abs(1 / mr - 1))
            print(f"{k:32s} meas {m['lut']:7.2f} r3 {p['r3']/m['lut']-1:+.0%} r2 {p['r2']/m['lut']-1:+.0%}")
        for n, v in E.items(): print(f'{n:10s} max {max(v):.0%} median {st.median(v):.0%} (n {len(v)})')
    else:
        json.dump(dict(clock_ghz=F / 1e9, scale_2T=SCALE2, l2_bytes_per_ns={T: l2_bns(T) for T in (1, 2)}, cells=pred), open(os.path.join(R, 'r3_pred.json'), 'w'), indent=1)
        print(f'clock {F/1e9:.3f} GHz (r2 used {P.f/1e9:.2f}) scale2T {SCALE2:.3f} L2 {l2_bns(1):.0f}/{l2_bns(2):.0f} B/ns')
        for k, p in pred.items(): print(f"{k:32s} lut r3 {p['r3']:7.2f} r2 {p['r2']:7.2f} | dot r3 {p['dot_r3']:7.2f}")
