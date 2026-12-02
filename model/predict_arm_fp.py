# ARM model revision 2 (pre-registered 2026-12-02): predict_arm_l2.py with one change: the 4 table-load cycles per lookup are scaled
# by rate_L1 / rate(table footprint), both from the Orin tabfoot probe (results/orin/probe/tabfoot.txt). Table footprint per tile =
# GT x 243 x 16 B. rate_L1 = median probed rate at footprints <= 46 KB. Only the table-load part slows; index, flush, build terms unchanged.
# Nothing fitted to kernel timings. Usage: python3 predict_arm_fp.py -> results/orin/arm_fp_pred.json ; ... score FILE
import json, os, statistics as st, sys
import predict_arm_l2 as P, tabfoot as TF
A = P.A; PTS = TF.load('orin'); R_L1 = st.median(r for k, r in PTS if k <= 46)
def slow(gt): return R_L1 / TF.rate(PTS, gt * 243 * 16 / 1024)
def cyc_per_lookup(M, T, gt): return (4 * slow(gt) + 8 / gt + A.PF + A.BUILD_UOPS / (M / T)) / A.U
def new_ms(M, K, N, T, gt):
    s = P.SCALE2 if T == 2 else 1.0; ceil = P.ceil
    c = P.lookups(M, K, N) / T * cyc_per_lookup(M, T, gt) / s
    fp = (ceil(N, 8) / 8) * (M / T) * 32
    if fp > P.L1:
        kb = next((k for k in (128, 512, 1024) if fp <= k * 1024), 1024)
        c += M / T * (K / 5 / gt) * (ceil(N, 8) / 8) * 64 / P.rmw_bpc(kb, T)
    return max(c / A.F, M * K / 5 / A.BW) * 1e3
CELLS = [(M, K, N, T, gt) for M, K in [(3072, 8192), (8192, 3072), (4096, 4096)] for N in [8, 16, 64] for T in [1, 2] for gt in [16, 32, 48]]
key = lambda c: '{}x{}|N{}|T{}|G{}'.format(*c)
if __name__ == '__main__':
    pred = {key(c): dict(fp=new_ms(*c), l2=P.new_ms(*c), roof=P.roof_ms(*c)) for c in CELLS}
    if len(sys.argv) > 2 and sys.argv[1] == 'score':
        Mz = json.load(open(sys.argv[2])); E = {n: [] for n in ('fp', 'l2', 'roof')}; G = []
        for k, p in pred.items():
            if k in Mz:
                for n in E: E[n].append(abs(p[n] / Mz[k] - 1))
                print(f"{k:28s} meas {Mz[k]:8.3f} fp {p['fp']/Mz[k]-1:+.0%} l2 {p['l2']/Mz[k]-1:+.0%} roof {p['roof']/Mz[k]-1:+.0%}")
        for n, v in E.items(): print(f'{n:5s} max {max(v):.0%} median {st.median(v):.0%} (n {len(v)})')
        for k in pred:   # GT ranking: does the model pick the fastest GT per (shape, N, T)?
            if k.endswith('G16') and k in Mz:
                b = k[:-3]; gs = [g for g in (16, 32, 48) if f'{b}G{g}' in Mz]
                G.append(min(gs, key=lambda g: Mz[f'{b}G{g}']) == min(gs, key=lambda g: pred[f'{b}G{g}']['fp']))
        print(f'best-GT picked right: {sum(G)}/{len(G)}')
    else:
        json.dump(dict(rate_L1=R_L1, slow={g: slow(g) for g in (16, 32, 48)}, cells=pred), open(os.path.join(P.RD, 'arm_fp_pred.json'), 'w'), indent=1)
        print(f'rate_L1 {R_L1:.3f}/ns slowdown G16 {slow(16):.2f} G32 {slow(32):.2f} G48 {slow(48):.2f}')
        for k, p in pred.items(): print(f"{k:28s} fp {p['fp']:8.3f} l2 {p['l2']:8.3f}")
