#!/system/bin/sh
# 8 Elite session 5, part B (after predictions): (1) hand dot vs LUT kernels, 1T cpu7, N = 8/16/64, 3 sessions -> raw/s5/twobuild_N/;
# (2) Q4_0 with and without i8mm vs reg-lut, T1/T6, N = 8,16,64,512, 2 interleaved sessions; (3) 1B tq2/vlut at N=16 T6;
# llama-bench -r 3, 10 s cooldown. (BitNet 2B4T moved to s6.sh: QDC sessions are capped at 60 min.)
D=/data/local/tmp/rl; cd $D; O=raw/s5; mkdir -p $O/twobuild_N; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; bin=$2; mod=$3; t=$4; mask=$5; args=$6; shift 6; sleep 10; f=$O/${tag}_t${t}_s$S.csv
  env "$@" taskset $mask $bin/llama-bench -m $M/$mod.gguf $args -t $t -r 3 -o csv > $f 2>/dev/null; echo "$(date +%T) T=$(temp) $tag t$t s$S: $(v $f)"; }
for s in 1 2 3; do for shp in "4096 4096" "14336 4096" "4096 14336"; do set -- $shp
  taskset 80 bench/bench $1 $2 1 warm 11 $s > $O/twobuild_N/s${s}_M$1_K$2_sdot.jsonl; taskset 80 bench/bench_nodot $1 $2 1 warm 11 $s > $O/twobuild_N/s${s}_M$1_K$2_nodot.jsonl
  echo "$(date +%T) kernel s$s $1x$2 done"; done; done
P="-p 8,16,64,512 -n 0"
for S in 1 2; do L="q4 q4n reg"; [ $S = 2 ] && L="reg q4n q4"
  for t in 1 6; do m=80; [ $t = 6 ] && m=3f; for k in $L; do case $k in
    q4) rb q4 bin-main Q4_0 $t $m "$P" X=0;; q4n) rb q4n bin-main-noi8mm Q4_0 $t $m "$P" X=0;;
    reg) rb reg bin-gt16 TQ2_0 $t $m "$P" G5_LUT=1 G5_SHARE=3 G5_DYN=1;; esac; done; done
  rb tq2 bin-gt16 TQ2_0 6 3f "-p 16 -n 0" G5_LUT=0; rb vlut bin-gt16 I2_V_4 6 3f "-p 16 -n 0" G5_LUT=0
done
echo DONE_B
