# Commands (M1, 2026-11-27, fork 7a813d9c + patches/vlut_bitnet2b4t.patch)
Model: microsoft/bitnet-b1.58-2B-4T-bf16 rev 276681394656abdadb8e80e5b2c3db5e5d7fcaff
convert_hf_to_gguf.py --outtype f16 -> F16.gguf; llama-quantize F16.gguf TQ2_0.gguf TQ2_0 (token embedding q4_K; output tied)
ppl_f16 / ppl_tq2_0: llama-perplexity -m <gguf> -f wiki.test.raw -c 256 --chunks 8 -t 4
ppl_reglut: G5_LUT=1 llama-perplexity -m TQ2_0.gguf -f wiki.test.raw -c 256 --chunks 8 -t 4
ppl_i2s: bitnet.cpp build-i2s llama-perplexity, Microsoft ggml-model-i2_s.gguf, same flags
