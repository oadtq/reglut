# Lookup rate vs table footprint, read from the tabfoot probes (scripts/{arm/tabfoot_neon,x86/tabfoot}.cpp). rate(kb): median over
# runs at each probed footprint, linear interpolation in KB, clamped at the ends. Shared by predict_arm_fp.py and predict_x86_r4.py.
import os, statistics as st
H = os.path.dirname(os.path.abspath(__file__))
def load(board):
    p = os.path.join(H, '..', 'results', *(('orin', 'probe') if board == 'orin' else ('x86',)), 'tabfoot.txt'); d = {}
    for l in open(p):
        x = l.split(); d.setdefault(float(x[3]), []).append(float(x[5]))
    return sorted((k, st.median(v)) for k, v in d.items())
def rate(pts, kb):
    if kb <= pts[0][0]: return pts[0][1]
    for (a, ra), (b, rb) in zip(pts, pts[1:]):
        if kb <= b: return ra + (rb - ra) * (kb - a) / (b - a)
    return pts[-1][1]
