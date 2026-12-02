# x86 model revision 2 (pre-registered 2026-12-02, after the two-build miss): adds an L2 accumulator-flush term to reg-lut.
# Change, fixed before any new timing: at every table tile, each row's W x int32 accumulator is read and written.
# If the per-thread accumulator (rows_per_thread x W x 4 B) exceeds L1 (48 KB), that traffic costs 2 x W x 4 B at the measured
# L2 read-modify-write rate (results/x86/l2rmw.txt, 196-590 KB median, converted to bytes/ns with that probe's own clock),
# ADDED to the existing per-lookup cycle bound (no overlap assumed). Everything else is predict_x86_twobuild.py unchanged.
# Usage: python3 predict_x86_l2.py -> results/x86/l2_pred.json ; python3 predict_x86_l2.py score FILE
import json, os, re, statistics as st, sys
import predict_x86_twobuild as P
X = P.X; H = P.H; R = P.R
rows = [l for l in open(os.path.join(R, 'l2rmw.txt')) if 'buf_kb' in l and int(re.search(r'buf_kb (\d+)', l)[1]) >= 196]
L2_BNS = st.median(float(re.search(r'median ([\d.]+)', l)[1]) * float(re.search(r'ghz ([\d.]+)', l)[1]) for l in rows)  # bytes/ns
L1 = 48 * 1024
def lut_ms(M, K, N, T, W, GT):
    base = P.lut_ms(M, K, N, T, W, GT)
    if (M / T) * W * 4 <= L1: return base
    flushes = M * (K / 5 / GT) * P.ceil(N, W) / W          # row-tile flushes in the whole matmul
    return base + flushes * 2 * W * 4 / L2_BNS / T * 1e-6
CELLS = [(M, K, N, T, W, GT) for M, K in [(2048, 8192), (8192, 2048), (4096, 4096)] for N in [32, 128] for T in [1, 2]
         for W, GT in [(16, 3), (16, 8), (8, 5)]]
key = lambda c: '{}x{}|N{}|T{}|W{}|GT{}'.format(*c)
if __name__ == '__main__':
    pred = {key(c): dict(new=lut_ms(*c), old=P.lut_ms(*c), dot=P.dot_ms(*c[:4], 0)) for c in CELLS}
    if len(sys.argv) > 2 and sys.argv[1] == 'score':
        Mz = json.load(open(sys.argv[2])); E = {'new': [], 'old': [], 'ratio_new': [], 'ratio_null': []}
        for k, p in pred.items():
            if k not in Mz: continue
            m = Mz[k]; E['new'].append(abs(p['new'] / m['lut'] - 1)); E['old'].append(abs(p['old'] / m['lut'] - 1))
            E['ratio_new'].append(abs((p['dot'] / p['new']) / (m['dot'] / m['lut']) - 1)); E['ratio_null'].append(abs(1 / (m['dot'] / m['lut']) - 1))
        for n, v in E.items(): print(f'{n:10s} max {max(v):.0%} median {st.median(v):.0%} (n {len(v)})')
    else:
        json.dump(dict(l2_bytes_per_ns=L2_BNS, cells=pred), open(os.path.join(R, 'l2_pred.json'), 'w'), indent=1)
        print(f'L2 rmw {L2_BNS:.0f} B/ns')
        for k, p in pred.items(): print(f"{k:32s} lut new {p['new']:7.2f} old {p['old']:7.2f} dot {p['dot']:7.2f} | dot/lut new {p['dot']/p['new']:.2f} old {p['dot']/p['old']:.2f}")
