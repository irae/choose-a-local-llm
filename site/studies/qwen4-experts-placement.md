# Qwen4 experts placement

When all routed experts sit in pinned host RAM and the GPU expert cache is sized by measurement, both cold prefill speed and usable context go up on a 16 GB GPU. This page documents my placement method, the measured curves on the [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) and the open runs.

## Findings

- **Pinning all routed experts in host RAM and sizing the GPU cache improves speed and context headroom.** With the experts out of a pageable pool, cold `260K` prefill rose by `92%` and decode by `21%`. The smallest GPU cache above `90%` of the safe peak speeds leaves gigabytes of VRAM for deeper context.
- **Check the effective prefill chunk and strict exact recall at every step.** The runtime can lower the prefill chunk without notice, which makes false throughput cliffs past the true `p2048` limit. Context allocation also succeeds past the last strict exact-recall pass.

## Method

These runs follow [Speed and Memory](/method/speed-and-memory#tiered-placement-and-gpu-cache-sizing) with four controls:

1. **Pin every routed expert in host RAM.** Disable partial pools and file fallback so every expert stays resident in pinned RAM. Hold direct NVMe reads for the auxiliary n-gram table constant.
2. **Sweep GPU expert cache at fixed target depth.** Run separate cold boots across increasing cache slots. Plot actual allocated GPU bytes rather than requested GiB, reject any silent prefill-chunk downgrade from the matched `p2048` curve, and stop before a projected step crosses `300 MiB` free VRAM.
3. **Select a safe cache size.** Pick either the largest matched point with at least `300 MiB` free VRAM for maximum speed, or the smallest matched point above `90%` of both safe peaks to keep VRAM free for context growth.
4. **Sweep context depth with separate speed and exact-recall probes.** Run cold `128`-token speed probes and separate thinking-off exact-recall sentinels with zero prompt reuse. Log host `MemAvailable`, scope swap, global paging, and full PSI beside VRAM.

Each cache cell is a single cold boot, so small dips between steps are single-run noise. The comparison of a pinned arena with a larger GPU cache against an earlier pageable pool changes residency and cache size at once. Global host paging still moved when process swap stayed at zero, so neither arm ran with zero paging.

## Measured curves

The charts plot measured cells only. Hover over or tab to any point to see its exact slot count, throughput and VRAM headroom.

<PlacementDepthCharts />

<PlacementSizingChart />

<PlacementClimbChart />

<IstaCacheSizingChart />

<IstaDepthSweepChart />

### Measured arms and key boundaries

The two pinned-RAM arms are separate datasets, with different weights, KV precision, n-gram files and reasoning effort. The scored setups are on the [Qwen4-35B-A3B](/models/qwen4-35b-a3b) page.

| Arm | Matched `p2048` cache | Chosen or tested cache | Cold `260K` prefill / decode | Min free VRAM | Recall and caveats |
|---|---|---|---|--:|---|
| Unsloth `UD-IQ3_S`, `int8` KV, pinned RAM | `1.00` to `8.63 GiB` (12 pts) | `8.50 GiB` safe pick | `2,287.6 / 87.8 tok/s` | 361 MiB | `8/8` pass (`4K` to `260K`); peak `2,304.2` at `8.63 GiB` (`231 MiB` free) |
| Unsloth `UD-IQ3_S`, `int8` KV, `6 GiB` pool | Baseline (`4.87 GiB` cache) | `4.87 GiB` | `1,192.7 / 72.5 tok/s` | 4,107 MiB | `4K`, `16K`, `128K` to `260K` measured; residency and cache both differ vs pinned arm |
| Unsloth `UD-IQ3_S`, `q8_0` KV, `llama.cpp` | Baseline (`8 GiB` MoE cache) | `8 GiB` | `597.9 / 24.5 tok/s` | 1,017 MiB | Lazy `mmap` n-gram; `4K` and `16K` from earlier scout, no `160K` rung |
| ISTA `IQ3_XXS-GSQ-RCO`, `FP16` KV, pinned RAM (separate) | `1.144` to `6.011 GiB` (8 pts) | `3.430 GiB` actual (`3 GiB` req) | `1,809.2 / 91.5 tok/s` | 2,989 MiB | `16/16` exact recall to `382,959` tok (`1,696.7 / 85.8 tok/s` at `385,024` alloc, `407 MiB` free; `393,216` not run); exact `3.0 GiB` untested; BF16 n-gram; mid-coverage adapt defaults from `2.287 GiB` up |

### Excluded points and recall limits

| Arm | Point | Observation and gate decision |
|---|---|---|
| Unsloth `UD-IQ3_S` | `0 GiB` (no profile) | Refused before warmup by stock serve verifier (not OOM); excluded. |
| Unsloth `UD-IQ3_S` | `8.72`, `8.76`, `8.89`, `9.01 GiB` | Silently reduced to `p1536`, `p1536`, `p1024`, `p512` at pre-allocation; excluded from matched `p2048` curve. |
| Unsloth `UD-IQ3_S` | `9.14` / `9.27 GiB` | Buffer retry to `p1024` (`17 MiB` free) / boot allocation failed; excluded. |
| Unsloth `UD-IQ3_S` (`3.00 GiB`) | `384K` (`391,152` tok) | Passed strict exact recall (`1,891.5 / 72.1 tok/s`, `4,485 MiB` free, no RoPE scaling). |
| Unsloth `UD-IQ3_S` (`3.00 GiB`) | `512K` (`522,233` tok) | Failed strict recall (`sentinel_ok: false`, wrapped sentinel); `5.56 GiB` `512K` sweep failed outright. Not a working ceiling; excluded from site decode charts. |
| ISTA `IQ3_XXS-GSQ-RCO` (`FP16` KV) | `6.107 GiB` projected | Not run; projected `248.8 MiB` free VRAM (`< 300 MiB` floor). No cliff or OOM trial observed through `6.011 GiB` (`347 MiB` free). |
| ISTA `IQ3_XXS-GSQ-RCO` (`FP16` KV, `3.430 GiB`) | `393,216` alloc projected | Not run; projected `269 MiB` free VRAM (`< 300 MiB` floor). Safety stop after `16/16` exact recall through `382,959` recall tokens (`407 MiB` free), not an OOM, recall failure, or `1M` window limit. |

### ISTA int8 depth and quality

With Strata v0.2.29 and engine 0.1.77, the int8 KV sweep passed strict recall 3/3 at each rung from 262,144 to 704,512 allocated tokens. The last speed probe used 702,418 input tokens, about 686 Ki tokens at the 688 Ki allocation. Cold prefill reached 1,824.1 tok/s and decode reached 60.8 tok/s, with 357 MiB of VRAM free. The next allocation was not tried because it would cross the 300 MiB floor. The loader requested the same cache setting as f16 (`--expert-cache 2725`), but the engine did not confirm the cache size or RAM residency.

[The int8 curve](/models/qwen4-35b-a3b#decode-speed-vs-context-depth) runs from 4K to the limit. Seven points from 4K to 192K ran later at the 262,144 allocation and decoded 84.8 to 99.6 tok/s. At `xhigh`, HumanEval+ scored **94.2%** in a [deterministic run](/method/quality#deterministic-runs), and blind agent coding **94%**. At `high`, HumanEval+ scored **91.8%** in a deterministic run, with `4` forced answers. Blind agent coding at `high` scored **51%**.

### ISTA f16 results

| Arm and stage | Effort | Status | Measured result |
|---|---|---|---|
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: inputs, pack, and `260K` cache curve | `xhigh` | Complete | `8` matched `p2048` points; `3.430 GiB` actual selected (`94.6%` / `96.5%` of `1,913.4` / `94.8` safe peaks) |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: depth sweep | `xhigh` speed, `off` recall | Complete | `16/16` exact recall through `382,959` recall tokens (`382,965` speed tokens, `1,696.7 / 85.8 tok/s` at `385,024` alloc, `407 MiB` free). Next `393,216` allocation not run (`269 MiB` projected). Pi window `380,928` ([curve](/models/qwen4-35b-a3b#decode-speed-vs-context-depth), [file](/files/qwen4-ista-iq3xxs-strata)). |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: coding smokes (EvalPlus 4, `xtend`) | `xhigh` | Passed | EvalPlus smoke `4/4` base and plus, no empty answers. `xtend`: 7 distinct calls, one clean commit, 11 s. Not scores; not repeated at `high`. |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: full EvalPlus (HumanEval+, 164) | `xhigh` | Complete | **91.8%** in a deterministic run: `0.951` base (`156/164`), `0.884` plus (`145/164`), `0` empty, `4` forced, `2,178.0 s` active. Clears the 80% base gate for agent coding. |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: agent coding blind (`v1.2`) and guided (`v3.1`) | `xhigh` | Scored | Blind **92%** (`8/8`, `0` code bugs, `0` compactions, `33.5m`). Guided **87%** in a sandboxed rerun. The first guided run scored 96% and was flagged as a cheat. |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: full EvalPlus (HumanEval+, 164) | `high` | Complete | **92.4%** in a deterministic run (`0.951` base, `0.896` plus), `0` empty, `6` forced. |
| ISTA `IQ3_XXS-GSQ-RCO` `FP16`: agent coding blind (`v1.2`) and guided (`v3.1`) | `high` | Scored | Blind **75%** in a sandboxed rerun (`8/8`, `0` compactions, `34.1m`). The first blind run scored 90.5% and was flagged as a cheat. Guided **86%** (`8/8`, `0` compactions, `53.2m`). |

<details>
<summary>Builds, hashes, and fixed settings</summary>

| Item | Value |
|---|---|
| Hardware and sampling | Compute-only RTX 5060 Ti 16 GB (`32 GB` RAM), `1` slot, zero prompt reuse, no drafting, temperature `1.0`, top-p `0.95`, top-k `20`, min-p `0` |
| Cold code corpus SHA-256 | `3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f` |
| Unsloth arm builds and pin | `Strata v0.2.28` (`engine 0.1.75.1` / `control 0.1.75.2`), `llama.cpp` CUDA `b13007` (`8f50b1db9`), `unsloth/Qwen4-35B-A3B-GGUF` `UD-IQ3_S` @ `85a51187d937d87d799be9a10fa30732ee31432c`, `14.45 GiB` pinned arena, `high` effort |
| ISTA arm builds and pin | `Strata v0.2.29` (`0.1.77`), `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` `IQ3_XXS-GSQ-RCO` @ `57c1c9fe6aeb68330d48cbe970f17e514896ba88` (`Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf`, `15.54 GB`; `ngram/Qwen4-35B-A3B-ngram-BF16.gguf`, `40.96 GB`; [file record](/files/qwen4-ista-iq3xxs-strata)), `11.28 GiB` pinned arena, alias `qwen4-35b-a3b-gsq-iq3xxs-strata-f16`, `xhigh` speed / `off` recall |
| Fixed Strata placement flags | `--prefill 2048 --no-prefill-borrow --ple-io direct --prompt-cache 1 --conversation-cache-mib 0`, `STRATA_ARENA_PIN_GIB=0`, `STRATA_ARENA_RELEASE=0`, `STRATA_ARENA_RAM_FALLBACK=0`, `STRATA_ARENA_FALLBACK_RESIDENT=0` |
| Host memory guard and telemetry | Stop below `2 GiB MemAvailable` for `10 s`. Unsloth `8.50 GiB` sweep: `MemAvailable >= 6,243.8 MiB`, `2.27%` peak full PSI, `18.2 MiB` peak scope swap, `+15,895` / `+59,343` host swap-in/out pages. ISTA sizing: `MemAvailable >= 12,143.3 MiB`, `0.0 MiB` scope swap, `30` to `4,408` swap-in, `0` to `16,806` swap-out, `1.11%` to `37.48%` peak full PSI; `STRATA_ADAPT_FETCH=2`, overlap off; first two cells split from a shared log by exact engine-start markers. ISTA depth sweep (`16` pts, `260,096` speed reused from `cache-3g`): `MemAvailable >= 10,134.8 MiB`, `0.0 MiB` scope swap, `0 KiB` engine `VmSwap`, up to `4.58%` peak full PSI, nonzero host paging deltas (max `1,402` paired swap-out pages) |
| Agent coding bases | Blind `v1.2` `5bc3d921`; guided `v3.1` `470429fc` |

</details>

## Prior art

- [CUDA Runtime API (`cudaHostRegister`)](https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__MEMORY.html) pins host RAM pages for PCIe DMA transfers without staging copies.
- [Strata](https://github.com/Niko1221/Strata) and its [Qwen4-35B guide](https://github.com/Niko1221/Strata/blob/v0.2.29/docs/QWEN4_35B.md) implement the three-tier layout (GPU expert cache, pinned host arena, direct NVMe n-gram reads) and packing recipes.
- [llama.cpp](https://github.com/ggml-org/llama.cpp) provides the baseline host MoE offload, GPU MoE cache, and lazy `mmap` embeddings.
- [Linux Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) reports kernel memory-stall counters (`full avg10`) for reclaim and paging.
- Quantized weights come from [Unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) and [ISTA-DASLab](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF).
