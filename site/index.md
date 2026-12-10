---
pageClass: page-home
---

# Irae's Local LLMs

<!-- Owner-locked intro: agents flag issues here but do not edit it without the owner's review. -->

This site documents how I choose my local LLMs. Manual testing is tedious and imprecise, so I designed my own method. [llama-benchy](https://github.com/eugr/llama-benchy) depth sweeps measure decode speed and usable context. [HumanEval+](/method/quality) checks single-turn code. My [agent coding challenge](/method/agent-coding) runs in the Pi harness on [a public codebase of mine](https://github.com/irae/mendel/tree/benchmark), so results are comparable, and a frontier cloud model scores each run out of 100.

I test on my RTX 5060 Ti 16 GB desktop and M1 Max 32 GB laptop. AI agents run and coordinate the benchmarks. For privacy, I use the winners in my [Local LLM Sandbox](https://github.com/irae/home-lab/blob/master/local-llm-sandboxed/README.md) and other projects.

## Current Winners

- **Best overall: [Qwen4-35B-A3B](/models/qwen4-35b-a3b) jesdga `NVFP4` on Basalt** (DFlash2 width 6, `int8` KV, `high`). Agent coding **95%**, HumanEval+ **92.7%** (base and plus averaged), **0h45** of test time. It decodes fastest to `128k`: `178.0 → 91.2 tok/s` to `482k` (thinking capped during speed probes). It takes over my whole Linux workstation to do so.
- **Lighter footprint: Qwen4-35B-A3B ISTA `IQ3_XXS` on Strata** (DFlash2 width 4, `int8` KV, `xhigh`). Agent coding **92.5%**, HumanEval+ **92.1%**, **0h57**. It decodes `104.8–153.5 tok/s` to `659k` and leaves room for the agent's tests on the same machine. Without the drafter, the same quant scored **94%**; a drafter changes speed, not output quality, and Qwen4 scores and speeds vary between runs. A close match from the same quantizer: [Inkling 2 Mini](/models/inkling-2-mini) ISTA `IQ3_S` (`q8_0` KV) scores agent coding **89%**† and HumanEval+ **96.3%** in **2h11**, and fits `128k` on the GPU at `67.84 → 44.95 tok/s`.

Both Qwen4 picks run on my [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/). I have not yet chosen between them for real work.

## Best Configuration per Model

<!-- gen:home-best-per-model:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | **482k** | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.957/0.896" sub="100% completion" /> | <ScoreCell value="95" pill="mendel-blind" top /> | <span title="HumanEval+ 0h10 · Agent coding 0h35"><b>0h45</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" top /> | 128k | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h30 · Agent coding 0h41"><b>2h11</b></span> |
| <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top /> | 65k | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h55 · Agent coding 1h15">4h10</span> |
| <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" top /> | 64k | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 3h24 · Agent coding 1h36">5h00</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 135k | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="82†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h05 · Agent coding 1h28">3h33</span> |
| <ModelSpec base="Gemma-4-26B-A4B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-26b-a4b-it-GGUF" drafter="mtp/2" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/gemma26-unsloth-ud-q4kxl" model-page="/models/gemma-4-26b-a4b" /> | **197k** | <TokCell shallow="60.1" deep="19.1" cap="mem" top-shallow /> | <ScoreCell value="0.988/0.957" sub="100% completion" top /> | <ScoreCell value="47.5" pill="mendel-blind" /> | <span title="HumanEval+ 1h57 · Agent coding 1h21">3h18</span> |
| <ModelSpec base="Gemma-4-12B" quant="Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | **245k** | <TokCell shallow="25.0" deep="9.2" cap="mem" /> | <ScoreCell value="0.976/0.939" sub="100% completion" top /> | <ScoreCell value="33.75" note="38%" pill="mendel-guided" /> | <span title="HumanEval+ 0h43 · Agent coding 1h38"><b>2h21</b></span> |
| <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | **204k** | <TokCell shallow="45.68" deep="26.41" cap="mem" top-shallow /> | <ScoreCell value="0.841/0.774" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="failed-smoke" /> | <span title="HumanEval+ 3h42 · Agent coding —">3h42†</span> |
<!-- gen:home-best-per-model:end -->

## Four Empirical Laws

1. **An 8192 thinking budget fixes single-turn benchmarks without hurting agents.** In fast mode, thinking-on beats thinking-off on every pair with zero empties. No forced failure passed in 12 re-runs with more thinking. Normal agent coding turns peak near ~1,400 thinking tokens.
2. **HumanEval+ is a gate, not an agent predictor.** [Gemma-4-12B](/models/gemma-4-12b-it) UD-Q4_K_XL (thinking on) leads HumanEval+ (**97.6%**) yet scores **0%** on agent coding (zero commits).
3. **Hardware flips optimal configs — never copy flags across machines.** On CUDA, `q8_0` KV doubles 27B context, MTP accelerates decode where VRAM fits, and `PQ2_0` decodes faster. On Metal, `f16` KV beats `q8_0`, MTP hurts dense 27Bs, and `PTQ1_0` beats `PQ2_0` by 4× context.
4. **Shallow speed hides deep collapse.** Dense layer offload (`-ngl 45/64`) collapses to `5.1 → 2.3 tok/s`; MoE expert offload holds `45–85+ tok/s` deep.
