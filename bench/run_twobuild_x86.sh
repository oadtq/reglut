#!/bin/bash
cd ~/reglut/bench; O=raw/twobuild_x86; mkdir -p $O
for s in 1 2 3; do
  cfgs="vnni nv rl16 rl8"; [ $((s%2)) = 0 ] && cfgs="rl8 rl16 nv vnni"
  for shp in "3072 3072" "9216 3072" "3072 9216"; do set -- $shp
    for N in 8 64 512; do for T in 1 2; do for c in $cfgs; do
      case $c in vnni) e="G5_LUT=2";; nv) e="G5_LUT=2 G5_SDOT_NV=1";; rl16) e="G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3";; rl8) e="G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3";; esac
      env $e ./kb_x86 $1 $2 $N $T 7 | sed "s/^/s=$s c=$c M=$1 K=$2 N=$N T=$T /" >> $O/all.txt
    done; done; done
  done; sleep 20
done; echo DONE >> $O/all.txt
