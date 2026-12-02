#!/bin/bash
# BitNet b1.58 2B4T on the M1 (same protocol as scripts/x86/bitnet2b4t.sh and the Orin): setup, WikiText-2 perplexity
# (c 256, 8 chunks), p512 prefill (4T, -fa off for the fork, 3 reps), and N = 8 / 64 / 512 at 4T, 3 interleaved sessions.
# Usage: [BCFGS="tq2 rl q4up"] [BTAG=prefix_] scripts/m1/bitnet2b4t.sh [setup] [convert] [ppl] [bench SESSIONS]   Raw output in scripts/m1/raw/bitnet2b4t/.
# Needs: ${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t/hf (microsoft/bitnet-b1.58-2B-4T-bf16 rev 276681394656abdadb8e80e5b2c3db5e5d7fcaff) and
#   ${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t/ggml-model-i2_s.gguf (microsoft/bitnet-b1.58-2B-4T-gguf rev a1f2f1c765812aa8af3f6eda4a313707064bba15).
# setup: applies patches/vlut_bitnet2b4t.patch to third_party/vlut (relu2 FFN, sub-norms, BPE vocab) and rebuilds build-tools;
#   builds third_party/bitnet/build-relu2 = build-i2s config (our NEON I2_S) + patches/bitnet_i2s_2b4t_relu2.patch (stock
#   bitnet.cpp runs this model with SiLU). Q4_0 uses the patched fork, since upstream llama.cpp has the same problem.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut; FB=$F/build-tools/bin; BN=$R/third_party/bitnet; IB=$BN/build-relu2/bin
D=${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw; O="$HERE/raw/bitnet2b4t"; mkdir -p "$O"; T=4

setup() {
  git -C $F apply --check $R/patches/vlut_bitnet2b4t.patch 2>/dev/null && git -C $F apply $R/patches/vlut_bitnet2b4t.patch
  cmake --build $F/build-tools -j --target llama-bench llama-perplexity llama-quantize
  git -C $BN/3rdparty/llama.cpp apply --check $R/patches/bitnet_i2s_2b4t_relu2.patch 2>/dev/null && git -C $BN/3rdparty/llama.cpp apply $R/patches/bitnet_i2s_2b4t_relu2.patch
  cmake -S $BN -B $BN/build-relu2 -DCMAKE_BUILD_TYPE=Release -DBITNET_ARM_TL1=OFF -DLLAMA_BUILD_COMMON=ON -DLLAMA_BUILD_EXAMPLES=ON -DLLAMA_BUILD_TOOLS=ON -DLLAMA_CURL=OFF -DBUILD_SHARED_LIBS=OFF -DGGML_BLAS=OFF -DGGML_METAL=OFF -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++
  cmake --build $BN/build-relu2 -j --target llama-bench llama-perplexity
}

convert() {
  export TMPDIR=${REGLUT_MODELS:-$HOME/ternary_models}/tmp; mkdir -p "$TMPDIR"; export PYTHONPATH=$F/gguf-py; P=$R/third_party/.venv/bin/python
  [ -f $D/F16.gguf ] || { $P $F/convert_hf_to_gguf.py $D/hf --outtype f16 --use-temp-file --outfile $D/F16.gguf.tmp && mv $D/F16.gguf.tmp $D/F16.gguf; }
  [ -f $D/TQ2_0.gguf ] || { $FB/llama-quantize $D/F16.gguf $D/TQ2_0.gguf.tmp TQ2_0 && mv $D/TQ2_0.gguf.tmp $D/TQ2_0.gguf; }
  [ -f $D/Q4_0.gguf ] || { $FB/llama-quantize $D/F16.gguf $D/Q4_0.gguf.tmp Q4_0 && mv $D/Q4_0.gguf.tmp $D/Q4_0.gguf; }
  if [ ! -f $D/I2_V_4.gguf ]; then
    $P $R/scripts/convert/make_vlut_converter.py $F/convert_hf_to_gguf.py $TMPDIR/convert_vlut_2b4t.py
    BITNET_VLUT=1 $P $TMPDIR/convert_vlut_2b4t.py $D/hf --outtype f16 --use-temp-file --outfile $D/F16_vlut.gguf
    $FB/llama-quantize $D/F16_vlut.gguf $D/I2_V_4.gguf.tmp I2_V_4 && mv $D/I2_V_4.gguf.tmp $D/I2_V_4.gguf; rm -f $D/F16_vlut.gguf
  fi
  shasum -a 256 $D/*.gguf $D/hf/model.safetensors > "$O/sha256.txt"
}

cfg() { case $1 in
  tq2) echo "$FB TQ2_0 G5_LUT=0";; rl) echo "$FB TQ2_0 G5_LUT=1 G5_SHARE=3";; vlut4) echo "$FB I2_V_4 G5_LUT=0";;
  q4_0) echo "$FB Q4_0 G5_LUT=0";; sdot) echo "$FB TQ2_0 G5_LUT=2";; i2s) echo "$IB ggml-model-i2_s X=0";;
  q4up) echo "$R/third_party/llamacpp_main/build-nokai/bin Q4_0 X=0";; esac; }  # q4up: upstream llama.cpp (has the Q4_0 repack; the fork runs Q4_0 about 2x slower)

ppl() { for c in tq2 rl vlut4 q4_0 i2s; do read -r b m e <<< "$(cfg $c)"; X=()
    [ $c = i2s ] && X=(--override-kv tokenizer.ggml.pre=str:llama-bpe)  # the Microsoft GGUF has no pre-tokenizer field
    env $e $b/llama-perplexity -m $D/$m.gguf -f $TXT -c 256 --chunks 8 -t $T "${X[@]}" > "$O/ppl_$c.log" 2>&1
    echo "$c $(grep -a 'Final estimate' "$O/ppl_$c.log")"; done; }

bench() { caffeinate -ims -w $$ & for s in $(seq 1 ${1:-3}); do
    order="${BCFGS:-tq2 rl vlut4 q4_0 i2s sdot}"; [ $((s % 2)) = 0 ] && order="$(echo $order | tr ' ' '\n' | tail -r | tr '\n' ' ')"
    for n in 8 64 512; do for c in $order; do read -r b m e <<< "$(cfg $c)"; sleep 10
      echo "$(python3 -c 'import time;print(int(time.time()*1000))') start $c N$n s$s $(sysctl -n vm.loadavg)" >> "$O/events.txt"
      r=3; [ $n = 8 ] && r=10
      env $e $b/llama-bench -fa 0 -m $D/$m.gguf -p $n -n 0 -r $r -t $T -o json > "$O/${BTAG}p${n}_${c}_s$s.json" 2> "$O/${BTAG}p${n}_${c}_s$s.err" || echo "FAILED $c N$n s$s"
    done; done; done; }

while [ $# -gt 0 ]; do case $1 in setup) setup;; convert) convert;; ppl) ppl;; bench) bench ${2:-3}; shift;; esac; shift; done
