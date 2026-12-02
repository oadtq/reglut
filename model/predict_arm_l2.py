# ARM model revision (pre-registered 2026-12-02): variant A of throughput_model_arm.py (Orin probes) plus
# (1) an accumulator-flush term priced from the measured NEON read-modify-write probe (results/orin/probe/l2rmw_scale.txt),
# (2) a measured 2-thread scaling factor (same probe file, L1 table-lookup loop on 1 vs 2 pinned cores), and
# (3) table builds amortised over the rows each thread owns (M/T), since every thread builds every table (lut5_run_mt).
# Flush term: the bench kernel (lut5_run / lut5_run_mt) loops tile -> token tile -> rows, so between two visits of one accumulator
# row every token tile's rows are touched: footprint = ceil(N,8)/8 x (M/T) x 8 x 4 B per thread. If that exceeds the 64 KB L1D,
# every (row, tile, token tile) flush moves 2 x 32 B at the probed RMW rate for the smallest probed buffer >= footprint
# (128/512/1024 KB; 1024 KB used above that), at the matching thread count, ADDED to the cycle bound (no overlap assumed).
# Nothing is fitted to kernel timings.  Usage: python3 predict_arm_l2.py -> results/orin/arm_l2_pred.json ; ... score FILE
import contextlib, io, json, math, os, re, statistics as st, sys
H = os.path.dirname(os.path.abspath(__file__)); RD = os.path.join(H, '..', 'results', 'orin')
argv, sys.argv = sys.argv, [sys.argv[0], 'orin']
with contextlib.redirect_stdout(io.StringIO()): import throughput_model_arm as A
sys.argv = argv
L = [l.split() for l in open(os.path.join(RD, 'probe', 'l2rmw_scale.txt')) if 'probe' in l]
def rmw_bpc(kb, T): return st.median(float(x[-1]) for x in L if x[4] == 'rmw' and int(x[6]) == T and int(x[8]) == kb)
SCALE2 = st.median(float(x[-1]) for x in L if x[4] == 'lookup' and x[6] == '2') / st.median(float(x[-1]) for x in L if x[4] == 'lookup' and x[6] == '1')
L1 = 64 * 1024
ceil = A.ceil
def cyc_per_lookup(M, T, gt): return (4 + 8 / gt + A.PF + A.BUILD_UOPS / (M / T)) / A.U
def lookups(M, K, N): return M * (K / 5) * (ceil(N, 8) / 8)
def old_ms(M, K, N, T, gt): return max(lookups(M, K, N) * A.lut_cycles_per_lookup(M, gt) / A.F / T, M * K / 5 / A.BW) * 1e3
def new_ms(M, K, N, T, gt):
    s = SCALE2 if T == 2 else 1.0
    c = lookups(M, K, N) / T * cyc_per_lookup(M, T, gt) / s
    fp = (ceil(N, 8) / 8) * (M / T) * 32
    if fp > L1:
        kb = next((k for k in (128, 512, 1024) if fp <= k * 1024), 1024)
        c += M / T * (K / 5 / gt) * (ceil(N, 8) / 8) * 64 / rmw_bpc(kb, T)
    return max(c / A.F, M * K / 5 / A.BW) * 1e3
def roof_ms(M, K, N, T, gt): return max(lookups(M, K, N) / (A.RATE_IDX * A.F) / T, M * K / 5 / A.BW) * 1e3
CELLS = [(M, K, N, T, gt) for M, K in [(2560, 6912), (6912, 2560), (5120, 5120)] for N in [8, 16, 64] for T in [1, 2] for gt in [16, 24]]
key = lambda c: '{}x{}|N{}|T{}|G{}'.format(*c)
if __name__ == '__main__':
    pred = {key(c): dict(new=new_ms(*c), old=old_ms(*c), roof=roof_ms(*c)) for c in CELLS}
    if len(sys.argv) > 2 and sys.argv[1] == 'score':
        Mz = json.load(open(sys.argv[2])); E = {n: [] for n in ('new', 'old', 'roof')}
        for k, p in pred.items():
            if k in Mz:
                for n in E: E[n].append(abs(p[n] / Mz[k] - 1))
                print(f"{k:28s} meas {Mz[k]:8.3f} new {p['new']:8.3f} ({p['new']/Mz[k]-1:+.0%}) old {p['old']/Mz[k]-1:+.0%} roof {p['roof']/Mz[k]-1:+.0%}")
        for n, v in E.items(): print(f'{n:5s} max {max(v):.0%} median {st.median(v):.0%} (n {len(v)})')
    else:
        json.dump(dict(clock_ghz=A.F / 1e9, U=A.U, scale_2T=SCALE2, rmw_bytes_per_cycle={f'{k}KB_T{T}': rmw_bpc(k, T) for k in (128, 512, 1024) for T in (1, 2)}, cells=pred),
                  open(os.path.join(RD, 'arm_l2_pred.json'), 'w'), indent=1)
        print(f'clock {A.F/1e9:.3f} GHz U {A.U:.2f} scale2T {SCALE2:.3f}')
        for k, p in pred.items(): print(f"{k:28s} new {p['new']:8.3f} old {p['old']:8.3f} roof {p['roof']:8.3f}")
