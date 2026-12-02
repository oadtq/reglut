#!/system/bin/sh
# Runs on the phone from /data/local/tmp/rl. Usage: sh run_device.sh smoke|full|ppl
# Layout: bin-gt24 bin-gt16 bin-main bench models/{TQ2_0,I2_V_4,Q4_0}.gguf wiki.test.raw ; output in raw/<phase>/
D=/data/local/tmp/rl; cd $D; P=${1:-smoke}; O=raw/$P; mkdir -p $O; M=$D/models
env_dump(){ { date; getprop ro.product.model; getprop ro.soc.model; getprop ro.build.fingerprint; uname -a; id
  for c in /sys/devices/system/cpu/cpu[0-9]*; do echo "$c $(cat $c/cpufreq/cpuinfo_max_freq 2>/dev/null) $(cat $c/cpufreq/scaling_governor 2>/dev/null)"; done
  cat /proc/cpuinfo | grep -m3 -i "features\|CPU part"; for z in /sys/class/thermal/thermal_zone*; do echo "$(cat $z/type) $(cat $z/temp)"; done 2>/dev/null | head -20; } > $O/env_$1.txt 2>&1; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
bench(){ tag=$1; bin=$2; model=$3; ns=$4; t=$5; shift 5; sleep ${COOL:-20}; echo "$(date +%T) $tag t$t p$ns temp=$(temp)"
  env "$@" taskset ${MASK:-ff} $D/$bin/llama-bench -m $M/$model.gguf -p $ns -n 0 -t $t -r ${REPS:-3} -o csv > $O/${tag}_t${t}_s$S.csv 2> $O/${tag}_t${t}_s$S.err
  echo "  rc=$? $(tail -n +2 $O/${tag}_t${t}_s$S.csv | awk -F, '{print $(NF-1)}' | tr '\n' ' ')"; }
cfgs(){ ns=$1; t=$2; for k in $CFGS; do case $k in
  tq2) bench tq2 bin-gt24 TQ2_0 $ns $t G5_LUT=0;; vlut) bench vlut bin-gt24 I2_V_4 $ns $t G5_LUT=0;;
  reg24) bench reg24 bin-gt24 TQ2_0 $ns $t G5_LUT=1 G5_SHARE=3;; reg16) bench reg16 bin-gt16 TQ2_0 $ns $t G5_LUT=1 G5_SHARE=3;;
  q4) bench q4 bin-main Q4_0 $ns $t X=0;; esac; done; }
case $P in
smoke) S=1; env_dump 1; CFGS="tq2 vlut reg24 reg16 q4"
  (cd bench; taskset 80 ./probe_neon > ../$O/probe.txt 2>&1; taskset 80 ./ldp_probe 5 > ../$O/ldp.txt 2>&1; ./stream_mt 1 5 256 7 > ../$O/stream1.txt; ./stream_mt 8 5 512 > ../$O/stream8.txt)
  COOL=10 REPS=2 cfgs 512 8; COOL=10 REPS=2 cfgs 64 8; MASK=80 COOL=10 REPS=2 cfgs 64 1; env_dump 2;;
full) CFGS=${CFGS:-"tq2 vlut reg24 reg16 q4"}; for S in 1 2 3; do env_dump s$S
  for t in ${THREADS:-8 6 2}; do MASK=ff; [ $t = 6 ] && MASK=3f; [ $t = 2 ] && MASK=c0; cfgs ${NS:-8,64,512} $t; done
  MASK=80 cfgs 64,512 1; CFGS=$(echo $CFGS | awk '{for(i=NF;i>0;i--) printf "%s ", $i}'); done;;
kernel) for s in 1 2 3; do for shp in "2048 2048" "8192 2048" "2048 8192"; do set -- $shp
  taskset 80 bench/bench $1 $2 1 warm 11 $s > $O/s${s}_M$1_K$2_sdot.jsonl; taskset 80 bench/bench_nodot $1 $2 1 warm 11 $s > $O/s${s}_M$1_K$2_nodot.jsonl; done; done;;
ppl) for k in tq2 reg24 q4; do case $k in tq2) B=bin-gt24 E=G5_LUT=0 F=TQ2_0;; reg24) B=bin-gt24 E="G5_LUT=1 G5_SHARE=3" F=TQ2_0;; q4) B=bin-main E=X=0 F=Q4_0;; esac
  env $E $B/llama-perplexity -m $M/$F.gguf -f wiki.test.raw -c 512 -b 512 --chunks ${CHUNKS:-20} -t 8 > $O/wt2_$k.log 2>&1; echo "$k $(grep 'Final estimate' $O/wt2_$k.log)"; done;;
esac; echo DONE_$P
