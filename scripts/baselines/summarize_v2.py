import csv,glob,json,re,statistics as st,os,collections
H=os.path.dirname(os.path.abspath(__file__)); D=collections.defaultdict(list)
for f in sorted(glob.glob(H+'/raw/v2/t*_s*.csv')):
    m=re.match(r't(\d)_(.+)_s(\d)\.csv',os.path.basename(f))
    if not m: continue
    T,c,s=int(m[1]),m[2],int(m[3])
    rows=list(csv.DictReader(open(f)))
    for r in rows:
        if r['n_prompt'] and int(r['n_prompt'])>0:
            samples=[float(r['avg_ts'])]  # one session mean (llama-bench -r reps)
            D[(c,T,int(r['n_prompt']))]+=samples
out={}
for (c,T,N),v in sorted(D.items()):
    out.setdefault(c,{}).setdefault(f'T{T}',{})[f'N{N}']={'n_sessions':len(v),'max_ts':max(v),'median_ts':st.median(v),'min_ts':min(v),'label':'measured'}
json.dump(out,open(os.path.join(H,'../../results/m1/baselines_v2.json'),'w'),indent=1)
for c in out:
    for T in out[c]: print(c,T,' '.join(f"N{k[1:]}:{x['median_ts']:.1f}(max {x['max_ts']:.1f},n{x['n_sessions']})" for k,x in out[c][T].items()))
