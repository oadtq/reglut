# Throughput model (the paper's theory contribution)

## Claim

On an edge CPU, a ternary GEMM kernel is limited by vector issue slots, not by memory and not by "lookups being slow". Each kernel family does a fixed amount of useful work per issued vector instruction. Comparing those amounts predicts which family wins, at what batch size it starts winning, and how to configure it, from a handful of instruction rates and no tuning search.

## Terms

| Symbol | Meaning | Source |
|---|---|---|
| g | Weights (trits) per table index. reg-lut uses g = 5: 3^5 = 243 patterns in one byte. | design |
| W | Tokens per vector lookup (lanes of int16 partial sums): 8 for 128-bit, 16 for 256-bit | ISA |
| r_L | Lookup+accumulate instructions per cycle (table load or shuffle, plus add) | probe |
| D | Weight·token products per dot instruction (SDOT 128-bit: 16; VPDPBUSD 256-bit: 32) | ISA |
| r_D | Dot instructions per cycle | probe or datasheet |
| T_b, T_q | Threads that each build tables or quantize activations: T if every thread repeats the work (row-parallel kernels), 1 if shared | design |
| N | Tokens per forward (batch) | workload |

## Results the model gives

1. **LUT advantage ratio**, A = g·W·r_L / (D·r_D): the useful work per cycle of a lookup kernel over a dot kernel. A > 1 means the LUT wins at large N.
2. **Crossover N\***. A lookup kernel pays a table build per group of activations (243 entries × W tokens for g = 5), amortized over the M output rows, and pads N up to a multiple of W. The dot kernel pays an unpack of ternary weights per row. N\* is the smallest N where LUT time < dot time.
3. **Best group size g\***. Lookup work falls as 1/g, but the table grows as 3^g, and the table tile must fit the register file plus L1 (the GT knob). g\* is where the two meet. On M1 this gives g = 5 at GT = 24. On x86 with a 48 KB L1 it gives GT = 10 at W = 8 and GT = 5 at W = 16 (measured to be best).
4. **Thread replication.** A row-parallel kernel has every thread quantize all activations and build all tables (T_b = T_q = T), so these fixed costs grow with T while the GEMM work is divided by T. Sharing them (`G5_SHARE`) sets T_b = T_q = 1. The model predicts the gain as a function of T and N.
5. **Memory term.** Ternary weights at 2 bits (TQ2_0) or 1.6 bits (g = 5 index) per weight are streamed once per forward. The model checks they stay under bandwidth at every N studied. This is an assumption to verify per device.

## Status

**2026-11-28:** used in the paper as an explanation only (held-out Orin test failed). Any post-hoc fix (one widening-MAC pipe, dot efficiency, L1 tile knee) counts as validated only after a new held-out device.

**Next step for the theory:** do not tune it further on the devices we have. (1) Write the three fixes as math: widening-MAC pipe count from a probe, measured dot efficiency, and the L1 tile knee. (2) Freeze the model and record its predictions for one new device in PREDICTIONS. (3) Run that device: a phone through QDC, or any ARM board. A pass makes the model a contribution again; a fail changes nothing in the kernel paper.

| Piece | Status |
|---|---|
| x86 instance (`model/throughput_model_x86.py`) | Built. Inputs: clock and L1 lookup rate measured, port counts from documentation, nothing fitted to end-to-end data. Max error 10–16% on hand VNNI / reg-lut ratios, but **ties or loses to the null model "A = 1"** because the measured ratios are all close to 1. |
| ARM instance (`model/throughput_model_arm.py`) | Built (2026-11-23). Probe-only model A predicts dot / LUT 0.92–0.94 (SDOT) and 1.90–1.94 (no SDOT) against measured 1.06–1.18 and 2.12–2.28 (new unit): max error 22% and 16% over N = 16, 64 on the new M1 unit (old unit: 21% and 17%). It **does not beat the null on the SDOT build** (null 15%) and beats it on the no-SDOT build (null 56%). The fitted version B (kernel efficiency taken from N = 8, errors 5–6%) is not held-out. The vector and load rates are assumed. Missing term: dot kernels run at 0.71–0.78 of the probe peak. |
| Group size term | Measured on M1 (N = 8, 1 thread): g = 5 fastest; g = 3 1.72–1.82×, g = 4 1.09–1.13×, g = 6 1.07–1.16× slower. The qualitative statement holds. The simple formula t ∝ (K/g)(1 + 3^g/M) gets g = 3 within 10% but under-predicts g = 6 time by 0.2 (no flush or 16-bit index cost), so it is not yet a predictor. |
| Thread sharing term | Measured on M1 NEON: gain about 1.22 at 4 threads, N = 64 (predicted 1.24); 1.04–1.07 at N = 8, 16 (predicted 1.10, 1.17); 1.0 at 1 thread. The model over-estimates the removable fixed cost at small N. |
| Held-out test | **Orin done, failed** (2026-11-24, RESULTS 5.2). Probe-only A: 30% (SDOT, null 31%) and 54% (no-SDOT, null 80%). A × M1 efficiencies (C): 15% / 46% with the new M1 unit's fit (17% / 47% as pre-registered with the old unit's fit). Cause: no-SDOT priced from pipe counts, not from the measured `smlal` rate (one pipe on A78). Post-hoc A2 fixes no-SDOT (5%) and must be tested on another device (Jetson Nano or Pi 5). The model also uses the M1 GT = 24, while G16 is best on the Orin. |
| Known misses | Vec-LUT sign at N ≥ 32; W = 16 over W = 8 over-predicted by 15–40%; T-MAC per-token cost not representable. |

## What the theory still needs before the paper can claim it

1. A per device, from probes, for the M1 (SDOT and no-SDOT builds), Jetson Nano and Orin.
2. N\* predicted vs measured on every device.
3. The g\* curve: predicted time vs g with measured points at g = 3, 4, 5, 6.
4. Thread sharing gain: predicted vs measured at 1/2/4/8 threads.
5. The memory-bandwidth assumption checked per device (stream benchmark).
6. A pass bar: beat both the null model (A = 1) and a plain roofline model by at least 2× on max error on held-out devices, and get the sign right wherever the measured ratio is beyond ±15%.
7. The model-picked configuration (g, W, GT, tiling) vs T-MAC's search-tuned one: the model should land within a few % without search.
8. Predict Vec-LUT's and T-MAC's published speedups from datasheet rates of their CPUs (a check against numbers we did not measure).
9. A write-up with every assumption stated and the error reported per term.

Pre-registered prediction for the M1 two-build test (write the numbers in `docs/PREDICTIONS.md` before running): with SDOT, LUT/dot ≈ 1.1 at N = 8; without SDOT (widening multiply-add path), LUT/dot ≈ 2–3. The null predicts no difference between the builds. Outcome (measured, 2026-11-22): 1.05–1.16 with SDOT and 2.12–2.27 without, so the first held-out test of the instruction-count term passes; it is an emulation on M1, not a no-SDOT core. At N = 16 and 64 the ratios are unchanged (1.06–1.17, 2.13–2.35). That N-independence follows from the kernels working in tiles of 8 tokens and is a weak test of the model.

- 2026-12-02, revision 2 (x86, pending test): reg-lut gets an L2 accumulator-flush term. When the per-thread accumulator (rows × W × 4 B) exceeds L1, every row-tile flush costs 2 × W × 4 B at the measured L2 read-modify-write rate, added to the lookup bound. Priced from `scripts/x86/l2rmw.cpp`. Fresh-cell test (2026-12-02): passes the 2× null bar on ratio error (38% vs 87%) and cuts the median abs. error from 44% to 15%. Misses the < 35% max-error call because of 2T scaling, which the model treats as linear. Code: `model/predict_x86_l2.py`.

- 2026-12-02, ARM revision (L2 flush + 2T scaling) and x86 revision 3 (measured clock + 2T scaling), fresh cells: ARM within 21% max / 13% median but no better than old variant A, and the tile-size (GT) term has the wrong sign on the Orin. x86 r3 fails (48% / 23%). Status: the model predicts the dot / reg-lut ratio usefully on both ISAs (x86 ratio max 28% vs null 93%); it does not predict absolute reg-lut time to 15% on x86 at 2T, nor the best tile size on either. Do not use it to pick GT.

- **Status 2026-12-02 (footprint revisions):** pricing table loads at the probed rate for the table's actual size fixes the direction of the tile-size cost. Orin now picks the fastest tile in 18 of 18 groups. Both boards' errors go down: Orin median 26% → 23%, i7 28% → 17%. The absolute-error bars were still missed. Use the model to rank tile sizes on Orin and to compare at 1 thread. It is not yet good enough for absolute times.
