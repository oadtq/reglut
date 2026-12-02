#!/usr/bin/env python3
"""Figure 11, i7 panel data: whole-forward GOPS against N for every method on Falcon3-1B, i7-1265U, 2 threads
(calculated from measured tok/s in results/x86/core_summary.json; GOPS = 2 x 1.1325e9 x tok/s / 1e9, as Table 6).
Writes results/x86/gops_vs_n.json; scripts/m1/gops_vs_n.py draws it as the i7 panel. Usage: python3 scripts/x86/gops_vs_n.py"""
import json, re
from pathlib import Path
R = Path(__file__).resolve().parents[2] / 'results' / 'x86'
W = 1.1325e9
SRC = {'reg-lut': 'rl16', 'Q4_0': 'q4_0', 'Vec-LUT': 'vlut4', 'TQ2_0': 'tq2', 'T-MAC': 'tmac', 'I2_S': 'i2s'}
cells = json.load(open(R / 'core_summary.json')); cells = cells.get('cells', cells)
out = {'label': 'calculated from measured tok/s (i7-1265U WSL2, Falcon3-1B, whole forward pass, median of 6 sessions); '
                'GOPS = 2 x 1.1325e9 x tok/s / 1e9; reg-lut = best of rl8 / rl16 per N',
       'sources': ['results/x86/core_summary.json'], 'gops': {}}
for t in (1, 2):
    g = out['gops'][f't{t}'] = {}
    for name, k in SRC.items():
        ks = ['rl8', 'rl16'] if name == 'reg-lut' else [k]
        ns = sorted({int(m.group(1)) for key in cells if (m := re.fullmatch(rf't{t}\|N(\d+)\|{ks[0]}', key))})
        g[name] = [[n, round(2 * W * max(cells[f't{t}|N{n}|{x}']['median'] for x in ks) / 1e9, 1)] for n in ns]
json.dump(out, open(R / 'gops_vs_n.json', 'w'), indent=1)
print({k: v[-1] for k, v in out['gops']['t2'].items()})
