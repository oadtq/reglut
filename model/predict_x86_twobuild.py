# x86 two-build model test (pre-registered 2026-12-02): predict the standalone kernel time of the hand dot kernel with VNNI
# (vpdpbusd) and without it (vpmaddubsw + vpmaddwd + vpaddd, G5_SDOT_NV=1), and of reg-lut W16/GT5 and W8/GT10 (shared),
# from probes only. Nothing here is fitted to kernel or end-to-end timings.
# Inputs (measured): clock and L1 lookup rates (results/x86/l1probe_summary.json, via throughput_model_x86), vpdpbusd rate
# (results/x86/vnni.txt), no-VNNI step rate (results/x86/nvprobe.txt), read bandwidth 1T / 2T (results/x86/stream.json, RESULTS).
# Assumed (documentation): 3 vector ports, 6-wide issue, 0.8 dot-kernel efficiency (all unchanged from throughput_model_x86.py).
# Usage: python3 predict_x86_twobuild.py            -> writes results/x86/twobuild_pred.json and prints the table
#        python3 predict_x86_twobuild.py score FILE -> scores a measured JSON {cell: ms} against model, null (ratio 1) and roofline
import json, math, os, statistics as st, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '..', 'results', 'x86')
argv, sys.argv = sys.argv, [sys.argv[0], 'clock_l1']
import throughput_model_x86 as X
sys.argv = argv
def med_col(path, col):
    v = [float(l.split()[col]) for l in open(path) if l.strip()]; return st.median(v)
R_VNNI = med_col(os.path.join(R, 'vnni.txt'), 5)      # vpdpbusd per cycle per core
R_NV = med_col(os.path.join(R, 'nvprobe.txt'), 5)     # maddubs+madd+add steps per cycle per core
BW = {1: 14.6e9, 2: 20.5e9}                           # measured stream read, best session medians (PREDICTIONS 2026-11-29)
f = X.f; VP = X.VP
ceil = lambda n, t: t * math.ceil(n / t)

def dot_ms(M, K, N, T, nv):
    RR, NT = 2, 4
    steps = (M / RR) * (ceil(N, 8) / NT) * (K / 32)                    # one step = RR x NT dot instructions on 32 bytes of K
    u = 3 if nv else 1
    cyc = max(RR * NT / (R_NV if nv else R_VNNI), (2 * RR + u * RR * NT) / VP) / 0.8
    return max(steps * cyc / T / f, M * K / 4 / BW[T]) * 1e3

def lut_ms(M, K, N, T, W, GT):
    X.cores = T
    c = X.lut(N, W, 5, GT, 1, Mrows=M) / X.Wt * (M * K)               # cycles, model's lut() scaled from Wt to this matrix
    return max(c / T / f, M * K / 5 / BW[T]) * 1e3

def roof_ms(M, K, N, T, kind):                                         # plain roofline: one probe peak + bandwidth, no port terms
    if kind == 'lut16':
        look = M * (K / 5) * ceil(N, 16) / 16; return max(look / (X.R_IDX * 1e9) / T, M * K / 5 / BW[T]) * 1e3
    r = R_NV if kind == 'nv' else R_VNNI
    return max(M * K * N / (32 * r) / f / T, M * K / 4 / BW[T]) * 1e3

SHAPES = [(3072, 3072), (9216, 3072), (3072, 9216)]
NS, TS = [8, 64, 512], [1, 2]
def cells():
    for M, K in SHAPES:
        for N in NS:
            for T in TS: yield M, K, N, T
def predict():
    out = {}
    for M, K, N, T in cells():
        k = f'{M}x{K}|N{N}|T{T}'
        out[k] = dict(vnni=dot_ms(M, K, N, T, 0), nv=dot_ms(M, K, N, T, 1), rl16=lut_ms(M, K, N, T, 16, 5), rl8=lut_ms(M, K, N, T, 8, 10),
                      roof_vnni=roof_ms(M, K, N, T, 'vnni'), roof_nv=roof_ms(M, K, N, T, 'nv'), roof_rl16=roof_ms(M, K, N, T, 'lut16'))
    return out
if __name__ == '__main__':
    P = predict()
    if len(argv) > 2 and argv[1] == 'score':
        Mz = json.load(open(argv[2])); E = {'model': [], 'null': [], 'roofline': []}
        print('cell                     build  meas  model  roof | err model / null / roof')
        for k, p in P.items():
            if k not in Mz: continue
            m = Mz[k]
            for b in ('vnni', 'nv'):
                meas = m[b] / m['rl16']; mod = p[b] / p['rl16']; roof = p['roof_' + b] / p['roof_rl16']
                e = [mod / meas - 1, 1 / meas - 1, roof / meas - 1]
                for n, x in zip(E, e): E[n].append(abs(x))
                print(f'{k:24s} {b:5s} {meas:5.2f} {mod:6.2f} {roof:5.2f} | {e[0]:+.0%} / {e[1]:+.0%} / {e[2]:+.0%}')
        for n, v in E.items(): print(f'{n:9s} max |err| {max(v):.0%}  median {st.median(v):.0%}  (cells {len(v)})')
    else:
        json.dump(dict(inputs=dict(f_ghz=f / 1e9, r_vnni=R_VNNI, r_nv=R_NV, r_idx=X.R_IDX, r_fix=X.R_FIX, bw=BW), cells=P),
                  open(os.path.join(R, 'twobuild_pred.json'), 'w'), indent=1)
        print(f'f {f/1e9:.2f} GHz  r_vnni {R_VNNI:.3f}  r_nv {R_NV:.3f}  (no-VNNI/VNNI rate {R_NV/R_VNNI:.2f})')
        for k, p in P.items():
            print(f"{k:24s} ms: vnni {p['vnni']:7.2f} nv {p['nv']:7.2f} rl16 {p['rl16']:7.2f} rl8 {p['rl8']:7.2f} | vnni/rl16 {p['vnni']/p['rl16']:.2f} nv/rl16 {p['nv']/p['rl16']:.2f} | roof {p['roof_vnni']/p['roof_rl16']:.2f} {p['roof_nv']/p['roof_rl16']:.2f}")
