#!/system/bin/sh
# 8 Elite session 6: BitNet b1.58 2B4T p512 T6, all kernels from the patched fork (upstream mis-runs this model), 2 sessions, -r 3.
D=/data/local/tmp/rl; cd $D; O=raw/s6; mkdir -p $O; M=models
v(){ tail -n +2 "$1" | awk -F, '{printf "%s ", $(NF-1)}'; }
temp(){ cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1; }
rb(){ tag=$1; bin=$2; mod=$3; t=$4; mask=$5; args=$6; shift 6; sleep 10; f=$O/${tag}_t${t}_s$S.csv
  env "$@" taskset $mask $bin/llama-bench -m $M/$mod.gguf $args -t $t -r 3 -o csv > $f 2>/dev/null; echo "$(date +%T) T=$(temp) $tag t$t s$S: $(v $f)"; }
for S in 1 2; do
  for k in tq2 vlut reg q4; do case $k in
    tq2) rb b2tq2 bin-gt16 b2_TQ2_0 6 3f "-p 512 -n 0" G5_LUT=0;; vlut) rb b2vlut bin-gt16 b2_I2_V_4 6 3f "-p 512 -n 0" G5_LUT=0;;
    reg) rb b2reg bin-gt16 b2_TQ2_0 6 3f "-p 512 -n 0" G5_LUT=1 G5_SHARE=3 G5_DYN=1;; q4) rb b2q4 bin-gt16 b2_Q4_0 6 3f "-p 512 -n 0" G5_LUT=0;; esac; done; done
echo DONE_6
