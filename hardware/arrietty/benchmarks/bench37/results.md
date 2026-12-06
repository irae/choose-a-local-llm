# Run 37 results

## Scout

Only llama.cpp passed the scout. Strata's native arena and lower-RAM loading path both triggered the swap-growth stop before the first HTTP completion. It produced no KV comparison, usable depth, or smoke result.

Pinned `unsloth/Qwen4-35B-A3B-GGUF:UD-IQ3_S` at `85a51187d937d87d799be9a10fa30732ee31432c`, one slot, RTX 5060 Ti, text only, no speculation. Llama.cpp CUDA b13007 (`8f50b1db9`), 32768 allocated tokens, 4096 MiB requested expert cache (4093.25 MiB actual). The logs show CPU-mapped 14800 MiB of host expert weights and lazy reads of the SSD-backed 10986 MiB PLE tensor. Both primary K/V and index K used the requested type on CUDA0. Cold matched code input after warmup, 128 output tokens, temperature 1.0, top-p 0.95, top-k 20, min-p 0. Server reported zero cached tokens. Free VRAM and RSS are the minimum and maximum sampled over the request; RSS includes file-backed pages.

| KV | Effort | Input / output tokens | TTFT (s) | Prefill (tok/s) | Decode (tok/s) | Min free RTX (MiB) | Max server RSS (MiB) | Swap Δ (MiB) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| q8_0 | high | 4081 / 128 | 9.35 | 436.88 | 55.27 | 8911 | 18603.3 | 0 |
| f16 | high | 4081 / 128 | 9.40 | 434.33 | 50.10 | 8545 | 19064.0 | 0 |
| q8_0 | high | 16379 / 128 | 35.82 | 457.43 | 52.11 | 8911 | 18978.4 | 0 |
| f16 | high | 16379 / 128 | 35.63 | 459.89 | 53.53 | 8545 | 19434.5 | 0 |
| q8_0 | off | 4080 / 128 | 8.56 | 477.04 | 51.77 | 8911 | 18985.4 | 0 |
| f16 | off | 4080 / 128 | 9.40 | 434.40 | 56.14 | 8545 | 18859.6 | 0 |

High-effort cells reached the cap in reasoning. Thinking-off cells had answer text and no reasoning text. The first q8_0 run was slower at 16K while Strata derivation was active (378.80 prefill, 51.68 decode); this table uses the repeat without conversion load. On matched high-effort cells, f16 did not reach a 20% gain. The q8_0 allocation ladder passed 65536, 131072 and 262144, each with a short 4079-token input, not a depth claim.

| Allocated context | Requested cache (MiB) | Input / output tokens | TTFT (s) | Prefill (tok/s) | Decode (tok/s) | Min free RTX (MiB), whole cell |
|---:|---:|---:|---:|---:|---:|---:|
| 65536 | 4096 | 4079 / 128 | 8.59 | 475.07 | 54.47 | 8421 |
| 131072 | 4096 | 4079 / 128 | 8.65 | 471.89 | 53.65 | 7361 |
| 262144 | 4096 | 4079 / 128 | 8.63 | 472.93 | 55.14 | 5115 |
| 262144 | 8192 | 4079 / 128 | 7.81 | 522.52 | 67.88 | 1017 |

All allocation cells had flat swap. The 8192 MiB request improved short-probe decode by 23% at the same allocation. Keep that q8_0 configuration for the sweep, subject to the 200 MiB peak guard at depth. Keep the 4096 MiB configuration as the fallback if the larger cache fails the guard.

## Strata blockers

| Requested KV | Configuration | Outcome |
|---|---|---|
| int8 | v0.2.28, q4_lite 0.1.75.1 CUDA 13, control 0.1.75.2, 32768, 200 MiB reserve, arena, mmap PLE | 0 → 11.42 MiB swap during startup; stopped before readiness. |
| int8 | Same release/weights, 32768, 512 MiB reserve, resident CPU complement, no prefill borrow, direct PLE | 11.42 → 11.86 MiB swap during GPU cache fill; stopped before readiness. |
| fp16 | Not run | Both int8 startups triggered the engine-wide swap-growth stop. |

No inference comparison across engines is valid. See `state.md` for startup flags, conversion details, and evidence paths.

## Depth and smokes

**Deepest clean measured cell: 16K, not 256K.** The 16K speed prompt contained 16406 tokens, and the separate 16370-token sentinel prompt returned the exact code. The 32K attempt stopped at swap growth before decoding. The 262144-token setting only passed allocation plus a 4079-token scout probe.

Llama.cpp CUDA b13007, q8_0, 262144 allocated, 8192 MiB requested expert cache (8190.71 MiB actual). Cold stdlib source, `llama-benchy` 0.4.0, one run per depth, high effort, same sampling as scout. Prefill/decode rates and counts below are from the engine. TTFT is client-side. The separate cold sentinel request used thinking off. VRAM/RSS include both requests at each successful depth.

| Target | Speed input / output | TTFT (s) | Prefill (tok/s) | Decode (tok/s) | Sentinel input / result | Min free RTX (MiB) | Max server RSS (MiB) | Swap Δ (MiB) |
|---:|---:|---:|---:|---:|---|---:|---:|---:|
| 4096 | 4118 / 128 | 8.33 | 494.51 | 69.30 | 4087 / exact | 1017 | 18994.9 | 0 |
| 16384 | 16406 / 128 | 24.76 | 662.94 | 69.72 | 16370 / exact | 1017 | 19679.9 | 0 |
| 32768 | 32790 / 0 | — | — | — | Not completed | 1017 | 20065.9 | +0.074 |

This is a memory stop, not a CUDA allocation failure, speed floor, or proven model limit. No second llama.cpp launch or cache-size fallback was allowed after swap growth. The 64K, 128K, 192K, and near-256K sweep cells and both smokes remain unrun. Both engines stopped; no serving recommendation was verified in the first scout. The recovery results below supersede that stop.

## Recovery — 2026-12-06

Llama.cpp passed both coding smokes on the measured 16K arm. Strata reached a clean HTTP completion and 4K code prefill with mmap experts and direct SSD PLE. The inactive llama.cpp weight file had been advised out of the file cache before those tests. There is no control proving what stopped paging. This is not a matched engine comparison or a deep-context ceiling.

Weights, quant and builds are unchanged. Llama.cpp b13007, one slot, q8_0 K/V, 32768 allocated context, 4096 MiB requested expert cache (4092.62 MiB actual), `-b 512 -ub 64 --n-cpu-moe 32`. The last eight routed layers use CUDA, while 11952 MiB of expert weights remain mapped on the host. Strata v0.2.28, engine 0.1.75.1 and control 0.1.75.2; fixed 768 requested expert slots (864 actual, 1.22 GiB), 512-token prefill, exact GGUF experts via mmap, direct SSD PLE, conversation cache off, no prefill borrowing, GEMM warm-up off. Both used cold code, high reasoning, temperature 1.0, top-p 0.95, top-k 20, min-p 0, no drafts. The Strata probes used a 16-token output cap to test safe startup. They are not the 128-output scout matrix.

| Engine / KV | Allocation | Input / output | TTFT (s) | Prefill (tok/s) | Decode (tok/s) | Min free RTX (MiB) | Paging |
|---|---:|---:|---:|---:|---:|---:|---|
| llama.cpp q8_0 | 32768 | 16379 / 128 | 104.81 | 156.30 | 60.33 | 6121 | Flat through 16K probes |
| Strata int8 | 8192 | 147 / 16 | 8.93 | 16.6 | 18.4 | 11243 | Flat |
| Strata int8 | 8192 | 4080 / 16 | 15.72 | 260.1 | 33.6 | 11243 | Flat |
| Strata int8 | 32768 | 147 / 16 | 1.84 | 81.5 | 34.7 | 10959 | Flat |
| Strata fp16 | 8192 | 147 / 16 | 1.83 | 81.5 | 35.1 | 11165 | Flat |
| Strata fp16 | 32768 | 147 / 16 | 1.88 | 79.5 | 35.0 | 10649 | Flat |

The separate llama.cpp 16366-token sentinel returned the exact value with thinking off. Paging started after both 16K probes, at the first smoke launch. A fresh launch with a read-only evaluator cache mount passed both smokes without paging. `pswpin` and `pswpout` stayed flat, at 0 and 4938 respectively. The Strata smoke attempt followed the quick tests after 16K recall passed.

| Gate | Config | Result | Verdict |
|---|---|---|---|
| EvalPlus smoke | llama.cpp 32K q8_0, high, 8192 reasoning / 16384 total cap | 4 base and 4 plus passes, 0 empty, 0 forced, 2274 output tokens | Smoke complete; no matched quality verdict |
| `xtend` fixture | Same llama.cpp server, Pi 1.8.0, high, 16384 window / 8192 keep | 8 valid tool calls, 0 errors, 1 clean commit, no loop, 20 s. Independent merge and dependency checks passed. | Pass |
| `xtend` fixture | Strata int8, 32768 allocated, 3455 slots, p2048, Pi 1.8.0, same window and keep | 6 parsed calls, 0 commits, uncommitted edits. Guard stopped on +5861 host `pswpout` pages; Pi received `ECONNRESET`. | Interrupted by paging; no harness verdict |
| EvalPlus smoke | Strata int8, 32768 allocated, 3455 slots, p2048, high, 8192 reasoning / 16384 total cap | 4 base and 4 plus passes, 0 empty, 0 forced, 2351 output tokens. All four generations were clean. CPU scoring completed after a host paging stop of the idle server. | Same counts as llama.cpp; not an end-to-end clean-memory cell |
| `xtend` retry | Same Strata settings with `--prompt-cache 0`, Pi 1.8.0, high, 16384 window / 8192 keep | 9 parsed calls, 1 test command error (fixture constructor undeclared), 1 clean commit, no loop, 27 s. Independent semantic verifier passed. | Pass; no paging |

### Strata 32K short tuning

The best measured Strata setting is int8 with 3072 requested expert slots and prefill 2048. It verified 16K input on a 32768 allocation, 32K on 65536, 64K on 98304, and 128K on 262144. The 16-token output cap in the quick tuning table only supports a short profile, not a long decode claim. All rows used identical code, high effort and sampling. The engine reported no prompt reuse and no drafts.

| KV | Cache requested / actual slots | Prefill chunk | TTFT (s) | Prefill (tok/s) | Decode (tok/s) | Min free RTX (MiB) | Paging |
|---|---:|---:|---:|---:|---:|---:|---|
| int8 | 768 / 864 | 512 | 14.43 | 283.5 | 34.3 | 10959 | Flat |
| fp16 | 768 / 864 | 512 | 14.86 | 275.2 | 35.3 | 10649 | One isolated page-in; no swap-out |
| int8 | 3072 / 3455 | 512 | 11.20 | 365.5 | 36.2 | 7215 | Flat |
| int8 | 3072 / 3455 | 1024 | 6.67 | 614.3 | 36.1 | 7063 | Flat |
| int8 | 3072 / 3455 | 2048 | 4.23 | 970.9 | 36.0 | 6757 | Flat |

Keep int8 as the provisional KV choice. FP16 did not gain 20% on these short probes. The 8192 cold-cache and warm-cache tiny probes do not establish a KV speed delta.

At 32768 allocation, the same int8/3455-slot/p1024 setup stopped during the 16378-token request. The last progress message showed 10240 input tokens processed. Host `pswpout` rose by 4855 pages while 7065 MiB of RTX VRAM remained free. There was no decode or sentinel result on p1024 at 16K, so there is no matched speed baseline at that depth. Increasing allocation alone to 65536 passed the 4080-token probe: 6.74 s TTFT, 608.2 prefill, 35.7 decode, 6685 MiB free RTX, flat host paging and PSI. The engine logged 47726.0 MB of expert reads and 200.4 MB of OS storage reads for that request. Allocation is not usable depth.

At 32768 allocation and p2048, the 16378-token prompt completed 128 reasoning tokens at 1169.9 prefill / 62.9 decode tok/s, 14.03 s TTFT. A separate 16367-token thinking-off request returned the exact sentinel. Minimum free RTX was 6757 MiB. Paging counters were flat. The engine logged 91249.3 MB of expert reads and 460.1 MB of OS storage reads for the speed request. At the matched 4080-token prompt, p2048 reduced expert reads to 30472.8 MB; OS storage reads were 205.7 MB. These are measured read volumes, not RAM or VRAM allocations.

On 65536 allocation, p2048 passed the 32749-input/128-output cold probe at 1117.2 prefill / 51.8 decode tok/s, 29.37 s TTFT. The separate 32756-input sentinel returned the exact code with zero reasoning. Minimum free RTX was 6379 MiB, with flat paging. The speed probe logged 177094.4 MB of expert reads and 1139.3 MB of storage reads. This verifies 32K usable depth, not 64K input. On 131072 allocation, the 65526-input prefill stopped after the last log at 59392 input tokens. The host guard saw three consecutive page-in samples (+13 pages total, zero new swap-out). Free RTX was 5625 MiB. Host PSI did not rise. No speed or sentinel result at 64K on that allocation. The 98304 allocation retried the exact 65526-token speed prompt and passed at 1125.9 prefill / 55.8 decode tok/s, 58.28 s TTFT. The separate 65529-token request returned the exact sentinel. Free RTX reached a minimum of 6001 MiB. No swap-out and one isolated page-in. This verifies 64K prompt depth without sustained paging.

The separate `--ssd-experts` diagnostic used unbuffered SSD expert reads, not the mmap baseline. Its 147-input/16-output probe passed without paging at 32.9 prefill / 7.2 decode tok/s, with 7063 MiB free RTX. It issued 15984.3 MB of OS storage reads for 15828.8 MB of expert reads. It is not a serving candidate.

### Ordered depth rungs

The profiles use cold standard-library code, 128 high-effort output tokens and a separate cold thinking-off recall check. The allocation is not counted as a depth result. The 4K fit gate warmed each backend but is not a depth rung.

| Engine / KV | Allocation | Speed input / output | TTFT (s) | Prefill / decode (tok/s) | Sentinel input / result | Min free RTX (MiB) | Paging |
|---|---:|---:|---:|---:|---|---:|---|
| Strata int8, p2048 | 262144 | 131065 / 128 | 116.06 | 1130.3 / 64.3 | 131064 / exact | 4109 | No swap-out; one isolated page-in in each request |
| Strata int8, p2048, smaller bracket | 262144 | 163829 / 128 | 148.16 | 1106.8 / 56.1 | 163827 / interrupted at 159744 | 4109 | Flat on speed; +651 host swap-out pages on recall |
| Strata int8, p2048 | 262144 | 196590 / not completed | — | — | Not run | 4109 | +1957 host swap-out pages during prefill; last logged 77824 inputs |

The 128K speed request recorded 614512.2 MB of expert reads and 2950.1 MB of storage reads. The 160K speed-only request recorded 779476.8 MB and 3917.9 MB, respectively. Reported expert volume counts repeated reads of the same mmap pages. It is not file size or resident memory. Strata's deepest verified speed-and-recall result is 128K. Paging during the 160K and 192K requests is not a model capacity or GPU OOM finding. Near-256K was not attempted after the failed 192K rung.

See `state.md` for the startup blocks, file-cache evidence and exact launcher paths. `results/recovery-cells.tsv` records per-launch memory extrema and paging/PSI deltas.

### Pressure-guard follow-up (10:56–11:53 -03)

New owner guard: a cell stops only for at least 64 MiB of global swap-out in 30 s, swap growth in the run scope, MemAvailable below about 4 GiB, sustained full host PSI, OOM or a GPU fault. Small host-only page-in/out is logged but does not stop a cell.

| Engine / config | Allocation | Speed input / output | TTFT (s) | Prefill / decode (tok/s) | Sentinel input / result | Min free RTX (MiB) | Paging |
|---|---:|---:|---:|---:|---|---:|---|
| Strata int8, p2048, 6 GiB pageable resident budget | 262144 | 131065 / 128 | 107.22 | 1222.4 / 56.2 | 131064 / exact | 4107 | Under guard |
| same | 262144 | 163829 / 128 | 134.24 | 1220.4 / 59.7 | 163827 / exact | 4107 | Under guard |
| same | 262144 | 196590 / 128 | 161.17 | 1219.8 / 73.5 | 196592 / exact | 4107 | Under guard |
| same | 262144 | 260081 / 128 | 218.06 | 1192.7 / 72.5 | 260080 / exact | 4107 | Under guard; swap 370→432 MiB over 19 min |
| llama.cpp q8_0, cache 4096, `--n-cpu-moe 32 -b 512 -ub 64` | 98304 | 65526 / 128 | 519.04 | 126.2 / 43.2 | 65529 / exact | 5241 | Under guard; swap flat at 583 MiB |

Strata logged `allocating 6.00 GiB pageable resident cache complement … ready: resident 6.00 GiB, pinned 0.00 GiB`, which covers 4250 of the 9.58 GiB of experts not held in the GPU cache. It did not fall back to file-only reads. Minimum MemAvailable was 16.2 GiB, and peak server-tree RSS was 21.7 GiB, mostly from mapped file pages. The full pageable `--resident-experts` complement tripped the guard at boot, with 102 MiB of global swap-out in 30 s, so it does not qualify. Strata's deepest verified speed-and-recall result is near-256K (260K input), using the 6 GiB budget arm.

Llama.cpp at 131072 allocation tripped the guard on two boots, with about 75 MiB of load-time swap-out each time. Allocation 98304 booted clean. The 64K rung needed a 10-minute cap; the earlier rc=124 was a timeout. A 128K rung cannot run on that allocation and the lane had no time for it, so the deepest llama.cpp result is 64K.

Strata KV A/B (int8 vs fp8, 32K mmap baseline) is blocked. Two fresh boots per arm each stopped on sustained full host PSI (4–12% avg10) during cold mmap reads. Swap-out was +5041 pages on int8 and +1771 on fp8, MemAvailable stayed above 24 GiB and free RTX was 6759 MiB. There is no speed result. The engine command line shows `--kv fp8`, but no fp8 request completed to confirm the runtime path.

### Strata KV A/B on the budget6 configuration (11:56–11:59 -03)

Fresh boot per arm, in the order int8, fp8, int8. Settings: 262144 allocation, 3072 requested / 3455 actual slots, p2048, direct PLE, `--resident-budget-gib 6`, `STRATA_RESIDENT_PIN=0`. Apart from `--kv`, the configs are byte-identical. Each arm ran a 512-token warm request (discarded), then cold 4K and 16K requests with high effort and 128 output tokens, using the same corpus files as earlier runs. Guard v3 logs PSI only. A global swap-out of at least 64 MiB in 30 s stops a cell only when MemAvailable is below 8 GiB. No guard fired.

| Arm | 4K TTFT (s) | 4K prefill / decode | 16K TTFT (s) | 16K prefill / decode | Min free RTX (MiB) | Min MemAvailable (GiB) | Swap used (MiB) | Max full PSI avg10 |
|---|---:|---:|---:|---:|---:|---:|---|---:|
| 1 int8 | 4.78 | 857.6 / 60.9 | 13.04 | 1258.9 / 69.1 | 4107 | 16.9 | 559.7→629.7 | 11.3% |
| 2 fp8 | 4.20 | 977.2 / 62.0 | 15.20 | 1079.6 / 71.9 | 4107 | 17.0 | 584.6→616.6 | 7.0% |
| 3 int8 | 3.72 | 1103.7 / 58.0 | 12.66 | 1297.1 / 82.4 | 4109 | 17.2 | 616.6→616.8 | 3.1% |

The fp8 16367-token thinking-off sentinel returned the exact answer. Run-scope swap and engine `VmSwap` stayed at zero in every arm.

At 16K, int8 is faster. Its prefill beat fp8 by 17–20% in both runs and its TTFT was 14–17% lower. Decode at 16K was within run-to-run noise. At 4K, the results are a tie. The two int8 runs (858 and 1104 tok/s prefill) bracket fp8 (977), and decode differed by less than 5%. Arm 1 ran first after an idle period and paged more (+26006 `pswpout` pages, against +14339 and +3518 in arms 2 and 3). This probably explains its slow 4K result. Every figure is a single sample. fp8 uses the same KV bytes as int8, so VRAM is identical. Keep int8. Per-request data is in `results/kvab3-cells.tsv`.
