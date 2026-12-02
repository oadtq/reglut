#!/system/bin/sh
# 8 Elite session 3: prefill p8/64/512 + decode tg128, 2 interleaved sessions; G5_ABL profile; perplexity. Output raw/s3/.
cd /data/local/tmp/rl; O=raw/s3; mkdir -p $O; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; mod=$2; t=$3; mask=$4; args=$5; shift 5; sleep ${COOL:-10}; f=$O/${tag}_t${t}_s$S.csv
  env "$@" taskset $mask $BIN/llama-bench -m $M/$mod.gguf $args -t $t -r 3 -o csv > $f 2>/dev/null; echo "$(date +%T) T=$(temp) $tag t$t: $(v $f)"; }
msk(){ case $1 in 1) echo 80;; 2) echo c0;; 6) echo 3f;; *) echo ff;; esac; }
BIN=bin-gt16
for S in 1 2; do L="tq2 vlut reg q4"; [ $S = 2 ] && L="q4 reg vlut tq2"
  for t in 1 2 6 8; do m=$(msk $t); for k in $L; do case $k in
    tq2) BIN=bin-gt16; rb tq2 TQ2_0 $t $m "-p 8,64,512 -n 128" G5_LUT=0;;
    vlut) BIN=bin-gt16; rb vlut I2_V_4 $t $m "-p 8,64,512 -n 128" G5_LUT=0;;
    reg) BIN=bin-gt16; rb reg TQ2_0 $t $m "-p 8,64,512 -n 0" G5_LUT=1 G5_SHARE=3 G5_DYN=1;;
    q4) BIN=bin-main; rb q4 Q4_0 $t $m "-p 8,64,512 -n 128" X=0;; esac; done; done; done
S=p; BIN=bin-gt16; for t in 1 6 8; do m=$(msk $t); for a in 0 1 2; do rb abl$a TQ2_0 $t $m "-p 512 -n 0" G5_LUT=1 G5_SHARE=3 G5_DYN=1 G5_ABL=$a; done; done
G5_LUT=1 G5_SHARE=3 G5_DYN=1 bin-gt16/llama-perplexity -m $M/TQ2_0.gguf -f wiki.test.raw -c 512 -b 512 --chunks 10 -t 8 > $O/ppl_reg_t8.log 2>&1
echo "ppl reg t8 $(grep -o 'Final estimate.*' $O/ppl_reg_t8.log)"; echo DONE
