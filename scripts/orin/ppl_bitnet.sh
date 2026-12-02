#!/bin/bash
# BitNet b1.58 2B4T WikiText-2 perplexity on Jetson Orin, same settings as the M1 (results/m1/bitnet2b4t/COMMANDS.md): -c 256 --chunks 8.
# Usage: scripts/orin/ppl_bitnet.sh   Raw logs in scripts/orin/raw/ppl_bitnet/.
HERE="$(cd "$(dirname "$0")" && pwd)"; R="$HERE/../.."; F=$R/third_party/vlut/build-tools/bin
B=$R/third_party/vlut/build-bal/bin; I=$R/third_party/bitnet_main/build-i2s/bin
D=${REGLUT_MODELS:-$HOME/ternary_models}/bitnet-2b; TXT=${REGLUT_MODELS:-$HOME/ternary_models}/eval/wt2/wiki.test.raw; O="$HERE/raw/ppl_bitnet"; mkdir -p "$O"
run(){ tag=$1; bin=$2; model=$3; t=$4; shift 4
  X=(); case $tag in i2s*) X=(--override-kv tokenizer.ggml.pre=str:llama-bpe);; esac
  env "$@" "$bin/llama-perplexity" -m "$D/$model.gguf" -f "$TXT" -c 256 --chunks 8 -t "$t" "${X[@]}" > "$O/$tag.log" 2>&1
  echo "$tag rc=$? $(grep -ah -A1 '\[1\]' "$O/$tag.log" | head -1)"; }
run tq2_t6 $F TQ2_0 6 G5_LUT=0
run reg_t6 $B TQ2_0 6 G5_LUT=1 G5_SHARE=3
run reg_t5 $B TQ2_0 5 G5_LUT=1 G5_SHARE=3
run sdot_t6 $B TQ2_0 6 G5_LUT=2
run vlut_t6 $F I2_V_4 6 G5_LUT=0
run q4f_t6 $F Q4_0 6 G5_LUT=0
# Two earlier I2_S runs are not reproduced by this script (kept in raw/ppl_bitnet): i2s_t6.log (137.5) used the same
# llama-perplexity command without --override-kv on a build without the relu2 patch; i2s_relu2_nopre_t6.log (26.4) used the
# patched build without --override-kv.
# I2_S needs patches/bitnet_i2s_2b4t_relu2.patch (stock graph is SiLU: perplexity 137) and the llama-bpe pre-tokenizer override.
run i2s_relu2_t6 $I ggml-model-i2_s 6 X=0
