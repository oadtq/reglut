#!/bin/bash
# Orin fresh-cell run for predict_arm_fp.py: 3 sessions, shape order reversed on even sessions, T1 on core 2, T2 on cores 2,3; every line time-stamped.
cd ~/reglut/bench; O=raw/arm_fp; rm -rf $O; mkdir -p $O; ./env.sh > $O/env.txt 2>&1
for s in 1 2 3; do
  shp="3072,8192 8192,3072 4096,4096"; [ $((s%2)) = 0 ] && shp="4096,4096 8192,3072 3072,8192"
  for x in $shp; do IFS=, read M K <<< "$x"; for T in 1 2; do c=2; [ $T = 2 ] && c=2,3
    taskset -c $c ./bench_r3 $M $K $T warm 5 $s | grep -E '"meta"|lut5_R16_G(16|32|48)"' | sed "s/^/$(date -u +%FT%TZ) /" >> $O/all.txt
  done; done; sleep 20
done; echo DONE >> $O/all.txt
