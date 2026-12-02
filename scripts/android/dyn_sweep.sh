#!/system/bin/sh
# 8 Elite: dynamic-split sweep, then interleaved comparison. Output raw/dyn/*.csv. Run from /data/local/tmp/rl.
cd /data/local/tmp/rl; O=raw/dyn; mkdir -p $O; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; bin=$2; mod=$3; t=$4; ns=$5; mask=$6; shift 6; sleep ${COOL:-15}; f=$O/${tag}_t${t}_s$S.csv
  env "$@" taskset $mask $bin/llama-bench -m $M/$mod.gguf -p $ns -n 0 -t $t -r ${REPS:-3} -o csv > $f 2>/dev/null; echo "$(date +%T) T=$(temp) $tag t$t: $(v $f)"; }
case ${1:-sweep} in
sweep) S=0; for gt in 16 20 24; do for d in 1 2 4; do rb reg$gt-d$d bin-gt$gt TQ2_0 8 64,512 ff G5_LUT=1 G5_SHARE=3 G5_DYN=$d; done; done;;
cmp) BEST=${BEST:-bin-gt16}; D=${D:-2}; for S in 1 2; do
  L="tq2 vlut reg q4"; [ $S = 2 ] && L="q4 reg vlut tq2"
  for t in 1 2 6 8; do mask=ff; [ $t = 1 ] && mask=80; [ $t = 2 ] && mask=c0; [ $t = 6 ] && mask=3f
    for k in $L; do case $k in
      tq2) rb tq2 bin-gt16 TQ2_0 $t 8,64,512 $mask G5_LUT=0;;
      vlut) rb vlut bin-gt16 I2_V_4 $t 8,64,512 $mask G5_LUT=0;;
      reg) rb reg $BEST TQ2_0 $t 8,64,512 $mask G5_LUT=1 G5_SHARE=3 G5_DYN=$D;;
      q4) rb q4 bin-main Q4_0 $t 8,64,512 $mask X=0;; esac; done; done; done;;
ppl) for k in tq2 reg; do E="G5_LUT=0"; [ $k = reg ] && E="G5_LUT=1 G5_SHARE=3 G5_DYN=${D:-2}"
  env $E ${BEST:-bin-gt16}/llama-perplexity -m $M/TQ2_0.gguf -f wiki.test.raw -c 512 -b 512 --chunks 10 -t 4 > $O/ppl_$k.log 2>&1; echo "$k $(grep -o 'Final estimate.*' $O/ppl_$k.log)"; done;;
esac; echo DONE
