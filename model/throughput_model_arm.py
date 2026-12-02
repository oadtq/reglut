# Constants-only issue/pipe model, Apple M1 Pro P-core, 1 thread. Throughput model (ARM instance), mirrors throughput_model_x86.py.
# Predicts ratio = (best dot kernel time) / (best reg-lut kernel time) for the SDOT and no-SDOT (-DNODOT) builds at N = 8, 16, 64.
# Inputs: bench/probe_neon.cpp medians over raw/probe/probe_neon_s{1,2,3}.jsonl (measured) plus micro-architecture constants (assumed, labelled).
# Nothing is fitted to the dot/LUT ratio data.  Variant A: ideal (no fitted knobs).  Variant B: per-kernel efficiency taken from the existing N=8
# results (results/m1/twobuild_summary.json), then extrapolated to N = 16, 64 (tests the N-scaling only).  Null model: ratio = 1.
# Usage: python3 throughput_model_arm.py [m1|orin]   (writes results/<dev>/arm_model.json; if results/<dev>/twobuild_N_summary.json exists also prints errors)
#   m1:   probes from results/m1/probe/probe_neon_s*.jsonl (committed), variant B fitted on results/m1/twobuild_summary.json.
#   8elite: probes from results/8elite/probe/probe_neon_s*.jsonl (QDC session 5); held-out like the Orin.
#   orin: probes from results/orin/probe/probe_neon_s*.jsonl (committed, a few KB); held-out, so variant A only (no fitted efficiency).
import glob, json, math, os, sys, statistics as st
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '..')
DEV = sys.argv[1] if len(sys.argv) > 1 else 'm1'
rows = [json.loads(l) for f in sorted(glob.glob(os.path.join(R, 'results', DEV, 'probe', 'probe_neon_s*.jsonl'))) for l in open(f) if l.strip()]
def med(pred, key): return st.median(r[key] for r in rows if pred(r))
F = med(lambda r: r['probe'] == 'clock', 'clock_ghz') * 1e9                                   # measured (dependent add chain), loaded machine
RATE_IDX = med(lambda r: r['probe'] == 'lookup_idx' and r['footprint_kb'] >= 8, 'lookup_per_cycle')    # measured, flat 4..62 KB
RATE_FIX = med(lambda r: r['probe'] == 'lookup_noidx', 'lookup_per_cycle')                    # measured
SDOT_PK = med(lambda r: r['variant'] == 'vdotq_s32_16acc', 'sdot_per_cycle')                  # measured
PAIR_PK = med(lambda r: r['variant'].startswith('smlal+smlal2_flush16'), 'unit_per_cycle')    # measured (unit = smlal+smlal2 = 16 MAC)
BW = med(lambda r: r['variant'] == 'read_1T_128MB', 'gb_per_s') * 1e9                         # measured single-thread DRAM read
# derived: a lookup costs 4 uops (idx extract, table load, add, + loop/address) and runs at RATE_IDX, so issue width U = 4*RATE_IDX.  The no-index probe
# (2 uops, RATE_FIX) gives U = 2*RATE_FIX; both ~6 uops/cycle (calculated from probes).
U = 4 * RATE_IDX
# vector ALU pipes, load pipes: assumed from public microarchitecture descriptions.
# M1 Firestorm: 4 x 128-bit vector, 3 loads (SDOT probe confirms VEC = 4).  Cortex-A78AE (Orin): 2 x 128-bit ASIMD pipes, 2 load pipes (Arm A78 TRM / optimization guide).
# Oryon (Snapdragon 8 Elite, added 2026-12-02 before its kernel runs): 4 x 128-bit vector (smoke SDOT probe 4.0/cycle), 4 loads (assumed, public descriptions).
VEC, LD = {'m1': (4, 3), 'orin': (2, 2), '8elite': (4, 4)}[DEV]
ceil = lambda n, t: t * math.ceil(n / t)
GT, PF = 24, 1 / 16     # LUT tile geometry of lut5_R16_G24 (flush every GT groups; one prefetch per 16 lookups); see kernel_bench_neon.cpp
BUILD_UOPS = 516        # per (group, 8-token tile) table build: 243 stores + ~270 adds (calculated from the kernel source)

def lut_cycles_per_lookup(M, gt=GT):  # cycles per (row, group, 8-token tile)
    return (4 + 8 / gt + PF + BUILD_UOPS / M) / U
def lut_time(M, K, N, gt=GT):
    n = M * (K / 5) * (ceil(N, 8) / 8)
    c = n * lut_cycles_per_lookup(M, gt)
    return max(c / F, (M * K / 5 * 1.0) / BW)  # packed weight stream: one byte per group per row (token tiles reuse in cache)
# dot kernels, R2 NT8: per 16-K chunk: 2 weight loads, 8 activation loads, 16 SDOT (or 16 smlal + 16 smlal2 + 4 sadalp), 0.75 loop uops
def dot_cycles_per_chunk(build):
    ld, loop = 10, 0.75
    vec = 16 if build == 'sdot' else 36
    return max((ld + vec + loop) / U, vec / VEC, ld / LD)
# POST-HOC variant A2 (added 2026-11-24 after the Orin held-out run missed): price the no-SDOT chunk from the measured smlal-pair probe
# rate (16 pairs at PAIR_PK per cycle + 4 sadalp at 1/cycle) instead of assuming all VEC pipes take widening MACs.  On A78AE only one pipe
# does them (pair rate 0.49/cycle); on M1 the two forms agree within 5%.  Not a held-out prediction for the Orin.
def dot_cycles_per_chunk_A2(build):
    if build == 'sdot': return dot_cycles_per_chunk(build)
    return max(dot_cycles_per_chunk(build), 16 / PAIR_PK + 4 / 1.0)
def dot_time_A2(M, K, N, build):
    chunks = (M / 2) * (K / 16) * (ceil(N, 8) / 8)
    return max(chunks * dot_cycles_per_chunk_A2(build) / F, (M * K * (ceil(N, 8) / 8)) / BW)
def dot_time(M, K, N, build):
    chunks = (M / 2) * (K / 16) * (ceil(N, 8) / 8)
    c = chunks * dot_cycles_per_chunk(build)
    return max(c / F, (M * K * (ceil(N, 8) / 8)) / BW)  # int8 weights re-streamed per token tile (worst case, from DRAM)
SHAPES = [(4096, 4096), (14336, 4096), (4096, 14336)]; NS = [8, 16, 64]
def ratio_A(M, K, N, b): return dot_time(M, K, N, b) / lut_time(M, K, N)
def ratio_A2(M, K, N, b): return dot_time_A2(M, K, N, b) / lut_time(M, K, N)
# variant B: efficiency (modelled/measured time) per kernel from existing N=8 data
tbp = os.path.join(R, 'results', DEV, 'twobuild_summary.json')
tb = json.load(open(tbp)) if DEV == 'm1' else None
def eff(b):
    es = []
    for M, K in SHAPES:
        d = tb[f'M{M}xK{K}'][b]['runs']; es.append(st.median(r['dot_ms'] for r in d) * 1e-3)
    return st.geometric_mean([dot_time(M, K, 8, b) / e for (M, K), e in zip(SHAPES, es)])
def eff_lut():
    es = []
    for M, K in SHAPES:
        d = tb[f'M{M}xK{K}']['sdot']['runs']; es.append(st.median(r['lut_ms'] for r in d) * 1e-3)
    return st.geometric_mean([lut_time(M, K, 8) / e for (M, K), e in zip(SHAPES, es)])
E, EL = ({'sdot': eff('sdot'), 'nodot': eff('nodot')}, eff_lut()) if tb else ({'sdot': 1.0, 'nodot': 1.0}, 1.0)
def ratio_B(M, K, N, b): return ratio_A(M, K, N, b) * EL / E[b]
# variant C (held-out devices only): A times the kernel efficiencies fitted on the M1 (results/m1/arm_model.json); fitted on one device, tested on another.
M1 = json.load(open(os.path.join(R, 'results', 'm1', 'arm_model.json'))) if DEV != 'm1' else None
def ratio_C(M, K, N, b): return ratio_A(M, K, N, b) * M1['eff_lut_modelled_over_measured_N8'] / M1['eff_dot_modelled_over_measured_N8'][b] if M1 else None
out = dict(inputs=dict(clock_ghz=F / 1e9, rate_idx_per_cycle=RATE_IDX, rate_noidx_per_cycle=RATE_FIX, sdot_peak_per_cycle=SDOT_PK, smlal_pair_flush_per_cycle=PAIR_PK,
                       stream_gb_s_128MB=BW / 1e9, uops_per_cycle=U, vec_pipes=VEC, load_pipes=LD, source='probe medians over 3 sessions (measured); VEC/LD assumed'),
           eff_dot_modelled_over_measured_N8=E, eff_lut_modelled_over_measured_N8=EL, pred={})
meas = None
mp = os.path.join(R, 'results', DEV, 'twobuild_N_summary.json')
if os.path.exists(mp): meas = json.load(open(mp))
print(f'inputs: clock {F/1e9:.3f} GHz [measured] | idx lookup {RATE_IDX:.3f}/cyc [measured] | no-idx {RATE_FIX:.3f}/cyc [measured] | SDOT peak {SDOT_PK:.2f}/cyc [measured] | smlal pair {PAIR_PK:.2f}/cyc [measured]')
print(f'        stream 1T DRAM {BW/1e9:.1f} GB/s [measured] | U={U:.2f} uops/cyc [calculated] | vec={VEC} ld={LD} [assumed] | build uops {BUILD_UOPS} [calculated]')
print(f'roofline check: dot 14336x4096 N=8 SDOT: ideal vec-bound {(14336/2*4096/16*16/VEC)/F*1e3:.2f} ms, model {dot_time(14336,4096,8,"sdot")*1e3:.2f} ms; LUT {lut_time(14336,4096,8)*1e3:.2f} ms; '
      f'weight stream floor dot {14336*4096/BW*1e3:.2f} ms, LUT {14336*4096/5/BW*1e3:.2f} ms')
print(f'efficiency at N=8 (modelled/measured): dot sdot {E["sdot"]:.2f}, dot nodot {E["nodot"]:.2f}, lut {EL:.2f}')
errs = {k: [] for k in ['A_sdot', 'A_nodot', 'A2_sdot', 'A2_nodot', 'B_sdot', 'B_nodot', 'C_sdot', 'C_nodot', 'null_sdot', 'null_nodot']}
for b in ['sdot', 'nodot']:
    print(f'--- {b}: shape N | predA pred{"B" if tb else "C"} | meas | errA err{"B" if tb else "C"} errNull')
    for M, K in SHAPES:
        for N in NS:
            a, bb, cc, a2 = ratio_A(M, K, N, b), ratio_B(M, K, N, b), ratio_C(M, K, N, b), ratio_A2(M, K, N, b)
            rec = dict(A=a, B=bb, A2_posthoc=a2) if tb else dict(A=a, C=cc, A2_posthoc=a2)
            line = f'{M}x{K} N={N:2d} | {a:5.2f} {(bb if tb else cc):5.2f}'
            if N == 8 and tb: m = st.median(r['ratio'] for r in tb[f'M{M}xK{K}'][b]['runs'])
            elif meas and str(N) in meas.get(f'M{M}xK{K}', {}).get(b, {}): m = meas[f'M{M}xK{K}'][b][str(N)]['ratio_median']
            else: m = None
            if m:
                rec['meas'] = m; ea, eb, en = a / m - 1, bb / m - 1, 1 / m - 1
                if tb: rec.update(errA=ea, errB=eb, errNull=en); line += f' | {m:5.3f} | {ea:+.0%} {eb:+.0%} {en:+.0%}'
                else:
                    ec = cc / m - 1; rec.update(errA=ea, errC=ec, errNull=en); line += f' | {m:5.3f} | {ea:+.0%} {ec:+.0%} {en:+.0%}'
                rec['errA2_posthoc'] = a2 / m - 1
                if N != 8 or not tb:
                    errs[f'A_{b}'].append(abs(ea)); errs[f'null_{b}'].append(abs(en)); errs[f'A2_{b}'].append(abs(a2 / m - 1))
                    if tb: errs[f'B_{b}'].append(abs(eb))
                    else: errs[f'C_{b}'].append(abs(ec))
            if DEV == 'orin':  # POST HOC (2026-11-27): LUT term priced for the Orin's own fastest tile, lut5_R16_G16 (the held-out A and C use G24)
                rec['A_G16_posthoc'] = a * lut_time(M, K, N) / lut_time(M, K, N, 16)
                if m:
                    rec['errA_G16_posthoc'] = rec['A_G16_posthoc'] / m - 1
                    lm = meas[f'M{M}xK{K}'][b][str(N)]['lut_ms_median']
                    rec['lut_meas_over_model_G16'] = lm * 1e-3 / lut_time(M, K, N, 16)
                    if N != 8:
                        errs.setdefault(f'A_G16_{b}', []).append(abs(rec['errA_G16_posthoc'])); errs.setdefault(f'lutG16_{b}', []).append(rec['lut_meas_over_model_G16'])
            print(line); out['pred'][f'{b}|{M}x{K}|N{N}'] = rec
lutg = {k: errs.pop(k) for k in list(errs) if k.startswith('lutG16')}
if lutg: out['posthoc_lut_G16_measured_over_modelled_N16_64'] = {k: dict(min=min(v), median=st.median(v), max=max(v)) for k, v in lutg.items()}
out['held_out_summary_N16_64_abs_err'] = {k: dict(max=max(v), median=st.median(v)) for k, v in errs.items() if v}
if out['held_out_summary_N16_64_abs_err']:
    print('held-out N=16,64 |err|:', {k: f"max {v['max']:.0%} med {v['median']:.0%}" for k, v in out['held_out_summary_N16_64_abs_err'].items()})
os.makedirs(os.path.join(R, 'results', DEV), exist_ok=True)
json.dump(out, open(os.path.join(R, 'results', DEV, 'arm_model.json'), 'w'), indent=1)
