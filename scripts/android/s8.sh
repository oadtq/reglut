#!/system/bin/sh
# 8 Elite session 8: Falcon3-1B at N = 1, 2, 4, 32, 128 (fills Figure 5's phone curve), T6 (cpu0-5, mask 3f), 3 interleaved sessions, llama-bench -r 3, 10 s cooldown.
# Same 1B files as sessions 1-5 (pushed from the Mac, sha256 logged). Kernels as s7, plus regf = reg with G5_MIN_N=1 (lookup forced below the N = 4 handover) at N = 1 and 2.
D=/data/local/tmp/rl; cd $D; O=raw/s8; mkdir -p $O; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; bin=$2; mod=$3; n=$4; shift 4; sleep 10; f=$O/${tag}_N${n}_t6_s$S.csv
  env "$@" taskset 3f $bin/llama-bench -m $M/$mod.gguf -p $n -n 0 -t 6 -r 3 -o csv > $f 2>$O/${tag}_N${n}_t6_s$S.err; echo "$(date +%T) T=$(temp) $tag N$n s$S: $(v $f)"; }
sha256sum $M/TQ2_0.gguf $M/I2_V_4.gguf $M/Q4_0.gguf > $O/sha256.txt; cat $O/sha256.txt
for S in 1 2 3; do L="tq2 vlut reg regf q4 q4n"; NS="1 2 4 32 128"
  [ $S = 2 ] && L="q4n q4 regf reg vlut tq2" && NS="128 32 4 2 1"
  for n in $NS; do for k in $L; do case $k in
    tq2) rb tq2 bin-gt16 TQ2_0 $n G5_LUT=0;; vlut) rb vlut bin-gt16 I2_V_4 $n G5_LUT=0;;
    reg) rb reg bin-gt16 TQ2_0 $n G5_LUT=1 G5_SHARE=3 G5_DYN=1;;
    regf) [ $n -le 2 ] && rb regf bin-gt16 TQ2_0 $n G5_LUT=1 G5_SHARE=3 G5_DYN=1 G5_MIN_N=1;;
    q4) rb q4 bin-main Q4_0 $n X=0;; q4n) rb q4n bin-main-noi8mm Q4_0 $n X=0;; esac; done; done; done
echo DONE_8
