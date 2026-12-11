# Decode speed vs context depth

A 4K benchmark misses what happens when an agent loads real code. The curves come mostly from [llama-benchy](https://github.com/eugr/llama-benchy) by eugr, and `†` marks my earlier context-creep tool. [Speed & Memory](/method/speed-and-memory) explains the stop rules and the 8 tok/s floor.

| What changes at depth | Observation |
|---|---|
| KV precision | On CUDA, `q8_0` doubles dense 27B context at modest cost. On Metal, `f16` runs up to 7× faster at depth. |
| Ternary weights | `PQ2_0` is faster on CUDA. `PTQ1_0` is faster on Metal. |
| MTP on Metal | Helps the MoE models tested but hurts dense 27B builds. |
| Offload | On 16 GB VRAM, 7 to 21 MoE expert layers in RAM keep decode above 45 tok/s at 97k. With 19 dense layers offloaded, decode fell from 5.1 to 2.3 tok/s. See [Qwen4 Experts Placement](/studies/qwen4-experts-placement). |
| OOM | `llama-server` slows as context grows. MLX stays fast until Metal runs out of memory. |

## Selected decode rates by model and backend

<!-- gen:decode-summary:start -->
| <span class="visually-hidden">Row variants</span> | best curve | tok/s (shallow → deep) | at |
|---|---|--:|--:|
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" serving /> | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | **482k** |
| <TableDisclosure group="2" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | <TokCell shallow="84.8" deep="60.8" cap="mem" top-shallow top-deep /> | **702k** |
| <TableDisclosure group="3" class="dc-e-llama dc-t-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" serving /> | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow /> | 128k |
| <TableDisclosure group="4" class="dc-e-llama dc-t-1" label="Gemma-4-26B-A4B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" serving /> | <TokCell shallow="60.1" deep="19.1" cap="mem" top-shallow /> | 197k |
| <TableDisclosure group="5" class="dc-e-llama dc-t-0" label="Gemma-4-26B-A4B, RTX 5060 Ti 16 GB, llama-server, catlilface" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | <TokCell shallow="58.77" deep="45.59" cap="mem" /> | 97k |
| <TableDisclosure group="6" class="dc-e-llama dc-t-1" label="Gemma-4-12B, RTX 5060 Ti 16 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | <TokCell shallow="47.39" deep="32.18" cap="mem" /> | 261k |
| <TableDisclosure group="7" class="dc-e-llama dc-t-0" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai" /> | <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | <TokCell shallow="45.68" deep="26.41" cap="mem" /> | 204k |
| <TableDisclosure group="8" class="dc-e-prism dc-t-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-llama, prism-ml" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" serving /> | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | 135k |
| <TableDisclosure group="9" class="dc-e-omlx dc-t-0" label="Inkling-2-Mini, M1 Max 32 GB, omlx, mlx-community" /> | <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" model-page="/models/inkling-2-mini" serving /> | <TokCell shallow="40.87" deep="29.90" cap="mem" /> | 64k |
| <TableDisclosure group="10" class="dc-e-llama dc-t-0" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" serving /> | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | 65k |
| <TableDisclosure group="11" class="dc-e-llama dc-t-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" /> | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | 64k |
| <TableDisclosure group="12" class="dc-e-llama dc-t-2" label="Gemma-4-12B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | <TokCell shallow="25.0" deep="9.2" cap="mem" /> | 245k |
| <TableDisclosure group="13" class="dc-e-mlx dc-t-0" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, mlx_lm.server, prism-ml" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="MLX 2-bit" server="mlx" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-mlx-2bit" adapter="bonsai2-mlx-server.py" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai2-prism-mlx-2bit" model-page="/models/bonsai-2-27b" /> | <TokCell shallow="21.47" deep="10.45" cap="mem" /> | 28k |
| <TableDisclosure group="14" class="dc-e-prism dc-t-1" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, prism-llama, prism-ml" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" serving /> | <TokCell shallow="17.9" deep="9.1" cap="mem" /> | 160k |
| <TableDisclosure group="15" class="dc-e-mlx dc-t-0" label="Qwen3.8-27B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | <ModelSpec base="Qwen3.8-27B" quant="4-bit" server="mlx_lm.server" publisher="mlx-community" repo="mlx-community/Qwen3.8-27B-4bit" kv="f16" effort="low" hardware="m1-max-32gb" page="/files/qwen38-mlx-4bit" model-page="/models/qwen3.8-27b" /> | <TokCell shallow="17.3" deep="14.8" cap="mem" /> | 25k |
| <TableDisclosure group="16" class="dc-e-llama dc-t-2" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, bartowski" /> | <ModelSpec base="Qwen3.8-27B" quant="Q4_K_M" server="llama-server" publisher="bartowski" repo="bartowski/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-bartowski-q4km" model-page="/models/qwen3.8-27b" serving /> | <TokCell shallow="12.4" deep="9.7" cap="mem" /> | 72k |
<!-- gen:decode-summary:end -->

## Drafters on Qwen4-35B-A3B

Strata MTP reaches about 1.4× the off rate at 4K and 32K. Lookup alone gives no gain. Host paging makes the scout provisional.

| setting | Strata | llama.cpp |
|---|---|---|
| build | Strata `0.2.29`, CUDA engine `0.1.77` | `llama-server` b13007 |
| allocation | `-c 131072`, one slot, `p2048`, route tail skip off | `-c 262144`, one slot |
| experts | same 3,738-slot GPU cache (7,443 MiB) for every arm, rest pinned in 12.65 GiB RAM, zero expert reads from disk | `--n-cpu-moe 40`, about 21 GB of weights in shared host memory, file reads and swap-ins on every probe |
| drafters | MTP from Qwen's Dec 7 weights; DFlash2 `RadixArk/Qwen4-35B-A3B-Dflash2` | embedded Dec 7 MTP |
| K | draft window | proposal cap |
| probes | 4K and 32K prompts of real code and of an agent edit (4,081 to 32,788 tokens), 512 output tokens, zero prompt reuse, not `llama-benchy` | same prompts |
| speedup | geometric mean of the four prompt ratios against drafting-off runs on the same cache | same, against a separate off control per K |
| runs | 12 for off, 3 for MTP K=2–5 and DFlash2 K=4–5, 1 for the rest | 1 to 3, 2 of 22 cells missing |

### Strata

<ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="12.65 GiB pinned RAM, 7,443 MiB cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" model-page="/models/qwen4-35b-a3b" />

| drafter | 4K code | 4K edit | 32K code | 32K edit | speedup | runs |
|---|--:|--:|--:|--:|--:|--:|
| off | 67.3 | 75.0 | 74.2 | 70.4 | 1.00 | 12 |
| MTP K=2 | 81.5 | 94.6 | 100.5 | 86.1 | 1.26 | 3 |
| MTP K=3 | 88.2 | 103.7 | 105.9 | 90.0 | 1.35 | 3 |
| MTP K=4 | 92.2 | 102.3 | 104.4 | 96.9 | 1.38 | 3 |
| **MTP K=5** | 93.8 | 104.6 | 114.8 | 91.0 | **1.40** | 3 |
| DFlash2 K=2 | 79.0 | 93.4 | 88.1 | 81.8 | 1.18 | 1 |
| DFlash2 K=3 | 82.5 | 104.3 | 98.4 | 96.1 | 1.31 | 1 |
| DFlash2 K=4 | 85.8 | 98.3 | 108.0 | 92.9 | 1.33 | 3 |
| DFlash2 K=5 | 84.9 | 106.6 | 102.9 | 90.2 | 1.35 | 3 |
| lookup cap 3 | 68.4 | 75.7 | 75.6 | 70.8 | 1.00 | 1 |
| lookup cap 4 | 67.4 | 70.6 | 71.4 | 73.5 | 0.99 | 1 |
| lookup cap 5 | 69.2 | 75.9 | 72.7 | 72.3 | 1.01 | 1 |
| MTP K=6, earlier scout with own control | | | | | 1.42 | 3 |
| MTP K=7 and K=8, earlier scout with own control | | | | | 1.27 | 1 |

### Strata at 64K and 128K

Provisional. One run per arm at 65,527 and 129,085 input tokens, each with its own off control.

| drafter | 64K tok/s (speedup) | 128K tok/s (speedup) |
|---|--:|--:|
| MTP K=3 | 93.6 (1.36x) | 88.4 (1.17x) |
| MTP K=4 | 81.4 (1.24x) | 102.1 (1.36x) |
| MTP K=5 | 79.9 (1.16x) | 107.3 (1.43x) |
| DFlash2 K=4 | 90.0 (1.36x) | 104.8 (1.45x) |
| DFlash2 K=5 | 93.6 (1.39x) | 99.5 (1.36x) |
| DFlash2 K=6, later run | | 81.8 |
| DFlash2 K=8, later run | | 90.2 |

MTP K=5 stays; its curve runs to the 196,608 limit.

| MTP K=5 allocation | Input tokens | Prefill / decode (tok/s) | Recall or startup |
|--:|--:|--:|---|
| 196,608 | 193,431 | ~2,190 / 51.5 | Passed one strict recall trial on retry; an earlier attempt was 0/3 strict, with the code in all 3 replies. |
| 262,144 | — | — | Prefill buffer and verify arena did not fit. |

### Strata on ISTA IQ3_XXS

<ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" model-page="/models/qwen4-35b-a3b" />

Scout: 262,144 allocation, 128-token probes. Decode tok/s:

| drafter | 32K | 128K |
|---|--:|--:|
| off | 93.3 | 94.7 |
| **DFlash2 width 4** | 120.7 | **133.9** (152.0, 115.8) |
| DFlash2 width 5 | 116.6 | 130.8 (151.1, 110.5) |
| MTP K=3 | 121.7 | 114.2 |
| MTP K=4 | 108.2 | 120.2 |
| MTP K=5 | 107.8 | 117.1 |

| DFlash2 width 4 allocation | Input tokens | Prefill / decode (tok/s) | Result |
|--:|--:|--:|---|
| 663,552 | 659,396 | 1,873.6 / 104.8 | Strict recall passed, 315 MiB free. Limit. |
| 671,744 | 667,573 | 1,870.4 / 93.2 | Failed: 219 MiB free, under the 300 MiB floor. |

Width 4 decodes 104.8 to 153.5 tok/s across its curve, against 60.8 to 99.6 tok/s without a drafter. The limit falls from 702k to 659k input tokens. Prefill stays about the same. Each curve point is one 128-token probe, and decode varies between runs at every depth for an unknown reason. Most of my coding tasks stay under 128K, so the decode gain is worth the lost 43K. Quality scores are on the [model page](/models/qwen4-35b-a3b).

### llama.cpp

<ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="n-cpu-moe 40" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" model-page="/models/qwen4-35b-a3b" />

Partial and provisional. File reads and swap-ins make these rates incomparable with Strata. Cells show MTP / off tok/s.

| K | runs | 4K code | 4K edit | 32K code | 32K edit | speedup | draft acceptance |
|--:|--:|--:|--:|--:|--:|--:|--:|
| 1 | 1 | 36.6 / 31.4 | 34.6 / 31.4 | 34.2 / 27.3 | 30.2 / 28.4 | 1.14 | 0.81 |
| **2** | 3 | 39.4 / 31.0 | 35.8 / 30.6 | 39.7 / 28.6 | 33.8 / 28.6 | **1.25** | 0.71 |
| 3 | 3 | 35.0 / 31.3 | 31.9 / 31.5 | 40.1 / 28.8 | 32.3 / 29.0 | 1.15 | 0.59 |
| 4 | 2 | 29.6 / 31.9 | 29.3 / 31.4 | 45.6 / 28.9 | 31.2 / 25.9 | 1.13 | 0.53 |
| 5 | 1 | 28.9 / 31.7 | 25.2 / 30.6 | 41.0 / 27.4 | 31.1 / 27.8 | 1.06 | 0.47 |

MTP K=2 is the curve config. Host RAM sets its limit at the 81,920 rung. This config has no HumanEval+ or agent coding run.

| MTP K=2 rung (`-c 262144`) | Input tokens | Prefill / decode (tok/s) | Result |
|--:|--:|--:|---|
| 81,920 | 79,915 | 517.5 / 35.8 | Strict recall 1/1 (one trial per rung). Limit. |
| 90,112 | — | — | RAM guard stopped both attempts. |
| 98,304 | — | — | RAM guard stopped both attempts. |
| near 128K | 127,132 | 518.1 / 29.9 | Recall failed. Past the limit, not on the curve. |

### Basalt

[Basalt v0.7.2 NVFP4](/files/qwen4-basalt-nvfp4), int8 KV, one slot. Scout and depth runs allocated 131,072 tokens and capped thinking at 240. Drafting arms used default lookup; off used neither. Widths 9 and 10 count as capped, not separate results.

Scout decode tok/s, with geometric mean speedup over off:

| arm | runs | 4K code | 4K edit | 32K code | 32K edit | speedup |
|---|--:|--:|--:|--:|--:|--:|--:|
| off | 10 | 101.4 | 102.4 | 100.8 | 99.9 | 1.000× |
| MTP 6 | 1 | 184.7 | 209.7 | 219.0 | 160.5 | 1.899× |
| MTP 7 | 3 | 185.9 | 182.6 | 215.1 | 158.2 | 1.823× |
| MTP 8 | 3 | 181.6 | 191.5 | 210.3 | 174.5 | 1.869× |
| DFlash2 6 | 3 | 178.0 | 196.9 | 202.1 | 166.7 | 1.833× |
| DFlash2 7 | 1 | 168.0 | 164.8 | 205.5 | 160.6 | 1.720× |
| DFlash2 8 | 3 | 190.8 | 170.5 | 189.9 | 169.1 | 1.778× |

Mean decode tok/s at depth:

| arm | runs | 64K | 128K |
|---|--:|--:|--:|
| off | 11 | 95.9 | 96.1 |
| MTP 7 | 3 | 160.5 | 171.9 |
| MTP 8 | 3 | 155.8 | 160.7 |
| DFlash2 6 | 3 | 167.0 | 182.3 |
| DFlash2 8 | 3 | 160.2 | 179.7 |

DFlash2 width 6 led at both depths and is the curve config. The first 64K prompt prefilled at only 3,640 tok/s on every run, against 9,851 on a second 64K prompt. The curve plots the second (158.8 tok/s decode; first-prompt mean 167.0).

| DFlash2 6 allocation | Input tokens | Prefill / decode (tok/s) | Result |
|--:|--:|--:|---|
| 475,136 | 474,993 | 6,531 / 97.8 | 2/3 strict recall, 789 MiB free. |
| 483,328 | 481,814 | 6,517 / 91.2 | 2/3 strict recall, 785 MiB free. Limit. |
| 491,520 | — | 6,612 / 92.7 | Failed: host swap grew 164 MiB. Strict recall 1/1. |
| 499,712 | — | 6,675 / 99.5 | Failed: 1/3 strict recall. |

At width 8, both drafters changed greedy text even with `--reproducible`. Quality scores are on the [model page](/models/qwen4-35b-a3b).

## Depth curves by machine

Curves can be partial. Missing depths are not estimates.

<!-- gen:decode-curves:start -->
### RTX 5060 Ti 16 GB (`rtx-5060ti-16gb`)

<DecodeChart machine="rtx-5060ti-16gb" />

| <span class="visually-hidden">Row variants</span> | arm | 4K | 16K | 24K | 32K | 48K | 64K | 80K | 96K | 128K | 160K | 192K | 208K | 224K | 240K | 256K | 288K | 320K | 352K | 360K | 368K | 376K | 384K | 448K | 464K | 472K | 512K | 576K | 640K | 644K | 688K |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), jesdga, NVFP4 (Basalt), DFlash2 width 6 + lookup, int8 KV, auto expert cache, xhigh, alloc 472K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="178" depth="4.0K" served /> |  | <CurveCell value="194" depth="22.9K" served /> | <CurveCell value="202" depth="32.0K" served /> |  | <CurveCell value="159" depth="63.0K" served /> |  | <CurveCell value="177" depth="94.8K" served /> | <CurveCell value="182" depth="126.1K" served /> |  | <CurveCell value="91.7" depth="186.6K" served /> |  |  |  | <CurveCell value="124" depth="253.8K" served /> |  | <CurveCell value="108" depth="315.2K" served /> |  |  |  | <CurveCell value="101" depth="379.9K" served /> |  | <CurveCell value="92.0" depth="446.6K" served /> | <CurveCell value="97.8" served /> | <CurveCell value="91.2" served /> |  |  |  |  |  |
| <TableDisclosure group="2" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab" toggle /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), IQ3_XXS (ISTA-DASLab, Strata), int8 KV, DFlash2 width 4, 2725 requested cache slots, xhigh, alloc 648K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="124" depth="1.9K" served /> |  | <CurveCell value="154" depth="22.0K" served /> | <CurveCell value="130" depth="30.0K" served /> |  | <CurveCell value="144" depth="62.0K" served /> |  | <CurveCell value="133" depth="94.0K" served /> | <CurveCell value="153" depth="125.9K" served /> |  | <CurveCell value="143" depth="190.0K" served /> |  |  |  | <CurveCell value="121" depth="254.0K" served /> |  | <CurveCell value="151" depth="318.0K" served /> |  |  |  |  | <CurveCell value="139" depth="382.0K" served /> | <CurveCell value="107" depth="446.0K" served /> |  |  | <CurveCell value="112" depth="509.9K" served /> | <CurveCell value="107" depth="574.0K" served /> | <CurveCell value="106" depth="637.9K" served /> | <CurveCell value="105" served /> |  |
| <TableDisclosure group="2" class="dc-e-strata dc-t-0" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), IQ3_XXS (ISTA-DASLab, Strata), f16 KV, full pinned RAM, 3.43 GiB cache, xhigh, alloc 376K | <CurveCell value="98.9" depth="4.0K" served /> | <CurveCell value="104" served /> |  | <CurveCell value="101" depth="32.0K" served /> |  | <CurveCell value="99.5" depth="64.0K" served /> |  | <CurveCell value="101" depth="96.0K" served /> | <CurveCell value="97.8" depth="128.0K" served /> | <CurveCell value="99.5" served /> | <CurveCell value="97.9" depth="192.0K" served /> |  | <CurveCell value="95.9" served /> |  | <CurveCell value="91.5" depth="254.0K" served /> | <CurveCell value="86.5" depth="286.0K" served /> | <CurveCell value="86.7" depth="318.0K" served /> | <CurveCell value="84.9" depth="350.0K" served /> | <CurveCell value="82.7" depth="358.0K" served /> | <CurveCell value="84.7" depth="366.0K" served /> | <CurveCell value="85.8" depth="374.0K" served /> |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="2" class="dc-e-strata dc-t-0" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), IQ3_XXS (ISTA-DASLab, Strata), int8 KV, 2725 requested cache slots, drafting off, alloc 688K | <CurveCell value="84.8" depth="1.9K" served /> |  | <CurveCell value="99.6" depth="22.0K" served /> | <CurveCell value="93.3" depth="30.0K" served /> |  | <CurveCell value="96.2" depth="62.0K" served /> |  | <CurveCell value="99.5" depth="94.0K" served /> | <CurveCell value="94.7" depth="125.9K" served /> |  | <CurveCell value="95.5" depth="190.0K" served /> |  |  |  | <CurveCell value="80.0" depth="254.0K" served /> |  | <CurveCell value="76.1" depth="318.0K" served /> |  |  |  |  | <CurveCell value="77.4" depth="382.0K" served /> | <CurveCell value="72.8" depth="446.0K" served /> |  |  | <CurveCell value="72.0" depth="509.9K" served /> | <CurveCell value="71.8" depth="574.0K" served /> | <CurveCell value="74.1" depth="637.9K" served /> |  | <CurveCell value="60.8" depth="686.0K" served /> |
| <TableDisclosure group="5" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" toggle /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-Q4_K_XL (Strata), int8 KV, MTP K5, 3391 requested cache slots, xhigh, alloc 192K | <CurveCell value="93.8" depth="4.0K" served /> |  | <CurveCell value="92.7" depth="21.8K" served /> | <CurveCell value="115" depth="32.0K" served /> |  | <CurveCell value="79.9" depth="64.0K" served /> |  | <CurveCell value="85.1" depth="93.5K" served /> | <CurveCell value="107" depth="126.1K" served /> |  | <CurveCell value="51.5" depth="188.9K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-1" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-Q4_K_M (Strata), f16 KV, full pinned RAM, 6.86 GiB cache, alloc 144K | <CurveCell value="64.0" depth="4.0K" served /> | <CurveCell value="65.4" served /> |  | <CurveCell value="65.3" depth="32.0K" served /> |  | <CurveCell value="71.5" depth="64.0K" served /> |  | <CurveCell value="68.4" depth="96.0K" served /> | <CurveCell value="75.0" depth="138.6K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-1" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S (Strata), int8 KV, 6 GiB RAM pool, alloc 256K | <CurveCell value="59.45" depth="4.0K" served /> | <CurveCell value="75.75" served /> |  | <CurveCell value="68.1" depth="32.0K" served /> |  | <CurveCell value="74.3" depth="64.0K" served /> |  |  | <CurveCell value="56.2" depth="128.0K" served /> | <CurveCell value="59.7" served /> | <CurveCell value="73.5" depth="192.0K" served /> |  |  |  | <CurveCell value="72.5" depth="254.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-1" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S (Strata), int8 KV, full RAM, 8.50 GiB cache, experimental, alloc 256K | <CurveCell value="94.4" depth="4.0K" /> | <CurveCell value="91.0" /> |  | <CurveCell value="107" depth="32.0K" /> |  | <CurveCell value="107" depth="64.0K" /> |  |  | <CurveCell value="105" depth="128.0K" /> | <CurveCell value="103" /> | <CurveCell value="102" depth="192.0K" /> |  |  |  | <CurveCell value="87.8" depth="254.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="9" class="dc-e-llama dc-t-0" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai" toggle /> | [S5-nano](/models/s5-nano), maritaca-ai, Q8_0, q8_0 KV, no drafter, alloc 256K | <CurveCell value="77.37" depth="4.0K" served /> |  | <CurveCell value="69.0" depth="24.0K" served /> | <CurveCell value="66.01" depth="32.0K" served /> |  | <CurveCell value="56.76" depth="64.0K" served /> |  |  | <CurveCell value="44.29" depth="128.0K" served /> |  | <CurveCell value="36.16" depth="192.0K" served /> |  |  | <CurveCell value="31.76" depth="240.0K" served /> | <CurveCell value="30.59" depth="255.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="9" class="dc-e-llama dc-t-0" /> | [S5-nano](/models/s5-nano), maritaca-ai, BF16, f16 KV, no drafter, alloc 200K | <CurveCell value="45.68" depth="4.0K" /> |  | <CurveCell value="42.46" depth="24.0K" /> | <CurveCell value="41.35" depth="32.0K" /> |  | <CurveCell value="37.31" depth="64.0K" /> |  |  | <CurveCell value="31.23" depth="128.0K" /> |  | <CurveCell value="26.41" depth="199.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="11" class="dc-e-llama dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth" toggle /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S, q8_0 KV, 8 GiB MoE cache (llama.cpp), alloc 256K | <CurveCell value="69.3" depth="4.0K" served /> | <CurveCell value="69.72" served /> |  | <CurveCell value="47.01" depth="32.0K" served /> |  | <CurveCell value="48.63" depth="64.0K" served /> |  |  | <CurveCell value="37.09" depth="128.0K" served /> |  | <CurveCell value="29.59" depth="192.0K" served /> |  |  |  | <CurveCell value="24.52" depth="254.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="11" class="dc-e-llama dc-t-0" /> | [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-Q4_K_XL, q8_0 KV, MTP K2, `--n-cpu-moe 40` (llama.cpp), alloc 80K | <CurveCell value="39.4" depth="4.0K" /> |  | <CurveCell value="40.83" depth="21.5K" /> | <CurveCell value="39.7" depth="32.0K" /> |  | <CurveCell value="37.6" depth="63.0K" /> | <CurveCell value="35.8" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="13" class="dc-e-llama dc-t-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab" toggle /> | [Inkling-2-Mini](/models/inkling-2-mini), IQ3_S (ISTA GSQ-RCO), q8_0 KV, no drafter, alloc 128K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="67.84" depth="4.0K" served /> |  |  | <CurveCell value="62.27" depth="32.0K" served /> |  | <CurveCell value="55.48" depth="64.0K" served /> |  |  | <CurveCell value="44.95" depth="127.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="13" class="dc-e-llama dc-t-0" /> | [Inkling-2-Mini](/models/inkling-2-mini), IQ3_S (ISTA GSQ-RCO), f16 KV, no drafter, alloc 96K | <CurveCell value="66.48" depth="4.0K" served /> |  |  | <CurveCell value="57.72" depth="32.0K" served /> |  | <CurveCell value="50.11" depth="64.0K" served /> |  | <CurveCell value="44.41" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="15" class="dc-e-llama dc-t-0" label="Qwen3.6-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth" toggle /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 2, q8_0 KV, `--n-cpu-moe 21`, alloc 96K | <CurveCell value="61.16" depth="4.0K" served /> |  |  |  |  | <CurveCell value="50.04" depth="64.0K" served /> |  | <CurveCell value="45.42" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="15" class="dc-e-llama dc-t-0" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 1, q8_0 KV, `--n-cpu-moe 19`, alloc 96K | <CurveCell value="60.6" depth="4.0K" /> |  |  |  |  | <CurveCell value="44.12" depth="64.0K" /> |  | <CurveCell value="37.92" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="15" class="dc-e-llama dc-t-0" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, `--n-cpu-moe 21`, alloc 96K | <CurveCell value="57.85" depth="4.0K" /> |  |  |  |  | <CurveCell value="47.25" depth="64.0K" /> |  | <CurveCell value="46.76" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="15" class="dc-e-llama dc-t-0" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, q8_0 KV, no drafter, `--n-cpu-moe 17`, alloc 96K | <CurveCell value="55.81" depth="4.0K" /> |  |  |  |  | <CurveCell value="42.52" depth="64.0K" /> |  | <CurveCell value="37.8" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="19" class="dc-e-llama dc-t-0" label="Gemma-4-26B-A4B, RTX 5060 Ti 16 GB, llama-server, catlilface" /> | [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), catlilface, NVFP4Q8, f16 KV, `--n-cpu-moe 7`, alloc 96K | <CurveCell value="58.77" depth="4.0K" served /> |  |  |  |  | <CurveCell value="49.56" depth="64.0K" served /> |  | <CurveCell value="45.59" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="20" class="dc-e-llama dc-t-1" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, unsloth" toggle /> | [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q3_K_XL, q8_0 KV, no drafter, alloc 64K | <CurveCell value="58.4" depth="4.0K" served /> |  |  | <CurveCell value="52.86" depth="32.0K" served /> |  | <CurveCell value="47.4" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="20" class="dc-e-llama dc-t-1" /> | [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q3_K_XL, q4_0 KV, no drafter, alloc 128K | <CurveCell value="51.59" depth="4.0K" /> |  |  | <CurveCell value="38.32" depth="32.0K" /> |  | <CurveCell value="29.36" depth="64.0K" /> |  |  | <CurveCell value="20.52" depth="127.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="22" class="dc-e-llama dc-t-0" label="Gemma-4-12B, RTX 5060 Ti 16 GB, llama-server, FreedomAISVR" /> | [Gemma-4-12B](/models/gemma-4-12b-it), FreedomAISVR, NVFP4, f16 KV, no drafter, alloc 256K | <CurveCell value="49.55" depth="4.0K" served /> |  |  |  |  |  |  | <CurveCell value="41.57" depth="96.0K" served /> |  |  |  |  |  |  | <CurveCell value="33.11" depth="255.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="23" class="dc-e-llama dc-t-1" label="Gemma-4-12B, RTX 5060 Ti 16 GB, llama-server, unsloth" /> | [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, UD-Q4_K_XL, f16 KV, no drafter, alloc 256K | <CurveCell value="47.39" depth="4.0K" served /> |  |  |  |  |  |  | <CurveCell value="40.26" depth="96.0K" served /> |  |  |  |  |  |  | <CurveCell value="32.18" depth="255.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="24" class="dc-e-llama dc-t-1" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, unsloth" toggle /> | [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, no drafter, alloc 64K | <CurveCell value="29.36" depth="4.0K" served /> |  | <CurveCell value="25.84" depth="24.0K" served /> |  |  | <CurveCell value="20.92" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="24" class="dc-e-llama dc-t-1" /> | [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 2, alloc 64K | <CurveCell value="47.05" depth="4.0K" /> |  | <CurveCell value="37.84" depth="24.0K" /> |  |  | <CurveCell value="30.82" depth="63.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="24" class="dc-e-llama dc-t-1" /> | [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 3, alloc 56K | <CurveCell value="41.42" depth="4.0K" /> |  | <CurveCell value="37.61" depth="24.0K" /> |  | <CurveCell value="28.57" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="24" class="dc-e-llama dc-t-1" /> | [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 1, alloc 64K | <CurveCell value="37.16" depth="4.0K" /> |  | <CurveCell value="34.34" depth="24.0K" /> |  |  | <CurveCell value="26.28" depth="63.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="24" class="dc-e-llama dc-t-1" /> | [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, f16 KV, no drafter, alloc 52K | <CurveCell value="29.96" depth="4.0K" /> |  | <CurveCell value="27.21" depth="24.0K" /> |  | <CurveCell value="24.34" depth="51.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="29" class="dc-e-prism dc-t-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-llama, prism-ml" toggle /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, no drafter, alloc 136K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="42.1" depth="4.0K" served /> |  | <CurveCell value="37.3" depth="24.0K" served /> |  |  | <CurveCell value="30.1" depth="64.0K" served /> |  |  | <CurveCell value="22.4" depth="135.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="29" class="dc-e-prism dc-t-0" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, q8_0 KV, no drafter, alloc 208K | <CurveCell value="46.0" depth="4.0K" served /> |  | <CurveCell value="38.2" depth="24.0K" served /> |  |  | <CurveCell value="28.2" depth="64.0K" served /> |  |  |  |  |  | <CurveCell value="14.5" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="29" class="dc-e-prism dc-t-0" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, q8_0 KV, no drafter, alloc 240K | <CurveCell value="41.7" depth="4.0K" served /> |  | <CurveCell value="34.9" depth="24.0K" served /> |  |  | <CurveCell value="26.5" depth="64.0K" served /> |  |  |  |  |  |  |  | <CurveCell value="12.8" depth="239.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="29" class="dc-e-prism dc-t-0" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, refusal-ablation LoRA at scale 1.0, alloc 136K | <CurveCell value="40.8" depth="4.0K" served /> |  | <CurveCell value="36.2" depth="24.0K" served /> |  |  | <CurveCell value="29.2" depth="64.0K" served /> |  |  | <CurveCell value="22.0" depth="135.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="29" class="dc-e-prism dc-t-0" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, f16 KV, no drafter, alloc 120K | <CurveCell value="46.3" depth="4.0K" /> |  | <CurveCell value="40.5" depth="24.0K" /> |  |  | <CurveCell value="32.2" depth="64.0K" /> |  |  | <CurveCell value="25.1" depth="119.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="34" class="dc-e-llama dc-t-0" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab" toggle /> | [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, no drafter, alloc 64K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="29.43" depth="4.0K" served /> |  | <CurveCell value="25.89" depth="24.0K" served /> |  |  | <CurveCell value="21.13" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="34" class="dc-e-llama dc-t-0" /> | [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 2, alloc 56K | <CurveCell value="45.88" depth="4.0K" /> |  | <CurveCell value="31.89" depth="24.0K" /> |  | <CurveCell value="26.19" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="34" class="dc-e-llama dc-t-0" /> | [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 3, alloc 48K | <CurveCell value="37.33" depth="4.0K" /> |  | <CurveCell value="30.8" depth="24.0K" /> |  | <CurveCell value="31.58" depth="47.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="34" class="dc-e-llama dc-t-0" /> | [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 1, alloc 56K | <CurveCell value="33.4" depth="4.0K" /> |  | <CurveCell value="29.68" depth="24.0K" /> |  | <CurveCell value="24.64" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="38" class="dc-e-llama dc-t-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski" /> | [Arete-27B](/models/arete-27b), bartowski, Q3_K_M, q8_0 KV, no drafter, alloc 64K | <CurveCell value="27.6" depth="4.0K" served /> |  | <CurveCell value="24.49" depth="24.0K" served /> | <CurveCell value="23.4" depth="32.0K" served /> |  | <CurveCell value="20.07" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.

A shaded row tagged `serving` is the config I serve.

### M1 Max 32 GB (`m1-max-32gb`)

<DecodeChart machine="m1-max-32gb" />

| <span class="visually-hidden">Row variants</span> | arm | 4K | 8K | 16K | 24K | 32K | 40K | 48K | 64K | 80K | 96K | 128K | 160K | 192K | 208K | 224K | 240K |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" label="Qwen3.6-35B-A3B, M1 Max 32 GB, llama-server, unsloth" toggle /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, alloc 96K | <CurveCell value="43.68" served /> |  |  |  |  |  | <CurveCell value="19.23" depth="48.0K" served /> |  | <CurveCell value="13.01" depth="80.0K" served /> |  |  |  |  |  |  |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, f16 KV, alloc 40K, wired 25000 † | <CurveCell value="69.12" /> | <CurveCell value="71.34" /> | <CurveCell value="65.66" /> | <CurveCell value="61.03" depth="24.0K" /> | <CurveCell value="56.52" depth="32.0K" /> | <CurveCell value="52.6" depth="40.0K" /> |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, f16 KV, no drafter, alloc 64K, wired 25000 † | <CurveCell value="50.49" /> | <CurveCell value="48.41" /> | <CurveCell value="46.17" /> | <CurveCell value="43.71" depth="24.0K" /> | <CurveCell value="41.5" depth="32.0K" /> | <CurveCell value="39.32" depth="40.0K" /> | <CurveCell value="37.2" depth="48.0K" /> | <CurveCell value="33.64" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, alloc 96K, wired 25000 † |  | <CurveCell value="44.1" /> | <CurveCell value="31.15" /> | <CurveCell value="24.16" depth="24.0K" /> | <CurveCell value="19.64" depth="32.0K" /> | <CurveCell value="16.55" depth="40.0K" /> |  | <CurveCell value="11.23" depth="64.0K" /> |  | <CurveCell value="7.86" depth="96.0K" /> |  |  |  |  |  |  |
| <TableDisclosure group="5" class="dc-e-llama dc-t-1" label="Gemma-4-26B-A4B, M1 Max 32 GB, llama-server, unsloth" /> | [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), unsloth, UD-Q4_K_XL, MTP, f16 KV, alloc 208K, wired 24000 † | <CurveCell value="61.25" /> | <CurveCell value="64.95" /> | <CurveCell value="56.65" /> | <CurveCell value="52.72" depth="24.0K" /> | <CurveCell value="46.46" depth="32.0K" /> |  | <CurveCell value="41.04" depth="48.0K" /> | <CurveCell value="36.22" depth="64.0K" /> | <CurveCell value="33.25" depth="80.0K" /> | <CurveCell value="28.73" depth="96.0K" /> | <CurveCell value="25.17" /> | <CurveCell value="21.25" /> | <CurveCell value="17.3" /> |  |  |  |
| <TableDisclosure group="6" class="dc-e-mlx dc-t-0" label="Qwen3.6-35B-A3B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), mlx-community, 4-bit, f16 KV, no drafter, alloc 36K, wired 24000 † | <CurveCell value="53.3" served /> |  | <CurveCell value="49.6" served /> |  | <CurveCell value="42.2" depth="33.0K" served /> | <CurveCell value="42.0" depth="37.0K" served /> |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="7" class="dc-e-mlx dc-t-0" label="Gemma-4-26B-A4B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), mlx-community, 4-bit, f16 KV, no drafter, alloc 64K, wired 24000 † | <CurveCell value="51.1" /> |  | <CurveCell value="43.5" /> | <CurveCell value="39.6" depth="24.5K" /> | <CurveCell value="35.6" depth="33.0K" /> |  | <CurveCell value="28.8" depth="49.0K" /> | <CurveCell value="12.83" depth="70.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="8" class="dc-e-omlx dc-t-0" label="Inkling-2-Mini, M1 Max 32 GB, omlx, mlx-community" /> | [Inkling-2-Mini](/models/inkling-2-mini), mlx-community, oQ4e (oMLX), unquantized KV, no drafter, alloc 64K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="40.87" served /> |  |  |  | <CurveCell value="33.26" depth="32.0K" served /> |  |  | <CurveCell value="29.9" depth="63.0K" served /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="9" class="dc-e-lms dc-t-0" label="Gemma-4-12B, M1 Max 32 GB, lms, lmstudio-community" /> | [Gemma-4-12B](/models/gemma-4-12b-it), lmstudio-community, LM Studio MLX 4-bit, retired, wired 24000 † | <CurveCell value="34.19" /> |  | <CurveCell value="32.05" /> |  | <CurveCell value="30.59" depth="32.0K" /> |  |  | <CurveCell value="27.08" depth="64.0K" /> |  | <CurveCell value="24.52" depth="96.0K" /> | <CurveCell value="23.23" /> |  |  |  |  |  |
| <TableDisclosure group="10" class="dc-e-llama dc-t-2" label="Gemma-4-12B, M1 Max 32 GB, llama-server, unsloth" toggle /> | [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, Q4_K_XL, f16 KV, no drafter, 2 slots, alloc 96K, wired 25000 † | <CurveCell value="24.98" served /> | <CurveCell value="24.14" served /> | <CurveCell value="22.83" served /> | <CurveCell value="21.53" depth="24.0K" served /> | <CurveCell value="20.57" depth="32.0K" served /> | <CurveCell value="19.51" depth="40.0K" served /> | <CurveCell value="18.63" depth="48.0K" served /> | <CurveCell value="16.93" depth="64.0K" served /> | <CurveCell value="15.72" depth="80.0K" served /> |  |  |  |  |  |  |  |
| <TableDisclosure group="10" class="dc-e-llama dc-t-2" /> | [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, Q4_K_XL, f16 KV, no drafter, 1 slot, wired 24000 † | <CurveCell value="24.64" /> | <CurveCell value="24.05" /> | <CurveCell value="22.66" /> | <CurveCell value="21.59" depth="24.0K" /> | <CurveCell value="20.58" depth="32.0K" /> |  | <CurveCell value="18.75" depth="48.0K" /> | <CurveCell value="17.42" depth="64.0K" /> | <CurveCell value="15.87" depth="80.0K" /> | <CurveCell value="14.91" depth="96.0K" /> | <CurveCell value="13.04" /> | <CurveCell value="11.3" /> | <CurveCell value="10.24" /> | <CurveCell value="9.69" /> | <CurveCell value="9.24" /> | <CurveCell value="8.86" /> |
| <TableDisclosure group="12" class="dc-e-mlx dc-t-0" label="Ternary-Bonsai-27B, M1 Max 32 GB, mlx_lm.server, prism-ml" /> | [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, 2-bit, f16 KV, no drafter (MLX), wired 24000 † | <CurveCell value="24.5" /> | <CurveCell value="24.2" /> | <CurveCell value="22.9" /> | <CurveCell value="22.0" depth="24.0K" /> | <CurveCell value="20.5" depth="32.0K" /> | <CurveCell value="12.1" depth="44.0K" /> | <CurveCell value="17.69" depth="56.0K" /> | <CurveCell value="17.27" depth="58.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="13" class="dc-e-mlx dc-t-0" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, mlx_lm.server, prism-ml" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, MLX 2-bit, f16, no drafter, bonsai2-mlx-server.py, alloc 28K † | <CurveCell value="21.47" served /> |  |  | <CurveCell value="12.13" depth="24.0K" served /> | <CurveCell value="10.45" depth="32.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="14" class="dc-e-llama dc-t-2" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, bartowski" toggle /> | [Qwen3.8-27B](/models/qwen3.8-27b), Q4_K_M (bartowski), MTP n-max 3, f16 KV, alloc 72K, wired 25000 † |  | <CurveCell value="18.21" /> | <CurveCell value="16.08" /> | <CurveCell value="17.22" depth="24.0K" /> | <CurveCell value="16.4" depth="32.0K" /> | <CurveCell value="15.61" depth="40.0K" /> | <CurveCell value="14.97" depth="48.0K" /> | <CurveCell value="14.3" depth="56.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="14" class="dc-e-llama dc-t-2" /> | [Qwen3.8-27B](/models/qwen3.8-27b), Q4_K_M (bartowski), MTP n-max 3, f16 KV, alloc 72K | <CurveCell value="11.77" /> |  |  |  |  |  |  | <CurveCell value="8.57" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="16" class="dc-e-prism dc-t-1" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, prism-llama, prism-ml" toggle /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, no drafter, alloc 256K, wired 25000 † <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="17.86" served /> |  |  | <CurveCell value="16.05" depth="24.0K" served /> |  |  |  | <CurveCell value="13.05" depth="64.0K" served /> |  |  |  | <CurveCell value="9.07" served /> |  |  |  |  |
| <TableDisclosure group="16" class="dc-e-prism dc-t-1" /> | [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, f16 KV, no drafter, alloc 256K, wired 25000 † | <CurveCell value="17.05" /> |  |  | <CurveCell value="12.26" depth="24.0K" /> |  |  |  | <CurveCell value="7.91" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| <TableDisclosure group="18" class="dc-e-mlx dc-t-0" label="Qwen3.8-27B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | [Qwen3.8-27B](/models/qwen3.8-27b), mlx-community, 4-bit, f16 KV, no drafter, alloc 24K, wired 24000 † |  | <CurveCell value="17.1" served /> | <CurveCell value="16.4" served /> | <CurveCell value="15.29" depth="28.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="19" class="dc-e-prism dc-t-0" label="Ternary-Bonsai-27B, M1 Max 32 GB, prism-llama, prism-ml" toggle /> | [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, Q2_g64, f16 KV, no drafter (prism fork), alloc 128K, wired 25000 † | <CurveCell value="14.95" /> | <CurveCell value="16.25" /> | <CurveCell value="15.62" /> | <CurveCell value="15.07" depth="25.0K" /> | <CurveCell value="14.45" depth="33.0K" /> | <CurveCell value="13.92" depth="41.0K" /> | <CurveCell value="13.4" depth="49.0K" /> | <CurveCell value="12.5" depth="66.0K" /> | <CurveCell value="11.45" depth="82.0K" /> | <CurveCell value="10.76" depth="98.0K" /> | <CurveCell value="9.67" /> |  |  |  |  |  |
| <TableDisclosure group="19" class="dc-e-prism dc-t-0" /> | [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, Q4_0 KV + bias, no drafter (prism fork), wired 24000 † | <CurveCell value="14.79" /> | <CurveCell value="13.22" /> | <CurveCell value="10.77" /> | <CurveCell value="9.08" depth="24.0K" /> | <CurveCell value="7.85" depth="32.0K" /> |  |  |  |  |  |  |  |  |  |  |  |
| <TableDisclosure group="21" class="dc-e-llama dc-t-3" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, ISTA-DASLab" /> | [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), f16 KV, no drafter, alloc 160K, wired 24000 † | <CurveCell value="14.14" /> | <CurveCell value="13.82" /> | <CurveCell value="13.25" /> | <CurveCell value="12.83" depth="24.0K" /> | <CurveCell value="12.39" depth="32.0K" /> | <CurveCell value="11.95" depth="40.0K" /> | <CurveCell value="11.51" depth="48.0K" /> | <CurveCell value="10.9" depth="64.0K" /> | <CurveCell value="10.24" depth="80.0K" /> | <CurveCell value="9.69" depth="96.0K" /> | <CurveCell value="8.72" /> | <CurveCell value="7.94" /> |  |  |  |  |
| <TableDisclosure group="22" class="dc-e-llama dc-t-2" label="Inkling-2-Mini, M1 Max 32 GB, llama-server, unsloth" /> | [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q4_K_XL, f16 KV, no drafter (llama.cpp), alloc 96K | <CurveCell value="7.31" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.

A shaded row tagged `serving` is the config I serve.

† measured with the earlier context-creep tool rather than `llama-benchy` on real code text. The two methods are not directly comparable.
<!-- gen:decode-curves:end -->
