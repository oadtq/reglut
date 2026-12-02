# Results so far

Every number has a label:
- **M**: measured.
- **C**: calculated from measured inputs.
- **P**: paper-reported.

Times are milliseconds per forward pass of N tokens through Falcon3-1B-Instruct-1.58bit (`llama-bench -p N -n 0`). Lower is better. Configs are interleaved, and the minimum over all repetitions is reported unless stated.

All runs so far are **preliminary**. They use one model, three machines, and small n (2–8 sessions of 3 reps each). Large raw CSVs are not committed; the summary JSONs in `results/` are. Summary JSONs are in `results/`.

## 1. Apple M1 Pro (ARM NEON, dot product via SDOT), macOS, CPU only

**Every number in 1.1–1.13 is from the full rerun on a new M1 Pro unit (2026-11-27).** The old unit ran 15–20% slower, so old and new M1 numbers are never combined. Old-unit results that were not rerun are in 1.14, labelled.

Setup:
- **Machine:** M1 Pro, 6 P + 2 E cores, 16 GB, macOS 26.1, Apple clang 17, AC power, display off.
- **Code:** Vec-LUT fork `7a813d9c` (TQ2_0, reg-lut, hand SDOT, Vec-LUT I2_V_4); upstream llama.cpp `56eea9e4b` for Q4_0 (`GGML_NATIVE=ON`, no BLAS, no Metal; with and without KleidiAI v1.32.0); bitnet.cpp `0b341e5` with our NEON I2_S patch (BLAS off).
- **Models:** Falcon3-1B/3B/7B-Instruct-1.58bit at revisions `72fd3f95` / `ff136ed7` / `84526f33` (sha256 checked).
- **Protocol** (`scripts/m1/run_core.sh`):
  - one process per (threads, N, config) cell, with a 10 s cooldown before each;
  - configs interleaved, with the order reversed in even sessions;
  - 3 sessions; `llama-bench -p N -n 0` with r = 10 (N ≤ 32), 5 (N = 64, 128) or 3 (N = 512) reps;
  - host load and the top other process logged every 2 s.
- **Reporting:** tokens/s is the median over reps, then over sessions. Ratios are taken within a session, then the median over sessions.
- **Sleep guard:** the queue (`scripts/m1/queue_full.sh`) holds its own sleep assertion and logs any heartbeat gap over 30 s. One stage that ran while the machine slept was deleted and rerun (`scripts/m1/raw/queue.log`).
- **Checked:** by a separate agent from the raw files.

### 1.1 Kernel microbenchmark (`bench/`, 1 thread, synthetic ternary weights, M)

Every cell is bit-exact against a scalar int32 reference. 3 sessions; ranges are over sessions. Summaries: `results/m1/twobuild_summary.json`, `twobuild_N_summary.json`.

| Shape (M×K) | best hand SDOT / reg-lut time, N = 8 | same, no-SDOT build | no SDOT / SDOT | N = 16, 64 (SDOT build) |
|---|---|---|---|---|
| 4096×4096 | 1.065 (1.058–1.067) | 2.13 | 2.00 | 1.067, 1.060 |
| 14336×4096 | 1.173 (1.123–1.178) | 2.28 | 1.94 | 1.127, 1.125 |
| 4096×14336 | 1.170 (1.163–1.184) | 2.26 | 1.93 | 1.178, 1.163 |

- The best g = 5 variant uses R = 16 rows and GT = 24 groups per tile with index prefetch. The table build is 5% of kernel time on the 4096 shapes and 1.5% on 14336×4096.
- Over all N the range is 1.059–1.173 with SDOT and 2.12–2.29 without. The ratio is flat in N within 4.5%. The kernels process N in tiles of 8, so this is a weak test.
- The no-SDOT build (`-DNODOT`) uses widening `smlal`/`smlal2` into int16 and `sadalp` into int32 every 256 K. It emulates a core without SDOT on the M1, so it tests the model's instruction-count term, not a Cortex-A57.

### 1.2 Probes and throughput model (M probe inputs, C model)

- **Probes** (`bench/probe_neon`, 3 sessions; copies in `results/m1/probe/`):
  - clock 3.22 GHz;
  - SDOT peak 4.0 per cycle;
  - indexed L1 lookup 1.53 per cycle (3.0 without the index stream);
  - `smlal` + `smlal2` pair 1.73 per cycle.
- **Read bandwidth** (`stream_mt`, 512 MB, unpinned, median of 3 sessions, `results/m1/stream_mt.json`):

  | Threads | 1 | 2 | 4 | 6 | 8 |
  |---|---|---|---|---|---|
  | GB/s | 60 | 63–106 (bimodal: 106.5, 62.8, 62.8) | 114.5 | 115 | 116 |

  The memory saturates at 4 threads. At 2 threads the result depends on whether the threads land in the same cluster, so no single value is given.
- **Model error** against the N = 16 and 64 cells (`model/throughput_model_arm.py`, `results/m1/arm_model.json`):

| Model | SDOT build, max / median | no-SDOT build, max / median |
|---|---|---|
| A: probe rates only, no fitted knobs (C) | 22% / 16% (predicts 0.92–0.94, under) | 16% / 15% (predicts 1.91–1.95) |
| B: A plus kernel efficiency fitted at N = 8 (C) | 6% / 4% | 5% / 2% |
| Null (ratio = 1) | 15% / 11% | 56% / 56% |

- **A does not beat the null on the SDOT build; it clearly beats it without SDOT.** This is the same finding as on the old unit.
- **B is in-sample, not a prediction.** Its three efficiency constants are fitted on the N = 8 cells of the same run and the same shapes. Model A gives the same value at every N that is a multiple of 8, so B's N = 16 and 64 values are its N = 8 fit. Its 2–6% error measures shape residual plus run-to-run noise.
- Roofline: the weight-stream floor is 0.96 ms (dot) and 0.19 ms (LUT) against 2.3–2.6 ms of compute on 14336×4096, so memory never binds at 1 thread.

### 1.3 Group size sweep, g = 3–6 (M, kernel bench, 1 thread, N = 8)

Time relative to g = 5; each g is at its best tile. 3 sessions × 21 reps, warm / cold, every kernel bit-exact. Summary: `results/m1/gsweep_summary.json`.

| Shape | g = 3 | g = 4 | g = 5 | g = 6 (729-entry) | g = 6 (365-entry, sign trick) |
|---|---|---|---|---|---|
| 4096×4096 | 1.63 | 1.05 | 1 (22.9 ns/output) | 1.06 | 1.44 |
| 14336×4096 | 1.69 | 1.08 | 1 (21.9) | **0.99** | 1.45 |
| 4096×14336 | 1.63 | 1.05 | 1 (79.7) | 1.06 | 1.45 |

- g = 5 is fastest on two shapes. g = 6 is 1% faster on 14336×4096, which is inside session noise (spread ≤ 2%). Warm and cold agree within 0.2%.
- The margins are smaller than on the old unit: g = 4 is 5–8% slower here, against 9–13% there.
- The hand model t ∝ (K/g)(1 + 3^g/M) (C) predicts g = 3 1.58, g = 4 1.20 and g = 6 0.93. It overstates g = 4's cost and has no flush or index-extraction term for g = 6.

### 1.4 End to end, Falcon3-1B, 1 and 4 threads (M, `results/m1/core_summary.json`)

Tokens/s, median of 3 sessions. Every reg-lut and baseline cell is within 3.5% across sessions (p512 within 2.8%). Q4_0 is the best published kernel at every N.

| T | N | TQ2_0 | Vec-LUT I2_V_4 | Q4_0 | hand SDOT | reg-lut | reg-lut / Q4_0 | reg-lut / TQ2_0 |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 33.3 | 3.8 | **39.8** | 33.3 | 33.3 | 0.84 | 1.00 |
| 1 | 8 | 49.5 | 28.1 | 91.4 | 111.1 | **128.5** | 1.41 | 2.60 |
| 1 | 16 | 51.7 | 51.5 | 111.7 | 121.2 | **142.0** | 1.27 | 2.75 |
| 1 | 64 | 53.6 | 90.6 | 117.0 | 130.1 | **152.2** | 1.30 | 2.84 |
| 1 | 512 | 54.1 | 89.2 | 112.8 | 125.3 | **142.8** | 1.27 | 2.64 |
| 4 | 1 | 98.6 | 13.2 | **112.6** | 98.8 | 98.8 | 0.88 | 1.00 |
| 4 | 8 | 173.0 | 93.3 | 336.9 | 308.0 | 339.0 | **1.00** | 1.96 |
| 4 | 16 | 186.1 | 165.5 | **415.5** | 351.2 | 397.7 | **0.97** | 2.14 |
| 4 | 32 | 194.0 | 277.3 | 432.8 | 389.2 | **508.7** | 1.17 | 2.62 |
| 4 | 64 | 197.5 | 293.8 | 428.3 | 391.0 | **531.9** | 1.24 | 2.69 |
| 4 | 128 | 200.3 | 308.5 | 436.0 | 393.0 | **542.7** | 1.25 | 2.71 |
| 4 | 512 | 200.9 | 311.9 | 419.7 | 386.9 | **512.1** | 1.22 | 2.55 |

- **Against the best published kernel (Q4_0):**
  - 1.27–1.41× at 1 thread, N ≥ 8;
  - 1.17–1.25× at 4 threads, N ≥ 32;
  - **a tie at 4 threads, N = 8 (1.00) and N = 16 (0.97)**;
  - slower at N = 1 (0.84× and 0.88×), where reg-lut stays on the stock TQ2_0 path and Q4_0's N = 1 kernel is faster.
- **Against Vec-LUT** at p512: 1.60× (1T) and 1.65× (4T). Vec-LUT pads to a 32-token tile, so it is slow at N ≤ 16.
- **Against TQ2_0:** the 2.0–2.8× speedups mostly measure how weak TQ2_0 is on NEON without i8mm.
- **Hand SDOT** is 0.73–0.91× reg-lut with sharing. That comparison is not fair: SDOT does not get the shared quantization (1.6). The 4T SDOT cells had one slow session (spread up to 1.52).
- **Hand SDOT with shared quantization** (M, 2026-11-28, `G5_LUT=2 G5_SHARE=1`, `results/m1/sdots_summary.json`, 3 interleaved sessions, spread ≤ 9%; perplexity bit-identical to unshared SDOT, 16.6955 on 512 × 10; unit test variant added). tokens/s reg-lut / SDOT / shared SDOT: 1T N = 8 128.0 / 111.4 / 116.5, N = 64 152.3 / 130.2 / 137.5, N = 512 142.5 / 125.2 / 131.9; 4T N = 8 332.4 / 292.8 / 351.8, N = 64 530.0 / 393.0 / 484.3, N = 512 510.6 / 388.2 / 479.4.
  - Shared / unshared SDOT: 1.05–1.06 at 1T and 1.20–1.24 at 4T. At 1T there is no cross-thread sharing; the shared path also uses the NEON quantizer (the unshared one a scalar loop) and reuses one quantization across the matrices that read the same input (Q/K/V, gate/up), which the unshared path does not. Either may explain the 1T gain (not separated, untested).
  - **reg-lut / shared SDOT: 1.08–1.11 at 1T; at 4T 1.09 (N = 64), 1.08 (N = 512) and 0.95 (N = 8).** Against a dot kernel that also shares quantization, reg-lut's 4T lead at N ≥ 64 shrinks from 1.31× (median, same run) to about 1.08×; at 4T N = 8 shared SDOT is faster. Hand SDOT is a calibration kernel, not a published baseline (Q4_0 is the published dot kernel).
- **GOPS** (C, 2 × 1.1325e9 ternary weights × tokens/s): reg-lut 4T N = 128 reaches 1.23 TOPS, Q4_0 0.99 TOPS.
- **Flash attention** (a fairness check the critic asked for; `results/m1/fa_summary.json`, `fa2_summary.json`, 2 sessions each):
  - Upstream llama.cpp's default (`-fa auto`) turns flash attention on for Q4_0. Forcing it off makes Q4_0 10–18% slower (1T 0.90 / 0.88 / 0.83 and 4T 0.89 / 0.89 / 0.82 at N = 8 / 64 / 512).
  - The fork's default is off. Turning it on does not help reg-lut (0.99–1.01 at N ≤ 64) and costs 8–9% at p512.
  - So the table compares **each system at its own fastest setting**: Q4_0 with flash attention, reg-lut without. At matched settings (both off) Q4_0 would be 10–18% slower still. The 3B, 7B and bitnet.cpp runs use the same defaults; flash attention was not re-checked on those models.

### 1.5 Thread scaling of the kernel (M, `bench`, LUT path multithreaded, 3 sessions × 11 reps, `results/m1/kernel_mt.json`)

Best SDOT kernel time / best g = 5 LUT time; above 1 means the LUT wins.

| Shape, N | 1T | 2T | 4T | 6T | 8T |
|---|---|---|---|---|---|
| 4096×14336, N = 8 | 1.17 | 1.04 | 0.81 | 0.74 | 0.96 |
| 4096×14336, N = 64 | 1.17 | 0.92 | 0.78 | 0.68 | 0.89 |
| 14336×4096, N = 8 | 1.13 | 1.04 | 0.99 | 0.92 | 0.69 |
| 14336×4096, N = 64 | 1.14 | 1.01 | 0.95 | 0.92 | 0.94 |

- **In the standalone kernel bench the LUT's 1-thread margin is gone at 2 threads on the M = 4096 shapes** (0.86–0.93 at N ≥ 16) and by 4–6 threads on 14336×4096. The SDOT kernel scales almost linearly to 6 threads (1.93 TOPS at 6T), while the LUT kernel scales 3.4–4.4× at 6 threads.
- The bench's LUT path has no shared quantization or table build. End to end, the shared path (1.6) is what wins at 4–6 threads.
- At 8 threads the E cores make every kernel erratic (per-session values such as 0.84 / 0.87 / 1.50), so no 8T claim is made.

### 1.6 Sharing quantization and table build (M, end to end, `G5_SHARE=0` vs `3`, `results/m1/share_summary.json`)

Gain = tokens/s(shared) / tokens/s(unshared, `sh0`). 3 sessions, plus 3 more for N = 8 and 16 at 4–8 threads. Bit-exact: every setting passes the unit test.

| Threads | N = 8 | N = 16 | N = 64 | N = 512 |
|---|---|---|---|---|
| 1 | 1.03 | 1.03 | 1.04 | 1.03 |
| 2 | 1.09 | 1.12 | 1.13 | 1.14 |
| 4 | 1.11 (5 of 6 sessions 1.09–1.18) | inconclusive | **1.41** | **1.48** |
| 6 | inconclusive | inconclusive | 1.15 | **1.84** |
| 8 | inconclusive | inconclusive | 1.48 | 1.64 |

- **N ≥ 64:** spread ≤ 12% at every thread count. The gain grows with threads, because unshared reg-lut quantizes activations and builds every table once per thread.
- **N = 16 at 4 threads, and N = 8 and 16 at 6–8 threads:** sessions are bimodal (spread up to 3.4× even over 6 sessions). These cells are short and unpinned on macOS, so no claim is made for them. 4T N = 8 is consistent at about 1.11 (one outlier session at 1.86).
- At 6T N = 64, quantization sharing alone (`sh1`, 536 tokens/s) beats sharing both (496); rl / sh1 0.94. Three sessions, so treat it as noise until rerun.
- **Ablation at 4T, N = 64:**

  | Setting | Tokens/s |
  |---|---|
  | no sharing | 376 |
  | shared quantization only (`sh1`) | 442 (1.18×) |
  | shared table build only (`sh2`) | 457 (1.21×) |
  | both | 532 (1.41×) |

  Each part alone gives under half of the combined gain.
- **Absolute numbers at 6T p512:** reg-lut 705 tokens/s against 383 unshared (old kernel; the hybrid gives the same, 699 vs 708 in RESULTS below).

- **Token split at 6 threads (2026-11-28, `results/m1/balance_summary.json`, `balance2_summary.json`, 3 sessions each).** The balanced (token tile, row block) split merged from the Orin work, compared interleaved with the kernel before it (`rlold`):
  - 4T N = 64 and 512 (tiles divide evenly): 0.98–1.02×, unchanged (measured on the fully balanced build; the hybrid uses the old whole-tile code there). Every M1 4T cell in this file has 1, 2, 4, 8, 16 or 64 token tiles (N = 1–512 powers of two), so none takes the changed path; 4T cells with tiles % 4 ≠ 0 (for example N = 40) were not run.
  - 6T N = 64 (8 tiles over 6 threads): 1.23–1.60×, median 1.35 (671 vs 505 tokens/s; the 1.60 is one low rlold session), and rl / sh0 becomes 1.42–1.63 (the 1.15 in the table above is the old kernel).
  - 6T N = 512 (64 tiles): the fully balanced split was 0.90–1.03× and unstable (reps 534–727 tokens/s), because threads rebuild tables for the tiles cut at their range ends, while the old split was only 3% unbalanced.
  - The kernel now uses the balanced split only when the whole-tile split's imbalance exceeds 1.1 (`G5_BALANCE_X100`, default 110). Rerun: 6T N = 512 0.98–1.00× old (reps 674–713), 6T N = 64 1.18–1.35× (642 vs 493). Bit-exact: perplexity identical to the fully balanced split; unit tests pass.
  - 6T N = 64 reg-lut / Q4_0 is now 1.09 (642 / 588), against 0.84 with the old kernel (493 / 588).

### 1.7 Q4_0 with and without KleidiAI (M, `results/m1/kai_summary.json`)

KleidiAI / plain repacked Q4_0 tokens/s: 0.89 at N = 1, 0.91–0.94 at N = 8, 0.85–0.86 at N ≥ 16, at both 1 and 4 threads (spread ≤ 3.3%). KleidiAI picks the dotprod micro-kernels, because the M1 has no i8mm or SME. **Plain Q4_0 is the stronger baseline and is the one used throughout.**

### 1.8 Bigger models (M, 4 threads, 3 sessions, `results/m1/m3b_summary.json`, `m7b_summary.json`)

| Model | N | TQ2_0 | Vec-LUT | Q4_0 | reg-lut | reg-lut / Q4_0 | reg-lut / TQ2_0 |
|---|---|---|---|---|---|---|---|
| 3B | 1 | 56.0 | 6.4 | **59.6** | 56.0 | 0.94 | 1.00 |
| 3B | 8 | 88.6 | 46.0 | 166.2 | **190.2** | 1.14 | 2.15 |
| 3B | 64 | 96.6 | 151.7 | 208.8 | **266.3** | 1.28 | 2.77 |
| 3B | 512 | 95.9 | 155.4 | 202.5 | **252.3** | 1.24 | 2.63 |
| 7B | 1 | 26.0 | 2.5 | **26.2** | 26.0 | 0.99 | 1.00 |
| 7B | 8 | 34.7 | 18.0 | 64.8 | **84.3** | 1.30 | 2.43 |
| 7B | 64 | 35.5 | 58.0 | 78.4 | **104.6** | 1.34 | 2.92 |
| 7B | 512 | 35.6 | 59.4 | 77.6 | **100.7** | 1.30 | 2.83 |

- Spread is at most 3.5% in every cell. reg-lut / Vec-LUT at p512: 1.61 (3B) and 1.69 (7B).
- A background indexer (`spotlightknowledged`) used up to a full core during parts of these runs, roughly evenly across configs. Ratios are taken within a session, so it adds noise rather than bias.
- The margin over Q4_0 grows with model size: at N = 8 it is 1.00 (1B), 1.14 (3B) and 1.30 (7B). The 1B model's small matrices give each of the 4 threads less work per table.

- 3B: all 151 ternary matrices repack (shapes 1024×3072, 3072×3072, 3072×9216, 9216×3072; K not a multiple of 5 is padded); the 3 not repacked are the last layer's one-row matrices at N = 1. 7B at N = 8 was noisy across sessions (116 and 139 ms).

### 1.9 Small batches: where reg-lut starts to pay (M, 4 threads, N = 2–8, 2 sessions, `results/m1/smalln_summary.json`, `smalln7_summary.json`)

reg-lut / TQ2_0 tokens/s, `llama-bench -p N` (one prompt pass, logits for the last token only):

| Model | N = 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| 1B | **0.76** | 0.99 | 1.14 | 1.36 | 1.36 | 1.71 | 1.74 |
| 7B | **0.80** | 1.08 | 1.35 | 1.64 | 1.95 | 2.21 | 2.43 |

- 2 sessions only. The 1B reg-lut cells at N = 6 and 8 spread 23–31% (1B N = 8 is 1.74 here against 1.96 in 1.4), so treat 1B N ≥ 6 as noisy.
- reg-lut works on 8-token tiles, so its cost is almost flat for N ≤ 8, while TQ2_0 grows with N. The crossover is N = 3 (7B) to 3–4 (1B). The old default `G5_MIN_N = 2` sent N = 2 to reg-lut, where it loses 20–24%; the default is now 4 (below).
- **Batched decode** (`llama-batched-bench`, 4T, 8-token prompt, 32 steps with npl parallel sequences, so each step is an N = npl batch with logits for every token, like a verify step).
  - Clean rerun (2026-11-28, 1B and 7B, N = 2–8, 2 sessions, order reversed, nothing else running; `OUT=xover scripts/m1/run_decode_diag.sh`, `results/m1/xover.json`), reg-lut forced on at every N (`G5_MIN_N=1`), rl / tq2 decode tokens/s:

    | Model | N = 2 | 3 | 4 | 5 | 6 | 7 | 8 |
    |---|---|---|---|---|---|---|---|
    | 1B | 0.80 | 0.96 | 1.10 | 1.23 | 1.32 | 1.39 | 1.51 |
    | 7B | 0.77 | 1.03 | 1.27 | 1.51 | 1.69 | 1.64 | 1.83 |

    Sessions agree within 2%, except 7B N = 7–8 (27–33%; session 1 slow for reg-lut, so the dip at N = 7 is not resolved by 2 sessions). The crossover is N\* = 3–4, the same as in `llama-bench` above.
  - The first diagnostic (`results/m1/decode_diag.json`, 7B, npl 1/2/4/8 in one process) showed reg-lut at half of stock speed at N = 2 (14.2 vs 25.7) and below stock at N = 4. A one-off `G5_PROF=1` timing (thread 0 only, wall time inside the hook; log not kept) put the extra time inside the hook: 708 / 678 / 631 µs per matmul at N = 2 / 4 / 8 in the npl 1/2/4/8 process, against 490 µs at N = 2 in a process that ran npl = 2 alone. So the slow state is in the kernel's own time on thread 0, not in work outside it. Its cause is not isolated (other threads not profiled; candidate: thread placement in the split-K path, which waits on the slowest thread). The clean rerun (19.8 tokens/s at N = 2) did not reproduce it.
  - **Dispatch:** the default `G5_MIN_N` on NEON is now 4 (was 2), so N ≤ 3 runs the stock path. Inferred from the forced-path runs, not measured with `G5_MIN_N=4` itself: in batched decode it is within 3% of the better path at every N in 2–8 (7B N = 3: stock where reg-lut is 1.025×); in `llama-bench`, 7B N = 3 gives up 8% (reg-lut 1.08×). A per-model threshold (3 for 7B) would remove that.
  - A run with an extra process using CPU (TL1 conversion) overlapping it is kept apart in `scripts/m1/raw/xover_overlapped` and not used.

### 1.10 Speculative decoding (M, Falcon3-7B target + 1B draft, 4T, greedy, 128 tokens, 3 prompts × 2 sessions, `results/m1/spec_summary.json`)

Per-step time = decode time / target steps, with steps = generated tokens − accepted drafts.

| Draft setting | tokens/s TQ2_0 / reg-lut | acceptance TQ2_0 / reg-lut | time per target step TQ2_0 / reg-lut | reg-lut gain per step |
|---|---|---|---|---|
| draft 8 (fixed) | 8.82 / 10.56 | 0.31 / 0.33 | 0.397 / 0.347 s | **1.14×** |
| draft 3 (fixed) | 14.62 / 12.63 | 0.53 / 0.51 | 0.178 / 0.203 s | **0.87×** |
| draft ≤ 8, p-min 0.75 | 19.64 / 15.18 | 0.94 / 0.89 | 0.081 / 0.104 s | **0.78×** |

- Plain 7B decode is 25.9 tokens/s for both kernels. **Every speculative setting is slower than plain decoding** (0.34–0.76×), because a 1B draft is accepted too rarely for a 7B target.
- reg-lut wins per step only when the verify batch is 9 tokens. With short drafts the verify batches are 2–4 tokens, where the hook is slower than stock in decode (1.9), for a reason not yet found. This is a finding against claim 4 of the paper plan as stated.
- Per-step time includes the 1B draft, which costs the same for both kernels. Target-only per-step gains are 1.20× (draft 8), 0.87× (draft 3) and 0.67× (p-min 0.75).
- With fixed draft lengths (8, 3) every verify batch has the same size, so per-step is a clean comparison. With p-min 0.75 the batch size varies per step and the two kernels' greedy outputs differ, so that row is confounded. On the one prompt where both kernels produce the same text the per-step gains are 1.10–1.15× (draft 8) and 0.78–0.84× (p-min 0.75).
- TQ2_0 ran first in every session with no cooldown (unbalanced order; 2 sessions).
- The two kernels produce slightly different greedy outputs, so acceptance differs and the tokens/s ratio is not a clean kernel comparison. Use the per-step figure.

- **Rerun with the `G5_MIN_N` = 4 default** (2026-11-28, tags `spec_*_ab` in `results/m1/spec_summary.json`; same protocol, plus `G5_MIN_N=2` as a same-session anchor; host load logged, load1 3–4.5). Per target step, reg-lut / TQ2_0:

  | Setting | `G5_MIN_N` = 4 | `G5_MIN_N` = 2 |
  |---|---|---|
  | draft 8 (verify batch 9) | 0.99 | 1.14 |
  | draft 3 (verify batch 4) | 0.76 | 0.84 |
  | draft ≤ 8, p-min 0.75 | 0.78 | 0.77 |

  - The threshold only reroutes 2–3-token batches, which here are the draft model re-evaluating accepted tokens. Yet with it at 4, the target's 9- and 4-token verify steps, which go through reg-lut either way, run slower. The mechanism is not found. Two models with separate 4-thread pools share the 6 P cores; draft polling off did not change the earlier result.
  - A first attempt (`raw/spec_*_m4_slowstate`) showed the same pattern and was first taken for a slow machine state; the same-session anchor shows it is the setting.
  - Every setting is still slower than plain 7B decoding for both kernels (speculative / plain 0.34–0.60), so speculative decoding is not a use case where reg-lut helps on this machine. The 1.14× per-step result at draft 8 holds only with `G5_MIN_N` = 2.
- **T-MAC with flash-attn on** (2026-11-28, `results/m1/tmacfa_summary.json`, 2 sessions): 0.99–1.05× its default (off) at 1T and 4T, N = 1 / 8 / 64, so the flash-attn difference to Q4_0 in 1.12 does not hold T-MAC back.

### 1.11 Quality (M, `results/m1/quality.json`)

WikiText-2 test perplexity, context 512, first 80 chunks, 4 threads (standard error in brackets):

| Model | TQ2_0 | reg-lut | hand SDOT | Vec-LUT | Q4_0 |
|---|---|---|---|---|---|
| 1B | 16.2922 (0.35) | 16.3065 | 16.3065 | 16.3264 | 16.4541 |
| 3B | 13.2885 (0.27) | 13.3391 | – | 13.3266 | 13.6129 |
| 7B | 11.6983 (0.23) | 11.7159 | – | 11.7118 | 11.7730 |

- **reg-lut over TQ2_0:** +0.09% (1B), +0.38% (3B), +0.15% (7B), all far inside one standard error. reg-lut and hand SDOT agree exactly.
  - Outputs are not bit-identical to TQ2_0: reg-lut quantizes activations per row (int8 absmax), TQ2_0 per Q8_K block.
  - So the claim is **no detectable degradation**, not equality.
- **Q4_0 over TQ2_0:** +1.0%, +2.4% and +0.6%. That is about one standard error on 3B and under one on 1B and 7B. Q4_0 cannot store ternary weights exactly: one sign clips to 7/8 of the scale (C).
- **HellaSwag**, first 400 validation tasks, 1B: TQ2_0 43.0%, reg-lut 44.0%, hand SDOT 44.0%, Vec-LUT 43.0%, Q4_0 42.75%. The standard error is about 2.5 points, so there is no detectable difference.
  - 3B (M, 2026-11-28): TQ2_0 51.25, reg-lut 50.50, Vec-LUT 51.00, Q4_0 49.00. 7B: TQ2_0 57.75, reg-lut 59.25, Vec-LUT 58.00, Q4_0 57.00. All within one standard error of TQ2_0 on each model; accuracy rises with size (1B 43 → 3B 51 → 7B 58). Superseded by the 1.16 rerun (51.75 / 51.25, 58.00 / 57.25); the logs at `scripts/m1/raw/quality/hs_{3b,7b}_*.log` now hold the rerun and those for these older numbers are lost.
- **bitnet.cpp I2_S on 1B** (M, 2026-11-28, `third_party/bitnet/build-i2s`, `~/bitnet_models/falcon3-1b/i2_s.gguf`, the file of the I2_S speed rows in 1.11; command in `scripts/m1/run_quality.sh`, cfg `i2s`): WikiText-2 512 × 80, 4T, 16.3062 ± 0.346 (TQ2_0 16.2922, +0.09%); HellaSwag 400 43.75%.
- **Drift from the old unit:** TQ2_0 is 16.2922 here against 16.2869 on the old unit and 16.2831 on the Orin; reg-lut is 16.3065 against 16.3285 and 16.3211. reg-lut drifts more than TQ2_0 (−0.13% against +0.03%), which points to a code or build difference from the old unit as well; not explained.
- HellaSwag uses llama.cpp's randomized task order, and the fork and upstream binaries may not draw the same 400 tasks (not verified). All differences are inside the ±4.8-point interval anyway.
  - The text is the same file (`ggml-org/ci` `wikitext-2-raw-v1.zip`, sha256 `173c87a5…`, as recorded in the README), and the re-converted `TQ2_0.gguf` and `I2_V_4.gguf` have the recorded byte sizes.
  - So the 0.05–0.14% spread between machines comes from the builds, likely floating-point summation order (C, not verified).
  - The old 8 × 256-token "llama.cpp docs" perplexity set cannot be reproduced (only a hash prefix was kept), so it is dropped.

- BitNet b1.58 2B4T (measured, M1, 2026-11-27): converted from `microsoft/bitnet-b1.58-2B-4T-bf16` (rev 2766813) with the fork converter plus `patches/vlut_bitnet2b4t.patch` (relu² FFN switch, sub-norm mapping, BPE vocab). TQ2_0 with q4_K token embedding (output tied). Preliminary, n = 8 chunks (2048 tokens), WikiText-2, c = 256, 8 chunks, 4 threads: F16 18.74 ± 1.81, TQ2_0 18.83 ± 1.82, reg-lut 18.87 ± 1.83 (reg-lut / TQ2_0 = 1.002; paired per-chunk gap ≤ 0.16). No published 2B4T perplexity at c = 256 was checked. Greedy generation with reg-lut is coherent on 3 prompts. Microsoft's I2_S GGUF gave NaN in our bitnet.cpp ARM build (it also warns of a missing pre-tokenizer); cause not isolated, so F16 is the reference. Commands and logs: `results/m1/bitnet2b4t/`. Speed runs pending (Orin, x86).
- **BitNet 2B4T on the new M1 unit** (M, 2026-11-28, `scripts/m1/bitnet2b4t.sh`, `results/m1/bitnet2b4t_summary.json`). Same model rev; files re-converted on this unit, sha256 in `scripts/m1/raw/bitnet2b4t/sha256.txt`. The patched fork passes `tests/run_tests.sh`, and Falcon3-1B reg-lut perplexity (512 × 10, 6T) is unchanged at 16.6955.
  - **Perplexity** (WikiText-2, c = 256, 8 chunks, 4T): TQ2_0 18.7716, reg-lut 18.7949 (+0.12%), Vec-LUT 18.8440, Q4_0 19.1781, I2_S 18.2620. I2_S is Microsoft's GGUF (rev a1f2f1c) in `third_party/bitnet/build-relu2` (our NEON I2_S + `patches/bitnet_i2s_2b4t_relu2.patch`), with `--override-kv tokenizer.ggml.pre=str:llama-bpe`. With the relu² patch it is finite; the old unit's NaN was with stock SiLU (inferred cause: the patch removes it; not isolated). I2_S is 2.7% below TQ2_0: different weights file (Microsoft's own quantization) and per-tensor activation quantization, not a like-for-like check.
  - **Speed** (`llama-bench -fa 0 -n 0`, 4T, median of `samples_ts` per session, median of 3 interleaved sessions with order reversed in session 2; spread ≤ 5% in every cell), tokens/s:

| | N = 8 | N = 64 | N = 512 |
|---|---|---|---|
| reg-lut | 189.1 | 276.0 | 253.1 |
| Q4_0 (upstream llama.cpp) | 155.0 | 190.8 | 170.7 |
| hand SDOT | 168.5 | 201.3 | 191.9 |
| Vec-LUT | 51.0 | 153.9 | 164.3 |
| TQ2_0 | 95.7 | 104.8 | 102.7 |
| I2_S (bitnet.cpp, our NEON port) | 46.7 | 49.5 | 47.8 |

  - reg-lut over Q4_0: 1.20 / 1.44 / 1.49× at N = 8 / 64 / 512, against the same-session reg-lut anchors (186.3 / 275.6 / 253.6) of a second 3-session run; the Q4_0 row comes from that run (TQ2_0 and reg-lut anchors within 2% of the first run). Dividing the table rows gives 1.22 / 1.45 / 1.48. Over Vec-LUT: 3.71 / 1.79 / 1.54×. Over TQ2_0: 1.98 / 2.63 / 2.46×. Over I2_S: 4.0–5.6×; on 1B, I2_S was also about 5.7× slower than reg-lut at N = 64 (1.11), so this is the speed of our NEON port on M1 (x86 I2_S not compared here).
  - **Q4_0 caveat:** the first run used the fork for Q4_0 (needed for the relu² FFN). The fork's Q4_0 is about 2× slower than upstream on the same file (98 vs 191 tok/s at p64; on 1B 189 vs about 390), cause not isolated: the fork also has an aarch64 Q4_0 dotprod repack path (`ggml-cpu-aarch64.cpp`), but its ggml is older than upstream's `repack.cpp`; the load logs do not show which path ran. Those fork Q4_0 cells (89 / 98 / 96) are kept in the JSON but are not a baseline. Upstream llama.cpp runs the file with its own BitNet graph; FFN activation choice costs little time, so the speed stands, but upstream's Q4_0 perplexity on this file was not checked. With flash attention on (upstream default), 1B Q4_0 was 10–18% faster (1.4); 2B4T was run with it off for every kernel.
  - Host load: load1 reached 11.5 at the start of reg-lut N = 512 session 1 (decaying to 4.1 over the next cells; only llama-bench was on the CPU, `ps` check); that cell is within 3% of the other sessions. The rerun had load1 1.6–3.1. Logged in `scripts/m1/raw/bitnet2b4t/events.txt`.
- **Litespark on BitNet 2B4T, new unit** (M, 2026-11-28, `scripts/m1/litespark_bench.py`, `results/m1/litespark_summary.json`): Litespark-Inference 1.0.3, its torchless NEON backend with int4 embedding (its default), same bf16 checkpoint (rev 2766813, repacked by Litespark at load), 4 threads via `OMP_NUM_THREADS=4`, wall time of `forward_prefill`, 5 reps × 3 sessions (spread ≤ 0.8%). 88.0 / 86.3 / 83.1 tokens/s at N = 8 / 64 / 512, so reg-lut (table above, `llama-bench`) is 2.15 / 3.20 / 3.05× faster. Litespark does not get faster with N: its prefill is nearly flat (old unit 86.9 / 84.7 at N = 8 / 64).
  - Litespark builds its kernel at install time and silently drops OpenMP when Homebrew `libomp` is missing. The first runs on this unit had no OpenMP (`has_omp() = False`) and ran single-threaded: 39.5 / 30.6 / 29.8 tokens/s, kept as `1T_no_openmp`. After `brew install libomp` and a reinstall, `max_threads()` follows `OMP_NUM_THREADS`.
  - Harness difference: Litespark is timed in Python around one prefill call, llama.cpp kernels by `llama-bench`; both are prompt-only forwards over the same N tokens. The embedding format differs (Litespark int4, our files q4_K/q6_K; a small share of the time).

**Zero-shot accuracy** (2026-11-29, Falcon3-1B, 4T, full validation sets via `llama-perplexity`: ARC-Easy 570, ARC-Challenge 299, PIQA 1838 as multiple choice, WinoGrande 1267; data pinned and PIQA converted by `scripts/evalrows/get_zeroshot.py`; run `scripts/evalrows/zeroshot.sh`, `results/m1/zeroshot.json`, raw logs `results/m1/raw_zeroshot/`). Accuracy %, std. error ARC-e 2.1, ARC-c 2.5, PIQA 1.1, WinoGrande 1.4 points:

| Kernel | ARC-e | ARC-c | PIQA | WinoGrande | HellaSwag 400 |
|---|---|---|---|---|---|
| TQ2_0 | 49.82 | 24.75 | 64.53 | 54.62 | 43.00 |
| reg-lut | 49.65 | 26.42 | 64.74 | 53.99 | 44.00 |
| Vec-LUT | 49.12 | 26.09 | 64.25 | 53.83 | 43.00 |
| Q4_0 (upstream, `-np 8`) | 46.67 | 22.41 | 65.13 | 53.67 | 42.75 |
| I2_S (bitnet.cpp, our NEON port) | 48.77 | 25.08 | 64.91 | 53.67 | 43.75 |

- reg-lut − TQ2_0: −0.18, +1.67, +0.22, −0.63 (HellaSwag +1.00); every gap is inside one standard error. Q4_0 is lowest on ARC (−3.2 / −2.3 against TQ2_0, about 1.5 and 1 standard errors).
- ARC-c sits at chance (25% for 4 options) for every kernel; the 1B model does not separate the kernels on it. Q4_0 PIQA moved 65.23 → 65.13 when rerun with `-np 8` (upstream needs `--parallel` ≥ 5 for ARC; batching changes numerics); the `-np 8` values are used.

### 1.12 Memory, repack, other baselines and tests (M)

- **Memory** (Falcon3-1B, 4T, 3 reps, `/usr/bin/time -l`, `results/m1/footprint.json`):

  | Kernel | Max RSS (MiB) |
  |---|---|
  | TQ2_0 | 693 |
  | Vec-LUT | 686 |
  | reg-lut | 912 (1.32× TQ2_0; the repacked copy sits beside the original) |
  | hand SDOT | 954 |

  - The one-time repack takes 1.58 s over 123 matrices.
  - **Falcon3-7B and BitNet 2B4T** (M, 2026-11-28, same method, 3 reps each, `results/m1/footprint.json` keys `falcon3-7b`, `bitnet2b4t`): max RSS TQ2_0 / reg-lut 2228 / 3481 MiB (7B) and 855 / 1254 MiB (2B4T); peak footprint 58 / 1311 MiB and 77 / 478 MiB, so the repacked copy adds 1253 MiB (7B) and 401 MiB (2B4T). Repack 9.34–9.45 s over 193 matrices (7B) and 2.89–2.91 s over 207 (2B4T): about 1.4 ns per ternary weight on all three models.
  - Max RSS includes memory-mapped model pages. Peak footprint (private memory) is the cleaner measure: TQ2_0 55 MiB against reg-lut 275 MiB, the difference being the repacked copy.
  - The file sizes are TQ2_0 668.2 MB, Vec-LUT I2_V_4 659.4 MB and Q4_0 1013.2 MB (1.52×).
- **bitnet.cpp I2_S** (our NEON port of the missing ARM path, 3 sessions, `results/m1/bitnet_summary.json`): 1T 18.6 / 23.6 / 24.0 / 24.3 and 4T 58.8 / 88.3 / 91.2 / 93.3 tokens/s at N = 1 / 8 / 16 / 64.
  - That is 0.45–0.60× TQ2_0 and about 0.22× Q4_0, so it is not a contender.
  - It is only 3–4% faster than on the old unit, unlike every other kernel. Not explained.
- **LUT baselines: bitnet.cpp TL1 and T-MAC** (M, 2026-11-28, Falcon3-1B, N = 1 / 8 / 16 / 64, 3 interleaved sessions, one process per cell, tq2 / rl / q4_0 as same-session anchors, `OUT=lut scripts/m1/run_core.sh`, `results/m1/lut_summary.json`; every cell within 3% across sessions except TL1 1T N = 64 and rl / q4_0 1T N = 1, 7–8%). tokens/s:

  | Kernel | 1T N = 1 | 8 | 16 | 64 | 4T N = 1 | 8 | 16 | 64 |
  |---|---|---|---|---|---|---|---|---|
  | TQ2_0 | 33.2 | 49.5 | 51.6 | 53.5 | 98.5 | 174 | 187 | 198 |
  | Q4_0 | 38.9 | 91.2 | 111 | 117 | 111 | 328 | 408 | 429 |
  | bitnet.cpp TL1 | 30.7 | 30.7 | 30.6 | 30.5 | 84.8 | 84.7 | 84.5 | 84.1 |
  | T-MAC | **40.9** | 72.7 | 77.2 | 80.6 | **115** | 245 | 269 | 294 |
  | reg-lut | 33.2 (stock path) | **128** | **142** | **152** | 98.4 (stock path) | **333** | 389 | **527** |

  - T-MAC is the fastest kernel measured at N = 1: 1.05× Q4_0 at 1T, 1.03× at 4T, and 1.23× / 1.16× reg-lut (which runs the stock TQ2_0 path at N = 1).
  - From N = 8, reg-lut leads T-MAC by 1.76× (1T N = 8) to 1.88× (1T N = 64), 1.36–1.79× at 4T. T-MAC grows with N (1T N = 64 / N = 1 = 1.97×), unlike on the old unit; it stays below Q4_0 at every N ≥ 8.
  - TL1 is flat in N (no N > 1 path; N single-token forwards), 0.20× (4T N = 64) to 0.79× (1T N = 1) of Q4_0.
  - T-MAC is the as-published configuration: TVM-tuned kernels for Falcon3-1B shapes at 1 thread and N = 1 (tuned on the old unit, same SKU), built here without TVM (`scripts/m1/setup_tmac.sh`), running the same TQ2_0 file as reg-lut (the new file has no separate `.scale` tensors, so the fold step is not needed). Every T-MAC log shows `ggml_tmac_init`; the logs do not list which tensors it took. Its `system_info` prints `NEON = 0`: the old fork asks macOS for `hw.optional.AdvSIMD`, which macOS 26 no longer has (`hw.optional.neon` = 1). That flag only gates the Q4_0_4_x repacked kernels, which are unused here; the other NEON paths are compile-time, so it is a reporting error, not a handicap. T-MAC ran with flash-attn off (its fork's default), Q4_0 with auto (on); turning it on for T-MAC changes it by 0.99–1.05× (1.10), so this does not hold T-MAC back. Host load1 was about 3 throughout (background macOS processes, spread evenly across configs), so the absolute 1T numbers carry that.
  - TL1 file: the old load failure was a converter bug. Our converter patch appends the 32-byte scale tail to each TL1 tensor, and the gguf writer also reserved 32 bytes per TL1 tensor in the offsets without writing them. Fixed in the writer (`patches/bitnet_tmac_m1/bitnet_llamacpp_submodule.diff`); reconverted from the HF checkpoint.
  - Perplexity (WikiText-2, ctx 512, 80 chunks, 4T): TL1 16.3094 (`-b 512 -ub 1`; it exits silently at `-ub 512`), T-MAC 16.2824, against tq2 16.2922 and rl 16.3065 (1.11). Both correct.
- **Correctness:** `tests/run_tests.sh` on this unit passes all 9 kernel variants (`G5_SHARE` 0–7 and hand SDOT), 172 cases each, 0 failures.

### 1.13 Energy per prefill token (M, 2026-11-28, Falcon3-1B, 4T, p512, 20 reps, 2 sessions, `powermetrics` cpu_power 200 ms, display asleep, `scripts/energy/run.sh`, `results/m1/energy.json`)

| Kernel | tokens/s | CPU W | mJ / token | mJ / token above idle | reg-lut / kernel |
|---|---|---|---|---|---|
| reg-lut | 514.9 | 21.8 | **42.1–42.6** | 41.4–42.4 | 1 |
| Q4_0 | 426.3 | 19.9 | 46.7 | 45.9–46.4 | 0.91 |
| Vec-LUT | 295.2 | 17.4 | 58.0–59.6 | 56.8–59.2 | 0.72 |
| TQ2_0 | 200.8 | 20.6 | 101.6–103.6 | 99.9–103.0 | 0.41 |

- Ranges are the two sessions (agree within 2%). Steady state = last 70% of the timed reps (58–165 samples per cell). Idle CPU power 0.35 / 0.11 W, so "above idle" changes little.
- reg-lut draws the most power (about 1.9 W more than Q4_0) but finishes 1.21× faster, so it uses the least energy per token: 9% less than Q4_0, 28% less than Vec-LUT.
- CPU-cluster power only (powermetrics "CPU Power" = sum of the E and P cluster rails); SoC fabric, DRAM and GPU are not included.
- Q4_0: upstream llama.cpp 56eea9e4b, flash-attn auto (on); reg-lut, Vec-LUT and TQ2_0: fork 7a813d9c, flash-attn off (each at its faster setting, 1.12).
- Idle session 1 mean 0.35 W is raised by spikes (median 0.15 W); it does not change any ratio. Run with the merged kernel (balanced split), which at 4T p512 (64 tiles / 4 threads) does the same work as before.

### 1.15 Per weight shape inside prefill (M, 2026-12-01, Falcon3-1B, N = 512, 4T, 3 interleaved sessions × 3 reps, `bench/nodetime.cpp`, `scripts/m1/run_nodetime.sh`, `results/m1/nodetime_1b.json`; not yet critic-checked)
- Tool: the stock eval callback asks for every node, so each node runs as its own graph. Instrumented total / same prefill without the callback: 1.01–1.05. The plain prefill in this tool, which includes context setup each rep, runs slower than llama-bench, for example RegLUT 1183 ms, or 433 tokens/s against 512. Use it for ratios between kernels, not absolute tokens/s.
- GOPS (median), Q,O 2048×2048 / K,V 1024×2048 / up,gate 8192×2048 / down 2048×8192: RegLUT 1169 / 967 / 1471 / 1255; Vec-LUT 755 / 602 / 896 / 844; Q4_0 (upstream, no KleidiAI) 966 / 937 / 1058 / 1020; TQ2_0 444 / 425 / 486 / 489; I2_S (bitnet.cpp) 221 / 212 / 237 / 163.
- Time over RegLUT: Vec-LUT 1.55 / 1.61 / 1.64 / 1.49; Q4_0 1.21 / 1.03 / 1.39 / 1.23; TQ2_0 2.63 / 2.28 / 3.03 / 2.56; I2_S 5.28 / 4.56 / 6.22 / 7.72. Session spread ≤ 3% for RegLUT, TQ2_0 and I2_S; up to 28% for Q4_0 and 17% for Vec-LUT. Both spreads come from session 2, so those medians are slightly pessimistic for them. Load average was 14 at the start of session 1.
- Matmul share of prefill time: RegLUT 0.71, Vec-LUT 0.80, Q4_0 0.79, TQ2_0 0.87, I2_S 0.97.

### 1.16 Zero-shot accuracy (M, 2026-12-01, CPU only, 4T, `scripts/m1/run_zeroshot.sh`, `scripts/m1/summarize_zeroshot.py`, `results/m1/zeroshot.json`; critic-checked 2026-12-01)

Fork `llama-perplexity` (`third_party/vlut/build-tools`, `GGML_METAL=OFF`, `-ngl 0`), TQ2_0 (`G5_LUT=0`) vs reg-lut (`G5_LUT=1 G5_SHARE=3`) on the same TQ2_0 files. Data: llama.cpp-format ARC files (`ikawrakow/validation-datasets-for-llama.cpp` rev 37884b8), WinoGrande (`ikawrakow/winogrande-eval-for-llama.cpp` rev 93f7fb0), PIQA dev converted by `scripts/m1/make_piqa_bin.py` (prompt "Question: …\nAnswer:"); sha256 in the JSON. Tasks: ARC-Easy 400 of 570, ARC-Challenge all 299, PIQA 400 of 1838, WinoGrande 400 of 1267, drawn by llama.cpp with `mt19937(1)`, so both kernels see the same tasks. Accuracy % ± standard error (measured):

| Model | Kernel | ARC-E | ARC-C | PIQA | WinoGrande | HellaSwag (400) |
|---|---|---|---|---|---|---|
| 1B | TQ2_0 | 49.75 ± 2.50 | 24.41 ± 2.49 | 64.75 ± 2.39 | 53.00 ± 2.50 | 43.0 (1.11) |
| 1B | reg-lut | 49.75 ± 2.50 | 26.09 ± 2.54 | 65.00 ± 2.39 | 51.25 ± 2.50 | 44.0 (1.11) |
| 3B | TQ2_0 | 53.75 ± 2.50 | 28.43 ± 2.61 | 72.25 ± 2.24 | 58.25 ± 2.47 | 51.75 ± 2.50 |
| 3B | reg-lut | 54.75 ± 2.49 | 28.09 ± 2.60 | 71.50 ± 2.26 | 57.75 ± 2.47 | 51.25 ± 2.50 |
| 7B | TQ2_0 | 59.25 ± 2.46 | 29.77 ± 2.65 | 69.00 ± 2.32 | 59.50 ± 2.46 | 58.00 ± 2.47 |
| 7B | reg-lut | 58.25 ± 2.47 | 29.10 ± 2.63 | 69.50 ± 2.31 | 59.25 ± 2.46 | 57.25 ± 2.48 |

- **reg-lut − TQ2_0** lies in [−1.75, +1.67] points on all 12 zero-shot cells, every one under one per-cell standard error (about 2.5); HellaSwag 3B / 7B gaps −0.50 / −0.75. No detectable degradation. The gaps are unpaired-SE comparisons on the same tasks, so they are conservative.
- ARC-C at 1B (24.4–26.1) is at the 25% chance level; 7B is 3.25 points below 3B on PIQA (about one SE of the difference, 3.22; unexplained).
- **Reruns of 1.11 items (logs were not in the checkout):** HellaSwag 3B/7B above (scripts/m1/run_quality.sh, `HS_ONLY=1`) differ from the 1.11 text (3B 51.25 / 50.50, 7B 57.75 / 59.25) by 0.25–2.0 points with the same binary (built 2026-11-27) and data; bitnet.cpp I2_S 1B WikiText-2 (512 × 80, 4T) gives **16.3378 ± 0.346** against 16.3062 in 1.11 (+0.19%; +0.28% over TQ2_0 16.2922). Cause not found; a different random 400-task HellaSwag draw on the earlier run is possible (not checked); both versions are inside one standard error. The 1.11 I2_S HellaSwag 43.75% has no surviving log. The 1B I2_S HellaSwag rerun was killed at 185 of 400 tasks (external SIGTERM) and is not reported.

### 1.14 Old M1 unit, not rerun (do not combine with 1.1–1.13)

These ran on the previous M1 Pro unit (2026-11-22 to 26), which was 15–20% slower and often shared with other load. They are kept only until rerun.

- **Other published baselines, Falcon3-1B tokens/s, best of sessions:**

  | Kernel | 1T N = 8 | 1T N = 64 | 4T N = 64 |
  |---|---|---|---|
  | T-MAC (per-token loop, time linear in N) | 70.9 | 78.5 | 292 |
  | bitnet.cpp TL1 | 30.1 | 30.1 | 95.4 |
  | old-unit Q4_0, for scale | 78.8 | 100.4 | 372.9 |

  TL1 has no N > 1 path and runs as N single-token forwards. Stock bitnet.cpp I2_S on ARM is a scalar fallback (2 tokens/s). Summary: `results/m1/baselines_v2.json`, `summary_v2.json`.
- **Litespark** 1.0.3 (4T): Falcon-E-1B prefill 31.0 / 30.9 / 30.6 tokens/s at N = 1 / 8 / 64 (no batching). BitNet-2B-4T: 19.3 / 86.9 / 84.7. These are different models from Falcon3-1B.
- **Energy per prefill token** (old unit; superseded by 1.13, whose file replaced the old `results/m1/energy.json`):

  | Kernel | mJ per token |
  |---|---|
  | reg-lut | 53.2–53.4 |
  | Q4_0 | 57.4–60.4 |
  | Vec-LUT | 66.3–66.6 |
  | TQ2_0 | 121.9 |

  CPU power only; DRAM is not covered.
- **BitNet b1.58 2B4T** was not converted: its GGUF uses the non-standard I2_S type, and the fork's converter does not handle its architecture.
- **Superseded old-unit files**, kept for history but not used: `results/m1/evalrows.json`, `rebuild_fp16.json`, `neonshare_summary.json`, `models.json`, `summary.json`, `summary_table.txt`.

## 2. Intel i7-1265U (x86, AVX2 + AVX-VNNI), Ubuntu under WSL2, 2 threads

### 2.1 Without sharing (run v3, M)

| | N = 8 | 16 | 32 | 64 |
|---|---|---|---|---|
| best hand VNNI | 63.2 | 104.1 | 198.8 | 417.7 |
| best reg-lut | 72.2 | 111.9 | 233.0 | 517.5 |
| bitnet.cpp I2_S | 78.5 | 140.7 | 292.5 | 557.0 |
| Vec-LUT I2_V_4 | 184.5 | 201.3 | 257.0 | 510.6 |
| T-MAC | 101.2 | 213.7 | 470.4 | 979.2 |
| TQ2_0 | 94.5 | 187.1 | 407.5 | 877.9 |

- The table tile must fit the 48 KB L1. The M1 setting (GT = 24) is the worst one on x86. The best is GT = 10 at W = 8 and GT = 5–6 at W = 16.
- The same config drifts up to 25% between sessions under WSL2.

### 2.2 With shared quantization and table build (`G5_SHARE=3`, run v5, M)

**Superseded by 2.6.** Run v5 gave best published baseline / best shared reg-lut, N = 1 / 8 / 16 / 32 / 64: 0.93 / 1.23 / 1.44 / 1.56 / 1.76. The 1.76 came from one slow Vec-LUT session (605 ms). It does not reproduce under the controlled protocol in 2.6. At N = 1 reg-lut is not used (stock path).

Run v6 (5 reps, min, ms):

| N | 1 | 8 | 16 | 32 | 64 |
|---|---|---|---|---|---|
| T-MAC | 27.7 | 112.0 | 241.5 | 528.3 | 1105.1 |
| best shared reg-lut | 35.3 | 71.2 | 94.7 | 181.5 | 312.3 |

Hand VNNI / shared reg-lut in v6: 1.00 / 0.80 / 1.12 / 1.00 / 1.18. VNNI still wins at N = 8, and the margin is inside session noise elsewhere. The N = 64 minimum rests on one fast rep: the median is 506 ms.

- Perplexity on wiki.test is 18.5001 for every `G5_SHARE` setting. Sharing is bit-exact.
- T-MAC's tuned config (kcfg) was verified as loaded. It is tuned for 1 thread and N = 1, and T-MAC's llama.cpp integration loops over tokens, so it is the as-published baseline but not the strongest possible LUT method at N > 1.

### 2.3 Forward-pass breakdown, 2T (M)

The ternary kernel is 63% of the forward, the LM head (Q6_K) about 17%, and activation quantization 7.5% before sharing.

### 2.4 Probes (M)

- An L1 random lookup plus vector add (256-bit) runs at **about 1.0 per cycle**, not the 3 per cycle the port count suggests. It is 1.24 per cycle without the index stream. The rate is flat from 4 KB to 32 KB.
- The sustained 2-thread clock is 3.93 GHz (assumed 4.4 before).
- Threads were unpinned on a 2 P-core + 8 E-core part, so the core type is not controlled. 1.0 per cycle is also what an E-core gives for 256-bit loads.

### 2.5 Integrated GPU (one line in the paper's Discussion, M)

The Iris Xe iGPU runs stock llama.cpp OpenCL on Q4_0; there is no ternary GPU path. Against shared reg-lut at 2T, the iGPU takes 0.86× the time cold and 0.65–0.67× sustained at N = 64–128, and 1.2–2.6× longer at N ≤ 32. Stock kernels run at about 20% of fp32 peak (C).

### 2.6 Controlled core run (M, 2026-11-25; checked by a separate agent from the raw files)

Setup:
- Falcon3-1B, llama-bench prompt-only runs, unpinned, WSL2. Windows idle, no Docker.
- One process per (config, N) cell, with a 20 s cooldown before each. 6 interleaved sessions; config order is reversed in even sessions.
- Reps: 20 for N ≤ 16, 10 for N = 32–64, 3 for N = 512.
- Script `scripts/x86/run_core.sh`, summary `scripts/x86/summarize_core.py` → `results/x86/core_summary.json`.
- Host power and clock were logged on the Windows side (`scripts/x86/host_monitor.ps1`).
- Builds:
  - reg-lut and Vec-LUT: fork 7a813d9c (`G5_SHARE=3`). W8 is GT10; W16 is GT5.
  - bitnet.cpp I2_S: 390c30775, clang.
  - T-MAC: eb07ecf0, clang, tuned for 1 thread and N = 1.
  - Q4_0: llama.cpp 56eea9e4b, `GGML_NATIVE=ON`.
- Each cell is the median over reps, then the median over sessions.
- Ratios are per session, then the median over sessions, with [min, max] in brackets.

2 threads, tok/s:

| N | TQ2_0 | reg-lut W8 | reg-lut W16 | Vec-LUT | I2_S | T-MAC | Q4_0 | best reg-lut / best published |
|---|---|---|---|---|---|---|---|---|
| 1 | 33.8 | 34.8 | 35.1 | 8.9 | 36.5 | 36.3 | 23.7 | 0.97 [0.88, 0.98] |
| 8 | 88.0 | 135.0 | 111.9 | 62.1 | 128.8 | 80.8 | 73.2 | 1.06 [1.01, 1.54] |
| 16 | 97.3 | 163.3 | 203.5 | 109.3 | 147.4 | 86.6 | 91.1 | 1.38 [1.32, 1.90] |
| 32 | 105.0 | 174.9 | 222.5 | 168.1 | 149.5 | 90.0 | 101.2 | 1.32 [1.16, 1.40] |
| 64 | 106.2 | 175.7 | 193.5 | 171.7 | 155.4 | 84.1 | 102.7 | 1.15 [1.05, 1.33] |
| 512 | 86.6 | 154.9 | 172.9 | 156.8 | 135.7 | 63.9 | 74.9 | 1.12 [1.03, 1.63] |

1 thread: best reg-lut / best published is 0.92 / 1.09 / 1.38 / 1.22 / 1.13 / 1.01 at N = 1 / 8 / 16 / 32 / 64 / 512. At N = 64 the range is [0.94, 1.16].

- The best published kernel is I2_S at N ≤ 16 and Vec-LUT at N ≥ 32.
- At 2T, best reg-lut / Q4_0 is 1.87–2.39 for N = 8–512.
- Best reg-lut / Vec-LUT at N = 64 is 1.15.
- Noise:
  - In session 1, I2_S ran at about half speed in some cells with normal power, which looks like a cold start.
  - In session 4 at 2T N = 512, the CPU was power-limited (13–15 W, clock 158–171% vs 214%).
  - Package power over the run was 11–18.5 W.
  - Medians are robust to these outliers. **Inconclusive:** 2T N = 8 and N = 512, and 1T N = 64.
- Fairness caveats (from the checking agent):
  - Q4_0 and I2_S ran with flash-attn auto; the others ran with it off.
  - Whether Q4_0's repack path is active was not checked.
  - T-MAC is tuned only for N = 1, so cite T-MAC only at N = 1.

### 2.7 Fairness rerun: flash-attn off, Q4_0 repack check (M, 2026-11-26; checked by a separate agent)

Setup:
- Same protocol as 2.6, but 3 sessions, 2T, N = 8 / 64 / 512.
- bitnet.cpp I2_S and Q4_0 ran with `-fa off`; every JSON confirms flash_attn = 0. reg-lut and Vec-LUT were rerun as anchors.
- Q4_0 also ran with `--repack 0`.
- `FA=off` option in `scripts/x86/run_core.sh`; `scripts/x86/summarize_fair.py` → `results/x86/fair_summary.json`.

| N | 8 | 64 | 512 |
|---|---|---|---|
| best reg-lut / best published | 1.15 [1.13, 1.17] | 1.19 [1.17, 1.30] | 1.10 [1.03, 1.11] |
| best reg-lut / Q4_0 | 2.21 [2.05, 2.26] | 2.96 [2.50, 3.50] | 1.88 [1.82, 1.95] |
| Q4_0 repack off / on | 0.76 | 0.50 | 0.63 |

- The Q4_0 repack path is active.
- The lead over the best published kernel matches 2.6.
- Noise:
  - Q4_0 at N = 64 is noisy. Session 1 was throttled (12 W, 130% clock), and that is where the 3.50 comes from.
  - Every N = 512 cell ran power-limited (about 12 W, 140%), so absolute speeds at N = 512 are not comparable with 2.6.
- Flash-attn:
  - This run has no auto arm, so it cannot isolate flash-attn.
  - At N = 8 and 64 the reg-lut anchors match 2.6 at equal power, while I2_S and Q4_0 are 12–18% slower with flash-attn off.
  - So the auto setting in 2.6 did not handicap the baselines; if anything it helped them. This is indirect, and N = 1 was not tested.

### 2.8 x86 paper column (M unless marked, 2026-11-27; checked by a separate agent from the raw files)

Common conditions: i7-1265U under WSL2, 2 threads unpinned, `llama-bench -fa off -r 3`, median of `samples_ts` per session, median of 3 interleaved sessions (spec: 2). Kernel settings tuned on Falcon3-1B, not re-tuned: rl8 = `G5_W=8 G5_GT=10 G5_SHARE=3`, rl16 = `G5_W=16 G5_GT=5`. Jobs ran under `scripts/x86/guard.sh` (systemd scope, MemoryHigh 7G for timing); no timed cell overlaps a guard pause. Binaries (vlut fork build-tools, bitnet.cpp, T-MAC) were rebuilt after the Falcon timings with the same sources and flags, after moving bitnet.cpp and T-MAC into `third_party/`; a Falcon spot-check is open (TODO).

- **Table 6, N = 16 (C, whole forward pass, from `core_summary.json` `t2|N16`):** GOPS = 2 × 1.1325e9 × tok/s. TQ2_0 220, I2_S 334 (187 in a cold first session), T-MAC 196, Vec-LUT 248, reg-lut rl16 461 (2.1× TQ2_0), rl8 370.
- **Table 7, p512 tok/s** (`m3b.json`, `m7b.json`, `bitnet2b4t.json`):

| | reg-lut (best) | Vec-LUT | I2_S | Q4_0 | TQ2_0 | reg-lut / Vec-LUT, sessions |
|---|---|---|---|---|---|---|
| Falcon3-3B | 66.0 (rl16) | 56.7 | 44.1 | 29.3 | 34.0 | 1.20 (1.09, 1.20, 1.20) |
| Falcon3-7B | 20.5 | 22.5 | 17.1 | 10.5 | 11.9 | 0.91 (0.91, 0.91, 0.96) |
| BitNet 2B4T | 56.9 (rl8; rl16 50.0) | 58.6 | 46.8 | 23.6 | 36.1 | 0.97 |

  2B4T sessions: TQ2_0 30.6 / 36.1 / 36.3 (s1 cold), rl8 55.1 / 57.4 / 56.9, rl16 50.0 / 50.3 / 48.1, Vec-LUT 58.4 / 59.1 / 58.6, I2_S 46.7 / 48.2 / 46.8, Q4_0 23.8 / 23.6 / 23.6. 2B4T: I2_S from Microsoft's GGUF (rev a1f2f1c) in `third_party/bitnet/build-relu2` (`patches/bitnet_i2s_2b4t_relu2.patch`, flags identical to `build/`) with `--override-kv tokenizer.ggml.pre=str:llama-bpe`; TQ2_0, Q4_0, I2_V_4 converted with `patches/vlut_bitnet2b4t.patch` from rev 2766813, token_embd q6_K in all three. Hashes `bitnet2b4t_sha256.txt`. On 7B and 2B4T reg-lut is slower than Vec-LUT at 1B-tuned settings; the cause is untested.
- **Table 8, speculative decoding** (`spec.json`): Falcon3-7B + 1B draft, 128 tokens, 3 prompts. Plain 7.32 (TQ2_0) / 7.46 (reg-lut rl8); draft 3: TQ2_0 4.53 (acceptance 47%), reg-lut 4.41 (49%); speculative / plain 0.62. At p-min 0.75 reg-lut / TQ2_0 is 0.87, from speed, not acceptance (0.932 vs 0.939). Output text differs between kernels (logits not bit-exact).
- **Table 10, energy** (`energy.json`): Falcon3-1B p512, Windows package-power counter (no RAPL in WSL2), gross, idle 4.81 W not subtracted. mJ/token: Q4_0 191, TQ2_0 177, Vec-LUT 111, rl16 100, rl8 114. Every kernel ran at about 12.4 W (power limit), so energy ≈ 1/speed. The first 8 s of power are dropped but speed uses all reps; biases fast kernels slightly low.
- **VNNI probe** (`vnni.txt`): 2.04 256-bit `vpdpbusd` per cycle per core.
- **Perplexity, WikiText-2:** Falcon3-1B 512 × 80: TQ2_0 16.2961, reg-lut 16.3220 (+0.16%); Falcon3-7B 11.6917 vs 11.6886 (−0.03%). 2B4T c = 256, 8 chunks: TQ2_0 18.77, reg-lut 18.72, Vec-LUT 18.76, Q4_0 19.20, I2_S 18.25. 1B Q4_0 was requantized from TQ2_0.
- **Memory (Table 12):** peak RSS rise with reg-lut: 1B +0.216 GB, repack 1.8 s (123 tensors); 7B 2.33 → 3.63 GB (+1.30 GB), repack about 10.5 s (193 tensors).
- Scripts: `scripts/x86/{run_core.sh,spec.sh,energy.sh,ppl.sh,bitnet2b4t.sh,summarize_extra.py,draft_cells.py}` → `results/x86/draft_cells.json`.

## 3. Throughput model, x86 instance (C)

Prediction error = predicted ratio (hand VNNI / reg-lut) ÷ measured ratio − 1.

| Data | N = 8 | 16 | 32 | 64 | max |error| |
|---|---|---|---|---|---|
| v6 min | −1% | −3% | +10% | −6% | 10% |
| pooled min (8 reps) | −2% | −3% | +10% | −6% | 10% |
| pooled median | −16% | −3% | −1% | +14% | 16% |

- The **null model** (ratio = 1) scores a 14% max error on v6 medians (a tie with the model) and 12% on the pooled median (better than the model). **On x86 the model does not beat the null.** The measured ratios are all near 1, so they cannot discriminate between the two.
- The cells where the model predicts something other than about 1 are all misses:
  - Vec-LUT vs reg-lut: wrong sign at N ≥ 32 (predicted 0.90, measured 1.30).
  - W = 16 advantage over W = 8: over-predicted by 15–40%.
  - T-MAC: predicted 1.6–3.7× too fast. The model cannot express T-MAC's per-token kernel cost.
- The ARM instance (section 1.2) has the same limit: with probe rates only it does not beat the null on the SDOT build, and the fitted version is not held-out.
- Conclusion: the theory needs held-out devices where the advantage ratio is far from 1 (an ARM chip without SDOT, Jetson Nano, Orin). See TODO.

### 2.10 x86 checks before writing (2026-11-29)

- **Spot-check after the fork rebuild** (M, 1 session, Falcon3-1B, 2T, `run_core.sh` OUT=spot; ratio to the `core_summary.json` median, N = 16 / 512): tq2 0.94 / 0.82, rl8 0.96 / 0.74, rl16 0.95 / 1.01, vlut4 0.95 / 0.98, q4_0 0.88 / 0.94, i2s 0.45 / 0.86, tmac 0.52 / 0.97. The largest drops are in bitnet.cpp and T-MAC, whose binaries were not rebuilt, with reps drifting within a process; the fork kernels sit at 0.94–0.96 at N = 16. Read as host state on this run, not a rebuild regression; one session cannot resolve a 5% shift.
- **`core_summary.json` re-derivation:** 24 raw files (session 1, 2T, N = 1–32, all kernels) are missing locally (git-ignored raw folder, likely lost in the 2026-11-28 storage cleanup). Rebuilt from the other 5 sessions, medians move by at most 3.1% (2T N = 32 tq2 105.0 → 101.8). The committed summary (6 sessions) is kept; the paper's x86 1B cells can no longer be re-derived bit for bit from local raw files.
- **Embedding types** (header read): I2_S, TQ2_0 and I2_V_4 Falcon3-1B files all store `token_embd` as Q4_K and `output` as Q6_K; the Q4_0 file stores `token_embd` as Q4_0. The ternary kernels see the same non-ternary tensors.
- **Read bandwidth** (M, `bench/stream_mt.cpp`, 512 MB, best of 7, 3 sessions, `results/x86/stream.json`): 1T 14.6 GB/s (14.5–16.4), 2T 20.45 GB/s (20.07–20.48), 30% of the 68 GB/s LPDDR4x theoretical under WSL2.

### 2.11 x86 row chunking as default, small-N threshold, headline reruns (M, 2026-11-29; critic-checked, fixes below applied)

All 2T under WSL2, fork `third_party/vlut` with `src/reglut_x86.cpp` at this commit; rl16c = `G5_W=16 G5_GT=5 G5_SHARE=3 G5_RC=2048`.
- **7B confirmation, 5 sessions** (`results/x86/nodeprof.json` key `lc7b`; p512, r 3, 45 s cool-down, order reversed every other session): median tok/s per session rl16c 23.10 / 24.38 / 23.24 / 22.80 / 23.28, vlut4 22.26 / 22.20 / 23.53 / 22.86 / 22.84, rl16s 20.59 / 20.05 / 20.98 / 21.38 / 20.46. rl16c / vlut4 1.02 [0.99, 1.10]; rl16c / rl16s 1.12 [1.07, 1.22]. Passes the 0.97× stop rule: rl16c is the W = 16 setting for x86 headline cells.
- **Small-N crossover** (`scripts/x86/xover.sh`, `results/x86/xover.json`; reg-lut forced on with `G5_MIN_N=1`, best of rl8 / rl16 (shared) over stock TQ2_0, median of 2 sessions). Prefill (llama-bench -p N, r 5), N = 2–8: 1B 0.76 / 0.87 / 0.95 / 1.14 / 1.26 / 1.42 / 1.57; 7B 0.47 / 0.63 / 0.79 / 0.87 / 1.17 / 1.33 / 1.18 (7B session 2: stock TQ2_0 ran faster, 16.6 vs 10.4 tok/s at N = 6, not reg-lut slower; session 1 alone gives 0.94 / 1.11 / 0.99 at N = 6 / 7 / 8, so the 7B prefill N\* is inconclusive within N ≤ 8; the 1B decode ratios are not monotone). Batched decode (llama-batched-bench npp 8, ntg 32, S_TG): 1B 0.76 / 0.96 / 0.94 / 0.90 / 1.12 / 1.32 / 1.41; 7B 0.46 / 0.71 / 0.87 / 1.06 / 1.16 / 1.37 / 1.52. N\* = 5 (1B prefill, 7B decode) and 6 (7B prefill, 1B decode), above M1's 3–4. **Default `G5_MIN_N` set 2 → 6** in `src/reglut_x86.cpp`; at N = 5 either choice gives up 6–14%, and 6 keeps the stock path. Inferred from forced-path runs; the headline reruns below (N = 512) do not exercise the threshold. The x86 speculative-decoding cell (Table 8, draft 3, verify N = 4) was measured at threshold 2. **Timed at the new default** (`results/x86/xover.json` key `at_default`, Falcon3-1B, r 10, 2 sessions): rl8 / tq2 N = 4 0.92 / 1.00, N = 5 0.99 / 1.00 (stock path on both sides), N = 6 1.30 / 1.33, N = 8 1.51 / 1.58.
- **Headline reruns with rl16c and the new default** (3 interleaved sessions, value per session = median of samples_ts, ratios per session then median [min, max]; best reg-lut = best rl* config per session):
  - Falcon3-7B p512 (`results/x86/m7b_rc.json`): tq2 12.35, rl8 21.37, rl16c 24.23, vlut4 23.68, i2s 18.19, q4_0 11.08 tok/s; best reg-lut / vlut4 1.02 [0.95, 1.15] (was 0.91× with rl16 unchunked, 2.8).
  - Falcon3-3B p512 (`results/x86/m3b_rc.json`): tq2 36.83, rl8 54.28, rl16c 65.36, vlut4 60.90, i2s 48.96, q4_0 30.02; best / vlut4 1.10 [1.07, 1.10] (was 1.20×: rl16c 65.4 matches the earlier rl16 66.0, tq2 +8% and i2s +11% too, so this is run-wide drift, not Vec-LUT alone).
  - BitNet 2B4T p512 (`results/x86/bitnet2b4t_rc.json`, `scripts/x86/summarize_bitnet2b4t.py`): tq2 37.77, rl8 59.27, rl16c 64.07, vlut4 63.89, i2s 50.27, q4_0 27.48; best / vlut4 1.01 [0.94, 1.02] (was 0.97×; the earlier rl16 there had no sharing). Perplexity rl16c 18.7175 (c 256, 8 chunks), identical to rl8 and rl16.
  - Energy, Falcon3-1B p512 (`results/x86/energy_rc.json`, 20 reps per process): J/token q4_0 0.190, tq2 0.178, vlut4 0.111, rl8 0.111, rl16 0.103, rl16c 0.102; rl16c / vlut4 0.93 [0.91, 0.98]. Package power 12.2–12.7 W for every kernel, idle 3.7 W.
- **Figure 14, x86** (`scripts/x86/fig14.sh` + `fig14.py`, `results/x86/fig14.json`; fork with `patches/vlut_nodeprof.patch`, Falcon3-1B, llama-bench -p 8 -r 20, last graph, thread-0 wall time per node incl. barrier, median of 3 alternating runs, rl8): without sharing 70.3 ms (116.7 tok/s), ternary GEMM 79.8%, LM head 16.2%, attention 1.5%, other 1.4%; with sharing 61.6 ms (128.7 tok/s), 78.3 / 18.5 / 1.8 / 1.6%. Diagnostic split, not a speed claim.
- Flash attention: i2s and q4_0 in the 3B and 7B reruns ran at llama-bench default (auto, `flash_attn` -1); every other cell had it off (2.7: auto does not slow them). Figure 14 shares are medians per category, so they sum to 98.9% / 100.2%; run totals spread about 20%. The at-default check (rl8 / tq2 per session, N = 4 0.92 / 1.00, N = 5 0.99 / 1.00, N = 6 1.30 / 1.33, N = 8 1.51 / 1.58) has about 8% noise, so it shows no loss above 6 and is inconclusive at 4–5.
- Old summaries (`m3b.json`, `m7b.json`, `bitnet2b4t.json`, `energy.json`) are kept as the 2.8 record; the draft's x86 Table 7 and Table 10 cells now come from the `_rc` files via `scripts/x86/draft_cells.py`.

## 5. Jetson Orin Nano 8 GB (6 × Cortex-A78AE, SDOT, no i8mm), Ubuntu 22.04, CPU only

Setup: JetPack 6.2 (L4T R36.4.3), gcc 11.4, fork built with `-mcpu=cortex-a78ae+dotprod+noi8mm` (`GGML_NATIVE=ON`), 15 W mode, `jetson_clocks` (all cores at 1.51 GHz). Model files converted on the board from the pinned revision (unpack, then fork converters); sizes identical to the M1 files. Q4_0 from upstream llama.cpp `56eea9e4b` (KleidiAI off, repack on at build time). Every number below was re-derived from the raw outputs by a separate agent (2026-11-24). Summaries: `results/orin/`.

### 2.9 x86 7B loss to Vec-LUT: where the time goes (M, diagnostic, 2026-11-28, `results/x86/nodeprof.json`; not yet critic-checked)
- Per-node wall time (fork opt-in `G5_NODEPROF`, thread 0 incl. barrier, one run, last graph), 7B p512 2T, reg-lut rl16 / Vec-LUT time: ffn_down + Q/K/V 1.88, ffn_up + gate 1.28, attention output 1.35, total 1.38. 3B: 1.45 / 1.29 / total 1.25. The loss is in every matmul, not only the largest accumulator (L2 hypothesis not supported).
- Activation quantization share of reg-lut matmul time (`G5_QPROF`, one run): unshared rl16 21% overall, 37% in ffn_down (K = 23040), 44% in K/V; shared rl8 6%. The x86 rl16 cells in 2.8 ran without `G5_SHARE`.
- With sharing (rl16s = `G5_W=16 G5_GT=5 G5_SHARE=3`), 7B p512 2T, 2 interleaved sessions, median tokens/s: rl16s 19.52 / 20.63, Vec-LUT 22.53 / 23.01, rl16 19.15 / 18.63, rl8 20.06 / 20.41. rl16s / Vec-LUT 0.87–0.90. Sharing gives 2–11%; the rest is the core lookup kernel, about 1.1–1.15× slower than Vec-LUT at 7B shapes on AVX2.
- Standalone kernel bench (`bench/kernel_bench_x86.cpp`, rl16 shared, N = 512): ns per lookup at 2T 0.92 on 7B ffn_up vs 0.61–0.65 on 3B ffn_up; cost grows with M because the token-split path sweeps an M × 64 B accumulator (1.47 MB at 7B, above the 1.25 MB L2). New opt-in `G5_RC` (row chunk) keeps it in L2; unit tests bit-exact with `G5_RC` 16 and 48.
- End to end, 7B p512 2T, 2 sessions: rl16 with `G5_SHARE=3 G5_RC=2048` 22.13 / 22.35 tokens/s vs Vec-LUT 21.98 / 22.02 (1.01×, a tie); unchunked rl16s 22.81 / 20.26 in the same run (gain from chunking inconclusive). rl8 with `G5_RC=2048` 18.13 / 17.87 (worse; do not chunk W = 8).
- Confirmation (3 sessions, order reversed every other session, 45 s cool-down): rl16c 22.48 / 19.77 / 21.42, rl16s 16.45 / 21.93 / 20.76, Vec-LUT 22.43 / 22.32 / 22.24. rl16c / Vec-LUT 0.89–1.00. Inconclusive: reg-lut sessions spread 14–33%, Vec-LUT 1%. The tie above is not confirmed, and the chunking gain is not resolved.
- Vec-LUT-style row split for large M (opt-in `G5_RSB=1048576`: row split when M × W × 4 > 1 MB, i.e. 7B ffn_up/gate; bit-exact in unit tests). Measured, 3 sessions as above: rl16x 19.78 / 23.60 / 21.30, rl16c 22.77 / 24.27 / 23.93, Vec-LUT 23.06 / 22.72 / 23.40 tok/s. rl16x / Vec-LUT 0.86–1.04, spread 19%; rl16c / Vec-LUT 0.99–1.07, spread 7%. The row split wins in the standalone kernel bench (7B ffn_up 130–138 vs 175–200 ms token split, 2T) but loses end to end; chunking is the better fix. In this run rl16c / Vec-LUT is 0.99 / 1.07 / 1.02, but 0.89–1.00 in the previous confirmation, and every config, Vec-LUT included, ran faster in this run: across runs rl16c vs Vec-LUT is mixed, inconclusive. Critic-checked: medians, ratios and spreads in 2.9 recomputed and confirmed from raw JSON. Kernel-bench numbers have no committed raw output (diagnostic only, not for the paper). "Core kernel about 1.1–1.15x slower" is an inference, not a measurement. Run timestamps are UTC (sw7b ran 2026-11-29 UTC). Perplexity (measured, WikiText-2, c 256, 8 chunks, 2T): rl16 and rl16c both 12.7465 ± 1.18751, all chunk values identical (bit-exact).
- 3B recheck without the profiler (rl16 vs Vec-LUT, 2 sessions): within-run reps swing 68 → 47 tokens/s and the sessions disagree on the winner. Inconclusive; the 2.8 3B lead is not re-confirmed.

### 5.1 Probes (M, 1 thread pinned to core 3, 3 sessions, agree within 0.5%)

Clock 1.51 GHz. SDOT 2.0 per cycle (4–16 accumulators): two vector pipes, half the M1. Index-driven L1 lookup 0.91 per cycle (median over 8–61 KB; not flat: 0.65 at 4 KB rising to 0.94 at 61 KB); 1.14 without the index stream. `smlal`+`smlal2` pair 0.49 per cycle (0.50 without flush), so only one pipe takes widening multiply-adds (M1: 1.73). `tbl1`/`tbl2` 0.5, `tbl4` 0.33 per cycle. 1-thread DRAM read 9.3 GB/s (M1: 54). Files: `results/orin/probe/`.

### 5.2 Held-out two-build test (M; C for the model)

Dot / LUT time, best dot kernel against best g = 5 LUT kernel per cell, median of 3 sessions × 11 reps, all cells bit-exact (single sessions spread wider: SDOT 1.19–1.44, no-SDOT 4.36–4.96). Summary `results/orin/twobuild_N_summary.json`.

| Build | 4096×4096 | 14336×4096 | 4096×14336 |
|---|---|---|---|
| SDOT | 1.40–1.44 | 1.27–1.35 | 1.33–1.37 |
| no SDOT | 4.87–4.91 | 4.58–4.96 | 4.57–4.70 |

Model error over N = 16, 64 (`model/throughput_model_arm.py orin`, `results/orin/arm_model.json`), predictions written before the run (`PREDICTIONS.md`):

| Model | SDOT max / median | no-SDOT max / median |
|---|---|---|
| A: Orin probe rates only (C) | 30% / 26% (predicts 1.01–1.03) | 54% / 53% (predicts 2.26–2.31) |
| C: A × kernel efficiencies fitted on the M1 (C; new-unit fit, `results/m1/arm_model.json`) | 15% / 10% | 46% / 45% |
| C as pre-registered (old M1 unit's fit, written before the Orin run) | 17% / 12% | 47% / 46% |
| Null (ratio = 1) | 31% / 27% | 80% / 79% |
| A2, **post hoc**: no-SDOT priced from the measured `smlal` pair rate (C) | 30% | 5% / 3% |

- **The held-out test fails the pass bar.** A ties the null on the SDOT build and beats it on the no-SDOT build (54% vs 80%), but is nowhere near 2× better on either. C, the cross-device transfer of the M1 efficiencies, beats A.
- Failed assumption: widening multiply-adds issue on every vector pipe. The Orin's own pair probe (0.49 per cycle) shows one pipe. A2 uses that probe and gets the no-SDOT build within 5%; it was added after seeing the result, so it needs a new held-out device.
- The SDOT dot kernel runs at 0.72–0.78 of its modelled time, as on the M1 (0.71–0.78): a stable dot-kernel inefficiency the model does not contain.
- **Kernel mismatch (critic):** the model prices the M1's best LUT tile `lut5_R16_G24`, but on the Orin the fastest LUT kernel is `lut5_R16_G16` in every cell; G24 is 1.18–1.34× slower there. Measured G16 time is 0.94–1.01 of the modelled G24 time, so G24 itself runs at about 1.1–1.35× its modelled time. The model's GT term does not predict this.
- The no-SDOT dot kernel picked is `R4_NT4` in 7 of 9 cells (within 4% of the modelled `R2_NT8`).

### 5.3 End to end, Falcon3-1B (M, `llama-bench -n 0 -r 3`, 3 sessions interleaved, best over sessions)

Tokens per second. Summary `results/orin/e2e.json`.

| Threads, N | TQ2_0 | Q4_0 | Vec-LUT I2_V_4 | hand SDOT | reg-lut (shared) |
|---|---|---|---|---|---|
| 1, 8 | 10.3 | 18.3 | 9.2 | 22.2 | 24.7 |
| 1, 64 | 11.4 | 23.7 | 30.3 | 26.8 | 32.9 |
| 1, 512 | 11.2 | 22.9 | 28.6 | 25.8 | **30.7** |
| 6, 8 | 58.4 | 95.2 | 44.8 | 99.9 | 104.6 |
| 6, 16 | 62.7 | 124.9 | 80.7 | 110.7 | 121.7 |
| 6, 64 | 66.5 | 129.3 | **144.0** | 124.3 | 127.1 |
| 6, 512 | 65.3 | 129.8 | 144.7 | 120.5 | **165.3** |

- p512: reg-lut is 2.76× / 2.53× TQ2_0, 1.34× / 1.27× Q4_0 and 1.08× / 1.14× Vec-LUT at 1 / 6 threads (C).
- **At 6 threads, N = 16–64, reg-lut is not the fastest**: it trails Vec-LUT at N = 64 (127 vs 144, real in all three sessions) and ties Q4_0. The 1-thread curve has no such drop, which points to work partitioning at small N across 6 threads (8-token tiles); cause not established.
- reg-lut beats the hand SDOT kernel from N = 8 (1.11× at 1T, 1.05× at 6T), so the measured crossover against the dot kernel is N\* ≤ 8. N = 2 and 4 were not run.
- Session spread: within 1% at p512; larger at small N (Q4_0 6T N = 8 15%, reg-lut 6T N = 16 4%). Only 3 reps per point.
- GOPS (C, as in 1.7), 6 threads, p512: reg-lut 374, Vec-LUT 328, Q4_0-equivalent 294, TQ2_0 148.

### 5.4 Perplexity (M, WikiText-2, context 512, 80 chunks, 6 threads)

TQ2_0 16.2831 ± 0.35, reg-lut 16.3211 (+0.23%), hand SDOT 16.3211 (identical to reg-lut), Vec-LUT 16.3347, Q4_0 16.4512 (+1.0%). TQ2_0 and reg-lut are within 0.03% of the M1 values (16.2869, 16.3285). Summary `results/orin/ppl.json`.

### 5.5 Energy per prefill token (M, 6 threads, p512, `tegrastats` 200 ms, steady state = last 70% of 20 reps, 2 sessions)

| Kernel | tokens/s | VDD_IN (W) | CPU+GPU rail (W) | mJ/token, board | mJ/token, board above idle | mJ/token, CPU rail |
|---|---|---|---|---|---|---|
| reg-lut | 161.6 | 9.50 | 4.88 | **58.8** | 28.4 | 30.2 |
| Q4_0 | 128.7 | 8.15 | 3.72 | 63.3 | **25.2** | **28.9** |
| Vec-LUT | 143.8 | 9.13 | 4.47 | 63.5 | 29.4 | 31.1 |
| TQ2_0 | 65.1 | 8.25 | 3.93 | 126.7 | 51.2 | 60.4 |

- Idle board power 4.9 W (CPU rail 0.96 W). Whole-board energy favours reg-lut (0.93× Q4_0, 0.93× Vec-LUT, 0.46× TQ2_0) **only because of that idle floor**. Above idle, or on the CPU rail alone, Q4_0 uses 4–13% less energy than reg-lut: reg-lut draws 1.35 W more for a 1.26× speed-up. reg-lut is still below Vec-LUT and TQ2_0 on every measure. **Superseded:** this run used the GT24 (M1) tile; the GT16 re-run in 5.11 (`energy_gt16.json`) removes the Q4_0 lead above idle (tie) and on the CPU rail. Neither run uses the balanced or hybrid token split (5.17).
- `VDD_CPU_GPU_CV` is one rail for CPU, GPU and CV engines; the GPU is idle in these CPU-only runs. DRAM is not on a separate rail. Summary `results/orin/energy.json`.

### 5.6 End to end, full grid, Falcon3-1B (M, `llama-bench -n 0 -r 3`, N = 1–512, 1/2/4/6 threads, 2 sessions interleaved, best over sessions, 2026-11-25)

`reg-lut` here is the **GT16 build** (`-DREGLUT_GT=16`, the largest table tile that fits the Orin's 64 KB L1) with sharing; 5.3 used the M1's GT24. Tokens per second; summary `results/orin/e2e_full.json`.

| Threads, N | TQ2_0 | Q4_0 | Vec-LUT | hand SDOT | reg-lut GT24 | reg-lut GT16 | GT16, no sharing |
|---|---|---|---|---|---|---|---|
| 1, 1 | 6.53 | 6.84 | 1.24 | – | – | 6.54 | – |
| 1, 8 | 10.3 | 18.0 | 9.2 | – | – | 29.9 | – |
| 1, 64 | 11.4 | 23.7 | 29.8 | – | – | 38.4 | – |
| 1, 512 | 11.2 | 22.9 | 28.5 | – | – | **34.5** | – |
| 6, 1 | 31.1 | 25.4 | 6.1 | 31.1 | 31.1 | 31.0 | 31.1 |
| 6, 2 | 41.6 | 32.7 | 12.1 | 30.7 | 29.0 | 32.7 | 28.6 |
| 6, 4 | 51.8 | 79.3 | 23.7 | 57.7 | 56.8 | 62.3 | 53.9 |
| 6, 8 | 58.3 | 95.4 | 44.3 | 100.4 | 104.5 | 114.2 | 95.6 |
| 6, 64 | 66.2 | 129.1 | 144.1 | 123.8 | 125.7 | 147.0 | 110.5 |
| 6, 128 | 66.9 | 133.6 | 147.2 | 125.7 | 165.6 | 188.1 | 100.3 |
| 6, 512 | 65.3 | 129.2 | 143.9 | 120.4 | 165.5 | **184.3** | 90.4 |

(1-thread hand-SDOT and GT24 columns are in the JSON; omitted for width.)

- **p512, 6 threads: reg-lut GT16 is 2.82× TQ2_0, 1.43× Q4_0, 1.28× Vec-LUT** (1 thread: 3.09×, 1.51×, 1.21×) (C).
- GT16 / GT24: 1.08–1.23× at every N ≥ 2 and thread count; identical at N = 1. The 6-thread dip of 5.3 shrinks: at N = 64 GT16 ties Vec-LUT (147 vs 144, inside noise); at N = 128 it leads 1.28× (188 vs 147). GT24 6T sessions disagree by up to 19% (p512: 139.5 vs 165.5), so GT ratios rely on best of 2 sessions. Between N = 64 and 128 the 6-thread reg-lut rate jumps 1.28× (147 → 188), on both builds; the 1-thread curve has no step. Cause not established.
- Sharing (`G5_SHARE` 3 vs 0): 1.12–1.19× at 1 thread, 2.04× at 6 threads p512 (C). Without sharing, 6-thread speed falls as N grows (115 at N = 32, 90 at p512), so the 2.04× is partly that build degrading at large N.
- **N = 1 (decode):** reg-lut is not used (falls back to TQ2_0's path); all ternary configs give 31 tok/s at 6T. Vec-LUT's decode is about 5× slower than the rest in this fork.
- **Small N at 6 threads:** reg-lut loses to TQ2_0 at N = 2 (0.79×) and to Q4_0 at N = 2–4 (1.00×, 0.79×); it leads from N = 8 against all.
- Thread scaling, reg-lut p512 over 1 thread: 2T 1.96×, 4T 3.81×, 6T 5.34×.
- Session spread: within 2% for most cells; reg-lut GT24 6T N = 128–512 8–9%, Q4_0 6T N = 1–4 4–8%.

### 5.7 Falcon3-3B and 7B, 6 threads (M, N = 1/8/64/512, 2 sessions, best)

Summaries `results/orin/e2e_3b.json`, `e2e_7b.json`.

| Model, N | TQ2_0 | Q4_0 | reg-lut GT16 | / TQ2_0 | / Q4_0 |
|---|---|---|---|---|---|
| 3B, 1 | 17.6 | 13.0 | 17.7 | 1.00 | 1.36 |
| 3B, 8 | 28.9 | 44.8 | 64.6 | 2.24 | 1.44 |
| 3B, 64 | 31.3 | 63.1 | 73.4 | 2.34 | 1.16 |
| 3B, 512 | 30.8 | 62.4 | **92.4** | 2.99 | 1.48 |
| 7B, 1 | 8.25 | 5.81 | 8.22 | 1.00 | 1.41 |
| 7B, 8 | 11.1 | 18.7 | 25.5 | 2.29 | 1.36 |
| 7B, 64 | 11.6 | 23.7 | 27.2 | 2.35 | 1.15 |
| 7B, 512 | 11.5 | 23.7 | **34.0** | 2.95 | 1.43 |

At N = 1 the ternary rows are TQ2_0's own decode; they beat Q4_0 by moving fewer bytes. The 3B reg-lut sessions differ by 6% (92.4 vs 86.7); with session medians the 3B p512 ratios are 2.90 / 1.44.

### 5.8 Quality (M, 6 threads)

- WikiText-2, context 512, 20 chunks: 3B TQ2_0 14.0660 ± 0.60, reg-lut 14.1011 (+0.25%), Q4_0 14.3303; 7B TQ2_0 12.0822 ± 0.50, reg-lut 12.0344 (−0.40%), Q4_0 12.1055. 1B reg-lut GT16 16.3211, identical to GT24 (integer sums). All within one standard error. `results/orin/ppl.json`.
- HellaSwag, first 400 validation tasks, acc_norm: TQ2_0 43.00, reg-lut 43.25, Vec-LUT 42.75, Q4_0 41.75 (standard error 2.5 points). No difference beyond noise. `results/orin/hellaswag.json`.

### 5.9 Memory and load time (M, Falcon3-1B, 6 threads, 3 reps, GNU `time -v`)

Max RSS: TQ2_0 718 MB, Vec-LUT 710 MB, reg-lut 940 MB (+31%: the repacked copy sits next to the TQ2_0 tensors), hand SDOT 989 MB. Measured on the GT24 build (the tile size does not change the repacked weight size). reg-lut repacks 123 tensors in 3.2 s at load (wall to ready 4.2 s vs 1.1 s for TQ2_0). `results/orin/footprint.json`.

### 5.10 Speculative decoding (M, Falcon3-7B target + 1B draft, draft 8 fixed, greedy, 128 tokens, 3 prompts × 2 sessions, 6 threads)

Total tokens over total time: TQ2_0 2.73, reg-lut 3.16 tok/s. Plain 7B decode 8.08 / 8.04. Pooled acceptance 0.30 / 0.26 (per prompt 0.21–0.39). **With a fixed draft length of 8 and no confidence cutoff, speculative decoding is 0.34–0.39× plain decode.** The setup causes this: about 1.4 accepted tokens per round, while 8 draft steps cost about 2 target steps. A run with draft-max 2–3 or p-min 0.5–0.8 is needed before any general claim. Not a paper claim. `results/orin/spec.json`.

Rerun (2026-11-25, same protocol, board idle at start): **draft 3 fixed:** TQ2_0 4.55, reg-lut 5.58 tok/s (1.23×), acceptance 0.51 / 0.55, 0.56× / 0.70× plain decode. **Draft up to 8 with confidence cutoff 0.75:** TQ2_0 6.45, reg-lut 6.23 (0.97×), acceptance 0.99 / 0.94, 0.80× / 0.78× plain. With the cutoff, only 36–57 of about 129 tokens per run were drafted, so the high acceptance is a selection effect of the cutoff. Sessions repeat identical drafts (greedy), so the sample is 3 prompts. Spec speed is from llama-speculative-simple and plain decode from llama-bench, not a matched run. Speculative decoding stayed below plain decode in both settings tried (gap 20–44%). `results/orin/spec_d3.json`, `spec_p75.json`.

### 5.11 Energy vs N (M, 6 threads, 2 sessions, tegrastats, same protocol as 5.5; GT16 build)

mJ per prefill token, board VDD_IN (above idle in brackets). Summaries `results/orin/energy_p8.json`, `energy_p64.json`.

| N | reg-lut GT16 | Q4_0 | Vec-LUT | TQ2_0 |
|---|---|---|---|---|
| 8 (300 reps) | **86.2** (40.5) | 102.8 (49.7) | 207.0 (92.2) | 149.1 (62.7) |
| 64 (60 reps) | **58.7** (24.4) | 65.9 (27.1) | 63.0 (28.4) | 125.2 (50.2) |

With the GT16 build reg-lut uses the least energy at N = 8 and 64 on the board and above idle (0.82× / 0.90× Q4_0 above idle). p512 re-run with GT16 (2026-11-25, `results/orin/energy_gt16.json`): board reg-lut 52.0, Q4_0 63.5, Vec-LUT 63.4, TQ2_0 127.0 mJ/token; above idle reg-lut 24.8 vs Q4_0 25.0 (tie: the 0.6% gap is smaller than reg-lut's 2.1% session spread), Vec-LUT 29.0; CPU rail reg-lut 26.4 vs Q4_0 29.0. With the tile sized to L1, reg-lut uses the least energy at N = 8, 64 and 512 on the board and on the CPU rail, and ties Q4_0 above idle at p512.

### 5.12 Kernel thread scaling (M, `bench` with a multithreaded LUT path, 2 sessions × 11 reps, N = 8/16/64, 3 shapes)

Best g = 5 LUT kernel vs best SDOT kernel, dot / LUT time: 1T 1.22–1.44, 6T 1.06–1.34; LUT wins in all 36 cells. The ratio falls with threads only at M = 4096; at M = 14336 it stays at 1.29–1.39. Each thread builds the full table (no sharing), which costs only the LUT side, so the margin is conservative. LUT 6T: 420–520 GOPS. `results/orin/kernel_mt.json`. (An earlier 6-thread run in which the bench's LUT path ignored the thread count was discarded.)

### 5.13 Fair g sweep (M, 1 thread core 3, N = 8, 3 shapes × warm/cold × 3 sessions, every g at an L1-fitting tile)

Time relative to g = 5 GT16: g = 5 GT12 1.00–1.02, GT8 1.10–1.14; g = 3 GT48 1.13–1.19 (GT80 1.36–1.40); g = 4 GT32 1.15–1.33, GT48 1.26–1.35; g = 6 R8 GT4 1.32–1.41, GT6 1.32–1.52; g = 6 half GT8 1.52–1.76. Medians of session medians. **g = 5 (GT12 and GT16 tied within 2%) is fastest on every shape**, as on the M1. On per-session minima, g = 4 GT32 is the closest other g (1.09–1.10 on two shapes). All kernels bit-exact. `results/orin/gsweep_fair_summary.json` (the first sweep with M1 tiles: `gsweep_summary.json`, `gt_sweep.json`).

### 5.14 All-core read bandwidth (M, `stream_mt`, 512 MB, 3 sessions)

1T 9.0, 2T 15.8–17.4, 4T 23.7–28.9, 6T 22.0 GB/s. The probe spawns unpinned threads each repeat and the main thread busy-waits (7 spinning threads on 6 cores), Rerun with threads spawned once, pinned to cores 0..T−1 (v2, 3 sessions within 0.5%): 1T 9.0, 2T 15.1, 4T 29.3, 6T 22.1 GB/s. The 6T drop is not caused by probe noise or thread spawning. Each thread reads an equal fixed slice and the slowest sets the time, so this is aggregate bandwidth with equal per-core slices (llama.cpp also splits statically); cause found in 5.16. `results/orin/stream_v2.json`.

### 5.15 Per-token baselines on the Orin (C, bound instead of a run)

bitnet.cpp TL1 and T-MAC run N tokens as N single-token forwards (BASELINES.md), so their prefill rate is at most their decode rate, which is at most bandwidth / bytes read per token. Falcon3-1B reads about 0.52 GB per token (TQ2_0 file 668 MB minus the 151 MB embedding, of which one row is read). At the best measured 29.3 GB/s the ceiling is 57 tokens/s. reg-lut measures 62 (N = 4), 114 (N = 8), 147 (N = 64) and 184 (p512) at 6 threads, above the ceiling from N = 4. They were not run: T-MAC's tuned kernels are macOS assembly and would need TVM tuning on the board, and the bound already settles the comparison for N ≥ 4. `results/orin/pertoken_bound.json`. `results/orin/stream.json`.

### 5.16 Two diagnostics (M, 2026-11-25)

**Bandwidth by core** (`stream_mt` v3, pinned, per-thread times, 3 sessions within 0.5%; `results/orin/stream_v3.json`). The L3 map (`bench/raw/orin/stream_v3/l3_map.txt`, captured after the run) and the pair results both show two clusters, cores {0,1} and {2,3,4,5} (`lscpu` reports 3 per cluster, which is wrong). Each core alone reads 9.0 GB/s. Two cores in one cluster: 15.1 GB/s; {0,4}: 17.7; {0–3}: 29.3; {2–5}: 14.9. **Each cluster caps near 15 GB/s.** With six equal slices the four cores of cluster B share 15 GB/s and set the time: 15 / (4/6) = 22.5, measured 22.1. Giving cores 0–1 twice the slice restores 29.1 GB/s, every thread finishing in 18 ms. llama.cpp also splits rows equally, so memory-bound phases (decode) at 6 threads may pay the same penalty; not tested, and prefill is mostly compute-bound (Q4_0 gains 1.46× from 4 to 6 threads).

**The 6-thread step is load imbalance** (end to end, GT16 shared, 2 sessions, best; `results/orin/e2e_nsweep.json`). When there are at least as many 8-token tiles as threads, the shared path gives thread i tiles i, i + T, … (`src/reglut_neon.cpp`), so balance = tiles / (T × ceil(tiles / T)). Tokens/s:

| N | 40 | 48 | 56 | 64 | 72 | 96 | 120 | 128 | 144 | 192 |
|---|---|---|---|---|---|---|---|---|---|---|
| balance, 6T | (K split) | 1.0 | 0.58 | 0.67 | 0.75 | 1.0 | 0.83 | 0.89 | 1.0 | 1.0 |
| reg-lut 6T | 147 | **203** | 130 | 148 | 160 | **207** | 180 | 189 | **208** | **208** |
| Vec-LUT 6T | 104 | 119 | 132 | 146 | 121 | 149 | 143 | 151 | 141 | 152 |
| Q4_0 6T | 127 | 133 | 130 | 129 | 129 | 134 | 133 | 134 | 135 | 137 |
| reg-lut 4T | 95 | 113 | 130 | **146** | 113 | **147** | 139 | **145** | 134 | **146** |

Peaks fall exactly where the tile count divides by the thread count, at both 6 and 4 threads. Measured / peak sits 2–7 points above the balance formula (6T: N = 56 0.63 vs 0.58, 64 0.71 vs 0.67, 128 0.91 vs 0.89), as expected when only the matmul share of time follows it. N = 40 at 6T has 5 tiles and uses the K-split path. The cluster bandwidth split may add a smaller second imbalance. The earlier "dip at N = 64, 6T" and "step from 64 to 128" are this effect. Vec-LUT has its own sawtooth (32-token padding). A finer split (rows within the leftover tiles, 4-token tiles, or a dynamic queue) should remove it, up to 1/balance (about 1.5× at N = 56); not done.

**Fair comparison wording (earlier split; superseded by 5.17):** at 6 threads reg-lut is 1.39× Vec-LUT and 1.55× Q4_0 when tiles divide evenly over threads; over N = 40–192 the ratio ranges 0.98–1.70× against Vec-LUT and 1.00–1.55× against Q4_0, because both LUT kernels split work in fixed tiles. At 4 threads it is 1.26–1.37× Vec-LUT at every N.

### 5.17 Balanced token split and the remaining paper cells (M unless labelled, 2026-11-27)

**Kernel change** (`src/reglut_neon.cpp`, shared path with tiles ≥ threads): the units split over threads are now (8-token tile, row block) pairs, not whole tiles. Unit tests pass (`G5_SHARE` 0–7 and SDOT, 2 seeds, 400 cases, GT16, `results/orin/unit_bal.txt`); WikiText-2 PPL 16.3211 at 6 and 5 threads, equal to the old build (`results/orin/ppl.json`).

6 threads, GT16, 2 sessions, best, tokens/s (`results/orin/nsweep_bal.json`):

| N | 40 | 48 | 56 | 64 | 72 | 96 | 120 | 128 | 144 | 192 | 512 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| old split | 148 | 203 | 131 | 147 | 164 | 209 | 179 | 190 | 208 | 208 | 185 |
| balanced | 151 | 203 | 198 | 201 | 204 | 208 | 208 | 205 | 208 | 208 | 187 |
| Vec-LUT | 105 | 119 | 131 | 146 | 122 | 148 | 144 | 149 | 141 | 151 | 146 |
| Q4_0 | 128 | 133 | 130 | 129 | 129 | 134 | 132 | 134 | 135 | 137 | 129 |

Prefill of 512 tokens, 6 threads (`results/orin/p512_3b.json`, `p512_7b.json`):

| Model | TQ2_0 | Q4_0 | Vec-LUT | reg-lut old | reg-lut balanced | balanced / Vec-LUT | / Q4_0 |
|---|---|---|---|---|---|---|---|
| 3B | 30.9 | 62.3 | 73.7 | 87.9 | 91.6 | 1.24 | 1.47 |
| 7B | 11.5 | 23.7 | 29.8 | 33.9 | 34.3 | 1.15 | 1.45 |

**Whole-forward GOPS at N = 16** (C from the 5.6 run, 2 × 1.1325e9 × tok/s): TQ2_0 142, Vec-LUT 181, reg-lut GT16 296. Q4_0 282 (124.5 tok/s), so reg-lut is 1.05× Q4_0 at this N.

**7B memory** (Falcon3-7B, 3 reps, medians, `results/orin/footprint_7b.json`): peak RSS TQ2_0 2.33 GB, Vec-LUT 2.28, reg-lut 3.64 (+1.31), hand SDOT 3.94. reg-lut repack 19.4 s (193 tensors); run 21.1 s against 2.6 s for TQ2_0.

**Model with the Orin's tile (C, post hoc, not held-out).** `model/throughput_model_arm.py orin` also prices GT16. Measured/modelled LUT time 0.95–1.03 (N = 16, 64), but the ratio error does not improve: max 33% SDOT, 56% no-SDOT (G24: 30%, 54%). `results/orin/arm_model.json`.

**Not run:** ARC-e, ARC-c, PIQA, WinoGrande (data not on the Mac or the board; needs a download). 7B accuracy (too slow; the HellaSwag numbers are 1B). bitnet.cpp and T-MAC (5.15).

### 5.18 BitNet b1.58 2B4T (M, 6 threads, 2026-11-27)

Model rev 276681394656, converted on the M1 (`results/m1/bitnet2b4t/COMMANDS.md`); sha256 of the files checked on the board. Q4_0: `llama-quantize F16.gguf Q4_0.gguf Q4_0`. Vec-LUT file: `scripts/convert/make_vlut_converter.py` (sign weights plus per-matrix scales). I2_S: Microsoft's `ggml-model-i2_s.gguf`, bitnet.cpp 0b341e5 with `patches/bitnet_i2s_2b4t_relu2.patch`. The I2_S speed is that of our minimal NEON port (1×1 SDOT in `quants.c`, no repack); bitnet.cpp's `src/ggml-bitnet-mad.cpp` kernels were apparently not built, so it is not a measure of bitnet.cpp's best ARM path. Token embedding type differs by file: q4_K (TQ2_0, also used by reg-lut and SDOT), q6_K (I2_V_4, Q4_0), F16 (I2_S; TQ2_0 and I2_S types read from the GGUF headers on the board, q6_K from the loader logs). Numbers in `results/orin/bitnet2b4t.json` (`scripts/orin/summarize_bitnet.py`).

| Kernel | Perplexity (WikiText-2, c256, 8 chunks) | p512 tok/s, median of 3 interleaved sessions | reg-lut / this |
|---|---|---|---|
| reg-lut (GT16 balanced) | 18.793 | 94.9 | 1 |
| Vec-LUT I2_V_4 | 18.84 | 75.6 | 1.26 |
| hand SDOT (balanced build) | 18.793 | 62.1 † | 1.50 † |
| Q4_0 (patched fork, 4x4 repack active) | 19.20 | 65.1 | 1.46 |
| bitnet.cpp I2_S | 18.33 | 37.8 | 2.51 |
| TQ2_0 | 18.789 | 34.1 | 2.78 |

† Separate run of 3 interleaved sessions (`scripts/orin/raw/e2e_bitnet_sdot`): reg-lut 93.3, hand SDOT 62.1, Vec-LUT 75.5 tok/s (reg-lut / Vec-LUT 1.24).

- reg-lut at 5 and 6 threads and hand SDOT print the same 4-decimal value on every chunk (logits not compared). They differ from TQ2_0 by 0.004 (a different activation quantizer).
- I2_S on the Orin: stock bitnet.cpp builds this model with SiLU instead of relu² and gave perplexity 137.5. With the relu² patch it gave 26.4 (its GGUF has no pre-tokenizer field); adding `--override-kv tokenizer.ggml.pre=str:llama-bpe` gave 18.33. This does not establish the cause of the M1 NaN (1.13). The 137.5 and 26.4 runs were made before the patch and override went into `scripts/orin/ppl_bitnet.sh` (how: comment there; their logs do not record the command or build state). I2_S perplexity is 2.5% lower than TQ2_0; the cause is not identified (the F16 embedding is unlikely to be the explanation; indirect evidence only: our M1 F16 file, 4 threads, different converter, binary and activation quantization, scored 18.74, still 2% above 18.33).
- Memory (3 runs, medians, GNU `time -v`, `llama-bench -p 8`): peak RSS TQ2_0 806 MB, Vec-LUT 872, reg-lut 1206 (+400, +50%), hand SDOT 1305. Vec-LUT's +66 MB over TQ2_0 is confounded by its q6_K embedding (about 85 MB larger, calculated). reg-lut repacks 207 tensors in 5.9 s (the other 3 are presumably the last layer's FFN matrices, which run at N = 1; inferred); the run takes 7.3 s against 1.7 s.
- **Not done:** the published bitnet.cpp / Vec-LUT 2B4T numbers were not reproduced in their own setting, so these are comparisons on our builds only. Energy and accuracy for 2B4T not run. The Vec-LUT build carries our local `VLUT_ABL` profiling branches (effect assumed negligible, not measured).

### 5.19 Hybrid token split and the small-N threshold on the Orin (M, 2026-11-29)

Current kernel (`src/reglut_neon.cpp`: balanced split only when the whole-tile imbalance is > 1.1, `G5_MIN_N` default 4), GT16 build `third_party/vlut/build-hyb`, jetson_clocks, 15 W. Unit tests pass (GT16, all variants). Raw `scripts/orin/raw/hyb_*`, `xover`.

**Hybrid vs fully balanced** (6T, 2 sessions, config order reversed in session 2, median tokens/s; `results/orin/hyb_*.json`; hybbal = same binary with `G5_BALANCE_X100=100`, the RESULTS 5.17 kernel):

| Cell | hybrid | balanced | Vec-LUT | hybrid / balanced | hybrid / Vec-LUT |
|---|---|---|---|---|---|
| 1B N = 64 | 188.7 | 199.1 | 143.3 | 0.95 | 1.32 |
| 1B N = 512 | 178.1 | 186.0 | 144.7 | 0.96 | 1.23 |
| 3B p512 | 89.1 | 88.5 | 71.3 | 1.01 | 1.25 |
| 7B p512 | 33.3 | 34.1 | 29.6 | 0.98 | 1.12 |
| 2B4T p512 | 93.1 | 95.2 | 74.9 | 0.98 | 1.24 |

- On the 1B sweep hybrid / balanced is 0.95–0.99 at **every** N, also at N = 40–72 and 120–128, where both settings take the same code path (imbalance > 1.1, or fewer tiles than threads). That gap is therefore a run-order or heat effect (hybrid ran first in session 1 and last in session 2, balanced always in the middle), not the split; see the A/B check below. The p512 cells on the larger models are within 3%.
- reg-lut over Vec-LUT holds under the shipped default: 1.23–1.66 on the 1B sweep, 1.12–1.25 at p512.

**Small-N crossover** (4T, 2 sessions reversed, median; `results/orin/xover.json`): reg-lut forced on (`G5_MIN_N=1`) / stock TQ2_0.

| | N = 2 | 3 | 4 | 5 | 6 | 8 |
|---|---|---|---|---|---|---|
| 1B batched decode | 0.90 | 1.11 | 1.25 | 1.37 | 1.47 | 1.59 |
| 3B batched decode | 0.92 | 1.16 | 1.34 | 1.50 | 1.61 | 1.80 |
| 1B prefill (`-p N`) | 0.87 | 1.13 | 1.37 | 1.63 | 1.87 | 2.33 |
| 3B prefill | 0.88 | 1.18 | 1.47 | 1.76 | 2.04 | 2.58 |
| 1B prefill, default (`G5_MIN_N` = 4) | 0.99 | 0.99 | 1.39 | 1.65 | 1.89 | 2.35 |

- **The Orin crossover is N\* = 3** on both models in both shapes (M1: 3–4, RESULTS 1.9). The shared default 4 gives up 11–18% at N = 3 on the Orin; N = 2 correctly stays on stock. The default stays 4 (one source for both ARM devices; N = 3 is a tie or a loss on the M1 1B); a per-device default would be `G5_MIN_N=3` on the Orin.

**A/B check of the split** (4 sessions alternating order, 20 s cool-down, `results/orin/hyb_ab.json`): hybrid / balanced 1.01 at N = 64 (197.3 vs 196.8 tok/s) and 1.00 at N = 512 (183.7 vs 183.0). Session 3 hybbal was an outlier (178.0 / 165.3 against about 197 / 183 in the others); the median absorbs it (without s3: 197.4 / 183.5, ratio still 1.00). **The shipped hybrid default equals the balanced split on the Orin**, so the 5.17 numbers stand for it; the 0.95–0.96 above was run order.

**Speculative decoding with the shipped default** (`G5_MIN_N` = 4, build-hyb, 7B + 1B draft, 6T, 3 prompts × 2 sessions, `results/orin/spec_hyb_*.json`). tok/s = total decoded tokens / total seconds over the 6 runs (as in 5.10); per-run medians: d8 2.54 / 2.93, d3 4.37 / 4.96, p75 6.41 / 5.52, min2 4.36 / 5.55. TQ2_0 speed and acceptance equal 5.10 in every setting; reg-lut acceptance equals 5.10 at draft 8 and 3 but differs at p-min 0.75 (296 accepted against 270), which confounds that cell.

| Setting | TQ2_0 tok/s (pooled) | reg-lut tok/s (pooled) | reg-lut / TQ2_0 | 5.10 (build-gt16, `G5_MIN_N` = 2) |
|---|---|---|---|---|
| draft 8 | 2.71 | 2.86 | 1.06 | 1.16 |
| draft 3 | 4.54 | 4.93 | 1.09 | 1.23 |
| draft ≤ 8, p-min 0.75 | 6.35 | 5.57 | 0.88 | 0.97 |
| draft 3, `G5_MIN_N=2` (build-hyb) | 4.52 | 5.57 | **1.23** | 1.23 |

- The kernel is not the cause: 7B `llama-bench -p 4,9,16`, 6T, `G5_MIN_N=1`, 3 alternating sessions: build-hyb / build-gt16 1.01, 1.01, 1.03 (`scripts/orin/raw/diag_spec`). Setting the threshold back to 2 restores 1.23 at draft 3 (5.10: 1.226). So the 4-token default costs draft 3 about 12%; draft 8 and p-min 0.75 were not rerun at threshold 2, so their 9% / 10% drop is attributed to the threshold by extension only (p-min 0.75 is also confounded by acceptance). Inferred mechanism, not measured: the 2–3-token batches (the draft model re-reading accepted tokens, short verify steps) go to stock TQ2_0, while reg-lut already wins from N = 3 there (crossover above). Every setting stays slower than plain decode (0.56–0.79×).
- Conclusion for the paper: the threshold must be per device (Orin 3, M1 4); with `G5_MIN_N` = 3 or 2 the Orin keeps the 5.10 numbers. The default stays 4 in the shared source; `G5_MIN_N=3` on the Orin is not separately timed in speculative decoding (2 was).

### 5.20 Zero-shot accuracy (M, 2026-11-29, Falcon3-1B, 6T, `results/orin/zeroshot.json`)

Same data, files and script as the M1 (RESULTS 1.11, `DEV=orin scripts/evalrows/zeroshot.sh`; data sha256 checked on the board). Accuracy %; HellaSwag 400 from 5.8:

| Kernel | ARC-e | ARC-c | PIQA | WinoGrande | HellaSwag 400 |
|---|---|---|---|---|---|
| TQ2_0 | 49.47 | 25.08 | 64.80 | 53.12 | 43.00 |
| reg-lut (GT16, hybrid build) | 50.35 | 24.75 | 64.53 | 53.75 | 43.25 |
| Vec-LUT | 49.65 | 25.75 | 64.58 | 53.59 | 42.75 |
| Q4_0 (upstream, `-np 8`) | 46.84 | 22.74 | 65.18 | 53.91 | 41.75 |

- reg-lut − TQ2_0: +0.88, −0.33, −0.27, +0.63: inside one standard error on every task. Q4_0 again lowest on ARC (−2.6 / −2.3).
- Orin reg-lut − M1 reg-lut: +0.70, -1.67, -0.22, -0.24 (ARC-e, ARC-c, PIQA, WinoGrande). The integer sums are bit-exact across tiles and builds, but the rest of the forward pass (attention, norms, thread-count-dependent reductions) is not, and 4 vs 6 threads changes it; TQ2_0 moves by a similar amount between the boards (ARC-e −0.35, ARC-c +0.33, PIQA +0.27, WinoGrande −1.50).
- The first Orin Q4_0 pass failed on ARC (`--parallel` too small); the rerun with `-np 8` replaced its logs.

### 5.21 Ablation ladder, hybrid kernel (M, 2026-12-01)

Falcon3-1B TQ2_0, `llama-bench -p 8,64,512 -n 0 -r 3`, 15 W, `jetson_clocks`, 3 interleaved sessions (order reversed in session 2; `OUT=ablation CFGS="s0 s1 s2 s3 s4 s5 l2" scripts/orin/run_e2e.sh 3 "1 6"`). Configs: s0 stock TQ2_0; s1 reg-lut GT24 build (`build-tools`) `G5_SHARE=0`; s2 GT16 hybrid build (`build-hyb`) `G5_SHARE=0`; s3 + `G5_SHARE=1` (shared quantization); s4 + `G5_SHARE=3` (shared tables, default kernel); s5 = s4 with `G5_BALANCE_X100=100`; l2 = `build-hyb` `G5_SHARE=2` (tables only). Before timing: `build-hyb` unit tests pass (`TEST_DEFS=-DREGLUT_GT=16 tests/run_tests.sh 400`, seeds 1 and 2, `scripts/orin/raw/unit_hyb`); WikiText-2 PPL with `G5_SHARE=3`, 6T, 16.3211, equal to 5.17 (`scripts/orin/raw/ppl_hyb`). Summary `results/orin/ablation.json` (`scripts/orin/summarize_ablation.py`).

Tokens/s, median of 3 session values (each session value = llama-bench avg over 3 reps):

| Config | 1T N=8 | 1T N=64 | 1T N=512 | 6T N=8 | 6T N=64 | 6T N=512 |
|---|---|---|---|---|---|---|
| s0 TQ2_0 | 10.3 | 11.4 | 11.1 | 58.4 | 66.3 | 65.2 |
| s1 GT24, no sharing | 22.5 | 28.6 | 26.6 | 86.6 | 100.4 | 80.2 |
| s2 GT16 hybrid, no sharing | 28.9 | 36.5 | 33.2 | 100.9 | 117.4 | 92.2 |
| s3 + shared quantization | 30.2 | 38.2 | 34.4 | 119.3 | 161.5 | 151.5 |
| s4 + shared tables (default) | 29.8 | 38.1 | 34.4 | 114.1 | 196.0 | 180.7 |
| s5 = s4, fully balanced split | 29.9 | 38.1 | 34.4 | 113.9 | 197.4 | 186.1 |
| l2 tables only | 29.6 | 37.4 | 33.7 | 111.0 | 143.7 | 103.8 |

Step ratios (median ratio; per-session range in brackets):

| Step | 1T N=8 | 1T N=64 | 1T N=512 | 6T N=8 | 6T N=64 | 6T N=512 |
|---|---|---|---|---|---|---|
| s1/s0 (LUT kernel) | 2.19 | 2.51 | 2.39 | 1.48 | 1.51 | 1.23 |
| s2/s1 (GT16 tile + hybrid split) | 1.28 | 1.28 | 1.25 | 1.17 (1.02–1.18) | 1.17 | 1.15 (1.07–1.24) |
| s3/s2 (shared quantization) | 1.05 | 1.05 | 1.04 | 1.18 (1.15–1.35) | 1.38 | 1.64 (1.52–1.71) |
| s4/s3 (+ shared tables) | 0.99 | 1.00 | 1.00 | **0.96** (0.95–0.96) | 1.21 | 1.19 (1.17–1.24) |
| s4/s2 (both sharing) | 1.03 | 1.04 | 1.04 | 1.13 (1.10–1.29) | 1.67 | 1.96 (1.88–2.04) |
| s5/s4 (balanced vs hybrid) | 1.00 | 1.00 | 1.00 | 1.00 | 1.01 (0.99–1.02) | 1.03 (1.01–1.05) |
| l2/s2 (shared tables alone) | 1.03 | 1.02 (0.99–1.03) | 1.01 (0.98–1.02) | 1.10 (1.09–1.22) | 1.22 | 1.13 (1.11–1.17) |

- Sharing is a multi-thread effect: at 1T it adds 3–4%; at 6T it doubles p512 (1.96×). At 6T N = 64 the combined log-gain of s4/s2 is 0.51; shared quantization alone (s3) gives 62% of it, shared tables alone (l2) 39% (sum 101%: additive, no interaction).
- At 6T N = 8 adding shared tables to shared quantization is 4% slower (s4/s3 0.954–0.961 in all three sessions); s3 is the fastest config there. N = 8 is one token tile, below the thread count, so the kernel uses its K-split path.
- 6T p512: the hybrid default (uses the whole-tile split here, imbalance 1.03 ≤ 1.1) is 1–5% slower than the fully balanced split in every session (median 0.97×). The threshold came from the M1 (1.6), where balanced lost at 6T p512; on the Orin it does not. Small, but consistent in direction.
- Spread: 6T s2 session 1 at N = 8 was 12% low (88.3 vs 101–102), which makes s2/s1 and s3/s2 at 6T N = 8 uncertain by about that much; s2 at 6T p512 spans 88.5–98.1 (10%). s0 6T N = 64 session 1 was 5% low. All 42 runs returned rc 0; 1T cells are within 1% except s1 session 3 (3% low).

### 5.22 Energy re-run with the hybrid kernel (M, 6 threads, 2 sessions, same protocol as 5.5/5.11, 2026-12-01)

`build-hyb`, `G5_SHARE=3`, against Q4_0 (upstream), Vec-LUT, TQ2_0; N = 8 (300 reps), 64 (60), 512 (20); `ETAG=energy_hyb_pN CFGS="tq2 vlut hyb q4" scripts/orin/energy.sh 2 6`. Idle board power 4.96–4.99 W each session (CPU rail 0.96–0.98 W). Summary `results/orin/energy_hyb.json` (`scripts/orin/summarize_energy_hyb.py`); median of 2 sessions, the two sessions within 2% on every energy cell.

mJ per prefill token, board VDD_IN (above idle; CPU rail):

| N | reg-lut (hybrid) | Q4_0 | Vec-LUT | TQ2_0 | reg-lut tok/s |
|---|---|---|---|---|---|
| 8 | **83.9** (**39.8**; **38.3**) | 103.0 (50.0; 41.8) | 207.5 (92.7; 99.8) | 149.3 (62.9; 68.5) | 112.3 |
| 64 | **49.6** (**23.7**; **25.4**) | 65.8 (26.9; 29.4) | 63.2 (28.4; 30.7) | 125.5 (50.0; 59.6) | 192.3 |
| 512 | **52.5** (25.1; **26.7**) | 63.6 (**25.0**; 29.0) | 63.9 (29.3; 31.1) | 127.6 (51.2; 60.8) | 181.7 |

reg-lut / Q4_0: board 0.82 / 0.75 / 0.82, above idle 0.80 / 0.88 / 1.01, CPU rail 0.92 / 0.87 / 0.92 (N = 8 / 64 / 512). reg-lut uses the least board energy at every N and the least CPU-rail energy at every N; above idle it ties Q4_0 at p512 (+0.6%, as in 5.11). The balanced/hybrid split lowers N = 64 board energy from 58.7 (5.11) to 49.6. Baselines are within 1% of 5.11.

### 5.23 bitnet.cpp I2_S at N = 16, Table 6 Orin column (M, 2026-12-01)

Falcon3-1B, 6T, 15 W, jetson_clocks, `llama-bench -p 16 -n 0 -r 3` (I2_S with `-fa off`), 3 interleaved sessions, session 2 in reverse order (`OUT=i2s16 NS=16 CFGS="tq2 hyb i2s i2sm" scripts/orin/run_e2e.sh 3 6`; summary `scripts/orin/summarize_i2s16.py` → `results/orin/i2s16.json`; raw `scripts/orin/raw/i2s16/`). i2s = board build `third_party/bitnet_main/build-i2s` (our minimal NEON port), i2sm = the M1 tree `third_party/bitnet` (bitnet 0b341e5 + our NEON I2_S patch) built on the board; same `i2_s.gguf` as the M1 rows.

| Config | tok/s sessions | median | GOPS (calculated) |
|---|---|---|---|
| reg-lut (hyb) | 132.0 / 131.1 / 130.9 | 131.1 | 297 |
| I2_S (i2s) | 68.3 / 68.2 / 68.2 | 68.2 | 154 |
| I2_S (i2sm) | 68.8 / 67.6 / 53.9 | 67.6 | 153 |
| TQ2_0 | 61.6 / 62.4 / 61.6 | 61.6 | 139 |

- reg-lut / I2_S 1.92, TQ2_0 / I2_S 0.90; the two I2_S builds agree (0.99; i2sm session 3 dropped to 53.9, cause not found).
- T-MAC and TL1 on the Orin: not run; the 5.15 bound caps any single-token-pass method at 56.7 tok/s = 128 GOPS (calculated, `results/orin/pertoken_bound.json`). Table 6 shows "≤ 128 (bound)".
- Correctness (M, 2026-12-01, Orin, 6T): Falcon3-1B I2_S WikiText-2 test, ctx 512, 80 chunks, PPL = 16.3286 ± 0.3463 on both bitnet.cpp builds (main and the pinned build). M1 I2_S gave 16.3378; the difference is inside the error bar, so the Orin I2_S kernel is correct.

## 4. Things that did not work (keep them out of the paper's claims)

- **Compiling the weights into code** (no index loads): 0.61× of VNNI at N = 16 and 0.80× at N = 64. Index decode is not the bottleneck.
- **Sharing additions across rows** (common subexpressions, as in RSR) on real Falcon3 weights removes only about 5% of additions after g = 5.
- **Weight-pattern codebooks:** Falcon3 ternary weights are near-uniform (1.580 bits per trit against a 1.585 maximum). Codebook or restricted-pattern formats lose weight energy beyond g = 3 without retraining.
- **Early-exit LM head over bit planes:** needs about all 7 planes, so there is no gain.

## Lookup inner loops in isolation (measured, 2026-12-01)
bench/ldp_probe_neon.cpp, 1 thread, tables in L1, best of 5 reps, 3 sessions; Orin pinned to core 2; summary results/{m1,orin}/ldp_probe.json (scripts/analysis/summarize_ldp.py). Products (weight·token) per cycle, median:
| Loop | M1 | Orin |
|---|---|---|
| Vec-LUT block4 (partials in memory, g=4, 32-token entries) | 49.7 | 39.6 |
| RegLUT rows16, W=8, one LDR q per lookup (30 KB tables) | 61.9 | 37.3 |
| RegLUT, W=16, two registers per lookup (LD1 x2) | 84.4 | 36.4 |
Loop-level load count (calculated, results/load_bound.json): ≤ 40 products per 128-bit transfer for g=5, int16, 128-bit; Vec-LUT 25.6, RegLUT 37 with write-out. The count does not predict speed: both loops are issue-bound (index extraction), not load-bound.

## Where the 1-thread gain over Vec-LUT comes from (measured, 2026-12-01)
**(a) Vec-LUT inner loop at real row counts.** Same probe, Vec-LUT block4 with its int16 partial-sum buffer sized to nc rows (`sum_i16` = 32 × nc × 2 B), 1T, 3 sessions (results/{m1,orin}/raw_ldp_nc, summary ldp_probe.json, keys `_nc*`). Products per cycle, median:
| nc (partials) | M1 | Orin |
|---|---|---|
| 128 (8 KB) | 50.5 | 39.6 |
| 1024 (64 KB) | 50.3 | 35.0 |
| 2048 (128 KB) | 44.5 | 34.6 |
| 8192 (512 KB) | 43.3 | 34.4 |
Falcon3-1B at 1T has nc = M = 256–8192. With partials out of L1 (M1 L1D 128 KB, Orin 64 KB) the loop loses 12–14% on both chips. RegLUT's loop (61.9 / 37.3) is then 1.39× faster on the M1 and 1.08× on the Orin (calculated).

**(b) Phase ablation in llama-bench.** Falcon3-1B p512, each phase skipped in turn (outputs wrong; timing only), cost = base − skipped, ms per prompt token, 3 interleaved sessions (`scripts/analysis/phase_abl.sh`, summary results/{m1,orin}/phase.json by `scripts/analysis/summarize_phase.py`). Vec-LUT: fork build with `VLUT_ABL` (bit0 build, bit1 lookup, bit2 int16→int32 flush, bit4 quantization). reg-lut: profiling copy of the current src/reglut_neon.cpp with opt-in `G5_ABL` (bit0 build, bit1 lookup), `G5_SHARE=3`; Orin GT16 (`~/vlut-prof`), M1 GT24 (scratch build); headline builds untouched. Orin 1T pinned to core 2, 15 W, jetson_clocks.
| | Orin 1T | Orin 6T | M1 1T | M1 4T |
|---|---|---|---|---|
| Vec-LUT total | 35.14 | 6.92 | 11.40 | 3.23 |
| reg-lut total | 28.94 | 5.54 | 7.14 | 1.96 |
| speedup (median of sessions) | 1.21 | 1.27 | 1.60 (min 1.59) | 1.63 |
| Vec-LUT lookup | 20.80 | 3.47 | 7.27 | 1.87 |
| reg-lut lookup | 20.62 | 3.75 | 5.45 | 1.42 |
| Vec-LUT table build | 0.65 | 0.61 | 0.28 | 0.28 |
| reg-lut table build | 1.86 | 0.46 | 0.53 | 0.16 |
| Vec-LUT flush | 5.24 | 0.56 | 1.15 | 0.18 |
| Vec-LUT quantization | 2.16 | 0.69 | 0.61 | 0.29 |
M1 columns: idle second M1 Pro (`baotq`, Apple clang 17, profiling source identical to the Orin one, GT24), 3 sessions back to back with order reversed in session 2, 2026-12-01 (results/m1/raw_phase, env.txt). The start-of-run load average (26 / 12 / 7) is from the profiling build that finished just before; session spreads ≤ 0.4% at 1T, ≤ 1.9% at 4T, all .err empty. reg-lut 1T here 140.1 tok/s vs headline 142.5 (−2%, within noise). An earlier M1 run beside a 4-thread zero-shot job (speedup 1.35) is discarded.
Reading (Orin 1T): the two lookups cost the same; Vec-LUT's flush of in-memory partial sums (5.2 ms) is close to the 6.2 ms gap, against reg-lut's dearer build (−1.2 ms) and an unablated remainder (Vec-LUT 6.29, reg-lut 6.46 ms, which includes reg-lut's quantization and write-out). Vec-LUT's quantization (2.2 ms) has no reg-lut counterpart measured, so it is not attributed. Costs are marginal and need not add. The probe's 1.08× loop advantage does not appear in the full model (probe reuses one table set, no weight streaming). The spill is a 1T effect (6T: 340–1365 rows per thread). Critic-checked 2026-12-01. reg-lut quantization and write-out were not ablated.
Reading (M1 1T, gap 4.28 ms): unlike the Orin, the lookups differ. Lookup difference 1.82 ms (0.42 of the gap; sessions 0.43–0.44), Vec-LUT flush 1.15 ms (0.27), Vec-LUT quantization 0.61 ms (0.14, not a partial-sum cost and not attributed), reg-lut's dearer build −0.25 ms; about 0.2 unattributed. At 4T: lookup 0.36, flush + quantization 0.32–0.41 across sessions. Only the flush is a cost of partial sums in memory outright. The lookup difference is mostly loop structure (g = 5 vs 4: about 20% fewer lookups per weight; the probe gives reg-lut 1.23× with Vec-LUT's partials in L1) and partly the spill (12–14% of Vec-LUT's loop at real row counts, probe (a)). Critic-checked 2026-12-01.

## 2026-12-02 Snapdragon 8 Elite (QRD8750, Android 16, QDC) — smoke, 1 session [smoke]
Falcon3-1B, llama-bench pp tok/s, r=2, 10 s cooldown, max temp 40 °C. Raw: scripts/android/raw/smoke/.
| cfg | T1 p64 (cpu7) | T8 p64 | T8 p512 |
|---|---|---|---|
| TQ2_0 | 64.0 | 259.6 | 228.7 |
| Vec-LUT | 126.7 | 291.2 | 278.8 |
| reg-lut GT24 | 160.0 | 244.5 | 259.0 |
| reg-lut GT16 | 168.9 | 283.2 | 334.3 |
| Q4_0 (i8mm) | 168.3 | 593.2 | 518.3 |
Sweep (GT16, p512, T8): SHARE 1/2/3/4/8 = 286/232/334/202/200; BALANCE 100/120/150 = 332/327/315.
T2 (cpu6-7): reg16 231 vs Q4 257. T6 (cpu0-5): reg16 294 vs Q4 341.
Probes: lookup 1.46-1.51/cycle @4.30 GHz; STREAM 73 GB/s (1T), 67 GB/s (8T).
PPL (10 chunks, c512): TQ2_0 16.6357; reg-lut run cut off when the device went offline, so bit-exactness on Android is not yet checked.

## x86 two-build kernel test (i7, wsl-dev, 2026-12-02)

Measured. Standalone kernel bench (`bench/kernel_bench_x86.cpp`, g++ -O2 -march=native -ffp-contract=off). The hand dot kernel 2×4 with VNNI and without it (`G5_SDOT_NV=1`, vpmaddubsw + vpmaddwd + vpaddd, unit tests pass). reg-lut W16 GT5 and W8 GT10 shared. 3 interleaved sessions × 7 reps, median of session medians. Session spread: median 12%, max 96% (one cell). Per-cell ms: `results/x86/twobuild_meas.json`.

- dot/rl16 time ratio: VNNI 0.35–0.48 at N = 8, 0.64–0.81 at N ≥ 64. No-VNNI 0.66–0.83 at N = 8, 1.18–1.48 at N ≥ 64. Removing VNNI makes reg-lut W16 the faster kernel at N ≥ 64 in all 12 cells.
- Measured no-VNNI/VNNI slowdown: 1.80 [1.65, 2.00]. The probe rate ratio says 2.23 (vpdpbusd 2.04/cycle, no-VNNI step 0.915/cycle).
- Probe-only model, pre-registered (PREDICTIONS 2026-12-02): ratio error max 130%, median 70%. Null (ratio 1): 190% / 30%. Plain roofline: 127% / 75%. **The model fails the pass bar.**
- Absolute pred/meas, median over 18 cells: VNNI dot 0.71, no-VNNI dot 0.91, rl16 0.47, rl8 0.73. Calculated. The model is optimistic for every kernel, and most for rl16, so the ratio error comes mainly from the LUT side.
- Critic check (2026-12-02): medians and error table reproduce within 1%; GMAC/s uses the real N for every config, so no padding bias. Machine is an i7-1265U (2 P + 8 E cores, hidden by WSL). Runs were not pinned; pinned rl16 3072² N64 1T took 4.2–4.3 ms on fast cores (5.2 ms on one E-core) vs 4.29 ms unpinned, so core placement does not explain rl16 being 2.1× slower than predicted. Clock vs 3.93 GHz and 2T hyperthread sharing unchecked; a clock error would shift all kernels equally. The miss stands and sits in the LUT-side model.

### 8 Elite, dynamic split (G5_DYN), QDC session 2, 2026-12-02 [measured]
Falcon3-1B, llama-bench prefill tok/s (median of 3 reps). Build: NDK, -DREGLUT_GT; reg-lut = G5_LUT=1 G5_SHARE=3. Raw files: scripts/android/raw/dyn/.
Sweep at T8 (p64 / p512): GT16 DYN1 280/394, DYN2 276/378, DYN4 260/362; GT20 257/356, 277/356, 265/333; GT24 234/319, 246/318, 245/304. Best: GT16 DYN=1. Static split (session 1) was 283/334.
Interleaved comparison, 2 sessions (orders were reversed), p8/p64/p512, session 1 | session 2:
| T | tq2 | vlut | reg-lut GT16 DYN1 | Q4_0 (main, i8mm) |
|---|---|---|---|---|
| 1 (cpu7) | 57/63/57 \| 57/60/56 | 39/122/110 \| 37/118/106 | 146/164/138 \| 142/160/135 | 118/162/149 \| 118/158/146 |
| 2 (cpu6-7) | 105/109/98 \| 102/105/94 | 64/187/176 \| 62/182/172 | 160/279/228 \| 158/273/223 | 211/283/258 \| 207/278/252 |
| 6 (cpu0-5) | 118/133/129 \| 119/130/129 | 76/244/240 \| 75/244/241 | 68/230/293 \| 66/246/290 | 229/303/305 \| 228/309/306 |
| 8 (all) | 210/231/211 \| 206/225/204 | 82/259/265 \| 80/255/254 | 36/287/355 \| 42/320/348 | 353/534/491 \| 352/532/488 |
reg-lut / Q4_0, p512 [calculated]: T1 0.93, T2 0.88, T6 0.95, T8 0.71. At p8, reg-lut beats Q4_0 at T1 (1.22) but collapses at T6/T8 (36-68 tok/s): with N=8 there is one tile, and DYN=1 gives one work unit, so one thread does all of it. Session spread is under 10% except reg-lut p64 T8 (11%).
Perplexity on the device (wiki.test.raw, c512, 10 chunks, -t 4) [measured]: TQ2_0 16.6357 ± 1.030, reg-lut DYN1 16.6319 ± 1.028. These are within noise; the gap comes from reg-lut's own activation quantization, as on the Mac.

### Why reg-lut W16 is slower than predicted on the i7 (diagnosis, 2026-12-02)

- Measured: cycles per lookup from the bench's own ns/lookup field × 3.93 GHz. rl16 1.9–4.8, model 1.34. rl8 1.3–2.5, model 1.18.
- Measured: GT sweep, 3072×3072 and 9216×3072, N = 64, 1T pinned to cpu 0, median of 7 (raw in this section's command; `G5_GT` = 1, 2, 3, 5, 8, 12, 20). ns/lookup falls as a + b/GT. M = 3072: W16 1.605 → 0.475 ns from GT 1 to 12; W8 0.896 → 0.341.
  - Calculated: the per-tile flush costs b ≈ 1.23 ns (≈ 4.8 cycles) for W16 and ≈ 0.61 ns (≈ 2.4 cycles) for W8. This is 2:1, the same ratio as the accumulator bytes per row (W × 4 B, read and written).
  - Past GT 12, W16 gets slower again (0.764 at GT 20): its table, GT × 243 × 32 B = 155 KB, no longer fits the 48 KB L1.
- Measured, independent probe (`scripts/x86/l2rmw.cpp`, `results/x86/l2rmw.txt`): 256-bit read-modify-write runs at 67 B/cycle in L1 (32 KB) and 31–35 B/cycle at 96–590 KB (L2).
  - Calculated: the W16 accumulator is M × 16 × 4 B = 196 KB at M = 3072, so it lives in L2. One row's flush moves 128 B, which is ≈ 3.9 cycles at 33 B/cycle. That is about 80% of the measured 4.8.
  - The model prices the flush as 8/GT L1 uops (≈ 1.6 uops at GT 5) and has no L2 term.
- Also found: the same probe's dependent-add clock reads 4.61 GHz single-core, against F_MIX 3.93 GHz used by the model. A wrong clock shifts every kernel equally, so it does not explain the reg-lut/dot gap, but it does change every absolute cycle count above by up to 17%.
- Status: an explanation found after the test, not a validated fix. Adding an L2 flush term priced from this probe would change the model after seeing the data. It needs a fresh pre-registered test on cells not yet measured.

## x86 model revision 2, fresh-cell test (i7, 2026-12-02)

Measured on 36 reg-lut cells never timed before (`results/x86/l2_meas.json`, raw `l2_raw.txt`): 2048×8192, 8192×2048 and 4096×4096; N = 32 / 128; 1T on cpu 0, 2T on cpus 0 and 2; W16 GT3, W16 GT8 and W8 GT5, plus the VNNI dot kernel. 3 sessions × 7 reps, median of session medians, session spread median 7%. The predictions were frozen first (`results/x86/l2_pred.json`, PREDICTIONS 2026-12-02).

- Absolute reg-lut time error (calculated): the revised model (with the L2 flush term) has max 50% and median 15%. The old model has max 62% and median 44%. The revised model is closer on 34 of 36 cells.
- dot/reg-lut ratio error: revised max 38%, median 15%; null (ratio 1) max 87%, median 59%. **Beats the null by 2.3× on max error, so it passes the THEORY item 6 bar on this test.**
- W16 GT8 beats GT3 in all 12 cells, as predicted.
- The remaining error is in the 2T cells. 34 of 36 reg-lut cells, and the dot kernel, gain only 1.30–1.87× from 1T to 2T on this 15 W chip (dot 2T prediction errors up to 43%). The exceptions are W16 GT3 and GT8 at 8192×2048 N32, at 2.05× and 2.25×. The model assumes linear core scaling. At 1T alone: max 31%, median 11%. At 2T: max 50%, median 30%.
- Roofline baseline, added after the critic check (calculated; W16 cells only, because the roofline has no W8 form): dot/reg-lut ratio error is 120% max and 66% median for the roofline, against 36% and 10% for the revised model. Unlike the two-build test, the model separates from the roofline here.
- Critic check: the medians and every error number reproduce. cpus 0 and 2 are distinct physical cores. The L2 term reads only the probe file. Pre-registration is plausible but not provable: the prediction file was written at 02:30 UTC and the raw file last written at 02:40 UTC, but the raw lines carry no timestamps. Future runs should stamp each line.

## Fresh-cell tests of the ARM model revision and x86 revision 3 (2026-12-02)

Probes (measured): `results/orin/probe/l2rmw_scale.txt` (`scripts/arm/l2rmw_neon.cpp`, cores 2/3, 3 sessions): Orin 1.51 GHz; accumulator read-modify-write 25.6 bytes/cycle at 1T (128 KB–1 MB), 24.3 (512 KB) and 21.0 (1 MB) per thread at 2T; L1 lookup rate at 2T = 1.02× of 1T per thread. `results/x86/scale2t.txt` (`scripts/x86/scale2t.cpp`, cpus 0/2): i7 4.61 GHz single-core; per-thread lookup rate at 2T = 0.89 of 1T; L2 RMW 153 / 147 bytes/ns at 1T / 2T.

Orin (calculated vs measured; `model/predict_arm_l2.py`, raw `results/orin/arm_l2_raw.txt`, `bench_r3`, g++ 11.4 -O3 -mcpu=native; 2560×6912, 6912×2560, 5120×5120 × N 8/16/64 × T 1/2 × tile 16/24 groups, median of 3 sessions × 5 reps): revised max abs. error 21%, median 13%; old variant A 23% / 12%; lookup roofline 33% / 23%. G16 cells mostly over-predicted (−6% to +21%, 17 of 18 over), G24 all under-predicted (−7% to −21%): measured G24 is 1.19× slower than G16; the model predicts 0.93×. The L2 term did not improve accuracy.

i7 (`model/predict_x86_r3.py`, raw `results/x86/r3_raw.txt`; 2560×6400, 6400×2560, 5120×5120 × N 32/128 × T 1/2 × W16 GT3, W16 GT8, W8 GT5): revision 3 max 48%, median 23%; revision 2 on the same cells 47% / 18%. 1T median 16% (r3) vs 10% (r2); 2T median 28% for both; all 12 W16 2T cells run slower than predicted (by 11–48%). Dot/reg-lut ratio: r3 max 28% vs null 93%.

Critic (separate agent): pre-registration timestamps precede all raw lines and hashes match; all numbers recomputed and confirmed; one range corrected (above). The measured clock lowering 1T accuracy is consistent with revision 2's low clock standing in for an unmodelled cost (inference, not identified).

## Lookup rate vs table footprint (post-hoc diagnosis of the GT error, 2026-12-02)

Measured, single pinned core, 2 runs × 7 reps, median. Probe walks the reg-lut access pattern (per row block, 16 random lookups into each of GT groups of 243 entries). Sources: `scripts/arm/tabfoot_neon.cpp` → `results/orin/probe/tabfoot.txt` (g++ -O3 -mcpu=native, core 2); `scripts/x86/tabfoot.cpp` → `results/x86/tabfoot.txt` (g++ -O3 -mavx2, cpu 0).

| Board | Table KB (GT) | lookups/ns |
|---|---|---|
| Orin (16 B rows, L1D 64 KB) | 15–46 (GT 4–12) | 1.65–1.70 |
| | 60.8 (GT 16) | 1.59 |
| | 75.9 (GT 20) | 1.28 |
| | 91.1 (GT 24) | 1.11 |
| | 121.5 / 182.2 (GT 32 / 48) | 0.92 / 0.69 |
| i7 (32 B rows, L1D 48 KB) | 22.8–30.4 (GT 3–4) | 3.26–3.38 |
| | 38.0–45.6 (GT 5–6) | 2.59–2.75 |
| | 60.8 (GT 8) | 2.37–2.41 |
| | 91.1 (GT 12) | 2.04–2.09 |

Calculated: Orin G24 lookups run 1.43× slower than G16 (1.59 / 1.11); the model prices both at one L1 rate and predicts G24 at 0.93× the G16 time, measured 1.19×. Scaling the model's G24/G16 ratio by 1.43 gives 1.33×: direction fixed, size overshoots (other kernel costs do not slow down). On the i7, W16 GT8 lookups run 1.39× slower than GT3 (3.33 / 2.39), while the model's R_IDX comes from a 32 KB table — consistent with the W16 GT8 cells being the largest under-predictions. Post-hoc: not a test. Any model that uses footprint-dependent rates must be pre-registered on fresh cells.

### 8 Elite, QDC session 3, 2026-12-02 [measured]
Two interleaved sessions in reversed order with a 10 s cooldown. Falcon3-1B. reg-lut is GT16 DYN1 with the few-tile split-K fallback. Prefill is p8/p64/p512 and decode is tg128, all in tok/s, given as s1 / s2. Raw files: `scripts/android/raw/s3/`.

| T | TQ2_0 p8/p64/p512, tg | Vec-LUT p8/p64/p512, tg | reg-lut p8/p64/p512 | Q4_0 p8/p64/p512, tg |
|---|---|---|---|---|
| 1 | 57/63/59, 37.0 · 56/58/54, 33.4 | 39/122/109, 5.0 · 36/112/102, 4.7 | 126/164/138 · 117/154/130 | 118/162/149, 33.1 · 113/150/140, 31.4 |
| 2 | 104/108/97, 54.7 · 97/99/90, 50.1 | 63/185/176, 7.9 · 60/177/164, 7.4 | 233/273/224 · 219/256/212 | 209/280/254, 51.0 · 199/267/243, 48.3 |
| 6 | 118/133/129, 62.9 · 118/133/128, 62.4 | 75/243/240, 10.1 · 75/243/230, 9.7 | 214/316/291 · 229/314/272 | 232/309/304, 56.5 · 230/309/305, 56.5 |
| 8 | 206/226/202, 82.5 · 199/213/181, 75.9 | 79/250/245, 9.6 · 81/246/233, 9.2 | 130/303/337 · 67/253/327 | 353/525/361*, 62.5 · 349/517/449, 61.6 |

\* Q4_0 p512 T8 s1 ran with the device at 89.6 °C; s2 and session 2 measured 449–491.
- Decode: reg-lut falls back to TQ2_0 at N=1. Measured: TQ2_0 beats Q4_0 at every thread count, by 1.09× at T1 and 1.27× at T8 (calculated). Vec-LUT decode is 5–10 tok/s.
- At p8, reg-lut beats Q4_0 at T1 (1.07×) and T2 (1.10×) and ties at T6. T8 p8 is unstable (67–130).
- p64 at T6: reg-lut 315 vs Q4_0 309, a tie or a small win.
- **Phase ablation (G5_ABL), p512, 1 run each.** full / skip-build / skip-lookup: T1 124/137/368, T6 277/302/851, T8 344/378/832.
  - Lookup share of the time (calculated): 0.66 at T1.
  - Scaling T1→T8: full 2.8×, skip-build run 2.75×, lookup time (full minus skip-lookup, calculated) 3.14×, everything except lookup (skip-lookup) 2.26×.
  - So both the lookup and the remaining work (quantization and other model ops) scale poorly across the two clusters. The other model ops at T8 run at 832 tok/s, which caps the reg-lut T8 ceiling.
- Perplexity at -t 8 (10 chunks): reg-lut 16.6319, identical to the reg-lut T1 run on the device.

## Footprint-aware model revisions, fresh cells (2026-12-02)

Pre-registered at 2026-12-02T03:07:42Z (PREDICTIONS). The first timing line is at 03:09:24Z. Raw data: `results/orin/arm_fp_raw.txt` and `results/x86/r4_raw.txt`. Measured medians: `results/orin/arm_fp_meas.json` and `results/x86/r4_meas.json`. Each cell is the median of per-session medians over 3 sessions. Scoring: `model/predict_arm_fp.py score` and `model/predict_x86_r4.py score`. Numbers were recomputed independently by a critic agent.

- **Orin** (54 cells, G16/G32/G48, all correct): the table-footprint revision has max error 42% and median 23%. The previous revision had 47% / 26%, and the roofline 54% / 37%. It picks the fastest tile in 18 of 18 groups; the previous revision predicted bigger tiles faster in every group. Measured: G32 runs 1.30–1.53× the G16 time and G48 1.50–1.91× (corrected 2026-12-02 from a paper-script recompute). The model still over-predicts: G16 by about +20% (+10% at 2 threads) and G48 by +18% to +42%. The probe's slowdown (G48 2.41×) overstates the kernel's slowdown.
- **i7** (40 of 60 cells): revision 4 has max error 37% and median 17%. Revision 3 had 52% / 28%. Median at 1 thread: 12.8% vs 21%. At 2 threads: 28% vs 33%. It picks the fastest W16 tile in 5 of 8 groups (one of them a tie). The 4480×4480 shape produced no output. A manual rerun printed "kernel refused", but the run itself kept no stderr. Revision 4 predicts about 14% above revision 3 on both the missing shape and the timed shapes, so leaving that shape out should not tilt the comparison between the two.
- **Session drift:** the median drift is small (Orin +0.3%, i7 +1.5%, session 3 vs session 1), but single cells range from −25% to +58%. i7 times are printed to 0.1 ms, which is about 2% resolution on the ~5 ms cells.

### 8 Elite, QDC session 4, 2026-12-02 [measured]
Third interleaved session of the session-3 matrix (Falcon3-1B, same binaries, kernel order as session 1), on a new booking. Raw in `scripts/android/raw/s4/`; medians over 3 sessions in `results/8elite/phone_summary.json` (`python3 scripts/android/summarize.py`).
- Medians, tok/s, p512 T1/T2/T6/T8: RegLUT 136/222/286/327; Q4_0 (i8mm) 148/252/305/448; Vec-LUT 109/172/240/243; TQ2_0 59/97/129/202.
- RegLUT/Q4_0 (calculated): N=8 1.03/1.06/0.99/0.19; N=64 1.01/0.96/1.02/0.49; N=512 0.92/0.88/0.94/0.73.
- T8 N=8 RegLUT: sessions 130/67/65, repeats 76/74/93 — the most variable cell; median 67 is below Vec-LUT (81) and TQ2_0 (206). On one cluster RegLUT is the fastest ternary kernel in every cell.
- Decode tg128 T8: TQ2_0 82.5 vs Q4_0 61.6 (1.34×, calculated).
- Scaling T1→T8 p512 (calculated, medians): RegLUT 2.40×, Q4_0 3.03×.
- Q4_0 perplexity T8, 10 chunks c=512: 16.70 ± 1.04.

## Snapdragon 8 Elite, QDC sessions 5–6 (2026-12-02)
Source: `results/8elite/phone_summary.json` (sections `session5_falcon1b` and `session6_bitnet2b4t`), `results/8elite/twobuild_N_summary.json` and `results/8elite/arm_model.json`. Runs used llama-bench -r 3 with taskset T1=80 and T6=3f. Each value is the median of 2 interleaved sessions; the sessions agree within about 2%. All tok/s values are measured; all ratios are calculated.
- Probes (measured): clock 4.07 GHz; indexed lookup 1.55 per cycle; SDOT 4.00 per cycle; smlal pair 1.82 per cycle; 1T DRAM 74 GB/s.
- Hand kernels, dot/LUT time (measured, 3 sessions, 1T, cpu7). SDOT: 4096² 1.07–1.09, 14336×4096 1.13, 4096×14336 1.14–1.15. No-SDOT: 1.93–2.05, 2.14–2.16, 1.91–1.94.
- Model error on the held-out N=16 and N=64 cells (calculated, max/median). Variant C: SDOT 5%/2%, no-SDOT 17%/11%. Variant A: 20%/16% and 9%/4%. Null model: 13%/11% and 54%/50%.
- Falcon3-1B prefill, tok/s at N=8/16/64/512:
  - T1: Q4_0 (i8mm) 118.4/152.2/160.4/148.3. Q4_0 without i8mm 103.5/125.6/131.0/121.8. RegLUT 126.6/147.5/163.6/136.9.
  - T6: Q4_0 (i8mm) 231.4/305.4/308.1/303.8. Q4_0 without i8mm 200.4/247.8/250.0/244.5. RegLUT 226.5/261.0/312.9/291.3.
  - T6 N16 only: TQ2_0 127.6, Vec-LUT 136.1.
- Ratios (calculated): Q4_0 without/with i8mm is 0.80–0.87 across all cells. RegLUT over Q4_0 without i8mm at N512 is 1.12 at T1 and 1.19 at T6. RegLUT over Q4_0 with i8mm at N64 is 1.02 at T1 and 1.02 at T6.
- BitNet b1.58 2B4T prefill, p512 T6 (measured): RegLUT 151.2, Q4_0 149.4, Vec-LUT 122.0, TQ2_0 67.6. RegLUT over Q4_0 is 1.01, within noise.
- Session 7, Falcon3-3B and 7B, p512 T6, 2 interleaved sessions, median (measured, `results/8elite/phone_summary.json` key `session7_falcon3b7b`, raw `scripts/android/raw/s7`). Q4_0 and I2_V_4 were requantized on the phone from TQ2_0; sha256 matches the Mac files.
  - 3B: RegLUT 144.2, Q4_0 (i8mm) 151.8, Q4_0 (no i8mm) 120.7, Vec-LUT 121.4, TQ2_0 61.7. RegLUT over them (calculated): 0.95, 1.19, 1.19, 2.34.
  - 7B: RegLUT 55.2, Q4_0 (i8mm) 54.3, Q4_0 (no i8mm) 42.7, Vec-LUT 48.6, TQ2_0 23.3. RegLUT over them (calculated): 1.02 (tie, inside the spread), 1.29, 1.14, 2.37.
