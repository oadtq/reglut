# Baselines

Headline comparisons use **reproducible published kernels only**. Our hand SDOT/VNNI kernels exist to calibrate the model and are not reported as baselines.

## Used so far

| Baseline | Version | Setup notes | Limits at N > 1 |
|---|---|---|---|
| llama.cpp TQ2_0 | inside the Vec-LUT fork at `7a813d9c` | stock | none (but stock NEON runs at about 29% of SDOT peak) |
| **llama.cpp Q4_0 (strongest stock baseline)** | `main` 56eea9e4b, M1, repacked, without KleidiAI | Falcon3-1B converted to Q4_0 (962 MiB, 4.83 bits per weight) | Fastest stock path on M1: 2.0× TQ2_0 at N = 64. KleidiAI (dotprod ukernels, no i8mm on M1) is 6–14% slower. Quality not measured; weights larger than ternary |
| Litespark | 1.0.3, torchless | int8 dot-packed ternary; Falcon-E 1B and BitNet-2B | No batching for Falcon (31 tokens/s flat in N); BitNet-2B prefill 85–87 tokens/s at N ≥ 8. Different models from Falcon3-1B |
| bitnet.cpp I2_S, TL1 (ARM), TL2 (x86) | `0b341e5` | M1: `patches/bitnet_tmac_m1/bitnet_*.diff`; I2_S on ARM is our NEON port, since upstream has none | TL1 has no N > 1 path (it crashes); runs as N single-token forwards. TL1 files need the gguf-writer offset fix in `bitnet_llamacpp_submodule.diff` |
| T-MAC | `7042f8f` (M1); Falcon3 fork `eb07ecf` (x86) | `tmac_fork_falcon3_pretok.diff`; TVM-tuned `kcfg.ini` for Falcon3 shapes, tuned at N = 1 | On the new M1, built without TVM from the tuned kernels (`scripts/m1/setup_tmac.sh`), running our TQ2_0 file directly; time grows with N but less than linearly (1T N = 64 / N = 1 = 1.97× tokens/s) |
| Vec-LUT (vlut.cpp) I2_V / I2_V_4 | `7a813d9c` | `vlut_local_fixes.patch` (a profiling mask; mask 0 is upstream) and `vlut_absmax_fix.patch`; activation tile offset fix in the hook diff | pads to 32-token tiles |

## Must add (from the baseline survey, `BASELINE_SURVEY.md`)

1. ~~bitnet.cpp current main~~ (checked 2026-11-23 at `0b341e5`): ARM I2_S is a scalar fallback (2 tokens/s), TL1 has no N > 1 path. Nothing new to compare against.
2. ~~Litespark~~ (arXiv 2605.06485): measured on the old M1 unit (RESULTS 1.14) and rerun on the new unit on BitNet 2B4T (RESULTS 1.11: 83–88 tokens/s at N = 8–512, 4T; reg-lut 2.2–3.2× faster; needs Homebrew libomp or it runs single-threaded). It does not batch tokens for Falcon, so it is not a competitor at N > 1 on this machine.
3. **Intel AVX2-VNNI 2-bit kernel** (arXiv 2508.06753): N = 1 only; use it for the decode row.
4. ~~llama.cpp Q4_0 with KleidiAI~~ measured on M1 (no i8mm). Still to do: x86 Linux, and an i8mm core. The headline comparison on M1 is against Q4_0 as well as TQ2_0 and Vec-LUT.

## Rules

- Before reporting that we beat a published method, reproduce its own published number in its own setting first.
- Every baseline gets the same model file (or a bit-identical conversion), threads, N list and interleaved runs.
- Report each baseline's known limits next to its number.
