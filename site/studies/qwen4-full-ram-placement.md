# Qwen4-35B-A3B Full-RAM Placement on RTX 5060 Ti 16 GB

Placing all `14.45 GiB` of [Qwen4-35B-A3B](/models/qwen4-35b-a3b) experts into a pinned host-RAM arena with an `8.50 GiB` GPU expert cache lifted cold `260K` prefill by **92%** (`2,287.6` vs `1,192.7 tok/s`) and decode by **21%** (`87.8` vs `72.5 tok/s`) over the original `6 GiB` pool Strata run on [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/). Exact recall passed at all eight depths through `260,080` tokens with `361 MiB` of free VRAM.

## Verdict

- **260K speed and recall:** Full-RAM Strata (`8.50 GiB` GPU cache) read a cold `260,081`-token code prompt at **2,287.6 tok/s** and decoded `128` high-effort tokens at **87.8 tok/s** (`115.37 s` wall, `361 MiB` free VRAM). Separate thinking-off recall prompts passed **8/8** depths from `4,087` to `260,080` tokens.
- **Host residency drove most of the prefill gain, while GPU cache governed decode:** On the same full pinned RAM arena at fixed `260K`, shrinking the GPU expert cache all the way to `1.00 GiB` (`8,047 MiB` free VRAM) still delivered **1,892.5 tok/s** prefill—`59%` faster than the original `6 GiB` pool's `1,192.7 tok/s`—but cut decode to **52.5 tok/s**. Between `1.00` and `2.00 GiB`, cold prefill barely moved (`1,892.5` vs `1,898.0 tok/s`) while decode jumped `27%` (`52.5 → 66.8 tok/s`). Growing from `1.00` to `8.63 GiB` added `21.8%` prefill (`1,892.5 → 2,304.2 tok/s`) and raised decode into the `85–89 tok/s` band while consuming `7,816 MiB` of VRAM headroom.
- **Full-RAM depth sweep vs original 6 GiB pool changed two variables:** Relative to the original `6 GiB` pageable pool (`4.87 GiB` GPU cache), the `8.50 GiB` depth sweep changed both host expert residency and GPU cache size. All series read the exact same Unsloth `UD-IQ3_S` weights (`85a51187d937d87d799be9a10fa30732ee31432c`).
- **Direct SSD n-gram/PLE was held fixed:** Both Strata setups read the per-layer embedding (PLE / n-gram) shard directly from NVMe (`--ple-io direct`), and `llama.cpp` read it lazily via `mmap`. This study does not vary PLE placement or establish it as the cause of the throughput gain.
- **Oversizing the GPU cache hurt prefill; zero slots was verifier-blocked:** Past `8.63 GiB` (`2,304.2 tok/s`), prefill fell nearly in half by `9.01 GiB` (`1,175.9 tok/s`), silently downgraded from `p2048` to `p1024` at `9.14 GiB`, and failed allocation at `9.27 GiB`. At the low end, a zero-slot no-profile diagnostic reached boot (`10,278 MiB` free before prompt init) and was refused before warmup by the stock serve verifier—not OOM—so `0 GiB` has no throughput result.
- **Exploratory fixed 3.00 GiB cache climb hit a failed-recall boundary at 512K:** Keeping the GPU expert cache fixed at `3.00 GiB` (`2,126` actual slots) on the same full pinned RAM arena passed strict exact recall at cold `384K` (`391,152` tokens, **1,891.5 / 72.1 tok/s**, `4,485 MiB` free), but **failed strict exact recall at `512K`** (`522,233` tokens, **1,734.8 / 67.2 tok/s**, `2,971 MiB` free, no RoPE scaling; returned the sentinel wrapped in a sentence, `sentinel_ok: false`). A follow-up `5.56 GiB` cache `512K` sweep without RoPE scaling failed `522K` exact recall outright. Because neither no-RoPE `512K` run passed strict exact recall, `512K` is documented here only as a failed-recall boundary—not a passing config—and is excluded from the site's decode-speed charts.
- **Swap, quality, and scope boundaries:** Host swap counters still rose during the runs (not zero-swap operation). Each cache-sizing cell is a single cold run across separate boots, so small step-to-step dips reflect single-run noise. No HumanEval+ or Mendel runs ran on full-RAM Strata (`260K` or `512K`), and no recall sweep ran on the `1–8 GiB` fixed-260K coarse steps. Existing scored configs on [Qwen4-35B-A3B](/models/qwen4-35b-a3b) stay untouched; Run 38 is outside this evidence.

## Cold Prefill and Decode vs Context Depth

All three series run on one compute-only RTX 5060 Ti 16 GB (`32 GB` host RAM) using the same Unsloth `UD-IQ3_S` weights, cold code prompts, and `128` high-effort output tokens.

<PlacementDepthCharts />

Provenance differs across the two baseline series. For `llama.cpp` (`b13007`, `q8_0` KV, `8 GiB` GPU MoE cache), the `4K` (`4,118`) and `16K` (`16,406`) points come from the earlier shallow scout, while `32K` through `260K` come from the later `8 GiB` sweep (`160K` was not run). For the original Strata `6 GiB` pageable pool (`4.87 GiB` GPU cache, `int8` KV), `4K` and `16K` come from the matched `int8` KV check and `128K` through `260K` come from the pressure-guard ladder; it has no matched `32K` or `64K` rung, so the line breaks across that gap.

### Full-RAM Strata Depth Sweep and Exact Recall

Speed (`high` effort, `128` output tokens) and exact recall (`thinking` off, `64` output cap, sentinel `DUNE-3145-EMBER` placed before the source) ran as separate cold requests with zero prompt reuse on the `5,360`-slot (`8,708.812 MiB` / `8.50 GiB`) sweep winner.

| Target | Speed input | Prefill / decode | Speed wall | Recall input | Recall result | Recall wall | Min free VRAM |
|--:|--:|--:|--:|--:|:--|--:|--:|
| 4,096 | 4,080 | 2,046.5 / 94.4 tok/s | 3.36 s | 4,087 | Pass (`DUNE-3145-EMBER`) | 1.66 s | 361 MiB |
| 16,384 | 16,378 | 2,684.0 / 91.0 tok/s | 7.53 s | 16,367 | Pass (`DUNE-3145-EMBER`) | 6.16 s | 361 MiB |
| 32,768 | 32,749 | 2,667.1 / 107.0 tok/s | 13.51 s | 32,756 | Pass (`DUNE-3145-EMBER`) | 12.37 s | 361 MiB |
| 65,536 | 65,526 | 2,625.2 / 107.1 tok/s | 26.20 s | 65,529 | Pass (`DUNE-3145-EMBER`) | 25.10 s | 361 MiB |
| 131,072 | 131,065 | 2,512.0 / 105.0 tok/s | 53.48 s | 131,064 | Pass (`DUNE-3145-EMBER`) | 52.23 s | 361 MiB |
| 163,840 | 163,829 | 2,453.6 / 103.4 tok/s | 68.14 s | 163,827 | Pass (`DUNE-3145-EMBER`) | 66.71 s | 361 MiB |
| 196,608 | 196,590 | 2,410.7 / 102.3 tok/s | 82.92 s | 196,592 | Pass (`DUNE-3145-EMBER`) | 81.66 s | 361 MiB |
| 260,096 | 260,081 | **2,287.6 / 87.8 tok/s** | 115.37 s | 260,080 | Pass (`DUNE-3145-EMBER`) | 113.00 s | 361 MiB |

## GPU Expert-Cache Sizing at Fixed 260K

Sixteen matched `p2048` cells map the full GPU expert-cache trade-off from `1.00` to `9.01 GiB` on the same pinned `14.45 GiB` RAM arena (`262,144` context, `260,081` cold input tokens, `128` high-effort output tokens, `int8` KV, direct SSD PLE, zero reuse). Coarse steps (`1`, `2`, `3`, `4`, `5`, `6`, `7`, and `8 GiB`) ran as separate fixed-260K probes; fine steps (`8.25` to `9.27 GiB`) located the upper-edge cliff and selected the `8.50 GiB` sweep winner.

<PlacementSizingChart />

At the low end (`1.00` vs `2.00 GiB`), cold `260K` prefill stayed nearly unchanged (`1,892.5` vs `1,898.0 tok/s`, `137.79` vs `137.29 s` TTFT), whereas decode dropped substantially at `1.00 GiB` (`52.5` vs `66.8 tok/s`, `-21.4%`). During large-batch `p2048` prefill, most experts are touched per chunk anyway and streamed from the pinned host arena, so doubling a tiny GPU cache barely shifts prefill time; during single-token decode, each generated step pays per-expert miss latency directly, so dropping from `1,418` to `708` cached expert slots hurts decode much harder. Because each cell is a single cold run across separate boots (`1.00 GiB` also logged higher host pressure: `393.5 MiB` peak scope swap, `81,632` swap-in pages, and `7.42%` peak full PSI vs `41.5 MiB`, `49,841`, and `2.04%` at `2.00 GiB`), treat these figures as single-run measurements without quality claims.

Above `2.00 GiB`, prefill climbs from `2,034.9 tok/s` at `3.00 GiB` (`5,999 MiB` free VRAM) to `2,304.2 tok/s` at `8.63 GiB` (`231 MiB` free), then collapses past `8.63 GiB`. Single-run nonmonotonic dips appear in the middle of the curve: prefill dipped at `6.00 GiB` (`2,097.7` vs `2,126.5 tok/s` at `5.00 GiB`, where `6.00 GiB` logged `81.4 MiB` peak scope swap), and decode showed small step-to-step reversals at `5.00`, `8.00`, `8.50`, and `8.63 GiB`. Do not read those small reversals as replicated physical drops.

At the upper edge, `5,760` requested slots (`9.14 GiB`) caused Strata to silently cut prefill from `p2048` to `p1024` (`17 MiB` free); we excluded that cell from the matched curve. At `5,840` slots (`9.27 GiB`), device allocations failed at boot. Backing off to `5,495` slots (`8.72 GiB`) left `297 MiB` free and missed the `300 MiB` guard, so the depth sweep used `5,360` slots (`8.50 GiB`, `361 MiB` free).

| Requested / actual slots | Effective cache | Min free VRAM | Prefill / decode | Wall (TTFT) | Min MemAvailable | Outcome |
|--:|--:|--:|--:|--:|--:|:--|
| 630 / 708 | 1.00 GiB (`1,072,693,248 B`) | 8,047 MiB | 1,892.5 / 52.5 tok/s | 140.21 s (`137.79 s`) | 6,437.8 MiB | Coarse pass (`393.5 MiB` peak scope swap; `7.42%` max full PSI) |
| 1,260 / 1,418 | 2.00 GiB (`2,146,828,288 B`) | 7,023 MiB | 1,898.0 / 66.8 tok/s | 139.19 s (`137.29 s`) | 5,608.4 MiB | Coarse pass (`41.5 MiB` peak scope swap; `2.04%` max full PSI) |
| 1,890 / 2,126 | 3.00 GiB (`3,220,422,656 B`) | 5,999 MiB | 2,034.9 / 75.4 tok/s | 129.73 s (`128.04 s`) | 6,964.6 MiB | Coarse pass (`2.15%` max full PSI) |
| 2,520 / 2,833 | 4.00 GiB (`4,293,869,568 B`) | 4,975 MiB | 2,082.1 / 79.3 tok/s | 126.74 s (`125.14 s`) | 6,921.2 MiB | Coarse pass (`1.19%` max full PSI) |
| 3,150 / 3,542 | 5.00 GiB (`5,366,546,432 B`) | 3,953 MiB | 2,126.5 / 78.5 tok/s | 124.16 s (`122.54 s`) | 7,291.2 MiB | Coarse pass (`6.31%` max full PSI; `127,931` swap-in) |
| 3,780 / 4,251 | 6.00 GiB (`6,440,206,336 B`) | 2,929 MiB | 2,097.7 / 80.0 tok/s | 125.80 s (`124.21 s`) | 6,460.0 MiB | Coarse pass (`81.4 MiB` peak scope swap) |
| 4,410 / 4,958 | 7.00 GiB (`7,514,062,848 B`) | 1,905 MiB | 2,142.4 / 82.3 tok/s | 123.19 s (`121.65 s`) | 6,069.7 MiB | Coarse pass (`0.91%` max full PSI) |
| 5,040 / 5,666 | 8.00 GiB (`8,586,264,576 B`) | 881 MiB | 2,214.6 / 81.7 tok/s | 119.23 s (`117.67 s`) | 6,297.2 MiB | Coarse pass (`1.90%` max full PSI) |
| 5,200 / 5,847 | 8.25 GiB (`8,449.0 MiB`) | 621 MiB | 2,273.1 / 84.3 tok/s | 116.28 s | 7,400.3 MiB | Fine pass |
| 5,280 / 5,937 | 8.38 GiB (`8,578.6 MiB`) | 491 MiB | 2,282.8 / 88.7 tok/s | 115.59 s | 6,646.0 MiB | Fine pass (retried after runner script error) |
| **5,360 / 6,026** | **8.50 GiB (`9,131,851,776 B`)** | **361 MiB** | **2,287.6 / 87.8 tok/s** | **115.37 s (`113.92 s`)** | **7,073.7 MiB** | **Sweep winner (>= 300 MiB headroom)** |
| 5,440 / 6,116 | 8.63 GiB (`8,839.8 MiB`) | 231 MiB | 2,304.2 / 85.4 tok/s | 114.59 s | 6,637.8 MiB | Fine pass (peak prefill, below 300 MiB guard) |
| 5,495 / 6,179 | 8.72 GiB (`8,928.7 MiB`) | 297 MiB | 2,038.1 / 87.0 tok/s | 129.31 s | 6,938.3 MiB | Backoff rejected (< 300 MiB free VRAM) |
| 5,520 / 6,207 | 8.76 GiB (`8,969.3 MiB`) | 257 MiB | 2,024.3 / 88.4 tok/s | 130.14 s | 6,719.8 MiB | Fine pass |
| 5,600 / 6,297 | 8.89 GiB (`9,098.9 MiB`) | 277 MiB | 1,698.8 / 87.1 tok/s | 154.79 s | 5,954.7 MiB | Fine pass |
| 5,680 / 6,386 | 9.01 GiB (`9,229.1 MiB`) | 271 MiB | 1,175.9 / 89.3 tok/s | 222.84 s | 6,570.2 MiB | Largest matched p2048 pass |
| 5,760 / 6,475 | 9.14 GiB (`9,358.7 MiB`) | 17 MiB | 1,723.7 / 87.9 tok/s | 152.56 s | 6,693.6 MiB | Excluded: silent downgrade to p1024 |
| 5,840 / 6,567 | 9.27 GiB (`9,489.6 MiB`) | 21 MiB (boot) | — | — | — | Boot failed: p2048/p1536 buffers and 34 MiB verifier arena did not fit |

### Zero-Slot Startup Diagnostic (Blocked Before Warmup, Excluded)

In stock Strata `v0.2.28`, passing `--expert-cache 0` together with `--expert-profile` selects automatic cache sizing rather than zero slots. To test zero resident GPU expert slots, the diagnostic omitted `--expert-profile`, which removes the profiled token-hit tier and resident adaptation. The engine registered the full `14.45 GiB` pinned RAM arena (`cudaHostRegister PORTABLE ok`), verified direct SSD PLE (`38,098 rows/s`), initialized the owned `p2048` prompt path with no reported downgrade, and logged the same **10,278 MiB** free VRAM before and after the expert-cache/graph step (falling to `9,204 MiB` after head and prompt-path init; `9,205 MiB` boot-only min free VRAM sampled, `7,341.8 MiB` min `MemAvailable`, zero scope swap, `2.17%` peak full PSI).

Zero resident expert slots is **not** KV-only VRAM: dense weights, the `262,144`-token `int8` KV cache, GDN state, PLE history, native head, and `p2048` prompt/working buffers still occupy VRAM. The stock serve verifier then refused startup before warmup or any request—not an OOM or device fault—with the exact error:

```text
strata serve: verify: needs the profile-filled VRAM expert tier (--expert-profile and --expert-cache)
```

No warmup, speed probe, or under-load VRAM measurement ran. This diagnostic is excluded from the `16`-point matched curve and never plotted as a throughput point.

## Exploratory 3 GiB Cache Context Climb (Failed-Recall Boundary at 512K)

Because the `3.00 GiB` GPU expert cache left `5,999 MiB` of free VRAM at `260K`, we ran an exploratory context climb at fixed `3.00 GiB` (`1,890` requested / `2,126` actual slots, `3,220,422,656 B`) on the exact same full pinned `14.45 GiB` RAM arena (`int8` KV on CUDA, `p2048`, direct SSD PLE, zero reuse, no RoPE scaling) to probe where exact recall breaks past `260K`. These rungs are kept separate from the fixed-260K cache-sizing curve above and excluded from the site's decode-speed charts because `512K` failed strict exact recall.

<PlacementClimbChart />

Both `384K` (`--max-context 393216`) and `512K` (`--max-context 524288`) completed cold `128`-token high-effort speed probes and separate thinking-off recall probes without OOM, device fault, or arena eviction, but only `384K` passed strict exact recall:

- **384K (`391,152` speed / `391,155` recall tokens):** **1,891.5 tok/s** prefill, **72.1 tok/s** decode (`207.23 s` TTFT / `209.00 s` wall), `4,485 MiB` min free VRAM (`4,578 MiB` loaded). Strict exact recall **passed** (`DUNE-3145-EMBER`, `10` output tokens). Host pressure spiked higher on this boot (`18.79%` peak full PSI, `741.9 MiB` peak scope swap, `295,071` speed / `41,267` recall host swap-in pages, `0` swap-out).
- **512K (`522,233` speed / `522,234` recall tokens — failed strict exact recall):** **1,734.8 tok/s** prefill, **67.2 tok/s** decode (`301.49 s` TTFT / `303.38 s` wall), `2,971 MiB` min free VRAM (`3,064 MiB` loaded). Recall failed the automated strict string-equality check (`sentinel_ok: false`), returning the sentinel wrapped in a sentence (`The merge audit reference code is **DUNE-3145-EMBER**.`, `18` output tokens). Host pressure was lower (`2.62%` peak full PSI, `0.0 MiB` peak scope swap, `43,215` speed / `4,345` recall swap-in, `17,672` speed / `0` recall swap-out). Treat `512K` without RoPE scaling as a failed-recall boundary, not a passing config.
- **GGUF metadata warning and RoPE policy:** At both `384K` and `512K`, Strata logged a warning that `--max-context` exceeded the GGUF's `context_length` (`262,144`) with no RoPE scaling active, whereas Qwen4-35B-A3B's published native context limit is `1,048,576` (`1M`). No RoPE scaling was applied in these probes.

| Allocation (`--max-context`) | Speed input / output | Prefill / decode | TTFT / wall | Recall input / output | Recall outcome | Min free VRAM | Min MemAvailable |
|--:|--:|--:|--:|--:|:--|--:|--:|
| 262,144 (256K anchor) | 260,081 / 128 | 2,034.9 / 75.4 tok/s | 128.04 / 129.73 s | — | Not run at 3 GiB | 5,999 MiB | 6,964.6 MiB |
| 393,216 (384K) | 391,152 / 128 | 1,891.5 / 72.1 tok/s | 207.23 / 209.00 s | 391,155 / 10 | **Pass** (`DUNE-3145-EMBER`) | 4,485 MiB | 6,468.8 MiB |
| 524,288 (512K) | 522,233 / 128 | 1,734.8 / 67.2 tok/s | 301.49 / 303.38 s | 522,234 / 18 | **Failed** (wrapped sentinel; strict equality failed) | 2,971 MiB | 5,180.9 MiB |

A follow-up `5.56 GiB` cache `512K` sweep without RoPE scaling failed exact recall at `522K` outright, so both no-RoPE `512K` experiments are excluded from the site's decode-speed charts. No RoPE-scaled `512K` comparison or quality/coding benchmark has run.

## Placement, Memory, and Guard Conditions

- **Builds and weights:** Official Strata `v0.2.28` (`engine 0.1.75.1` / `control 0.1.75.2`) and `llama.cpp` CUDA `b13007` (`8f50b1db9`), both reading the pinned Unsloth `UD-IQ3_S` files (`85a51187d937d87d799be9a10fa30732ee31432c`) on a single compute-only RTX 5060 Ti 16 GB (`1` slot, drafting off, temperature `1.0`, top-p `0.95`, top-k `20`, min-p `0`). All fixed-260K sizing probes used the same calibrated `260,081`-token cold code prompt (SHA-256 `3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`).
- **Strata placement flags:** `--max-context 262144 --kv int8 --prefill 2048 --ple-io direct --no-prefill-borrow --conversation-cache-mib 0 --prompt-cache 1`, with `STRATA_ARENA_PIN_GIB=0`, `STRATA_ARENA_RELEASE=0`, `STRATA_ARENA_RAM_FALLBACK=0`, and `STRATA_ARENA_FALLBACK_RESIDENT=0`. Every qualified cell confirmed `cudaHostRegister PORTABLE ok`, kept the **15,520,628,736-byte** (`14.45 GiB`, distinct from the `15,518,924,800`-byte packed payload) anonymous arena fully resident after warmup and request completion, logged about `6.40 GB` of process storage reads per `260K` request, and used zero expert-source fallback.
- **RAM and swap guard telemetry:** The earlier experimental `8 GiB` RAM-reserve flags (`--ram-keep-gib 8`, `STRATA_RESIDENT_HEADROOM_GIB=8`) were removed; the engine kept its built-in `2,560 MiB` startup floor, and the host watchdog stopped only below `2 GiB MemAvailable` for `10` continuous seconds (or on OOM/device fault). Across the `8.50 GiB` depth sweep, `MemAvailable` stayed at or above **6,243.8 MiB**, peak host `full` PSI `avg10` reached **2.27%**, scope swap peaked near **18.2 MiB**, and host swap counters rose by **15,895** pages in and **59,343** pages out. Across the coarse `1–8 GiB` cells, `MemAvailable` stayed at or above `5,608.4 MiB`, peak full PSI ranged from `0.91%` to `7.42%`, and scope swap appeared on `1.00 GiB` (`393.5 MiB` peak), `2.00 GiB` (`41.5 MiB` peak), `5.00 GiB` (`25.4 → 16.4 MiB`), and `6.00 GiB` (`81.4 MiB` peak). Do not read these runs as zero-swap operation.

## Scope and Limits

- **Fixed direct SSD PLE:** Direct SSD n-gram/PLE was held constant across Strata runs; this study does not isolate or prove that SSD PLE caused the speedup.
- **Single run per cache size:** Each of the `16` matched `1.00–9.01 GiB` cache points is one cold request on a separate boot with differing host paging and PSI; small nonmonotonic dips are un-replicated noise. The `8.50 GiB` depth comparison against the original `6 GiB` pool still combines host residency and GPU cache size.
- **Generalization limit:** Expert residency and GPU cache sizing apply conceptually to other sparse MoE models (see [Tiered Placement and GPU Cache Sizing](/method/speed-and-memory#tiered-placement-and-gpu-cache-sizing)), but these throughput figures do not generalize beyond this Qwen4-35B-A3B n-gram/PLE setup on RTX 5060 Ti 16 GB.
- **Untested quality, coarse-step recall, zero-slot load, and 512K recall boundary:** No HumanEval+ or Mendel agent tests ran on full-RAM Strata (`260K`, `384K`, or `512K`), no recall sweep ran on the `1–8 GiB` fixed-260K coarse settings, and the `0 GiB` diagnostic stopped before warmup. At `512K` without RoPE scaling, neither the fixed `3.00 GiB` probe (wrapped sentinel, strict equality failed) nor a follow-up `5.56 GiB` sweep (`522K` recall failed outright) passed strict exact recall, so `512K` is recorded only as an exploratory boundary rather than a passing config, and no RoPE-scaled `512K` comparison or quality check exists. Do not infer coding or quality parity from speed and sentinel recall alone; scored configurations stay on [Qwen4-35B-A3B](/models/qwen4-35b-a3b). Run 38 is excluded from this evidence.
