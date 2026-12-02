#!/usr/bin/env python3
"""Figure 11, M1 panels: whole-forward GOPS against N for every method on Falcon3-1B (calculated from measured tok/s).
GOPS = 2 x 1.1325e9 ternary weights x tokens/s / 1e9 (the definition of Table 6). Reads only committed summaries:
results/m1/core_summary.json (TQ2_0, reg-lut, Vec-LUT, Q4_0, hand SDOT), lut_summary.json (T-MAC, TL1), bitnet_summary.json (I2_S).
Also draws the Orin panels from results/orin/e2e_full.json. Writes results/m1/gops_vs_n.json, results/orin/gops_vs_n.json and replaces the <svg> of Figure 11 in ../reglut-project/paper/reglut_draft.html (if present) (between the
<!--fig11:begin--> / <!--fig11:end--> markers, inserted on the first run). Usage: python3 scripts/m1/gops_vs_n.py
"""
import json, math, re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]; R = ROOT / 'results' / 'm1'; HTML = next((p for p in (ROOT.parent / 'paper' / 'reglut_draft.html', ROOT.parent / 'reglut-project' / 'paper' / 'reglut_draft.html') if p.exists()), ROOT.parent / 'paper' / 'reglut_draft.html')
W = 1.1325e9
SRC = {'reg-lut': ('core_summary', 'rl'), 'Q4_0': ('core_summary', 'q4_0'), 'hand SDOT': ('core_summary', 'sdot'),
       'Vec-LUT': ('core_summary', 'vlut4'), 'TQ2_0': ('core_summary', 'tq2'), 'T-MAC': ('lut_summary', 'tmac'),
       'TL1': ('lut_summary', 'tl1'), 'I2_S': ('bitnet_summary', 'i2s')}
COL = {'reg-lut': 'var(--c1)', 'Q4_0': 'var(--c3)', 'hand SDOT': 'var(--muted)', 'Vec-LUT': 'var(--c5)', 'TQ2_0': 'var(--c4)',
       'T-MAC': 'var(--c2)', 'TL1': 'var(--c2)', 'I2_S': 'var(--c4)'}
DASH = {'TL1': '4 3', 'I2_S': '4 3', 'hand SDOT': '2 3'}
out = {'label': 'calculated from measured tok/s (M1 Pro new unit, Falcon3-1B, whole forward pass); GOPS = 2 x 1.1325e9 x tok/s / 1e9',
       'sources': sorted({f'results/m1/{s}.json' for s, _ in SRC.values()}), 'gops': {}}
for t in (1, 4):
    for name, (f, k) in SRC.items():
        cells = json.load(open(R / f'{f}.json'))['cells']
        pts = sorted((int(m.group(1)), c['median']) for key, c in cells.items() if (m := re.fullmatch(rf't{t}\|N(\d+)\|{k}', key)))
        out['gops'].setdefault(f't{t}', {})[name] = [[n, round(2 * W * v / 1e9, 1)] for n, v in pts]
json.dump(out, open(R / 'gops_vs_n.json', 'w'), indent=1)
# Orin panels (Jetson Orin Nano, Falcon3-1B, 1 and 6 threads): results/orin/e2e_full.json, medians over sessions.
# reg-lut = GT16 build (reg16), whose 6-thread cells predate the balanced token split (RESULTS 5.6, 5.17).
OSRC = {'reg-lut': 'reg16', 'Q4_0': 'q4', 'hand SDOT': 'sdot', 'Vec-LUT': 'vlut', 'TQ2_0': 'tq2'}
oe = json.load(open(ROOT / 'results' / 'orin' / 'e2e_full.json'))['tok_s']
orin = {'label': 'calculated from measured tok/s (Jetson Orin Nano 15 W, Falcon3-1B, whole forward pass, median over sessions); GOPS = 2 x 1.1325e9 x tok/s / 1e9',
        'sources': ['results/orin/e2e_full.json'], 'gops': {f't{t}': {name: [[int(n), round(2 * W * c['median'] / 1e9, 1)] for n, c in sorted(oe[str(t)][k].items(), key=lambda x: int(x[0]))]
                                                                  for name, k in OSRC.items()} for t in (1, 6)}}
json.dump(orin, open(ROOT / 'results' / 'orin' / 'gops_vs_n.json', 'w'), indent=1)

# ---- SVG: two panels (1 and 4 threads), log2 N on x, log GOPS on y
PW, PH, X0, Y0, GAP = 330, 210, 60, 20, 30
NS = [1, 8, 16, 32, 64, 128, 512]
ymin, ymax = 5, 2000
def px(n, p): return X0 + p * (PW + GAP) + (math.log2(n) / 9) * PW
def py(g): return Y0 + PH - (math.log10(g / ymin) / math.log10(ymax / ymin)) * PH
def panels(data, threads, dev, names):
  s = [f'<svg viewBox="0 0 {X0 + 2 * PW + GAP + 120} {Y0 + PH + 50}" width="100%" role="img" aria-label="GOPS against N on the {dev}, {threads[0]} and {threads[1]} threads">', '<g font-size="11">']
  for p, t in enumerate(threads):
      x0 = X0 + p * (PW + GAP)
      s.append(f'<line x1="{x0}" y1="{Y0 + PH}" x2="{x0 + PW}" y2="{Y0 + PH}" stroke="var(--muted)"/><line x1="{x0}" y1="{Y0}" x2="{x0}" y2="{Y0 + PH}" stroke="var(--muted)"/>')
      s.append(f'<text x="{x0 + PW / 2}" y="{Y0 - 6}" text-anchor="middle" class="m">{t} thread{"s" if t > 1 else ""} ({dev})</text>')
      for n in NS: s.append(f'<text x="{px(n, p):.1f}" y="{Y0 + PH + 14}" text-anchor="middle" class="m">{n}</text>')
      for g in (10, 30, 100, 300, 1000):
          s.append(f'<line x1="{x0}" y1="{py(g):.1f}" x2="{x0 + PW}" y2="{py(g):.1f}" stroke="var(--muted)" stroke-opacity=".25"/>')
          if p == 0: s.append(f'<text x="{x0 - 6}" y="{py(g) + 4:.1f}" text-anchor="end" class="m">{g}</text>')
      for name, pts in data[f't{t}'].items():
          if not pts: continue
          d = ' '.join(f'{px(n, p):.1f},{py(g):.1f}' for n, g in pts)
          da = f' stroke-dasharray="{DASH[name]}"' if name in DASH else ''
          w = 2.5 if name == 'reg-lut' else 1.5
          s.append(f'<polyline points="{d}" fill="none" stroke="{COL[name]}" stroke-width="{w}"{da}/>')
          s += [f'<circle cx="{px(n, p):.1f}" cy="{py(g):.1f}" r="2.5" fill="{COL[name]}"/>' for n, g in pts]
  lx = X0 + 2 * PW + GAP + 12
  for i, name in enumerate(names):
      da = f' stroke-dasharray="{DASH[name]}"' if name in DASH else ''
      s.append(f'<line x1="{lx}" y1="{Y0 + 10 + 16 * i}" x2="{lx + 18}" y2="{Y0 + 10 + 16 * i}" stroke="{COL[name]}" stroke-width="2"{da}/><text x="{lx + 22}" y="{Y0 + 14 + 16 * i}">{name}</text>')
  s.append(f'<text x="{X0 + PW + GAP / 2}" y="{Y0 + PH + 34}" text-anchor="middle" class="m">tokens per forward N (log)</text>')
  s.append(f'<text x="16" y="{Y0 + PH / 2}" class="m" transform="rotate(-90 16 {Y0 + PH / 2})" text-anchor="middle">GOPS (log)</text>')
  s += ['</g>', '</svg>']
  return s
svg = '<!--fig11:begin-->' + '\n'.join(panels(out['gops'], (1, 4), 'M1 Pro', SRC)) + '\n' + '\n'.join(panels(orin['gops'], (1, 6), 'Orin', OSRC)) + '<!--fig11:end-->'
if HTML.exists():  # the HTML draft now lives in ../reglut-project; the paper figures are drawn there from these JSONs
    h = HTML.read_text()
    if '<!--fig11:begin-->' in h:
        h = re.sub(r'<!--fig11:begin-->.*?<!--fig11:end-->', lambda m: svg, h, flags=re.S)
    else:  # first run: replace the placeholder <svg> directly before the Figure 11 caption
        i = h.index('<b>Figure 11.</b>'); a = h.rindex('<svg', 0, i); b = h.index('</svg>', a) + 6
        assert a > h.rindex('<figure', 0, i), 'placeholder svg not inside the Figure 11 figure'
        h = h[:a] + svg + h[b:]
    HTML.write_text(h)
for d, ts in ((out, ('t1', 't4')), (orin, ('t1', 't6'))):
    for t in ts: print(t, {k: v[-1] if v else None for k, v in d['gops'][t].items()})
