#!/usr/bin/env python3
"""Memory footprint and repack/load time. Usage: [MODEL=falcon3-1b | D=model-dir] [BDIR=build-dir] [THREADS=4] [GT16=1] [CFGS="tq2 reg"] [OUT=foot] footprint.py REPS   (macOS and Linux; Linux needs GNU time: apt-get install time)
On x86 pass G5_W=8 G5_GT=10 in the environment.
Each run: /usr/bin/time -l (macOS) or -v (Linux) llama-bench -p 8 -n 0 -r 1 -t THREADS with G5_VERBOSE=1; stderr lines are timestamped as they arrive.
load  = start -> first 'g5: repack' (or first 'llama_model_loader' end for non-hook runs, via wall total)
repack = first -> last 'g5: repack' line (hook runs). wall = process wall time. RSS = maximum resident set size (bytes) from time -l.
Raw logs in raw/foot/."""
import platform, subprocess, time, os, re, sys, json
H = os.path.dirname(os.path.abspath(__file__)); B = H + '/../../third_party/vlut/' + (os.environ.get('BDIR') or ('build-gt16' if os.environ.get('GT16') else 'build-tools')) + '/bin'; D = os.path.expanduser(os.environ.get('D') or '~/ternary_models/' + os.environ.get('MODEL', 'falcon3-1b'))
LOCK = os.environ.get('BENCHLOCK', H + '/../benchlock.py'); OD = H + '/raw/' + os.environ.get('OUT', 'foot'); os.makedirs(OD, exist_ok=True)
MAC = platform.system() == 'Darwin'; TFLAG = '-l' if MAC else '-v'; T = os.environ.get('THREADS', '4')
cfgs = {'tq2': ('TQ2_0', {'G5_LUT': '0'}), 'vlut': ('I2_V_4', {'G5_LUT': '0'}), 'reg': ('TQ2_0', {'G5_LUT': '1', 'G5_SHARE': '3'}), 'sdot': ('TQ2_0', {'G5_LUT': '2'}),
        'drop': ('TQ2_0', {'G5_LUT': '1', 'G5_SHARE': '3', 'G5_DROP': '1', 'G5_MIN_N': '1'})}  # drop: run with BDIR=build-drop
reps = int(sys.argv[1]) if len(sys.argv) > 1 else 3
out = {}
for rep in range(reps):
    for name, (model, env) in [(n, cfgs[n]) for n in os.environ.get('CFGS', ' '.join(cfgs)).split()]:
        e = dict(os.environ, G5_VERBOSE='1', **env)
        cmd = ['python3', LOCK, '/usr/bin/time', TFLAG, B + '/llama-bench', '-m', f'{D}/{model}.gguf', '-p', '8', '-n', '0', '-t', T, '-r', '1', '-ngl', '0', '-o', 'csv']
        p = subprocess.Popen(cmd, env=e, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, bufsize=1)
        lines = []; t0 = time.time()  # benchlock prints nothing; queued runs do not wait
        # lock wait precedes start: take t0 at the '[lock] waited' line (lock acquired)
        for l in p.stderr:
            now = time.time(); lines.append((now, l.rstrip()))
        p.wait(); tend = time.time()
        open(f'{OD}/{name}_r{rep}.log', 'w').write('\n'.join(f'{t - (t0 or t):.3f} {l}' for t, l in lines))
        rp = [t for t, l in lines if re.search(r'(g5|sdot): repack', l)]
        rss = [int(m.group(1)) for _, l in lines if (m := re.match(r'\s*(\d+)\s+maximum resident set size', l))]
        rss += [int(m.group(1)) * 1024 for _, l in lines if (m := re.match(r'\s*Maximum resident set size \(kbytes\): (\d+)', l))]  # GNU time -v
        pf = [int(m.group(1)) for _, l in lines if (m := re.match(r'\s*(\d+)\s+peak memory footprint', l))]
        out.setdefault(name, []).append({'wall_s': tend - t0, 'repack_s': (rp[-1] - rp[0]) if rp else None, 'n_repack': len(rp),
                                         'first_repack_at_s': (rp[0] - t0) if rp else None, 'max_rss_bytes': rss[0] if rss else None, 'peak_footprint_bytes': pf[0] if pf else None})
        print(name, out[name][-1], flush=True)
json.dump(out, open(OD + '/summary_raw.json', 'w'), indent=1)
