# reg-lut: register-resident ternary LUT GEMM for edge CPUs

Code and data for the paper *RegLUT: Register-Blocked Lookup for Batched Ternary LLM Inference on Edge CPUs*.

On ARM, inside llama.cpp and with bit-exact outputs, reg-lut speeds up 512-token prefill by 1.15–1.69× over Vec-LUT across four ternary models (Falcon3 1B/3B/7B, BitNet b1.58 2B4T) on an Apple M1 Pro and a Jetson Orin Nano; on an Intel i7-1265U it ties or beats Vec-LUT (1.00–1.10×).

The repository has two parts:

- **reg-lut**, a ternary (1.58-bit) matrix-multiply kernel for llama.cpp. It packs 5 weights (trits) into one byte, so each byte indexes a table of 243 precomputed partial sums. The table tiles stay in vector registers and L1, and the lookups use NEON `TBL` on ARM and AVX2 shuffles on x86.
- **A throughput model.** From a few instruction rates of a CPU, it predicts when a lookup-table kernel beats a dot-product kernel (the advantage ratio and the crossover batch size), the best group size, and how much sharing table construction across threads helps.

Status: research code released with the paper. All results come from three machines: an Apple M1 Pro, an Intel i7-1265U (under WSL2) and a Jetson Orin Nano. See [`docs/RESULTS.md`](docs/RESULTS.md) for every number with its run conditions.

## Citation

```bibtex
@misc{tran2026reglut,
  title         = {RegLUT: Register-Blocked Lookup for Batched Ternary LLM Inference on Edge CPUs},
  author        = {Tran, Bao Q. and Do, Cuong D.},
  year          = {2026},
  eprint        = {XXXX.XXXXX},
  archivePrefix = {arXiv},
  primaryClass  = {cs.LG}
}
```

## Layout

| Path | What |
|---|---|
| `src/reglut_neon.cpp` | ARM NEON kernel. It is dropped into the Vec-LUT llama.cpp fork as `ggml/src/ggml-cpu/g5-lut.cpp`, and also holds the hand SDOT comparison kernel (`G5_LUT=2`). |
| `src/reglut_x86.cpp` | x86 SSE4.1/AVX2 kernel (W = 8 or 16 tokens), with shared quantization and table build (`G5_SHARE`), plus the hand AVX-VNNI comparison kernel (`G5_LUT=2`). |
| `patches/` | Hooks into the Vec-LUT fork, our fixes to Vec-LUT (activation tile offset, absmax scale, profiling mask), and the patches used to build bitnet.cpp and T-MAC on the M1. |
| `bench/` | Standalone NEON kernel microbenchmark (`kernel_bench_neon.cpp`) and the x86 L1 lookup-rate and clock probe (`l1probe_x86.cpp`). |
| `model/` | Throughput model, x86 instance (`throughput_model_x86.py`), and the pooled check against the null model. |
| `scripts/m1`, `scripts/x86`, `scripts/orin` | End-to-end, perplexity and energy drivers (`llama-bench`) and summarizers, per platform. `scripts/benchlock.py` keeps timed runs from overlapping. |
| `results/` | Summary JSONs of every reported run. Large raw CSVs are not committed; the summaries and the logs needed to re-derive them are. |
| `docs/` | Results, insights, theory, literature, baselines, paper plan, TODO. Start at [`docs/README.md`](docs/README.md). |

## Runtime switches (environment variables, read by the kernel)

| Variable | Meaning |
|---|---|
| `G5_LUT` | 0 = stock path, 1 = reg-lut for N ≥ `G5_MIN_N` tokens, 2 = hand dot-product kernel (SDOT or AVX-VNNI) |
| `G5_MIN_N` | Smallest batch that goes to reg-lut. Default 4 on ARM, 6 on x86 (the measured crossover). |
| `G5_W` | x86 only: tokens per register row, 8 (SSE) or 16 (AVX2) |
| `G5_GT` | Groups per table tile, sized to L1: 24 on the M1 (default), 16 on the Orin. On x86, 10 at W = 8 and 5 at W = 16, so the tile fits a 48 KB L1. |
| `G5_SHARE` | Bit mask: 1 = quantize activations once and share them across threads, 2 = split the table build along K across threads with an int32 reduction, 3 = both. Bit-exact with 0. On ARM, 4 = the new code path with nothing shared (control). |
| `G5_DROP` | ARM: 1 = release the TQ2_0 weight pages after repacking, to cut peak memory (see the paper appendix, Memory) |
| `G5_SDOT_VAR` | x86 hand VNNI tiling: 0/1/2 = 2×4 / 4×4 / 4×2 |
| `G5_VERBOSE` | Logs repacking and dispatch |

N = 1 (single-token decode) stays on the stock kernel. reg-lut is for batched forwards: prefill, speculative-decoding verification, and batched serving.

## Reproduce

Three platforms are supported. Each step below gives the command per platform.

| | Apple Silicon (M1 Pro) | Intel x86 (i7-1265U) | Jetson Orin Nano (Cortex-A78AE) |
|---|---|---|---|
| OS, compiler | macOS, Apple clang | Linux (WSL2 so far), gcc | Ubuntu 22.04 (JetPack 6.2, L4T R36.4.3), gcc 11.4 |
| Kernel | `src/reglut_neon.cpp` | `src/reglut_x86.cpp` | `src/reglut_neon.cpp` |
| Fork build | `setup_vlut_fork.sh neon` | `setup_vlut_fork.sh x86` | `setup_vlut_fork.sh neon` |
| Before timing | close other apps | pin P-cores | `sudo nvpmodel -q` (15 W used), `sudo jetson_clocks` after every boot |
| Energy | `powermetrics` (`scripts/energy/`) | RAPL (not done yet) | `tegrastats` (`scripts/orin/energy.sh`) |

Packages: cmake ≥ 3.22, a C++17 compiler, git, Python 3. On the Jetson: `sudo apt-get install cmake build-essential python3-pip python3-venv`.

### 0. Model and evaluation text

All scripts read models and evaluation text from `$REGLUT_MODELS`, default `~/ternary_models` (bitnet.cpp's own model files from `$REGLUT_BITNET_MODELS`, default `~/bitnet_models`). To use another location:

```bash
export REGLUT_MODELS=/path/to/models
```

The commands below write to `~/ternary_models`; replace it with `$REGLUT_MODELS` if you changed it. Logs in `results/` show this directory as `$REGLUT_MODELS`.


Falcon3-1B-Instruct-1.58bit, Hugging Face revision `72fd3f95fcd82639c902304919629edda8c6f2b4`. The checkpoint stores packed 2-bit weights plus a `weight_scale` per tensor, which the converters cannot read, so unpack it first. Then convert with the fork's converters. Needs Python with `torch~=2.2`, `transformers`, `safetensors`, `sentencepiece`, `numpy~=1.26` and the fork's `gguf-py` (a venv works on every platform). Run this from `third_party/vlut` after step 1:

```bash
D=~/ternary_models/falcon3-1b && python3 ../../scripts/x86/unpack_bitnet.py $D/hf $D/hf_bf16 && python3 convert_hf_to_gguf.py $D/hf_bf16 --outtype f16 --outfile $D/F16.gguf && ./build-tools/bin/llama-quantize --output-tensor-type q6_K --token-embedding-type q4_K $D/F16.gguf $D/TQ2_0.gguf TQ2_0
```

```bash
D=~/ternary_models/falcon3-1b && python3 convert_hf_to_gguf_vlut.py $D/hf_bf16 --outtype f16 --outfile $D/F16_vlut.gguf && ./build-tools/bin/llama-quantize $D/F16_vlut.gguf $D/I2_V_4.gguf I2_V_4
```

`$D/hf` holds the Hugging Face files at the pinned revision. Expected sizes: `TQ2_0.gguf` 668,202,432 bytes, `I2_V_4.gguf` 659,365,632 bytes (identical on the M1 and the Orin). WikiText-2: `wikitext-2-raw-v1.zip` from `huggingface.co/datasets/ggml-org/ci`, file `wiki.test.raw` (sha256 `173c87a5…`), at `~/ternary_models/eval/wt2/wiki.test.raw`.

### 1. Build llama.cpp with reg-lut

```bash
scripts/setup_vlut_fork.sh neon
```

```bash
scripts/setup_vlut_fork.sh x86
```

The first is for Apple Silicon and the Jetson, the second for x86. The script clones `OpenBitSys/vlut.cpp` at `7a813d9c` into `third_party/vlut`. It then applies `patches/vlut_local_fixes.patch`, `patches/vlut_absmax_fix.patch` and the hook for your architecture, copies the kernel in, and builds `llama-bench`, `llama-perplexity` and `llama-quantize` (CPU only, `GGML_NATIVE=ON`; on the Orin this gives `-mcpu=cortex-a78ae+dotprod+noi8mm`).

The Q4_0 baseline uses upstream llama.cpp `56eea9e4b`, built with `-DGGML_NATIVE=ON -DGGML_CPU_KLEIDIAI=OFF` into `third_party/llamacpp_main/build`, and `llama-quantize F16.gguf Q4_0.gguf Q4_0`.

### 2. Unit test (bit-exact kernel check)

```bash
tests/run_tests.sh 100 1
```

It picks the kernel and flags for the machine (Apple Silicon, Linux aarch64, x86_64) and must print `ALL PASS`.

### 3. End-to-end latency

```bash
scripts/m1/setup_models.sh 1b 3b 7b          # untimed: models, eval text, bench binaries, KleidiAI build
scripts/m1/run_core.sh 1 3 && python3 scripts/m1/summarize_core.py core
scripts/m1/queue_full.sh &                     # kernel suite, sharing, KleidiAI, 3B/7B, footprint, spec, quality, bitnet, small N
scripts/m1/watch_queue.sh                      # reports stage ends, sleep gaps, failures and stalls
```

```bash
CFGS="tq2 reglut8s_sh reglut16_sh sdotA vlut4 i2s tmac" scripts/x86/run_bench.sh 2 5 && python3 scripts/x86/summarize.py
```

```bash
scripts/orin/run_e2e.sh 3 "1 6" && python3 scripts/orin/summarize_e2e.py
```

These are for the M1, x86 and the Orin, in that order. Configs are interleaved and the whole set is repeated. The M1 scripts run one process per cell with a cooldown and report the median over sessions; the queue holds its own sleep assertion (macOS idle sleep otherwise stops long runs) and marks any stage with a heartbeat gap INVALID. The x86 and Orin scripts hold `scripts/benchlock.py`, so two timed runs never overlap.

### 4. Perplexity (correctness)

```bash
G5_LUT=1 third_party/vlut/build-tools/bin/llama-perplexity -m ~/ternary_models/falcon3-1b/TQ2_0.gguf -f wiki.test.raw -c 256 -b 256 --chunks 8 -t 4
```

```bash
scripts/orin/ppl.sh 6 && python3 scripts/orin/summarize_ppl.py
```

Expected results:
- x86, on wiki.test: 18.5001 for every `G5_SHARE` setting.
- WikiText-2, context 512, 80 chunks: M1 (new unit, 4 threads) TQ2_0 16.2922, reg-lut 16.3065; Orin TQ2_0 16.2831, reg-lut 16.3211 (hand SDOT identical to reg-lut on both).

### 5. Baselines

- **bitnet.cpp:** commit `0b341e5` with `patches/bitnet_tmac_m1/bitnet_*.diff`.
- **T-MAC:** commit `7042f8f`, with `patches/bitnet_tmac_m1/tmac_fork_falcon3_pretok.diff` and the tuned `tmac_kernels/kcfg.ini`.

`scripts/setup_bitnet.sh` clones bitnet.cpp into `third_party/bitnet`, applies the patches, installs the Falcon3-1B TL1 kernel header and config, and builds `build-i2s` and `build-tl1` (BLAS off: the Accelerate backend crashes on I2_S at N ≥ 32). Clone T-MAC into `third_party/tmac` and run `scripts/m1/setup_tmac.sh`. Convert with `utils/convert-hf-to-gguf-bitnet.py <hf dir> --outtype i2_s`, and run the `bitnet` stage of `scripts/m1/queue_full.sh`. Full setup notes are in [`docs/BASELINES.md`](docs/BASELINES.md). Not yet run on the Orin.

### 6. Kernel microbenchmark, probes and the ARM model

```bash
cd bench && ./build.sh && ./run.sh 1
```

`build.sh` uses clang with `-mcpu=apple-m1` on macOS and g++ with `-mcpu=native` on Linux aarch64 (override with `CXX=`). On the Orin, pin the probes and the two-build test to one core:

```bash
cd bench && mkdir -p raw/orin/probe && for s in 1 2 3; do taskset -c 3 ./probe_neon > raw/orin/probe/probe_neon_s$s.jsonl; done
```

```bash
cd bench && for s in 1 2 3; do PREFIX="taskset -c 3 ../scripts/benchlock.py" ./run_twobuild_N.sh $s; done
```

Then copy `raw/twobuild_N` to `bench/raw/orin/twobuild_N` and the probe files to `results/orin/probe/`, and run:

```bash
python3 bench/analyze_twobuild_N.py orin && python3 model/throughput_model_arm.py orin
```

On x86:

```bash
g++ -O3 -march=native bench/l1probe_x86.cpp -o l1probe -lpthread
```

```bash
python3 model/throughput_model_x86.py clock_l1
```

The model command reproduces the x86 model table from `results/x86/`.

### 7. Energy

```bash
scripts/orin/energy.sh 2 6 && python3 scripts/orin/summarize_energy.py
```

This is for the Orin. On the M1, record `sudo powermetrics --samplers cpu_power -i 200 > ~/reglut_power.txt` in another terminal, then run `scripts/energy/run.sh` and `python3 scripts/energy/summarize.py`.

## Pinned versions

- Vec-LUT fork: `7a813d9c`. Upstream llama.cpp (Q4_0): `56eea9e4b`.
- bitnet.cpp: `0b341e5`.
- T-MAC: `7042f8f`, with the Falcon3 fork at `eb07ecf` on x86.
- Model: HF revision `72fd3f95`.
- M1 Pro: macOS, Apple clang, `-mcpu=native+dotprod`.
- i7-1265U: Ubuntu under WSL2, gcc, `-march=native`.
- Jetson Orin Nano 8 GB: JetPack 6.2 (L4T R36.4.3), Ubuntu 22.04, gcc 11.4, `-mcpu=cortex-a78ae`, 15 W mode, `jetson_clocks` (1.51 GHz).

## License

MIT (see [`LICENSE`](LICENSE)). The patched upstreams (the Vec-LUT fork, bitnet.cpp, T-MAC) are also MIT.
