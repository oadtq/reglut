#!/bin/bash
cd ~/reglut/bench; O=raw/r3_x86; rm -rf $O; mkdir -p $O
for s in 1 2 3; do
  cfgs="dot w16g3 w16g8 w8g5"; [ $((s%2)) = 0 ] && cfgs="w8g5 w16g8 w16g3 dot"
  for shp in "2560 6400" "6400 2560" "5120 5120"; do set -- $shp
    for N in 32 128; do for T in 1 2; do cpus=0; [ $T = 2 ] && cpus=0,2
      for c in $cfgs; do
      case $c in dot) e="G5_LUT=2";; w16g3) e="G5_LUT=1 G5_W=16 G5_GT=3 G5_SHARE=3";; w16g8) e="G5_LUT=1 G5_W=16 G5_GT=8 G5_SHARE=3";; w8g5) e="G5_LUT=1 G5_W=8 G5_GT=5 G5_SHARE=3";; esac
      env $e taskset -c $cpus ./kb_x86 $1 $2 $N $T 7 | sed "s/^/$(date -u +%FT%TZ) s=$s c=$c M=$1 K=$2 N=$N T=$T /" >> $O/all.txt
    done; done; done
  done; sleep 20
done; echo DONE >> $O/all.txt
