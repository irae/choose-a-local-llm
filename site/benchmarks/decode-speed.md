# Decode Speed vs Context Depth

Shallow 4K benchmarks hide how fast a local model actually runs once an agent loads real code into context. Every configuration is swept from `4K` up to its usable ceiling — stopping at the first OOM, swap growth, or drop below the **8 tok/s** usability floor. See [Speed & Memory Method](/method/speed-and-memory).

## Key Takeaways

- **Hardware determines optimal flags:** On RTX 5060 Ti (CUDA), `q8_0` KV doubles 27B context cleanly with modest speed cost, and `PQ2_0` outpaces `PTQ1_0`. On M1 Max (Metal), `f16` KV outpaces `q8_0` by up to 7× at depth, MTP helps MoEs while hurting dense 27B builds, and `PTQ1_0` beats `PQ2_0` (opposite of CUDA).
- **MoE expert offload works; dense layer offload collapses:** Keeping 7–21 MoE expert layers in host RAM (`--n-cpu-moe`) sustains `45+ tok/s` at `97k` on 16 GB VRAM, while offloading 19 dense layers (`-ngl 45/64`) collapsed to `5.1 → 2.3 tok/s`. For cold prefill, decode, and GPU expert-cache sizing with a pinned host-RAM expert arena, see [Qwen4 Experts Placement](/studies/qwen4-experts-placement).
- **MLX runs flat until an abrupt OOM:** `llama-server` degrades smoothly inside `-c`; `mlx_lm.server` stays fast until the generation thread dies on Metal OOM.

## Best Curve per Model & Backend

<!-- gen:decode-summary:start -->
| best curve | tok/s (shallow → deep) | at |
|---|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | **383k** |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow top-deep /> | 128k |
| <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" /> | <TokCell shallow="60.1" deep="19.1" cap="mem" top-shallow /> | 197k |
| <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | <TokCell shallow="58.77" deep="45.59" cap="mem" top-shallow top-deep /> | 97k |
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | <TokCell shallow="47.39" deep="32.18" cap="mem" /> | **261k** |
| <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | <TokCell shallow="45.68" deep="26.41" cap="mem" /> | 204k |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | 135k |
| <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" model-page="/models/inkling-2-mini" /> | <TokCell shallow="40.87" deep="29.90" cap="mem" /> | 64k |
| <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" /> | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | 65k |
| <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" /> | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | 64k |
| <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | <TokCell shallow="25.0" deep="9.2" cap="mem" /> | **245k** |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="MLX 2-bit" server="mlx" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-mlx-2bit" adapter="bonsai2-mlx-server.py" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai2-prism-mlx-2bit" model-page="/models/bonsai-2-27b" /> | <TokCell shallow="21.47" deep="10.45" cap="mem" /> | 28k |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | <TokCell shallow="17.9" deep="9.1" cap="mem" /> | 160k |
| <ModelSpec base="Qwen3.8-27B" quant="4-bit" server="mlx_lm.server" publisher="mlx-community" repo="mlx-community/Qwen3.8-27B-4bit" kv="f16" effort="low" hardware="m1-max-32gb" page="/files/qwen38-mlx-4bit" model-page="/models/qwen3.8-27b" /> | <TokCell shallow="17.3" deep="14.8" cap="mem" /> | 25k |
| <ModelSpec base="Qwen3.8-27B" quant="Q4_K_M" server="llama-server" publisher="bartowski" repo="bartowski/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-bartowski-q4km" model-page="/models/qwen3.8-27b" /> | <TokCell shallow="12.4" deep="9.7" cap="mem" /> | 72k |
<!-- gen:decode-summary:end -->

## Drafters on Qwen4-35B-A3B

On Strata at 4K and 32K, MTP K=4 and K=5 reach about `1.4x` over no drafter, with DFlash2 close behind. The fastest width is not settled. Prompt lookup gives no gain. Host paging makes every rate provisional. These drafter configurations have no output-parity, recall or coding check.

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

An earlier scout, against matched controls, measured `1.42x` at MTP K=6 (3 runs) and `1.27x` at K=7 and K=8 (1 run). Later sweeps stop at K=5.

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

### Strata at 64K and 128K

One run per arm at 65,527 and 129,085 tokens, each against its own off run. The order flips with depth, so no width is settled.

| drafter | 64K tok/s (speedup) | 128K tok/s (speedup) |
|---|--:|--:|
| MTP K=3 | 93.6 (1.36x) | 88.4 (1.17x) |
| MTP K=4 | 81.4 (1.24x) | 102.1 (1.36x) |
| MTP K=5 | 79.9 (1.16x) | 107.3 (1.43x) |
| DFlash2 K=4 | 90.0 (1.36x) | 104.8 (1.45x) |
| DFlash2 K=5 | 93.6 (1.39x) | 99.5 (1.36x) |

### llama.cpp

<ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="n-cpu-moe 40" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" model-page="/models/qwen4-35b-a3b" />

Partial and provisional. This sweep failed its residency gate, so its rates do not compare with Strata. Cells show MTP / off tok/s.

| K | runs | 4K code | 4K edit | 32K code | 32K edit | speedup | draft acceptance |
|--:|--:|--:|--:|--:|--:|--:|--:|
| 1 | 1 | 36.6 / 31.4 | 34.6 / 31.4 | 34.2 / 27.3 | 30.2 / 28.4 | 1.14 | 0.81 |
| **2** | 3 | 39.4 / 31.0 | 35.8 / 30.6 | 39.7 / 28.6 | 33.8 / 28.6 | **1.25** | 0.71 |
| 3 | 3 | 35.0 / 31.3 | 31.9 / 31.5 | 40.1 / 28.8 | 32.3 / 29.0 | 1.15 | 0.59 |
| 4 | 2 | 29.6 / 31.9 | 29.3 / 31.4 | 45.6 / 28.9 | 31.2 / 25.9 | 1.13 | 0.53 |
| 5 | 1 | 28.9 / 31.7 | 25.2 / 30.6 | 41.0 / 27.4 | 31.1 / 27.8 | 1.06 | 0.47 |

## Full Depth Curves by Machine

Every curve recorded in `data/setups/*/models.json`, generated automatically.

<!-- gen:decode-curves:start -->
### RTX 5060 Ti 16 GB (`rtx-5060ti-16gb`)

<DecodeChart machine="rtx-5060ti-16gb" />

| arm | 4K | 16K | 24K | 32K | 48K | 64K | 96K | 128K | 160K | 192K | 208K | 224K | 240K | 256K | 288K | 320K | 352K | 360K | 368K | 376K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| [Qwen4-35B-A3B](/models/qwen4-35b-a3b), IQ3_XXS (ISTA-DASLab, Strata), f16 KV, full pinned RAM, 3.43 GiB cache, xhigh, -c 376K | <CurveCell value="98.9" served /> | <CurveCell value="104" served /> |  | <CurveCell value="101" served /> |  | <CurveCell value="99.5" depth="64.0K" served /> | <CurveCell value="101" depth="96.0K" served /> | <CurveCell value="97.8" depth="128.0K" served /> | <CurveCell value="99.5" served /> | <CurveCell value="97.9" depth="192.0K" served /> |  | <CurveCell value="95.9" served /> |  | <CurveCell value="91.5" depth="254.0K" served /> | <CurveCell value="86.5" served /> | <CurveCell value="86.7" served /> | <CurveCell value="84.9" served /> | <CurveCell value="82.7" served /> | <CurveCell value="84.7" served /> | <CurveCell value="85.8" served /> |
| [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-Q4_K_M (Strata), f16 KV, full pinned RAM, 6.86 GiB cache, -c 144K | <CurveCell value="64.0" served /> | <CurveCell value="65.4" served /> |  | <CurveCell value="65.3" served /> |  | <CurveCell value="71.5" depth="64.0K" served /> | <CurveCell value="68.4" depth="96.0K" served /> | <CurveCell value="75.0" depth="138.6K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S (Strata), int8 KV, 6 GiB RAM pool, -c 256K | <CurveCell value="59.45" served /> | <CurveCell value="75.75" served /> |  | <CurveCell value="68.1" served /> |  | <CurveCell value="74.3" depth="64.0K" served /> |  | <CurveCell value="56.2" depth="128.0K" served /> | <CurveCell value="59.7" served /> | <CurveCell value="73.5" depth="192.0K" served /> |  |  |  | <CurveCell value="72.5" depth="254.0K" served /> |  |  |  |  |  |  |
| [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S (Strata), int8 KV, full RAM, 8.50 GiB cache, experimental, -c 256K | <CurveCell value="94.4" /> | <CurveCell value="91.0" /> |  | <CurveCell value="107" /> |  | <CurveCell value="107" depth="64.0K" /> |  | <CurveCell value="105" depth="128.0K" /> | <CurveCell value="103" /> | <CurveCell value="102" depth="192.0K" /> |  |  |  | <CurveCell value="87.8" depth="254.0K" /> |  |  |  |  |  |  |
| [S5-nano](/models/s5-nano), maritaca-ai, Q8_0, q8_0 KV, no drafter, -c 256K | <CurveCell value="77.37" served /> |  | <CurveCell value="69.0" served /> | <CurveCell value="66.01" served /> |  | <CurveCell value="56.76" depth="64.0K" served /> |  | <CurveCell value="44.29" depth="128.0K" served /> |  | <CurveCell value="36.16" depth="192.0K" served /> |  |  | <CurveCell value="31.76" depth="240.0K" served /> | <CurveCell value="30.59" depth="255.0K" served /> |  |  |  |  |  |  |
| [S5-nano](/models/s5-nano), maritaca-ai, BF16, f16 KV, no drafter, -c 200K | <CurveCell value="45.68" /> |  | <CurveCell value="42.46" /> | <CurveCell value="41.35" /> |  | <CurveCell value="37.31" depth="64.0K" /> |  | <CurveCell value="31.23" depth="128.0K" /> |  | <CurveCell value="26.41" depth="199.0K" /> |  |  |  |  |  |  |  |  |  |  |
| [Qwen4-35B-A3B](/models/qwen4-35b-a3b), unsloth, UD-IQ3_S, q8_0 KV, 8 GiB MoE cache (llama.cpp), -c 256K | <CurveCell value="69.3" served /> | <CurveCell value="69.72" served /> |  | <CurveCell value="47.01" served /> |  | <CurveCell value="48.63" depth="64.0K" served /> |  | <CurveCell value="37.09" depth="128.0K" served /> |  | <CurveCell value="29.59" depth="192.0K" served /> |  |  |  | <CurveCell value="24.52" depth="254.0K" served /> |  |  |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), IQ3_S (ISTA GSQ-RCO), q8_0 KV, no drafter, -c 128K | <CurveCell value="67.84" served /> |  |  | <CurveCell value="62.27" served /> |  | <CurveCell value="55.48" depth="64.0K" served /> |  | <CurveCell value="44.95" depth="127.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), IQ3_S (ISTA GSQ-RCO), f16 KV, no drafter, -c 96K | <CurveCell value="66.48" served /> |  |  | <CurveCell value="57.72" served /> |  | <CurveCell value="50.11" depth="64.0K" served /> | <CurveCell value="44.41" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 2, q8_0 KV, `--n-cpu-moe 21`, -c 96K | <CurveCell value="61.16" served /> |  |  |  |  | <CurveCell value="50.04" depth="64.0K" served /> | <CurveCell value="45.42" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 1, q8_0 KV, `--n-cpu-moe 19`, -c 96K | <CurveCell value="60.6" /> |  |  |  |  | <CurveCell value="44.12" depth="64.0K" /> | <CurveCell value="37.92" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, `--n-cpu-moe 21`, -c 96K | <CurveCell value="57.85" /> |  |  |  |  | <CurveCell value="47.25" depth="64.0K" /> | <CurveCell value="46.76" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, q8_0 KV, no drafter, `--n-cpu-moe 17`, -c 96K | <CurveCell value="55.81" /> |  |  |  |  | <CurveCell value="42.52" depth="64.0K" /> | <CurveCell value="37.8" depth="95.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), catlilface, NVFP4Q8, f16 KV, `--n-cpu-moe 7`, -c 96K | <CurveCell value="58.77" served /> |  |  |  |  | <CurveCell value="49.56" depth="64.0K" served /> | <CurveCell value="45.59" depth="95.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q3_K_XL, q8_0 KV, no drafter, -c 64K | <CurveCell value="58.4" served /> |  |  | <CurveCell value="52.86" served /> |  | <CurveCell value="47.4" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q3_K_XL, q4_0 KV, no drafter, -c 128K | <CurveCell value="51.59" /> |  |  | <CurveCell value="38.32" /> |  | <CurveCell value="29.36" depth="64.0K" /> |  | <CurveCell value="20.52" depth="127.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Gemma-4-12B](/models/gemma-4-12b-it), FreedomAISVR, NVFP4, f16 KV, no drafter, -c 256K | <CurveCell value="49.55" served /> |  |  |  |  |  | <CurveCell value="41.57" depth="96.0K" served /> |  |  |  |  |  |  | <CurveCell value="33.11" depth="255.0K" served /> |  |  |  |  |  |  |
| [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, UD-Q4_K_XL, f16 KV, no drafter, -c 256K | <CurveCell value="47.39" served /> |  |  |  |  |  | <CurveCell value="40.26" depth="96.0K" served /> |  |  |  |  |  |  | <CurveCell value="32.18" depth="255.0K" served /> |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, no drafter, -c 64K | <CurveCell value="29.36" served /> |  | <CurveCell value="25.84" served /> |  |  | <CurveCell value="20.92" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 2, -c 64K | <CurveCell value="47.05" /> |  | <CurveCell value="37.84" /> |  |  | <CurveCell value="30.82" depth="63.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 3, -c 56K | <CurveCell value="41.42" /> |  | <CurveCell value="37.61" /> |  | <CurveCell value="28.57" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, q8_0 KV, MTP n-max 1, -c 64K | <CurveCell value="37.16" /> |  | <CurveCell value="34.34" /> |  |  | <CurveCell value="26.28" depth="63.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), unsloth, UD-IQ3_S, f16 KV, no drafter, -c 52K | <CurveCell value="29.96" /> |  | <CurveCell value="27.21" /> |  | <CurveCell value="24.34" depth="51.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, q8_0 KV, no drafter, -c 208K | <CurveCell value="46.0" served /> |  | <CurveCell value="38.2" served /> |  |  | <CurveCell value="28.2" depth="64.0K" served /> |  |  |  |  | <CurveCell value="14.5" served /> |  |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, no drafter, -c 136K | <CurveCell value="42.1" served /> |  | <CurveCell value="37.3" served /> |  |  | <CurveCell value="30.1" depth="64.0K" served /> |  | <CurveCell value="22.4" depth="135.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, q8_0 KV, no drafter, -c 240K | <CurveCell value="41.7" served /> |  | <CurveCell value="34.9" served /> |  |  | <CurveCell value="26.5" depth="64.0K" served /> |  |  |  |  |  |  | <CurveCell value="12.8" depth="239.0K" served /> |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, refusal-ablation LoRA at scale 1.0, -c 136K | <CurveCell value="40.8" served /> |  | <CurveCell value="36.2" served /> |  |  | <CurveCell value="29.2" depth="64.0K" served /> |  | <CurveCell value="22.0" depth="135.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, f16 KV, no drafter, -c 120K | <CurveCell value="46.3" /> |  | <CurveCell value="40.5" /> |  |  | <CurveCell value="32.2" depth="64.0K" /> |  | <CurveCell value="25.1" depth="119.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, no drafter, -c 64K | <CurveCell value="29.43" served /> |  | <CurveCell value="25.89" served /> |  |  | <CurveCell value="21.13" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 2, -c 56K | <CurveCell value="45.88" /> |  | <CurveCell value="31.89" /> |  | <CurveCell value="26.19" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 3, -c 48K | <CurveCell value="37.33" /> |  | <CurveCell value="30.8" /> |  | <CurveCell value="31.58" depth="47.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), q8_0 KV, MTP n-max 1, -c 56K | <CurveCell value="33.4" /> |  | <CurveCell value="29.68" /> |  | <CurveCell value="24.64" depth="55.0K" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| [Arete-27B](/models/arete-27b), bartowski, Q3_K_M, q8_0 KV, no drafter, -c 64K | <CurveCell value="27.6" served /> |  | <CurveCell value="24.49" served /> | <CurveCell value="23.4" served /> |  | <CurveCell value="20.07" depth="63.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.

### M1 Max 32 GB (`m1-max-32gb`)

<DecodeChart machine="m1-max-32gb" />

| arm | 4K | 8K | 16K | 24K | 32K | 40K | 48K | 64K | 80K | 96K | 128K | 160K | 192K | 208K | 224K | 240K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, -c 96K | <CurveCell value="43.68" served /> |  |  |  |  |  | <CurveCell value="19.23" depth="48.0K" served /> |  | <CurveCell value="13.01" depth="80.0K" served /> |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, f16 KV, -c 40K, wired 25000 † | <CurveCell value="69.12" /> | <CurveCell value="71.34" /> | <CurveCell value="65.66" /> | <CurveCell value="61.03" depth="24.0K" /> | <CurveCell value="56.52" depth="32.0K" /> | <CurveCell value="52.6" depth="40.0K" /> |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, f16 KV, no drafter, -c 64K, wired 25000 † | <CurveCell value="50.49" /> | <CurveCell value="48.41" /> | <CurveCell value="46.17" /> | <CurveCell value="43.71" depth="24.0K" /> | <CurveCell value="41.5" depth="32.0K" /> | <CurveCell value="39.32" depth="40.0K" /> | <CurveCell value="37.2" depth="48.0K" /> | <CurveCell value="33.64" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), unsloth, UD-Q4_K_XL, MTP n-max 3, q8_0 KV, -c 96K, wired 25000 † |  | <CurveCell value="44.1" /> | <CurveCell value="31.15" /> | <CurveCell value="24.16" depth="24.0K" /> | <CurveCell value="19.64" depth="32.0K" /> | <CurveCell value="16.55" depth="40.0K" /> |  | <CurveCell value="11.23" depth="64.0K" /> |  | <CurveCell value="7.86" depth="96.0K" /> |  |  |  |  |  |  |
| [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), unsloth, UD-Q4_K_XL, MTP, f16 KV, -c 208K, wired 24000 † | <CurveCell value="61.25" /> | <CurveCell value="64.95" /> | <CurveCell value="56.65" /> | <CurveCell value="52.72" depth="24.0K" /> | <CurveCell value="46.46" depth="32.0K" /> |  | <CurveCell value="41.04" depth="48.0K" /> | <CurveCell value="36.22" depth="64.0K" /> | <CurveCell value="33.25" depth="80.0K" /> | <CurveCell value="28.73" depth="96.0K" /> | <CurveCell value="25.17" /> | <CurveCell value="21.25" /> | <CurveCell value="17.3" /> |  |  |  |
| [Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b), mlx-community, 4-bit, f16 KV, no drafter, -c 36K, wired 24000 † | <CurveCell value="53.3" served /> |  | <CurveCell value="49.6" served /> |  | <CurveCell value="42.2" depth="33.0K" served /> | <CurveCell value="42.0" depth="37.0K" served /> |  |  |  |  |  |  |  |  |  |  |
| [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b), mlx-community, 4-bit, f16 KV, no drafter, -c 64K, wired 24000 † | <CurveCell value="51.1" /> |  | <CurveCell value="43.5" /> | <CurveCell value="39.6" depth="24.5K" /> | <CurveCell value="35.6" depth="33.0K" /> |  | <CurveCell value="28.8" depth="49.0K" /> | <CurveCell value="12.83" depth="70.0K" /> |  |  |  |  |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), mlx-community, oQ4e (oMLX), unquantized KV, no drafter, -c 64K | <CurveCell value="40.87" served /> |  |  |  | <CurveCell value="33.26" depth="32.0K" served /> |  |  | <CurveCell value="29.9" depth="63.0K" served /> |  |  |  |  |  |  |  |  |
| [Gemma-4-12B](/models/gemma-4-12b-it), lmstudio-community, LM Studio MLX 4-bit, retired, wired 24000 † | <CurveCell value="34.19" /> |  | <CurveCell value="32.05" /> |  | <CurveCell value="30.59" depth="32.0K" /> |  |  | <CurveCell value="27.08" depth="64.0K" /> |  | <CurveCell value="24.52" depth="96.0K" /> | <CurveCell value="23.23" /> |  |  |  |  |  |
| [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, Q4_K_XL, f16 KV, no drafter, 2 slots, -c 96K, wired 25000 † | <CurveCell value="24.98" served /> | <CurveCell value="24.14" served /> | <CurveCell value="22.83" served /> | <CurveCell value="21.53" depth="24.0K" served /> | <CurveCell value="20.57" depth="32.0K" served /> | <CurveCell value="19.51" depth="40.0K" served /> | <CurveCell value="18.63" depth="48.0K" served /> | <CurveCell value="16.93" depth="64.0K" served /> | <CurveCell value="15.72" depth="80.0K" served /> |  |  |  |  |  |  |  |
| [Gemma-4-12B](/models/gemma-4-12b-it), unsloth, Q4_K_XL, f16 KV, no drafter, 1 slot, wired 24000 † | <CurveCell value="24.64" /> | <CurveCell value="24.05" /> | <CurveCell value="22.66" /> | <CurveCell value="21.59" depth="24.0K" /> | <CurveCell value="20.58" depth="32.0K" /> |  | <CurveCell value="18.75" depth="48.0K" /> | <CurveCell value="17.42" depth="64.0K" /> | <CurveCell value="15.87" depth="80.0K" /> | <CurveCell value="14.91" depth="96.0K" /> | <CurveCell value="13.04" /> | <CurveCell value="11.3" /> | <CurveCell value="10.24" /> | <CurveCell value="9.69" /> | <CurveCell value="9.24" /> | <CurveCell value="8.86" /> |
| [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, 2-bit, f16 KV, no drafter (MLX), wired 24000 † | <CurveCell value="24.5" /> | <CurveCell value="24.2" /> | <CurveCell value="22.9" /> | <CurveCell value="22.0" depth="24.0K" /> | <CurveCell value="20.5" depth="32.0K" /> | <CurveCell value="12.1" depth="44.0K" /> | <CurveCell value="17.69" depth="56.0K" /> | <CurveCell value="17.27" depth="58.0K" /> |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, MLX 2-bit, f16, no drafter, bonsai2-mlx-server.py, -c 28K † | <CurveCell value="21.47" served /> |  |  | <CurveCell value="12.13" depth="24.0K" served /> | <CurveCell value="10.45" depth="32.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), Q4_K_M (bartowski), MTP n-max 3, f16 KV, -c 72K, wired 25000 † |  | <CurveCell value="18.21" /> | <CurveCell value="16.08" /> | <CurveCell value="17.22" depth="24.0K" /> | <CurveCell value="16.4" depth="32.0K" /> | <CurveCell value="15.61" depth="40.0K" /> | <CurveCell value="14.97" depth="48.0K" /> | <CurveCell value="14.3" depth="56.0K" /> |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), Q4_K_M (bartowski), MTP n-max 3, f16 KV, -c 72K | <CurveCell value="11.77" /> |  |  |  |  |  |  | <CurveCell value="8.57" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PTQ1_0, f16 KV, no drafter, -c 256K, wired 25000 † | <CurveCell value="17.86" served /> |  |  | <CurveCell value="16.05" depth="24.0K" served /> |  |  |  | <CurveCell value="13.05" depth="64.0K" served /> |  |  |  | <CurveCell value="9.07" served /> |  |  |  |  |
| [Ternary-Bonsai-2-27B](/models/bonsai-2-27b), prism-ml, PQ2_0, f16 KV, no drafter, -c 256K, wired 25000 † | <CurveCell value="17.05" /> |  |  | <CurveCell value="12.26" depth="24.0K" /> |  |  |  | <CurveCell value="7.91" depth="64.0K" /> |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), mlx-community, 4-bit, f16 KV, no drafter, -c 24K, wired 24000 † |  | <CurveCell value="17.1" served /> | <CurveCell value="16.4" served /> | <CurveCell value="15.29" depth="28.0K" served /> |  |  |  |  |  |  |  |  |  |  |  |  |
| [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, Q2_g64, f16 KV, no drafter (prism fork), -c 128K, wired 25000 † | <CurveCell value="14.95" /> | <CurveCell value="16.25" /> | <CurveCell value="15.62" /> | <CurveCell value="15.07" depth="25.0K" /> | <CurveCell value="14.45" depth="33.0K" /> | <CurveCell value="13.92" depth="41.0K" /> | <CurveCell value="13.4" depth="49.0K" /> | <CurveCell value="12.5" depth="66.0K" /> | <CurveCell value="11.45" depth="82.0K" /> | <CurveCell value="10.76" depth="98.0K" /> | <CurveCell value="9.67" /> |  |  |  |  |  |
| [Ternary-Bonsai-27B](/models/bonsai-27b), prism-ml, Q4_0 KV + bias, no drafter (prism fork), wired 24000 † | <CurveCell value="14.79" /> | <CurveCell value="13.22" /> | <CurveCell value="10.77" /> | <CurveCell value="9.08" depth="24.0K" /> | <CurveCell value="7.85" depth="32.0K" /> |  |  |  |  |  |  |  |  |  |  |  |
| [Qwen3.8-27B](/models/qwen3.8-27b), IQ3_S-mtp (ISTA GSQ-RCO), f16 KV, no drafter, -c 160K, wired 24000 † | <CurveCell value="14.14" /> | <CurveCell value="13.82" /> | <CurveCell value="13.25" /> | <CurveCell value="12.83" depth="24.0K" /> | <CurveCell value="12.39" depth="32.0K" /> | <CurveCell value="11.95" depth="40.0K" /> | <CurveCell value="11.51" depth="48.0K" /> | <CurveCell value="10.9" depth="64.0K" /> | <CurveCell value="10.24" depth="80.0K" /> | <CurveCell value="9.69" depth="96.0K" /> | <CurveCell value="8.72" /> | <CurveCell value="7.94" /> |  |  |  |  |
| [Inkling-2-Mini](/models/inkling-2-mini), unsloth, UD-Q4_K_XL, f16 KV, no drafter (llama.cpp), -c 96K | <CurveCell value="7.31" /> |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.

† measured with the earlier context-creep tool rather than `llama-benchy` on real code text. The two methods are not directly comparable.
<!-- gen:decode-curves:end -->
