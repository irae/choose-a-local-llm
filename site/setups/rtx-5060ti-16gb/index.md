# RTX 5060 Ti 16 GB

My desktop Linux CUDA workstation (Blackwell, compute capability 12.0) runs `llama-server`, Strata, Basalt and the PrismML `llama.cpp` fork. Retired builds are in the [RTX 5060 Ti archive](/setups/rtx-5060ti-16gb/archive).

## Hardware and standing limits

- **GPU and host.** NVIDIA GeForce RTX 5060 Ti 16 GB (`16,311 MiB`), 12 CPU threads, 32 GB RAM, Linux.
- **Compute-only card.** A separate Radeon drives the desktop. Older rows kept about 1 GB of VRAM free for a shared display.
- **Explicit placement.** Every `llama-server` row runs `-ngl 999 --fit off -fa on`, so offload never shifts without notice.

## Top picks

- **Best coding agent.** I serve [Qwen4-35B-A3B](/models/qwen4-35b-a3b) on Strata. ISTA `IQ3_XXS-GSQ-RCO` (DFlash2 width 4, `int8` KV, `xhigh`) scores up to **97%** on agent coding (blind), 92.5% to 97% over three attempts, and **92.1%** on HumanEval+. It decodes 104.8 to 153.5 tok/s up to `659k` ([drafter results](/benchmarks/decode-speed#strata-on-ista-iq3-xxs-gsq-rco)). Unsloth `UD-Q4_K_XL` (MTP K5, `int8` KV, `high`) scores up to **94%** and **93.0%**, and stops at `193k`. I have not picked one yet.
- **Fastest, not served.** jesdga `NVFP4` on Basalt reaches 178.0 tok/s shallow and 91.2 tok/s at `482k` in short probes. Its [repeat runs](/models/qwen4-35b-a3b#repeat-runs) scored 84% to 95%, so I do not serve it.
- **Best MoE fully on the GPU.** [Inkling 2 Mini](/models/inkling-2-mini) ISTA `IQ3_S-GSQ-RCO` (`q8_0` KV, `high`, b12909) fits `128k` in VRAM at 67.84 tok/s shallow and 44.95 tok/s deep. It scores **93.5%**† guided and **89%**† blind on agent coding, and **96.3%** on HumanEval+.
- **Best dense 27B.** [Qwen3.8-27B](/models/qwen3.8-27b) ISTA `IQ3_S-GSQ-RCO-mtp` (`q8_0` KV, no drafter, `xhigh`) ties [Arete-27B](/models/arete-27b) at **91%**† blind. It reaches `65k` at 29.43 tok/s shallow and 21.13 tok/s deep. Arete's blind run used a **53,248-token Pi window**. For long context, [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) `PTQ1_0` (`prism-ml` fork `prism-b10685-7dffb15`, `f16` KV, `xhigh`) scores **82%**† blind at `135k`.

## RTX 5060 Ti CUDA quirks

- **`q8_0` KV works on CUDA.** Unlike on Metal, it widens 27B windows at a small cost, for example `65k` against `53k` on Qwen3.8. `f16` still beat `q8_0` on Bonsai-2 agent coding in one run per arm, 82%† and 77%† against 73.5%† and 60.5%†.
- **MTP speed against stability.** On Qwen3.8 ISTA, `mtp/2` lifts decode to 45.9 tok/s shallow and 26.2 tok/s deep, but it left about 440 MiB of VRAM free and crashed 3 times under desktop contention.
- **MoE offload against dense offload.** MoE expert offload holds 45 to 85 tok/s or more at depth, while dense layer offload (`-ngl 45/64`) fell from 5.1 to 2.3 tok/s. Inkling 2 Mini fails to load if an expert of its looped layers 6 to 17 sits in host RAM.

## Complete configurations

<!-- gen:setup-complete:start -->
| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ISTA-DASLab, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="97" pill="mendel-blind" top /> | <span title="HumanEval+ 0h24 · Agent coding 0h28"><b>0h52</b></span> |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h32 · Agent coding 0h31"><b>1h02</b></span> |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" quiet /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.884" sub="100% completion" /> | <ScoreCell value="89.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h21 · Agent coding 0h25"><b>0h46</b></span> |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.957/0.909" sub="100% completion" /> | <ScoreCell value="51" pill="mendel-blind" /> | <span title="HumanEval+ 0h29 · Agent coding 0h10"><b>0h40</b></span> |
| <TableDisclosure group="3" class="dc-m-1 dc-s-2" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, jesdga, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="95" pill="mendel-blind" top /> | <span title="HumanEval+ 0h11 · Agent coding 0h35"><b>0h46</b></span> |
| <TableDisclosure group="3" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.939/0.878" sub="100% completion" /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h12 · Agent coding 0h24"><b>0h36</b></span> |
| <TableDisclosure group="4" class="dc-m-1 dc-s-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.957/0.902" sub="100% completion" /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h31 · Agent coding 0h23"><b>0h54</b></span> |
| <TableDisclosure group="4" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" quiet /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="92.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h33 · Agent coding 0h43"><b>1h16</b></span> |
| <TableDisclosure group="4" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="59.45" deep="72.5" cap="mem" /> | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="87.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h31 · Agent coding 0h30"><b>1h01</b></span> |
| <TableDisclosure group="5" class="dc-m-1 dc-s-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ISTA-DASLab, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h38 · Agent coding 0h34"><b>1h11</b></span> |
| <TableDisclosure group="5" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.951/0.896" sub="100% completion" /> | <ScoreCell value="77.4" pill="mendel-guided" /> | <span title="HumanEval+ 0h29 · Agent coding 0h53"><b>1h22</b></span> |
| <TableDisclosure group="6" class="dc-m-1 dc-s-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="69.30" deep="24.52" cap="mem" /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h38 · Agent coding 0h49"><b>1h27</b></span> |
| <TableDisclosure group="6" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="xhigh" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="69.30" deep="24.52" cap="mem" /> | <ScoreCell value="0.957/0.896" sub="100% completion" /> | <ScoreCell value="91.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h39 · Agent coding 1h27">2h06</span> |
| <TableDisclosure group="11" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, ISTA-DASLab, q8_0 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" top mark="serving" /> | 128k | <TokCell shallow="67.84" deep="44.95" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h30 · Agent coding 0h41">2h11</span> |
| <TableDisclosure group="13" label="Swift-Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ukisai, int8 KV" /> | <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/swift-qwen4-ukisai-q4kxl-strata" model-page="/models/swift-qwen4-35b-a3b" top mark="best" /> | 201k | <TokCell shallow="105.26" deep="94.06" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="89" pill="mendel-blind" top /> | <span title="HumanEval+ 0h27 · Agent coding 0h27"><b>0h54</b></span> |
| <TableDisclosure group="14" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, ISTA-DASLab, q8_0 KV" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-GSQ-RCO-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" top mark="serving" /> | 65k | <TokCell shallow="29.43" deep="21.13" cap="mem" /> | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h55 · Agent coding 1h15">4h10</span> |
| <TableDisclosure group="15" label="Arete-27B, RTX 5060 Ti 16 GB, bartowski, q8_0 KV" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" top /> | 64k | <TokCell shallow="27.60" deep="20.07" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 3h24 · Agent coding 1h36">5h00</span> |
| <TableDisclosure group="16" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, ISTA-DASLab, f16 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | 96k | <TokCell shallow="66.48" deep="44.41" cap="mem" /> | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | <ScoreCell value="86.5†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h37 · Agent coding 0h45">2h21</span> |
| <TableDisclosure group="17" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, f16 KV" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | 142k | <TokCell shallow="64.0" deep="75.0" cap="mem" /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="85.05" pill="mendel-guided" /> | <span title="HumanEval+ 0h40 · Agent coding 1h05"><b>1h45</b></span> |
| <TableDisclosure group="18" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | 64k | <TokCell shallow="58.40" deep="47.40" cap="mem" /> | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | <ScoreCell value="83†" pill="mendel-blind" /> | <span title="HumanEval+ 1h46 · Agent coding 0h56">2h42</span> |
| <TableDisclosure group="19" class="dc-m-0 dc-s-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-ml, f16 KV" toggle /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" mark="best" /> | 135k | <TokCell shallow="42.1" deep="22.4" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="82†" pill="mendel-blind" /> | <span title="HumanEval+ 2h05 · Agent coding 1h28">3h33</span> |
| <TableDisclosure group="19" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 119k | <TokCell shallow="46.3" deep="25.1" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="77†" pill="mendel-blind" /> | <span title="HumanEval+ 2h01 · Agent coding 1h15">3h16</span> |
| <TableDisclosure group="19" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" adapter="refusal-ablation LoRA 1.0" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 135k | <TokCell shallow="40.8" deep="22.0" cap="mem" /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="75†" pill="mendel-blind" /> | <span title="HumanEval+ 2h32 · Agent coding 1h22">3h54</span> |
| <TableDisclosure group="23" class="dc-m-0 dc-s-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-ml, q8_0 KV" toggle /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 240k | <TokCell shallow="41.7" deep="12.8" cap="mem" /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="73.5†" pill="mendel-blind" /> | <span title="HumanEval+ 2h20 · Agent coding 2h03">4h23</span> |
| <TableDisclosure group="23" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 208k | <TokCell shallow="46.0" deep="14.5" cap="mem" /> | <ScoreCell value="0.988/0.945" sub="100% completion" top /> | <ScoreCell value="60.5†" pill="mendel-blind" /> | <span title="HumanEval+ 1h59 · Agent coding 1h32">3h31</span> |
| <TableDisclosure group="24" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" /> | 65k | <TokCell shallow="29.36" deep="20.92" cap="mem" /> | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | <ScoreCell value="71.1†" note="88%" pill="mendel-guided" /> | <span title="HumanEval+ 3h08 · Agent coding 4h46">7h54</span> |
| <TableDisclosure group="27" label="Gemma-4-26B-A4B, RTX 5060 Ti 16 GB, catlilface, f16 KV" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | 97k | <TokCell shallow="58.77" deep="45.59" cap="mem" /> | <ScoreCell value="0.988/0.951" sub="100% completion" top /> | <ScoreCell value="33.75†" note="38%" pill="mendel-guided" /> | <span title="HumanEval+ 2h34 · Agent coding 0h23">2h57</span> |
| <TableDisclosure group="28" label="Gemma-4-12B, RTX 5060 Ti 16 GB, unsloth, f16 KV" /> | <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="47.39" deep="32.18" cap="mem" /> | <ScoreCell value="0.988/0.963" sub="100% completion" top /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="HumanEval+ 3h18 · Agent coding 0h05">3h23</span> |
| <TableDisclosure group="29" class="dc-m-7 dc-s-0" label="Gemma-4-12B, RTX 5060 Ti 16 GB, FreedomAISVR, f16 KV" toggle /> | <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="on" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="49.55" deep="33.11" cap="mem" /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="HumanEval+ 3h31 · Agent coding 0h06">3h37</span> |
| <TableDisclosure group="29" class="dc-m-7 dc-s-0" /> | <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="off" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 261k | <TokCell shallow="49.55" deep="33.11" cap="mem" /> | <ScoreCell value="0.927/0.896" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="HumanEval+ 0h51 · Agent coding 0h01"><b>0h52</b></span> |
| <TableDisclosure group="31" label="S5-nano, RTX 5060 Ti 16 GB, maritaca-ai, f16 KV" /> | <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | 204k | <TokCell shallow="45.68" deep="26.41" cap="mem" /> | <ScoreCell value="0.841/0.774" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="failed-smoke" /> | <span title="HumanEval+ 3h42 · Agent coding —">3h42†</span> |
<!-- gen:setup-complete:end -->

## In-progress configurations

<!-- gen:setup-partial:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" top /> | **261k** | <TokCell shallow="47.39" deep="32.18" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.909" sub="100% completion" top /> | <ScoreCell value="not run" /> | <span title="HumanEval+ 0h26 · Agent coding —">0h26†</span> |
| <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" top /> | **261k** | <TokCell shallow="77.37" deep="30.59" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.811/0.726" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 1h56 · Agent coding —">1h56†</span> |
<!-- gen:setup-partial:end -->

## Fast-mode HumanEval+

<!-- gen:setup-evalplus:start -->
| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-7 dc-s-1" label="Gemma-4-12B, RTX 5060 Ti 16 GB, unsloth, f16 KV" toggle /> | <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="on" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | 8192 | 16384 | <ScoreCell value="0.988/0.963" sub="100% completion" top /> | none | 34/164 | <TokCell shallow="47.39" deep="32.18" /> | 3h18 |
| <TableDisclosure group="1" class="dc-m-7 dc-s-1" /> | <ModelSpec base="Gemma-4-12B" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/gemma-4-12b-it-GGUF" kv="f16" effort="off" page="/files/gemma12-unsloth-ud-q4kxl" model-page="/models/gemma-4-12b-it" /> | none | 8192 | <ScoreCell value="0.951/0.909" sub="100% completion" top /> | none | — | <TokCell shallow="47.39" deep="32.18" /> | 0h26 |
| <TableDisclosure group="2" label="Gemma-4-26B-A4B, RTX 5060 Ti 16 GB, catlilface, f16 KV" /> | <ModelSpec base="Gemma-4-26B-A4B" quant="NVFP4Q8" server="llama-server" publisher="catlilface" repo="catlilface/Gemma-4-26B-A4B-NVFP4-GGUF" offload="n-cpu-moe 7" kv="f16" effort="on" page="/files/gemma26-catlilface-nvfp4q8" model-page="/models/gemma-4-26b-a4b" /> | 8192 | 16384 | <ScoreCell value="0.988/0.951" sub="100% completion" top /> | none | 19/164 | <TokCell shallow="58.77" deep="45.59" /> | 2h34 |
| <TableDisclosure group="3" class="dc-m-0 dc-s-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-ml, q8_0 KV" toggle /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.988/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="46.0" deep="14.5" /> | 1h59 |
| <TableDisclosure group="3" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | none | 16/164 | <TokCell shallow="41.7" deep="12.8" /> | 2h20 |
| <TableDisclosure group="6" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, ISTA-DASLab, q8_0 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | 1 budget | 14/164 | <TokCell shallow="67.84" deep="44.95" /> | 1h30 |
| <TableDisclosure group="7" class="dc-m-7 dc-s-0" label="Gemma-4-12B, RTX 5060 Ti 16 GB, FreedomAISVR, f16 KV" toggle /> | <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="on" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | 8192 | 16384 | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | none | 44/164 | <TokCell shallow="49.55" deep="33.11" /> | 3h31 |
| <TableDisclosure group="7" class="dc-m-7 dc-s-0" /> | <ModelSpec base="Gemma-4-12B" quant="NVFP4" server="llama-server" publisher="FreedomAISVR" repo="FreedomAISVR/Gemma-4-12B-it-NVFP4-GGUF" kv="f16" effort="off" page="/files/gemma12-freedomaisvr-nvfp4" model-page="/models/gemma-4-12b-it" /> | none | 8192 | <ScoreCell value="0.927/0.896" sub="100% completion" /> | none | — | <TokCell shallow="49.55" deep="33.11" /> | 0h51 |
| <TableDisclosure group="8" label="Arete-27B, RTX 5060 Ti 16 GB, bartowski, q8_0 KV" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/arete-bartowski-q3km" model-page="/models/arete-27b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | none | 7/164 | <TokCell shallow="27.60" deep="20.07" /> | 3h24 |
| <TableDisclosure group="9" class="dc-m-0 dc-s-0" label="Ternary-Bonsai-2-27B, RTX 5060 Ti 16 GB, prism-ml, f16 KV" toggle /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" mark="best" /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="42.1" deep="22.4" /> | 2h05 |
| <TableDisclosure group="9" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | none | 12/164 | <TokCell shallow="46.3" deep="25.1" /> | 2h01 |
| <TableDisclosure group="9" class="dc-m-0 dc-s-0" /> | <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" adapter="refusal-ablation LoRA 1.0" kv="f16" effort="xhigh" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 18/164 | <TokCell shallow="40.8" deep="22.0" /> | 2h32 |
| <TableDisclosure group="11" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, ISTA-DASLab, q8_0 KV" /> | <ModelSpec base="Qwen3.8-27B" quant="IQ3_S-GSQ-RCO-mtp" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen3.8-27B-GSQ-RCO-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-ista-iq3s-mtp" model-page="/models/qwen3.8-27b" mark="serving" /> | 8192 | 10240 | <ScoreCell value="0.976/0.933" sub="100% completion" top /> | none | 11/164 | <TokCell shallow="29.43" deep="21.13" /> | 2h55 |
| <TableDisclosure group="13" class="dc-m-1 dc-s-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ISTA-DASLab, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h38 |
| <TableDisclosure group="13" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.951/0.896" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h29 |
| <TableDisclosure group="14" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, ISTA-DASLab, f16 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | 8192 | 16384 | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | 1 budget | 18/164 | <TokCell shallow="66.48" deep="44.41" /> | 1h37 |
| <TableDisclosure group="15" class="dc-m-1 dc-s-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
| <TableDisclosure group="15" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h37 |
| <TableDisclosure group="15" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="xhigh" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h39 |
| <TableDisclosure group="17" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | 8192 | 16384 | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | 4 budget | 12/164 | <TokCell shallow="58.40" deep="47.40" /> | 1h46 |
| <TableDisclosure group="18" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, unsloth, q8_0 KV" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | none | 8/164 | <TokCell shallow="29.36" deep="20.92" /> | 3h08 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, jesdga, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h12 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h10 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.890" sub="100% completion" top /> | none | 5/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h14 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h11 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h10 |
| <TableDisclosure group="20" class="dc-m-1 dc-s-2" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.939/0.878" sub="100% completion" /> | none | 3/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h12 |
| <TableDisclosure group="22" class="dc-m-1 dc-s-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.957/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h31 |
| <TableDisclosure group="22" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |
| <TableDisclosure group="22" class="dc-m-1 dc-s-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h33 |
| <TableDisclosure group="28" class="dc-m-1 dc-s-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ISTA-DASLab, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" top /> | none | 4/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h24 |
| <TableDisclosure group="28" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="84.8" deep="60.8" /> | 0h32 |
| <TableDisclosure group="28" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.957/0.909" sub="100% completion" top /> | none | — | <TokCell shallow="84.8" deep="60.8" /> | 0h29 |
| <TableDisclosure group="28" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.945/0.884" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h21 |
| <TableDisclosure group="31" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, unsloth, f16 KV" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="64.0" deep="75.0" /> | 0h40 |
| <TableDisclosure group="33" label="Swift-Qwen4-35B-A3B, RTX 5060 Ti 16 GB, ukisai, int8 KV" /> | <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" page="/files/swift-qwen4-ukisai-q4kxl-strata" model-page="/models/swift-qwen4-35b-a3b" mark="best" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="105.26" deep="94.06" /> | 0h27 |
| <TableDisclosure group="37" label="S5-nano, RTX 5060 Ti 16 GB, maritaca-ai, f16 KV" /> | <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" page="/files/s5-nano-maritaca-bf16" model-page="/models/s5-nano" /> | 8192 | 16384 | <ScoreCell value="0.841/0.774" sub="100% completion" /> | none | 31/164 | <TokCell shallow="45.68" deep="26.41" /> | 3h42 |
| <TableDisclosure group="38" class="dc-m-3 dc-s-0" label="S5-nano, RTX 5060 Ti 16 GB, maritaca-ai, q8_0 KV" toggle /> | <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" /> | 8192 | 16384 | <ScoreCell value="0.811/0.726" sub="100% completion" /> | none | 26/164 | <TokCell shallow="77.37" deep="30.59" /> | 1h56 |
| <TableDisclosure group="38" class="dc-m-3 dc-s-0" /> | <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="off" page="/files/s5-nano-maritaca-q8" model-page="/models/s5-nano" /> | none | 16384 | <ScoreCell value="0.720/0.634" sub="100% completion" /> | none | 0/164 | <TokCell shallow="77.37" deep="30.59" /> | 0h26 |
<!-- gen:setup-evalplus:end -->

## Router serve presets

<!-- gen:setup-presets:start -->
### Official `llama-server` presets

```ini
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
