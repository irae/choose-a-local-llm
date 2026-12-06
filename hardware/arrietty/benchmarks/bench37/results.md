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

This is a memory stop, not a CUDA allocation failure, speed floor, or proven model limit. No second llama.cpp launch or cache-size fallback was allowed after swap growth. The 64K, 128K, 192K, and near-256K sweep cells and both smokes remain unrun. Both engines stopped; no serving recommendation was verified.
