#!/bin/bash
# Orin fresh-cell run for predict_arm_l2.py: 3 sessions, shape order reversed on even sessions, T1 on core 2, T2 on cores 2,3; every line time-stamped.
cd ~/reglut/bench; O=raw/arm_l2; rm -rf $O; mkdir -p $O; ./env.sh > $O/env.txt 2>&1
for s in 1 2 3; do
  shp="2560,6912 6912,2560 5120,5120"; [ $((s%2)) = 0 ] && shp="5120,5120 6912,2560 2560,6912"
  for x in $shp; do IFS=, read M K <<< "$x"; for T in 1 2; do c=2; [ $T = 2 ] && c=2,3
    taskset -c $c ./bench_r3 $M $K $T warm 5 $s | grep -E '"meta"|lut5_R16_G(16|24)"' | sed "s/^/$(date -u +%FT%TZ) /" >> $O/all.txt
  done; done; sleep 20
done; echo DONE >> $O/all.txt
