---
pageClass: page-home
---

# Irae's Local LLMs

<!-- Owner-locked intro: agents flag issues here but do not edit it without the owner's review. -->

This site documents how I choose my local LLMs. Manual testing is tedious and imprecise, so I designed my own method. [llama-benchy](https://github.com/eugr/llama-benchy) depth sweeps measure decode speed and usable context. [HumanEval+](/method/quality) checks single-turn code. My [agent coding challenge](/method/agent-coding) runs in the Pi harness on [a public codebase of mine](https://github.com/irae/mendel/tree/benchmark), so results are comparable, and the best model available at scoring time scores each run out of 100.

I test on my RTX 5060 Ti 16 GB desktop and M1 Max 32 GB laptop. AI agents run and coordinate the benchmarks. For privacy, I use the winners in my [Local LLM Sandbox](https://github.com/irae/home-lab/blob/master/local-llm-sandboxed/README.md) and other projects.

## Best models so far

- **[Qwen4-35B-A3B](/models/qwen4-35b-a3b) on Strata** is what I serve. ISTA `IQ3_XXS-GSQ-RCO` (DFlash2 width 4, `int8` KV, `xhigh`) scores up to **97%** on agent coding (92.5% to 97% over three attempts) and **92.1%** on HumanEval+ in 0h52. It decodes 104.8 to 153.5 tok/s up to `659k`. Unsloth `UD-Q4_K_XL` (MTP K5, `int8` KV, `high`) scores up to **94%** (81.5% to 94%) and **93.0%** in 0h54, and stops at `193k`. I will try both and decide later. Qwen4 is very good and very fast, but its scores [vary between runs](/models/qwen4-35b-a3b#repeat-runs). Basalt is faster, but too unstable to serve.
- **ISTA's [Inkling 2 Mini](/models/inkling-2-mini) and [Qwen3.8-27B](/models/qwen3.8-27b)** come close. Inkling 2 Mini `IQ3_S-GSQ-RCO` (`q8_0` KV, `high`) scores **89%**† on agent coding and **96.3%** on HumanEval+ in 2h11. It fits `128k` on the GPU. Before Qwen4, I used Qwen3.8-27B `IQ3_S-GSQ-RCO-mtp` (`q8_0` KV, no drafter, `xhigh`) for months on my personal finance and email. It scores **91%**† on agent coding and **95.4%** on HumanEval+ in 4h10.

All of these run on my [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/). HumanEval+ here is the mean of the base and plus scores.

## Best configuration per model

<!-- gen:home-best-per-model:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="97" pill="mendel-blind" top /> | <span title="HumanEval+ 0h24 · Agent coding 0h28"><b>0h52</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" top mark="serving" /> | 128k | <TokCell shallow="67.84" deep="44.95" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h30 · Agent coding 0h41">2h11</span> |
| <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" model-page="/models/swift-qwen4-35b-a3b" top mark="best" /> | **201k** | <TokCell shallow="105.26" deep="94.06" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="89" pill="mendel-blind" top /> | <span title="HumanEval+ 0h27 · Agent coding 0h27"><b>0h54</b></span> |
| <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-GSQ-RCO-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top mark="serving" /> | 65k | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h55 · Agent coding 1h15">4h10</span> |
| <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" top /> | 64k | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 3h24 · Agent coding 1h36">5h00</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" top mark="best" /> | 135k | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="82†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h05 · Agent coding 1h28">3h33</span> |
| <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" variant="mac" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" mark="best" /> | **197k** | <TokCell shallow="60.1" deep="19.1" cap="mem" /> | <ScoreCell value="0.988/0.957" sub="100% completion" top /> | <ScoreCell value="47.5" pill="mendel-blind" /> | <span title="HumanEval+ 1h57 · Agent coding 1h21">3h18</span> |
| <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" variant="mac" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | **245k** | <TokCell shallow="25.0" deep="9.2" cap="mem" /> | <ScoreCell value="0.976/0.939" sub="100% completion" top /> | <ScoreCell value="33.75" note="38%" pill="mendel-guided" /> | <span title="HumanEval+ 0h43 · Agent coding 1h38">2h21</span> |
| <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | **204k** | <TokCell shallow="45.68" deep="26.41" cap="mem" /> | <ScoreCell value="0.841/0.774" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="failed-smoke" /> | <span title="HumanEval+ 3h42 · Agent coding —">3h42†</span> |
<!-- gen:home-best-per-model:end -->

## Four empirical laws

1. **An 8192-token thinking budget fixes single-turn benchmarks without hurting agents.** In fast mode, thinking on beats thinking off on every pair, with zero empty answers.
2. **HumanEval+ is a gate, not an agent predictor.** [Gemma-4-12B](/models/gemma-4-12b-it) UD-Q4_K_XL on the RTX leads HumanEval+ at **97.6%** but scores **0%**† on agent coding.
3. **Never copy flags across machines.** On CUDA, `q8_0` KV doubles dense 27B context and `PQ2_0` decodes faster. On Metal, `f16` KV beats `q8_0`, MTP slows dense 27Bs, and `PTQ1_0` reaches 4× the context of `PQ2_0`.
4. **Agent autonomy is now the bar.** The blind task tests autonomy. The guided task tests whether a model follows detailed instructions. Before Qwen4, guided was enough to keep my private work off cloud models. Local models are gaining autonomy, so I may drop guided in 2027 ([details](/benchmarks/mendel#blind-and-guided)).
