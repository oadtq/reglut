#!/bin/bash
# Fresh-machine setup for the M1 suite (untimed; run before any timed stage, never during one).
# Needs third_party/vlut (setup_vlut_fork.sh neon), third_party/llamacpp_main/build-nokai, and the converter venv third_party/.venv
# (Python 3.11: torch 2.2.2, transformers 4.46.3, safetensors, sentencepiece, numpy 1.26, protobuf, -e vlut/gguf-py).
# Usage: scripts/m1/setup_models.sh [1b 3b 7b]  -> ${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-<s>/{TQ2_0,I2_V_4,Q4_0}.gguf, revisions in revision.txt,
# eval text in ${REGLUT_MODELS:-$HOME/ternary_models}/eval, bench binaries in bench/, KleidiAI build of llama.cpp in build-kai.
set -e
R="$(cd "$(dirname "$0")/../.." && pwd)"; TP=$R/third_party; P=$TP/.venv/bin/python; E=${REGLUT_MODELS:-$HOME/ternary_models}/eval
mkdir -p $E/wt2
[ -f $E/wt2/wiki.test.raw ] || { curl -sL -o $E/wt2.zip https://huggingface.co/datasets/ggml-org/ci/resolve/main/wikitext-2-raw-v1.zip && unzip -o -j -q $E/wt2.zip 'wikitext-2-raw/wiki.test.raw' -d $E/wt2 && rm $E/wt2.zip; }
[ -f $E/hellaswag_val_full.txt ] || curl -sL -o $E/hellaswag_val_full.txt https://raw.githubusercontent.com/klosax/hellaswag_text_data/main/hellaswag_val_full.txt
shasum -a 256 $E/wt2/wiki.test.raw $E/hellaswag_val_full.txt
for s in ${@:-1b 3b 7b}; do
  D=${REGLUT_MODELS:-$HOME/ternary_models}/falcon3-$s; mkdir -p $D
  REV=""; [ $s = 1b ] && REV="--revision 72fd3f95fcd82639c902304919629edda8c6f2b4"
  for i in 1 2 3 4 5 6; do  # resumes partial files; the connection has dropped mid-download before
    huggingface-cli download tiiuae/Falcon3-$(echo $s | tr a-z A-Z)-Instruct-1.58bit $REV --local-dir $D/hf > /dev/null && break
    [ $i = 6 ] && exit 1; sleep 30
  done
  cat $D/hf/.cache/huggingface/download/config.json.metadata 2>/dev/null | head -1 > $D/revision.txt
  cd $TP/vlut
  [ -f $D/TQ2_0.gguf ] || { $P "$R/scripts/x86/unpack_bitnet.py" $D/hf $D/hf_bf16 && $P convert_hf_to_gguf.py $D/hf_bf16 --outtype f16 --outfile $D/F16.gguf \
      && ./build-tools/bin/llama-quantize --output-tensor-type q6_K --token-embedding-type q4_K $D/F16.gguf $D/TQ2_0.gguf TQ2_0; }
  [ -f $D/Q4_0.gguf ] || $TP/llamacpp_main/build-nokai/bin/llama-quantize $D/F16.gguf $D/Q4_0.gguf Q4_0
  [ -f $D/I2_V_4.gguf ] || { $P convert_hf_to_gguf_vlut.py $D/hf_bf16 --outtype f16 --outfile $D/F16_vlut.gguf && ./build-tools/bin/llama-quantize $D/F16_vlut.gguf $D/I2_V_4.gguf I2_V_4; }
  [ $s = 1b ] || rm -f $D/F16_vlut.gguf $D/hf_bf16/*.safetensors   # keep F16.gguf (Q4_0 source); drop the big intermediates
  stat -f '%z %N' $D/*.gguf
done
cd $R/bench && ./build.sh && ./build_gsweep.sh
LM=$TP/llamacpp_main; [ -x $LM/build-kai/bin/llama-bench ] || { cmake -S $LM -B $LM/build-kai -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=ON -DGGML_CPU_KLEIDIAI=ON -DGGML_METAL=OFF -DGGML_BLAS=OFF -DLLAMA_CURL=OFF > /dev/null && cmake --build $LM/build-kai -j --target llama-bench > /dev/null; }
echo SETUP_DONE
