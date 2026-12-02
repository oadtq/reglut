"""Thread-sharing gain model for the M1 NEON reg-lut kernel (calculated). Prints inputs with labels and predictions.
time_old(T)    = other/T + L/T + B + Q            (every thread builds all tables for its rows, quantizes all tokens)
time_shared(T) = other/T + L/T + B/T + Q/T + S    (S = barrier cost)
L = lookups*t_look, B = table builds*t_build, Q = quantizations*t_q."""
import math, sys
H, I, NL, HD, NH, NKV = 2048, 8192, 18, 256, 8, 4
mats = [(NH*HD, H, 'q'), (NKV*HD, H, 'k'), (NKV*HD, H, 'v'), (H, NH*HD, 'o'), (I, H, 'gate'), (I, H, 'up'), (H, I, 'down')]
# distinct quantized inputs per layer: x(attn in: q,k,v), attn-out (o), x(ffn in: gate,up), act (down) -> 4
quant_groups = {'q': 1, 'k': 0, 'v': 0, 'o': 1, 'gate': 1, 'up': 0, 'down': 1}
t_look = 0.20e-9      # s per lookup incl. 5% build at 4096x4096, 1T  (measured, RESULTS 1.1)
b_frac = 0.05         # table-build fraction of kernel time at M=4096 (measured)
nsum = 4096
t_build_g = b_frac / (1 - b_frac) * t_look * nsum      # s per (group, token tile)  (calculated from the two above)
t_look_only = t_look * (1 - b_frac)
t_q_el = float(sys.argv[1]) if len(sys.argv) > 1 else 0.6e-9   # s per element, scalar absmax+lrintf+strided store (ASSUMED, unmeasured)
S_bar = 10e-6         # s per barrier (ASSUMED)
meas_1T = {8: 76.3, 16: 138.7, 64: 522.6}   # ms, measured (RESULTS 1.2)
def terms(N):
    nt = (N + 7) // 8
    L = B = Q = 0.0; nbar = 0
    for (M, K, nm) in mats:
        ng = (K + 4) // 5
        L += M * ng * nt * t_look_only * NL
        B += ng * nt * t_build_g * NL
        if quant_groups[nm]:
            Q += N * K * t_q_el * 2 * NL   # absmax + quantize pass folded in t_q_el (x2 passes -> 0.3 ns each)
            nbar += 3 * NL
    return L * 1e3, B * 1e3, Q * 1e3, nbar
print('inputs: t_look=0.20ns (M) b_frac=0.05 (M) t_build_g=%.1fns (C) t_q_el=%.2fns/el (ASSUMED) barrier=%gus (ASSUMED)' % (t_build_g*1e9, t_q_el*1e9, S_bar*1e6))
res = {}
for N in (8, 16, 64):
    L, B, Q, nb = terms(N)
    other = max(meas_1T[N] - L - B - Q, 0)
    print(f'N={N}: 1T model L={L:.1f} B={B:.1f} Q={Q:.1f} ms; measured 1T {meas_1T[N]} => other(residual)={other:.1f} ms')
    for T in (1, 2, 4, 8):
        eff = T if T <= 6 else 6 + 2 * 0.0   # ignore E-cores: static equal split => T=8 limited by slowest; handled below
        Teff = T if T <= 4 else (6.0 if T == 6 else T)
        # nominal split
        old = (other + L) / T + B + Q
        # shared: token split if ntiles>=T else split-K; imbalance for ntiles not divisible
        nt = (N + 7) // 8
        imb = math.ceil(nt / T) * T / nt if nt >= T else 1.0
        new = (other + L) / T + (B + Q) / T * imb + (nb * S_bar * 1e3 if T > 1 else 0)
        if T == 1: new = old
        res[(N, T)] = (old, new)
        print(f'   T={T}: old={old:7.1f} shared={new:7.1f} gain={old/new:.3f}')
