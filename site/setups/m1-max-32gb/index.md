# Apple M1 Max 32 GB

My Apple Silicon laptop serves models over Metal with `llama-server`, the PrismML `llama.cpp` fork, `omlx` and `mlx_lm.server`. I rarely code with it now, but I keep testing on it. Retired runtimes are in the [M1 Max archive](/setups/m1-max-32gb/archive).

## Hardware and standing limits

- **Chip and memory.** Apple M1 Max, 32 GB unified memory, macOS.
- **Standing Metal limit.** `iogpu.wired_limit_mb=25000` caps GPU wired memory at 25 GB and leaves headroom for macOS.
- **Workload profile.** A dedicated single-stream model server (`--parallel 1`, `-ngl 999 -fa on`).

## Top picks

- **Best coding agent.** [Qwen3.8-27B](/models/qwen3.8-27b) bartowski `Q4_K_M` (`f16` KV, `xhigh`) scores **93%**† blind, with an `mtp/3` drafter in that run. It finished 8 of 8 libraries with 1 medium bug and 3 compactions in 213 min, and scored 91%† under an `8192` thinking budget. It scores **96.6%** on HumanEval+ and reaches `72k` at 12.4 tok/s shallow and 9.7 tok/s deep without a drafter.
- **Best long-context 27B.** The 3-bit [Qwen3.8-27B](/models/qwen3.8-27b) builds, ISTA `IQ3_S-mtp` and unsloth `UD-IQ3_S` (`f16` KV, no drafter, `xhigh`), reach `147k` near the 8 tok/s floor and score **96.0%** on HumanEval+. ISTA scores **80.5%**† blind. Unsloth scores **90.5%**† blind, but that run merged `master` mid-run, so it is not strictly comparable on the base. [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) `PTQ1_0` (`prism-ml` fork `prism-b10685-7dffb15`) reaches `160k` at 17.9 tok/s shallow and 9.1 tok/s deep, with **96.3%** on HumanEval+. Its agent coding run is pending.
- **Fast MoE and the widest complete agent window.** [Inkling 2 Mini](/models/inkling-2-mini) `oQ4e` on oMLX decodes 40.87 tok/s shallow and 29.90 tok/s at `64k`, and scores **72%**† guided. [Gemma-4-26B-A4B](/models/gemma-4-26b-a4b) UD-Q4_K_XL (`f16` KV, `mtp/2`, thinking on) stretches to `197k` at 60.1 tok/s shallow and 19.1 tok/s deep. It scores **97.3%** on HumanEval+, **47.5%**† blind and **57%**† guided.

## M1 Max Metal quirks

- **Prefer `f16` KV over `q8_0`.** Metal dequantization of `q8_0` KV costs 2 to 4 µs per token against 0.2 to 0.3 µs for `f16`, which drops Gemma-4-26B from 45.9 to 6.3 tok/s at 32K. Use `q8_0` only when memory forces it.
- **MTP helps MoEs and slows dense 27B models.** On real code text, MTP loses at every depth on dense Qwen3.8 builds, so serve them without a drafter. MTP wins on Qwen3.6 (`mtp/3`) and Gemma-4-26B (`mtp/2`).
- **Ternary packing flips on Metal.** [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) `PTQ1_0` beats `PQ2_0`, which hits the floor at `41k`, at every depth. On CUDA the result is the opposite.
- **Engine choice for looped models.** [Inkling 2 Mini](/models/inkling-2-mini) runs at 7.3 tok/s on `llama.cpp` b12909, below the floor, and at 40.9 tok/s shallow on oMLX 0.8.4.
- **MLX trade-off.** `mlx_lm.server` has no slots, ignores `--reasoning-budget` and can run out of memory without warning. Always pass `--prompt-cache-size 2` and keep a 5% margin on the agent window.

## Complete configurations

<!-- gen:setup-complete:start -->
| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-llama dc-t-2" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, bartowski" toggle /> | <ModelSpec base="Qwen3.8-27B" quant="Q4_K_M" server="llama-server" publisher="bartowski" repo="bartowski/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-bartowski-q4km" model-page="/models/qwen3.8-27b" top serving /> | 72k | <TokCell shallow="12.4" deep="9.7" cap="mem" /> | <ScoreCell value="0.982/0.951" sub="100% completion" top /> | <ScoreCell value="93" pill="mendel-blind" top /> | <span title="HumanEval+ 5h04 · Agent coding 3h33">8h38</span> |
| <TableDisclosure group="1" class="dc-e-llama dc-t-2" /> | <ModelSpec base="Qwen3.8-27B" quant="Q4_K_M" server="llama-server" publisher="bartowski" repo="bartowski/Qwen3.8-27B-GGUF" kv="f16" effort="medium" page="/files/qwen38-bartowski-q4km" model-page="/models/qwen3.8-27b" top /> | 72k | <TokCell shallow="12.4" deep="9.7" cap="mem" /> | <ScoreCell value="0.982/0.939†" sub="100% completion" top /> | <ScoreCell value="87" pill="mendel-blind" top /> | <span title="HumanEval+ 3h32 · Agent coding 2h09">5h42</span> |
| <TableDisclosure group="2" class="dc-e-llama dc-t-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" top serving /> | 147k | <TokCell shallow="13.60" deep="7.97" cap="speed" /> | <ScoreCell value="0.976/0.945" sub="100% completion" /> | <ScoreCell value="90.5" pill="mendel-blind" top /> | <span title="HumanEval+ 6h29 · Agent coding 3h05">9h34</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-3" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, ISTA-DASLab" toggle /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top serving /> | 147k | <TokCell shallow="14.1" deep="8.1" cap="speed" /> | <ScoreCell value="0.976/0.945" sub="100% completion" /> | <ScoreCell value="80.5" pill="mendel-blind" top /> | <span title="HumanEval+ 5h32 · Agent coding 1h49">7h21</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-3" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" drafter="mtp/3" kv="f16" effort="medium" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top /> | 128k | <TokCell shallow="15.1" deep="9.7" cap="mem" stale /> | <ScoreCell value="0.976/0.945†" sub="99% completion" /> | <ScoreCell value="76.5" pill="mendel-blind" /> | <span title="HumanEval+ 3h12 · Agent coding 2h15">5h27</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-3" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="f16" effort="low" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" /> | 147k | <TokCell shallow="14.1" deep="8.1" cap="speed" /> | <ScoreCell value="0.976/0.933†" sub="99% completion" /> | <ScoreCell value="66" note="88%" pill="mendel-blind" /> | <span title="HumanEval+ 2h27 · Agent coding 2h43">5h10</span> |
| <TableDisclosure group="7" class="dc-e-llama dc-t-1" label="Gemma-4-26B-A4B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" serving /> | **197k** | <TokCell shallow="60.1" deep="19.1" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.988/0.957" sub="100% completion" top /> | <ScoreCell value="47.5" pill="mendel-blind" /> | <span title="HumanEval+ 1h57 · Agent coding 1h21"><b>3h18</b></span> |
| <TableDisclosure group="8" class="dc-e-llama dc-t-0" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, AtomicChat" /> | <ModelSpec base="Qwen3.8-27B" quant="AD-IQ3_S" server="llama-server" publisher="AtomicChat" repo="AtomicChat/Qwen3.8-27B-GGUF" kv="f16" effort="medium" page="/files/qwen38-atomicchat-ad-iq3s" model-page="/models/qwen3.8-27b" /> | 104k | <TokCell shallow="14.3" deep="9.6" cap="mem" /> | <ScoreCell value="0.988/0.927†" sub="100% completion" top /> | <ScoreCell value="37.5" note="38%" pill="mendel-blind" /> | <span title="HumanEval+ 3h11 · Agent coding 1h00"><b>4h10</b></span> |
| <TableDisclosure group="9" class="dc-e-llama dc-t-2" label="Gemma-4-12B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | **245k** | <TokCell shallow="25.0" deep="9.2" cap="mem" top-shallow /> | <ScoreCell value="0.976/0.939" sub="100% completion" /> | <ScoreCell value="33.75" note="38%" pill="mendel-guided" /> | <span title="HumanEval+ 0h43 · Agent coding 1h38"><b>2h21</b></span> |
| <TableDisclosure group="10" class="dc-e-mlx dc-t-0" label="Qwen3.8-27B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | <ModelSpec base="Qwen3.8-27B" quant="4-bit" server="mlx_lm.server" publisher="mlx-community" repo="mlx-community/Qwen3.8-27B-4bit" kv="f16" effort="low" page="/files/qwen38-mlx-4bit" model-page="/models/qwen3.8-27b" /> | 25k | <TokCell shallow="17.3" deep="14.8" cap="mem" top-deep /> | <ScoreCell value="0.976/0.927" sub="100% completion" /> | <ScoreCell value="12.5†" note="13%" pill="mendel-blind" /> | <span title="HumanEval+ 2h09 · Agent coding 1h25"><b>3h34</b></span> |

† from an earlier serving config or method; re-run pending.
<!-- gen:setup-complete:end -->

## In-progress configurations

<!-- gen:setup-partial:start -->
| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-prism dc-t-1" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, prism-llama, prism-ml" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" top serving /> | **160k** | <TokCell shallow="17.9" deep="9.1" cap="mem" /> | <ScoreCell value="0.988/0.939" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 4h49 · Agent coding —">4h49†</span> |
| <TableDisclosure group="2" class="dc-e-llama dc-t-1" label="Gemma-4-26B-A4B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" top /> | **2x82k** | <TokCell shallow="66.6" deep="33.6" cap="mem" stale top-shallow top-deep /> | <ScoreCell value="0.988/0.957" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 1h57 · Agent coding —">1h57†</span> |
| <TableDisclosure group="3" class="dc-e-mlx dc-t-0" label="Qwen3.8-27B, M1 Max 32 GB, mlx_lm.server, mlx-community" /> | <ModelSpec base="Qwen3.8-27B" quant="4-bit" server="mlx_lm.server" publisher="mlx-community" repo="mlx-community/Qwen3.8-27B-4bit" kv="f16" effort="medium" page="/files/qwen38-mlx-4bit" model-page="/models/qwen3.8-27b" top /> | 25k | <TokCell shallow="17.3" deep="14.8" cap="mem" /> | <ScoreCell value="0.982/0.939" sub="100% completion" top /> | <ScoreCell value="not run" /> | <span title="HumanEval+ 3h32 · Agent coding —">3h32†</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-2" label="Gemma-4-12B, M1 Max 32 GB, llama-server, unsloth" toggle /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" top /> | **2x82k** | <TokCell shallow="25.0" deep="15.7" cap="mem" stale /> | <ScoreCell value="0.976/0.939" sub="100% completion" /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 0h43 · Agent coding —">0h43†</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-2" /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" drafter="mtp/4" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" top /> | 4x49k | <TokCell shallow="42.9" deep="27.7" cap="mem" stale top-shallow top-deep /> | <ScoreCell value="0.976/0.939" sub="100% completion" /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 0h43 · Agent coding —">0h43†</span> |
| <TableDisclosure group="4" class="dc-e-llama dc-t-2" /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" drafter="mtp/4" kv="q8_0" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" top /> | 16k | <TokCell shallow="13.8" deep="6.5" cap="speed" stale /> | <ScoreCell value="0.976/0.939" sub="100% completion" /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 0h43 · Agent coding —">0h43†</span> |
| <TableDisclosure group="7" class="dc-e-omlx dc-t-0" label="Inkling-2-Mini, M1 Max 32 GB, omlx, mlx-community" /> | <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" page="/files/inkling2-mini-omlx-oq4e" model-page="/models/inkling-2-mini" serving /> | **64k** | <TokCell shallow="40.87" deep="29.90" cap="mem" top-shallow top-deep /> | <ScoreCell value="not run" /> | <ScoreCell value="64.8" pill="mendel-guided" top /> | <span title="HumanEval+ — · Agent coding 2h12">2h12†</span> |

† from an earlier serving config or method; re-run pending.
<!-- gen:setup-partial:end -->

## Fast-mode HumanEval+

<!-- gen:setup-evalplus:start -->
| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" label="Gemma-4-26B-A4B, M1 Max 32 GB, llama-server, unsloth" toggle /> | <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" serving /> | 8192 | 16384 | <ScoreCell value="0.988/0.957" sub="100% completion" top /> | none | 19/164 | <TokCell shallow="60.1" deep="19.1" /> | 1h57 |
| <TableDisclosure group="1" class="dc-e-llama dc-t-1" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="off" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" /> | none | 8192 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | — | <TokCell shallow="60.1" deep="19.1" /> | 0h20 |
| <TableDisclosure group="2" class="dc-e-prism dc-t-1" label="Ternary-Bonsai-2-27B, M1 Max 32 GB, prism-llama, prism-ml" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" serving /> | 8192 | 16384 | <ScoreCell value="0.988/0.939" sub="100% completion" top /> | none | 10/164 | <TokCell shallow="17.9" deep="9.1" /> | 4h49 |
| <TableDisclosure group="3" class="dc-e-llama dc-t-2" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, bartowski" /> | <ModelSpec base="Qwen3.8-27B" quant="Q4_K_M" server="llama-server" publisher="bartowski" repo="bartowski/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-bartowski-q4km" model-page="/models/qwen3.8-27b" serving /> | 8192 | 16384 | <ScoreCell value="0.982/0.951" sub="100% completion" top /> | none | 9/164 | <TokCell shallow="12.4" deep="9.7" /> | 5h04 |
| <TableDisclosure group="5" class="dc-e-llama dc-t-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" serving /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 17/164 | <TokCell shallow="13.60" deep="7.97" /> | 6h29 |
| <TableDisclosure group="6" class="dc-e-llama dc-t-3" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, ISTA-DASLab" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" serving /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 13/164 | <TokCell shallow="14.1" deep="8.1" /> | 5h32 |
| <TableDisclosure group="7" class="dc-e-llama dc-t-2" label="Gemma-4-12B, M1 Max 32 GB, llama-server, unsloth" /> | <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | none | 8192 | <ScoreCell value="0.976/0.939" sub="100% completion" top /> | none | — | <TokCell shallow="25.0" deep="9.2" /> | 0h43 |
| <TableDisclosure group="8" class="dc-e-lms dc-t-0" label="Gemma-4-12B, M1 Max 32 GB, lms, lmstudio-community" /> | <ModelSpec base="Gemma-4-12B" quant="4-bit" server="lms" publisher="lmstudio-community" repo="lmstudio-community/gemma-4-12B-it-MLX-4bit" kv="f16" effort="off" page="/files/gemma12-lmstudio-mlx-4bit" model-page="/models/gemma-4-12b-it" /> | none | 30000 | <ScoreCell value="0.909/0.872" sub="100% completion" /> | none | — | <TokCell shallow="34.19" deep="23.23" /> | 1h33 |
<!-- gen:setup-evalplus:end -->

## Router serve presets

<!-- gen:setup-presets:start -->
### Official `llama-server` presets

```ini
[qwen3.8-27b-iq3s-f16]
hf = unsloth/Qwen3.8-27B-GGUF:UD-IQ3_S
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 188416
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-q4km]
hf = bartowski/Qwen3.8-27B-GGUF:Q4_K_M
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 73728
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-ista-f16]
hf = ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF:IQ3_S-mtp
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 163840
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-ista-f16-mtp3]
hf = ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF:IQ3_S-mtp
no-mmproj = true
spec-type = draft-mtp
spec-draft-n-max = 3
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 131072
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-26b-a4b-q4kxl-mtp2]
hf = unsloth/gemma-4-26b-a4b-it-GGUF:UD-Q4_K_XL
no-mmproj = true
spec-type = draft-mtp
spec-draft-n-max = 2
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 212992
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-ad-iq3s]
hf = AtomicChat/Qwen3.8-27B-GGUF:AD-IQ3_S
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 106496
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-12b-q4kxl]
hf = unsloth/gemma-4-12b-it-GGUF:Q4_K_XL
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 262144
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-12b-q4kxl-2slot]
hf = unsloth/gemma-4-12b-it-GGUF:Q4_K_XL
no-mmproj = true
parallel = 2
n-gpu-layers = 999
flash-attn = on
ctx-size = 196608
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```
<!-- gen:setup-presets:end -->
