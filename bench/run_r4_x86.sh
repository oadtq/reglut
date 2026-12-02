#!/bin/bash
cd ~/reglut/bench; O=raw/r4_x86; rm -rf $O; mkdir -p $O
for s in 1 2 3; do
  cfgs="g4 g6 g10 g12 w8g12"; [ $((s%2)) = 0 ] && cfgs="w8g12 g12 g10 g6 g4"
  for shp in "3072 7680" "7680 3072" "4480 4480"; do set -- $shp
    for N in 32 128; do for T in 1 2; do cpus=0; [ $T = 2 ] && cpus=0,2
      for c in $cfgs; do
      case $c in w8g12) e="G5_LUT=1 G5_W=8 G5_GT=12 G5_SHARE=3";; *) e="G5_LUT=1 G5_W=16 G5_GT=${c#g} G5_SHARE=3";; esac
      env $e taskset -c $cpus ./kb_x86 $1 $2 $N $T 7 | sed "s/^/$(date -u +%FT%TZ) s=$s c=$c M=$1 K=$2 N=$N T=$T /" >> $O/all.txt
    done; done; done
  done; sleep 20
done; echo DONE >> $O/all.txt
