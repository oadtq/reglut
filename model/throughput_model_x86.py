# Constants-only issue-port model, Golden Cove P-core (i7-1265U), 2T. Throughput model (x86 instance).
# Changes vs the charter version (the only ones): (1) f = measured 2T clock instead of 4.4 GHz assumed; (2) the load-port term of the
# register-tile LUT kernels is replaced by the measured L1 random 256-bit lookup rate (l1probe.cpp). Nothing is fitted to the e2e data.
# Usage: python3 lio_x86_model.py [variant]   variant in {charter, clock, clock_l1}; prints tables for v5 and v6 and the kill metric.
import json, math, sys, os
H = os.path.dirname(os.path.abspath(__file__))
Pj = json.load(open(os.path.join(H, '..', 'results', 'x86', 'l1probe_summary.json')))
pm = lambda k: Pj[k]['median']
# measured at 2 threads (median of 7 reps x 2 threads), see docs/RESULTS.md
F_MIX = pm('2|clk_mix_ghz|0')          # clock next to a load+add mix, GHz
R_IDX = pm('2|asm_idx|32')             # lookups/ns: idx load + shl + 256-bit table load + vpaddw, 32 KB table
R_FIX = pm('2|asm_fix|32')             # table loads+add/ns without the index stream
variant = sys.argv[1] if len(sys.argv) > 1 else 'clock_l1'
f = 4.4e9 if variant == 'charter' else F_MIX * 1e9
use_l1 = variant == 'clock_l1'
c_look = f / (R_IDX * 1e9)             # cycles per lookup with index
c_tab = f / (R_FIX * 1e9)              # cycles per table load+add without index stream
c_idx = max(0.0, c_look - c_tab)
cores = 2; Wt = 1.08e9
VP = 3; IP = 5; LP = 3; ISSUE = 6
ceil = lambda n, t: t * math.ceil(n / t)
def vnni(N):
    RR, NT = 2, 4; mac = 32 * RR * NT; vec = 2 * RR + RR * NT; cyc = max(RR * NT / 2, vec / VP) / 0.8
    return Wt * ceil(N, NT) / (mac / cyc)
def i2s(N):
    cyc = max(0.5, 3 / VP); return Wt * N / (32 / cyc)
def tq2(N): return Wt * N / (32 / (4 / VP))
def tmac(N): return Wt * N / (128 / max(6 / VP, 2 / 2))
def lut(N, W, g, GT, share, Mrows=2048):
    flush = 8 / GT; build = (3 ** g) * 2.3 / (Mrows if share else Mrows / cores)
    uops = 1 + 1 + 2.5 + 0.125 + flush + build
    ld = (1.125 + flush / 4) / LP
    if use_l1: ld = (1 + flush / 4) * c_tab + c_idx
    cyc = max(uops / ISSUE, (1 + 2.5 + flush * 0.75) / IP, ld)
    return Wt / g * ceil(N, W) / W * cyc
def vlut(N):
    uops = 2 + 2 + 1.5 + 0.125 + 8 / 8 + 81 * 2.3 * 2 / (2048 / cores) / 2
    ld = 2.125 / LP
    if use_l1: ld = 2 * c_tab + c_idx
    cyc = max(uops / ISSUE, (2 + 1.5) / IP, ld)
    return Wt / 4 * ceil(N, 32) / 32 * cyc
M = {'vnni': vnni, 'i2s': i2s, 'tq2': tq2, 'tmac': tmac, 'vlut4': vlut,
     'reglut8s_sh': lambda N: lut(N, 8, 5, 10, 1), 'reglut16_sh': lambda N: lut(N, 16, 5, 5, 1)}
BW = 40e9; BYTES = {'vnni': .25, 'i2s': .25, 'tq2': .27, 'tmac': .25, 'vlut4': .25, 'reglut8s_sh': .2, 'reglut16_sh': .2}
def T(m, N):
    if N == 1 and m.startswith('reglut'): m = 'vnni'
    return max(M[m](N) / cores / f, Wt * BYTES[m] / BW)
R = lambda N: (12.8 + 1.03 * N) * 1e-3
key = {'vnni': 'sdotA'}
if __name__ == '__main__':
    print(f'variant={variant} f={f/1e9:.2f} GHz  c_look={c_look:.3f} c_tab={c_tab:.3f} c_idx={c_idx:.3f} cycles (R_IDX={R_IDX:.3f}, R_FIX={R_FIX:.3f} /ns, F_MIX={F_MIX:.3f})')
    for run in ['summary_v5.json', 'summary_v6.json']:
        d = json.load(open(os.path.join(H, '..', 'results', 'x86', run)))
        print(f'--- {run} (measured min over reps; ratios to best shared reg-lut)')
        print(' N method       kernel_ms pred_e2e meas_e2e pred/meas | ratio to shared reg-lut: pred meas | err')
        errs = []
        for N in [1, 8, 16, 32, 64]:
            ref_p = min(T('reglut8s_sh', N), T('reglut16_sh', N)) + R(N)
            ref_m = min(d[f't2|reglut8s_sh|N{N}']['ms_min'], d[f't2|reglut16_sh|N{N}']['ms_min'])
            for m in M:
                k = T(m, N); p = k + R(N); mm = d[f"t2|{key.get(m, m)}|N{N}"]['ms_min']
                rp, rm = p / ref_p, mm / ref_m
                print(f"{N:2d} {m:12s} {k*1e3:8.1f} {p*1e3:8.1f} {mm:8.1f} {p*1e3/mm:6.2f}  | {rp:5.2f} {rm:5.2f} | {rp/rm-1:+.0%}")
                if m == 'vnni' and N >= 8: errs.append((N, rp / rm - 1))
        print('KILL METRIC reg-lut / hand VNNI ratio error (pred ratio / meas ratio - 1), N = 8..64:',
              ' '.join(f'N{n}:{e:+.0%}' for n, e in errs), f'| max |err| {max(abs(e) for _, e in errs):.0%} median |err| {sorted(abs(e) for _, e in errs)[len(errs)//2]:.0%}')
