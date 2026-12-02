#!/bin/bash
# BitNet b1.58 2B4T on x86 (WSL2): convert, WikiText-2 perplexity (c 256, 8 chunks, as on the M1 and Orin), then p512 prefill,
# interleaved sessions. Usage: scripts/x86/bitnet2b4t.sh [convert] [ppl] [bench SESSIONS]   Raw output in scripts/x86/raw/bitnet2b4t/.
# Needs: ${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t/hf (microsoft/bitnet-b1.58-2B-4T-bf16 rev 276681394656abdadb8e80e5b2c3db5e5d7fcaff),
#   ${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t/ggml-model-i2_s.gguf (microsoft/bitnet-b1.58-2B-4T-gguf rev a1f2f1c765812aa8af3f6eda4a313707064bba15),
#   third_party/vlut with patches/vlut_bitnet2b4t.patch (build-tools), and third_party/bitnet/build-relu2 built with
#   patches/bitnet_i2s_2b4t_relu2.patch (stock bitnet.cpp runs this model with SiLU). Q4_0 uses the patched fork for the same reason.
# Kernel settings as in run_core.sh: rl8 = G5_W=8 G5_GT=10 G5_SHARE=3, rl16 = G5_W=16 G5_GT=5.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut; FB=$F/build-tools/bin; IB=$R/third_party/bitnet/build-relu2/bin
D=${REGLUT_MODELS:-$HOME/ternary_models}/bitnet2b4t; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw; O="$HERE/raw/${OUT:-bitnet2b4t}"; mkdir -p "$O"

convert() {
  export TMPDIR=${REGLUT_MODELS:-$HOME/ternary_models}/tmp; mkdir -p "$TMPDIR"; export PYTHONPATH=$F/gguf-py
  [ -f $D/F16.gguf ] || { python3 $F/convert_hf_to_gguf.py $D/hf --outtype f16 --use-temp-file --outfile $D/F16.gguf.tmp && mv $D/F16.gguf.tmp $D/F16.gguf; }
  [ -f $D/TQ2_0.gguf ] || { $FB/llama-quantize $D/F16.gguf $D/TQ2_0.gguf.tmp TQ2_0 && mv $D/TQ2_0.gguf.tmp $D/TQ2_0.gguf; }
  [ -f $D/Q4_0.gguf ] || { $FB/llama-quantize $D/F16.gguf $D/Q4_0.gguf.tmp Q4_0 && mv $D/Q4_0.gguf.tmp $D/Q4_0.gguf; }
  if [ ! -f $D/I2_V_4.gguf ]; then
    python3 $R/scripts/convert/make_vlut_converter.py $F/convert_hf_to_gguf.py $TMPDIR/convert_vlut_2b4t.py
    BITNET_VLUT=1 python3 $TMPDIR/convert_vlut_2b4t.py $D/hf --outtype f16 --use-temp-file --outfile $D/F16_vlut.gguf
    $FB/llama-quantize $D/F16_vlut.gguf $D/I2_V_4.gguf.tmp I2_V_4 && mv $D/I2_V_4.gguf.tmp $D/I2_V_4.gguf; rm -f $D/F16_vlut.gguf
  fi
  sha256sum $D/*.gguf $D/hf/model.safetensors > "$O/sha256.txt"
}

# cfg -> binary dir, model file, env
cfg() { case $1 in
  tq2) echo "$FB TQ2_0 G5_LUT=0";; rl8) echo "$FB TQ2_0 G5_LUT=1 G5_W=8 G5_GT=10 G5_SHARE=3";;
  rl16) echo "$FB TQ2_0 G5_LUT=1 G5_W=16 G5_GT=5";; rl16c) echo "$FB TQ2_0 G5_LUT=1 G5_W=16 G5_GT=5 G5_SHARE=3 G5_RC=2048";; vlut4) echo "$FB I2_V_4 G5_LUT=0";;
  q4_0) echo "$FB Q4_0 G5_LUT=0";; i2s) echo "$IB ggml-model-i2_s X=0";; esac; }

ppl() { for c in tq2 rl8 rl16 vlut4 q4_0 i2s; do read -r b m e <<< "$(cfg $c)"; X=()
    [ $c = i2s ] && X=(--override-kv tokenizer.ggml.pre=str:llama-bpe)  # the Microsoft GGUF has no pre-tokenizer field
    env $e $b/llama-perplexity -m $D/$m.gguf -f $TXT -c 256 --chunks 8 -t 2 "${X[@]}" > "$O/ppl_$c.log" 2>&1
    echo "$c $(grep -a 'Final estimate' "$O/ppl_$c.log")"; done; }

bench() { for s in $(seq 1 ${1:-3}); do for c in ${CFGS:-tq2 rl8 rl16 vlut4 i2s q4_0}; do read -r b m e <<< "$(cfg $c)"
    echo "$(date +%s%3N) start $c s$s" >> "$O/events.txt"
    env $e $b/llama-bench -fa off -m $D/$m.gguf -p 512 -n 0 -r 3 -t 2 -o json > "$O/p512_${c}_s$s.json" 2> "$O/p512_${c}_s$s.err"
    echo "$c s$s $(python3 -c "import json;print(json.load(open('$O/p512_${c}_s$s.json'))[0]['avg_ts'])")"; done; done; }

while [ $# -gt 0 ]; do case $1 in convert) convert;; ppl) ppl;; bench) bench ${2:-3}; shift;; esac; shift; done
