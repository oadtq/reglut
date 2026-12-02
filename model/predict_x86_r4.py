# x86 model revision 4 (pre-registered 2026-12-02): revision 3 (predict_x86_r3.py) with one change: the table-load cost c_tab is
# scaled by rate(32 KB) / rate(table footprint) from the i7 tabfoot probe (results/x86/tabfoot.txt); 32 KB because R_IDX was probed
# on a 32 KB table. Footprint per tile = GT x 243 x W x 2 B (W8 rows looked up at the 32 B-row probe rate: an assumption).
# Nothing fitted to kernel timings. Usage: python3 predict_x86_r4.py -> results/x86/r4_pred.json ; ... score FILE
import json, os, statistics as st, sys
import predict_x86_r3 as Q3, tabfoot as TF
X = Q3.X; PTS = TF.load('x86'); C_TAB = X.c_tab
def slow(W, GT): return TF.rate(PTS, 32) / TF.rate(PTS, GT * 243 * W * 2 / 1024)
def lut_ms(M, K, N, T, W, GT):
    X.c_tab = C_TAB * slow(W, GT)
    try: return Q3.lut_ms(M, K, N, T, W, GT)
    finally: X.c_tab = C_TAB
CFG = [(16, 4), (16, 6), (16, 10), (16, 12), (8, 12)]
CELLS = [(M, K, N, T, W, GT) for M, K in [(3072, 7680), (7680, 3072), (4480, 4480)] for N in [32, 128] for T in [1, 2] for W, GT in CFG]
key = lambda c: '{}x{}|N{}|T{}|W{}|GT{}'.format(*c)
if __name__ == '__main__':
    pred = {key(c): dict(r4=lut_ms(*c), r3=Q3.lut_ms(*c)) for c in CELLS}
    if len(sys.argv) > 2 and sys.argv[1] == 'score':
        Mz = json.load(open(sys.argv[2])); E = {'r4': [], 'r3': []}; G = []
        for k, p in pred.items():
            if k in Mz:
                for n in E: E[n].append(abs(p[n] / Mz[k] - 1))
                print(f"{k:34s} meas {Mz[k]:7.2f} r4 {p['r4']/Mz[k]-1:+.0%} r3 {p['r3']/Mz[k]-1:+.0%}")
        for n, v in E.items(): print(f'{n:3s} max {max(v):.0%} median {st.median(v):.0%} (n {len(v)})')
        for c in CELLS:  # GT ranking among the W16 tiles
            if c[4:] == (16, 4):
                ks = [key(c[:4] + (16, g)) for g in (4, 6, 10, 12)]
                if all(k in Mz for k in ks): G.append(min(ks, key=Mz.get) == min(ks, key=lambda k: pred[k]['r4']))
        print(f'best W16 GT picked right: {sum(G)}/{len(G)}')
    else:
        json.dump(dict(slow={f'W{w}GT{g}': slow(w, g) for w, g in CFG}, cells=pred), open(os.path.join(Q3.R, 'r4_pred.json'), 'w'), indent=1)
        print(' '.join(f'W{w}GT{g} x{slow(w, g):.2f}' for w, g in CFG))
        for k, p in pred.items(): print(f"{k:34s} r4 {p['r4']:7.2f} r3 {p['r3']:7.2f}")
