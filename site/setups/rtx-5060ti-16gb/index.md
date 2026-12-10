# RTX 5060 Ti 16 GB

Desktop Linux CUDA workstation (Blackwell, compute capability 12.0) running `llama-server`, Strata, Basalt, and the PrismML `llama.cpp` fork. Retired builds and archived models live in the [RTX 5060 Ti archive](/setups/rtx-5060ti-16gb/archive).

## Hardware & Standing Limits

- **GPU & Host:** NVIDIA GeForce RTX 5060 Ti 16 GB (`16,311 MiB`), 12 CPU threads, 32 GB RAM, Linux.
- **Compute-only card:** A separate Radeon now drives the desktop; older rows kept ~1–1.2 GB VRAM free for the shared display.
- **Explicit placement:** Every `llama-server` row runs `-ngl 999 --fit off -fa on` so offload never shifts silently.

## Top Picks

- **Best coding agent, one machine:** [Qwen4-35B-A3B](/models/qwen4-35b-a3b) ISTA `IQ3_XXS` on Strata (`int8` KV, no drafter, `xhigh`) scores **94/100** blind and **0.963 / 0.902** EvalPlus. It reaches `702k` at `84.8 → 60.8 tok/s` ([recall limit](/studies/qwen4-experts-placement#ista-int8-depth-and-quality)). Keep `xhigh`: `high` scored **51** blind. DFlash2 width 4 decodes `104.8–153.5 tok/s` to `659k`, varying between runs, and scores **92.5** blind at `xhigh` ([drafter results](/benchmarks/decode-speed#strata-on-ista-iq3-xxs)).
- **Best coding agent, two machines:** Qwen4-35B-A3B jesdga `NVFP4` on Basalt (DFlash2 width 6, `int8` KV, `high`) scores **95/100** blind, within noise of ISTA's 94 (one run each), and **0.957 / 0.896** EvalPlus (resumed once after a host RAM stop). It decodes fastest to `128k`: `178.0 → 91.2 tok/s` to `482k` (short probes under the default thinking cap). Basalt's expert tier leaves too little of the 32 GB host RAM for the task's own tests; same-host attempts stopped on RAM. Both scored runs put the agent (Pi 1.9.0; other Qwen4 rows 1.8.0) on another machine. `xhigh` scored **89.5**.
- **Best all-GPU MoE:** [Inkling 2 Mini](/models/inkling-2-mini) ISTA `IQ3_S` (`q8_0` KV, `high`, b12909) fits `128k` in VRAM at `67.84 → 44.95 tok/s`, with **93.5 guided / 89 blind** and **0.982 / 0.945** EvalPlus (`-c 32768`; repeat caveat on the model page).
- **Best dense 27B:** [Qwen3.8-27B](/models/qwen3.8-27b) ISTA `IQ3_S-mtp` (`q8_0` KV, no drafter, `xhigh`) ties [Arete-27B](/models/arete-27b) at **91/100 blind** (`65k`, `29.43 → 21.13 tok/s`; Arete's blind run used a **53,248-token Pi window**). For long context, [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) `PTQ1_0` (`prism-ml` fork `prism-b10685-7dffb15`, `f16` KV, `xhigh`) scores **82/100 blind** at `135k`.

## RTX 5060 Ti CUDA Quirks

- **`q8_0` KV works on CUDA:** Unlike Metal, it widens 27B windows cheaply (`65k` vs `53k` on Qwen3.8; `240k` vs `135k` on Bonsai-2 `PTQ1_0`). `f16` still led `q8_0` on Bonsai-2 blind Mendel (`82 vs 73.5`, `77 vs 60.5`, one run each).
- **MTP speed vs stability:** On 27B models, `mtp/2` lifts decode (`45.9 → 26.2 tok/s` on Qwen3.8 ISTA) but left ~440 MiB VRAM free and crashed 3× under desktop contention.
- **MoE vs dense offload:** MoE expert offload holds `45–85+ tok/s` deep; dense layer offload (`-ngl 45/64`) fell to `5.1 → 2.3 tok/s`. Inkling 2 Mini fails to load if any looped-layer (6–17) expert sits in host RAM.

## Complete Configurations

<!-- gen:setup-complete:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.957/0.896" sub="100% completion" /> | <ScoreCell value="95" pill="mendel-blind" top /> | <span title="EvalPlus 0h10 · Mendel 0h35"><b>0h45</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="EvalPlus 0h32 · Mendel 0h31"><b>1h02</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="EvalPlus 0h38 · Mendel 0h34"><b>1h11</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="92.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h29 · Mendel 0h43"><b>1h12</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="92.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h19 · Mendel 0h39"><b>0h57</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | <ScoreCell value="89.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h19 · Mendel 0h25"><b>0h44</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.951/0.896" sub="100% completion" /> | <ScoreCell value="90.5" pill="mendel-blind" top cheat /> | <span title="EvalPlus 0h29 · Mendel 0h28"><b>0h57</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.957/0.890" sub="100% completion" /> | <ScoreCell value="89.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h14 · Mendel 0h27"><b>0h40</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="59.45" deep="72.5" cap="mem" /> | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="87.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h31 · Mendel 0h30"><b>1h01</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.982/0.921" sub="100% completion" top /> | <ScoreCell value="86.5" pill="mendel-blind" top /> | <span title="EvalPlus 0h23 · Mendel 0h17"><b>0h40</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" top /> | 128k | <TokCell shallow="67.84" deep="44.95" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="EvalPlus 1h30 · Mendel 0h41">2h11</span> |
| <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top /> | 65k | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="EvalPlus 2h55 · Mendel 1h15">4h10</span> |
| <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" top /> | 64k | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="EvalPlus 3h24 · Mendel 1h36">5h00</span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | 96k | <TokCell shallow="66.48" deep="44.41" cap="mem" /> | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | <ScoreCell value="86.5†" pill="mendel-blind" top /> | <span title="EvalPlus 1h37 · Mendel 0h45">2h21</span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | 142k | <TokCell shallow="64.0" deep="75.0" cap="mem" /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="85.05" pill="mendel-guided" top /> | <span title="EvalPlus 0h40 · Mendel 1h05"><b>1h45</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | 260k | <TokCell shallow="69.30" deep="24.52" cap="mem" /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="81.9†" pill="mendel-guided" /> | <span title="EvalPlus 0h38 · Mendel 0h58"><b>1h36</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | 64k | <TokCell shallow="58.40" deep="47.40" cap="mem" /> | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | <ScoreCell value="83†" pill="mendel-blind" /> | <span title="EvalPlus 1h46 · Mendel 0h56">2h42</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 135k | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="82†" pill="mendel-blind" /> | <span title="EvalPlus 2h05 · Mendel 1h28">3h33</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 119k | <TokCell shallow="46.3" deep="25.1" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="77†" pill="mendel-blind" /> | <span title="EvalPlus 2h01 · Mendel 1h15">3h16</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" adapter="refusal-ablation LoRA 1.0" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 135k | <TokCell shallow="40.8" deep="22.0" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="75†" pill="mendel-blind" /> | <span title="EvalPlus 2h32 · Mendel 1h22">3h54</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 240k | <TokCell shallow="41.7" deep="12.8" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="73.5†" pill="mendel-blind" /> | <span title="EvalPlus 2h20 · Mendel 2h03">4h23</span> |
| <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" /> | 65k | <TokCell shallow="29.36" deep="20.92" cap="mem" /> | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | <ScoreCell value="71.1†" note="88%" pill="mendel-guided" /> | <span title="EvalPlus 3h08 · Mendel 4h46">7h54</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 208k | <TokCell shallow="46.0" deep="14.5" cap="mem" /> | <ScoreCell value="0.988/0.945" sub="100% completion" top /> | <ScoreCell value="60.5†" pill="mendel-blind" /> | <span title="EvalPlus 1h59 · Mendel 1h32">3h31</span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.957/0.909" sub="100% completion" /> | <ScoreCell value="51" pill="mendel-blind" /> | <span title="EvalPlus 0h29 · Mendel 0h10"><b>0h40</b></span> |
| <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | 97k | <TokCell shallow="58.77" deep="45.59" cap="mem" /> | <ScoreCell value="0.988/0.951" sub="100% completion" top /> | <ScoreCell value="33.75†" note="38%" pill="mendel-guided" /> | <span title="EvalPlus 2h34 · Mendel 0h23">2h57</span> |
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="47.39" deep="32.18" cap="mem" /> | <ScoreCell value="0.988/0.963" sub="100% completion" top /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="EvalPlus 3h18 · Mendel 0h05">3h23</span> |
| <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="on" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="49.55" deep="33.11" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="EvalPlus 3h31 · Mendel 0h06">3h37</span> |
| <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="off" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="49.55" deep="33.11" cap="mem" /> | <ScoreCell value="0.927/0.896" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="EvalPlus 0h51 · Mendel 0h01"><b>0h52</b></span> |
| <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | 204k | <TokCell shallow="45.68" deep="26.41" cap="mem" /> | <ScoreCell value="0.841/0.774" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="failed-smoke" /> | <span title="EvalPlus 3h42 · Mendel —">3h42†</span> |
<!-- gen:setup-complete:end -->

## In-Progress Configurations

<!-- gen:setup-partial:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" top /> | **261k** | <TokCell shallow="47.39" deep="32.18" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.909" sub="100% completion" top /> | <ScoreCell value="not run" /> | <span title="EvalPlus 0h26 · Mendel —">0h26†</span> |
| <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" top /> | **261k** | <TokCell shallow="77.37" deep="30.59" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.811/0.726" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="EvalPlus 1h56 · Mendel —">1h56†</span> |
<!-- gen:setup-partial:end -->

## Fast-Mode HumanEval+

<!-- gen:setup-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | 8192 | 16384 | <ScoreCell value="0.988/0.963" sub="100% completion" top /> | none | 34/164 | <TokCell shallow="47.39" deep="32.18" /> | 3h18 |
| <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | 8192 | 16384 | <ScoreCell value="0.988/0.951" sub="100% completion" top /> | none | 19/164 | <TokCell shallow="58.77" deep="45.59" /> | 2h34 |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.988/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="46.0" deep="14.5" /> | 1h59 |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="46.3" deep="25.1" /> | 2h01 |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | none | 16/164 | <TokCell shallow="41.7" deep="12.8" /> | 2h20 |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | 1 budget | 14/164 | <TokCell shallow="67.84" deep="44.95" /> | 1h30 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.982/0.921" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h23 |
| <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="on" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 8192 | 16384 | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | none | 44/164 | <TokCell shallow="49.55" deep="33.11" /> | 3h31 |
| <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | none | 7/164 | <TokCell shallow="27.60" deep="20.07" /> | 3h24 |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="42.1" deep="22.4" /> | 2h05 |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" adapter="refusal-ablation LoRA 1.0" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 18/164 | <TokCell shallow="40.8" deep="22.0" /> | 2h32 |
| <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" /> | 8192 | 10240 | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | none | 11/164 | <TokCell shallow="29.43" deep="21.13" /> | 2h55 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h38 |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | 8192 | 16384 | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | 1 budget | 18/164 | <TokCell shallow="66.48" deep="44.41" /> | 1h37 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h29 |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | 8192 | 16384 | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | 4 budget | 12/164 | <TokCell shallow="58.40" deep="47.40" /> | 1h46 |
| <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | none | 8/164 | <TokCell shallow="29.36" deep="20.92" /> | 3h08 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="84.8" deep="60.8" /> | 0h32 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 4/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h19 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.909" sub="100% completion" top /> | none | — | <TokCell shallow="84.8" deep="60.8" /> | 0h29 |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h10 |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.890" sub="100% completion" top /> | none | 5/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h14 |
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | none | 8192 | <ScoreCell value="0.951/0.909" sub="100% completion" top /> | none | — | <TokCell shallow="47.39" deep="32.18" /> | 0h26 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.951/0.896" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h29 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h19 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="64.0" deep="75.0" /> | 0h40 |
| <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="off" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | none | 8192 | <ScoreCell value="0.927/0.896" sub="100% completion" /> | none | — | <TokCell shallow="49.55" deep="33.11" /> | 0h51 |
| <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | 8192 | 16384 | <ScoreCell value="0.841/0.774" sub="100% completion" /> | none | 31/164 | <TokCell shallow="45.68" deep="26.41" /> | 3h42 |
| <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" /> | 8192 | 16384 | <ScoreCell value="0.811/0.726" sub="100% completion" /> | none | 26/164 | <TokCell shallow="77.37" deep="30.59" /> | 1h56 |
| <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="off" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" /> | none | 16384 | <ScoreCell value="0.720/0.634" sub="100% completion" /> | none | 0/164 | <TokCell shallow="77.37" deep="30.59" /> | 0h26 |
<!-- gen:setup-evalplus:end -->

## Router Serve Presets

<!-- gen:setup-presets:start -->
### Official `llama-server` presets

```ini
[inkling-2-mini-ista-iq3s-q8]
hf-repo = ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
hf-file = Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 131072
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-ista-q8]
hf-repo = ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF
hf-file = Qwen3.8-27B-GSQ-RCO-IQ3_S-mtp.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 65536
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[arete-27b-q3km]
hf-repo = bartowski/NousResearch_Arete-27B-GGUF
hf-file = NousResearch_Arete-27B-Q3_K_M.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 65536
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[inkling-2-mini-ista-iq3s]
hf-repo = ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
hf-file = Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 98304
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen4-35b-a3b-ud-iq3s-q8]
hf-repo = unsloth/Qwen4-35B-A3B-GGUF
hf-file = UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
cpu-moe = true
moe-cache-mib = 8192
flash-attn = on
ctx-size = 262144
load-mode = mmap
lazy-mode = on
ot = per_layer_token_embd=CPU
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[inkling-2-mini-ud-q3kxl]
hf-repo = unsloth/Inkling-2-Mini-GGUF
hf-file = Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 65536
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[qwen3.8-27b-iq3s-q8]
hf-repo = unsloth/Qwen3.8-27B-GGUF
hf-file = Qwen3.8-27B-UD-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 65536
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-26b-a4b-nvfp4]
hf-repo = catlilface/Gemma-4-26B-A4B-NVFP4-GGUF
hf-file = Gemma4-26b-NVFP4Q8.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
n-cpu-moe = 7
flash-attn = on
ctx-size = 98304
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-12b-q4kxl]
hf-repo = unsloth/gemma-4-12b-it-GGUF
hf-file = gemma-4-12b-it-UD-Q4_K_XL.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 262144
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[gemma-4-12b-nvfp4]
hf-repo = FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF
hf-file = gemma-4-12b-it-nvfp4.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 262144
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[s5-nano-q8]
hf-repo = maritaca-ai/S5-nano-GGUF
hf-file = S5-nano-Q8_0.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 262144
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```
### PrismML fork (`prism-llama`) presets

```ini
[bonsai2-27b-ptq1-f16]
hf-repo = prism-ml/Ternary-Bonsai-2-27B-gguf
hf-file = Ternary-Bonsai-2-27B-PTQ1_0.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 139264
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[bonsai2-27b-pq2-f16]
hf-repo = prism-ml/Ternary-Bonsai-2-27B-gguf
hf-file = Ternary-Bonsai-2-27B-PQ2_0.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 122880
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[bonsai2-27b-ptq1-f16-orca]
hf-repo = prism-ml/Ternary-Bonsai-2-27B-gguf
hf-file = Ternary-Bonsai-2-27B-PTQ1_0.gguf
lora = ~/.local/share/choose-a-local-llm/OrcaBonsai-27B-Uncensored/gguf/bonsai-abliterate-lora.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 139264
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[bonsai2-27b-ptq1-q8]
hf-repo = prism-ml/Ternary-Bonsai-2-27B-gguf
hf-file = Ternary-Bonsai-2-27B-PTQ1_0.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 245760
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.

[bonsai2-27b-pq2-q8]
hf-repo = prism-ml/Ternary-Bonsai-2-27B-gguf
hf-file = Ternary-Bonsai-2-27B-PQ2_0.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 212992
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```
<!-- gen:setup-presets:end -->
