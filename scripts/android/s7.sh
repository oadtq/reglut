#!/system/bin/sh
# 8 Elite session 7: Falcon3-3B and 7B, p512 T6 (cpu0-5, mask 3f), 2 interleaved sessions, llama-bench -r 3, 10 s cooldown.
# Only TQ2_0 is pushed; Q4_0 and I2_V_4 are requantized on the phone with the fork's llama-quantize (same as the Mac files; sha256 logged).
# Kernels: tq2 (TQ2_0), vlut (Vec-LUT I2_V_4), reg (RegLUT GT16 SHARE=3 DYN=1), q4 (Q4_0 main, i8mm), q4n (Q4_0 main, no i8mm).
D=/data/local/tmp/rl; cd $D; O=raw/s7; mkdir -p $O; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; bin=$2; mod=$3; t=$4; mask=$5; args=$6; shift 6; sleep 10; f=$O/${tag}_t${t}_s$S.csv
  env "$@" taskset $mask $bin/llama-bench -m $M/$mod.gguf $args -t $t -r 3 -o csv > $f 2>$O/${tag}_t${t}_s$S.err; echo "$(date +%T) T=$(temp) $tag t$t s$S: $(v $f)"; }
for m in f3 f7; do for q in Q4_0 I2_V_4; do [ -f $M/${m}_$q.gguf ] || bin-gt16/llama-quantize --allow-requantize $M/${m}_TQ2_0.gguf $M/${m}_$q.gguf $q 8 > $O/q_${m}_$q.log 2>&1; done; done
sha256sum $M/f3_* $M/f7_* > $O/sha256.txt; cat $O/sha256.txt; echo QUANT_DONE
P="-p 512 -n 0"
for S in 1 2; do L="tq2 vlut reg q4 q4n"; MS="f3 f7"; [ $S = 2 ] && L="q4n q4 reg vlut tq2" && MS="f7 f3"
  for m in $MS; do for k in $L; do case $k in
    tq2) rb ${m}tq2 bin-gt16 ${m}_TQ2_0 6 3f "$P" G5_LUT=0;; vlut) rb ${m}vlut bin-gt16 ${m}_I2_V_4 6 3f "$P" G5_LUT=0;;
    reg) rb ${m}reg bin-gt16 ${m}_TQ2_0 6 3f "$P" G5_LUT=1 G5_SHARE=3 G5_DYN=1;;
    q4) rb ${m}q4 bin-main ${m}_Q4_0 6 3f "$P" X=0;; q4n) rb ${m}q4n bin-main-noi8mm ${m}_Q4_0 6 3f "$P" X=0;; esac; done; done; done
echo DONE_7
