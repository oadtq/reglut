#!/system/bin/sh
# 8 Elite session 5, part A: probes only (3 sessions on cpu7), so model predictions can be written before any kernel run. Output raw/s5/probe/.
cd /data/local/tmp/rl/bench; O=../raw/s5/probe; mkdir -p $O
{ date; getprop ro.product.model; getprop ro.soc.model; for c in 6 7; do cat /sys/devices/system/cpu/cpu$c/cpufreq/cpuinfo_max_freq; done; } > $O/env.txt 2>&1
for s in 1 2 3; do taskset 80 ./probe_neon > $O/probe_neon_s$s.jsonl 2>$O/probe_s$s.err; echo "probe s$s rc=$? $(grep -c . $O/probe_neon_s$s.jsonl) lines"; sleep 10; done
taskset 80 ./ldp_probe 5 > $O/ldp.txt 2>&1; echo DONE_A
