import csv,glob,json,re,statistics as st,collections
R=collections.defaultdict(lambda: collections.defaultdict(list)) # (tag,cell,test)[build]->per-session avg_ts
for f in glob.glob('raw/bench/*.csv'):
    b,tag,cell,s=re.match(r'.*/(old|new)_(\w+?)_(ctx|p512t1|p512t4)_(?:)?(?:t)?.*?_s(\d+)\.csv',f).groups() if False else (None,)*4
    m=re.match(r'.*/(old|new)_([a-z0-9]+)_(ctx|p512t1|p512t4)_s(\d+)\.csv',f)
    if not m: continue
    b,tag,cell,s=m.groups()
    rows=list(csv.DictReader(open(f)))
    for r in rows:
        key=(tag,cell,f"T{r['n_threads']}_{r['n_prompt']}")
        R[key][b].append(float(r['avg_ts']))
out={'label':'measured: llama-bench -n 0 -ngl 0, falcon3-1b, M1 Pro; tok/s; per-session mean of 3 reps, 3 sessions; speedup = new/old (calculated)','cells':{}}
for k,v in sorted(R.items()):
    o,n=v['old'],v['new']
    out['cells']['/'.join(k)]={'old':{'n':len(o),'max_ts':max(o),'median_ts':st.median(o)},'new':{'n':len(n),'max_ts':max(n),'median_ts':st.median(n)},
      'speedup_best':max(n)/max(o),'speedup_median':st.median(n)/st.median(o)}
# derived: reg-lut vs tq2 and vs vlut at p512, per build (median)
for b in ('old','new'):
    for T in ('T1','T4'):
        g=lambda t:st.median(R[(t,'p512t'+T[1:],f'{T}_512')][b])
        out['cells'][f'derived/{b}/{T}/reg_over_tq2']=g('reg')/g('tq2'); out['cells'][f'derived/{b}/{T}/reg_over_vlut']=g('reg')/g('vlut')
for T in ('T4',):
  for N in (8,16,64):
    for b in ('old','new'):
        g=lambda t:st.median(R[(t,'ctx',f'{T}_{N}')][b])
        out['cells'][f'derived/{b}/ctx_N{N}/sh3_over_sh0']=g('sh3')/g('sh0'); out['cells'][f'derived/{b}/ctx_N{N}/sdot_over_tq2']=g('sdot')/g('tq2'); out['cells'][f'derived/{b}/ctx_N{N}/vlut_over_tq2']=g('vlut')/g('tq2')
json.dump(out,open('summary.json','w'),indent=1)
for k,v in out['cells'].items():
    print(k, f"old {v['old']['median_ts']:.1f} new {v['new']['median_ts']:.1f} x{v['speedup_median']:.3f} (best x{v['speedup_best']:.3f})" if isinstance(v,dict) else f"{v:.3f}")
