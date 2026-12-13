# Swift Qwen4-35B-A3B

Fine-tune of [Qwen4-35B-A3B](/models/qwen4-35b-a3b) by UkisAI. It keeps the base architecture and ships the base model's MTP head. UkisAI trained and benchmarked it at `xhigh` effort, so I tested only `xhigh`.

## Findings

- **Swift scores close to base Qwen4 on the RTX 5060 Ti 16 GB.** [Swift `Q4_K_XL`](/files/swift-qwen4-ukisai-q4kxl-strata) on Strata (MTP K4, `int8` KV, `xhigh`) scores **89%** on agent coding (blind) and **92.1%** on HumanEval+, in 0h54. Base Qwen4 Unsloth `UD-Q4_K_XL` on Strata (MTP K5, `int8` KV, `xhigh`) scores 92.5% and 92.1% in 1h16. Both configs give the same deterministic HumanEval+ reading, 0.945/0.896.
- **Speed and context.** Swift decodes **105.26 tok/s** shallow and **94.06 tok/s** at `200,704` tokens, measured with [llama-benchy](https://github.com/eugr/llama-benchy). The allocation limit is 204,800 tokens, with at least 309 MiB of VRAM free, and the Pi window is 200,704 tokens. In the drafter climb, MTP K4 was faster than K5 at 4K, 32K and 128K. The base Qwen4 curves come from hand-built probes, so I do not compare the two curves directly.
- **One attempt so far.** The agent coding score rests on one blind attempt. Attempts of one base Qwen4 config differ by up to 12.5 points ([repeat runs](/models/qwen4-35b-a3b#repeat-runs)), so the gap to Unsloth is within that spread. I skipped the guided test because the blind score was 87% or more.
- **Recall at 64K.** The strict recall check at 65,536 tokens passed 1 of 3 trials, because the model wrapped the code in prose or a code fence. Every other curve depth passed.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" top mark="best" /> | **201k** | <TokCell shallow="105.26" deep="94.06" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | <ScoreCell value="89" pill="mendel-blind" top /> | <span title="HumanEval+ 0h27 · Agent coding 0h27"><b>0h54</b></span> |
<!-- gen:model-configs:end -->

## Decode speed vs context depth

<!-- gen:model-curves:start -->
<DecodeChart model="swift-qwen4-35b-a3b" />

| arm | 4K | 24K | 32K | 64K | 96K | 128K | 192K |
|---|--:|--:|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, ukisai, Q4_K_XL (Strata), int8 KV, MTP K4, 3391 requested cache slots, xhigh, alloc 200K <span class="ms-pill ms-best" title="The best config for this model file on this hardware">best</span> | <CurveCell value="105" served /> | <CurveCell value="99.74" served /> | <CurveCell value="91.93" served /> | <CurveCell value="98.2" served /> | <CurveCell value="102" served /> | <CurveCell value="99.7" served /> | <CurveCell value="94.06" depth="196.0K" served /> |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.

A row tagged `best` is the best config for its model file on that hardware.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" mark="best" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="105.26" deep="94.06" /> | 0h27 |
<!-- gen:model-evalplus:end -->

## Agent coding runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" mark="best" /> | <ScoreCell value="89" top /> | **27 min** | <span class="ctxuse">**196k**<br><TokCell shallow="105.26" deep="94.06" top-shallow top-deep /></span> | <span class="ctxuse">75k<br><span class="ms-pill cs-pill cs-pill-gray">9.6M</span></span> | **66%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 186/8</span> <span class="ms-pill cs-pill cs-pill-gray">commits 18</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">turns 144</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 1m</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 86%</span></span> |

Older prompt versions of these runs are on [the agent coding page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Compared with Qwen4-35B-A3B

<!-- gen:model-compare:start -->
Every config of both models ranked together. Sibling model: [Qwen4-35B-A3B](/models/qwen4-35b-a3b).

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="97" pill="mendel-blind" top /> | <span title="HumanEval+ 0h24 · Agent coding 0h28"><b>0h52</b></span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.970/0.915" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h36 · Agent coding 0h31">1h06</span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" quiet /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.884" sub="100% completion" /> | <ScoreCell value="89.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h21 · Agent coding 0h25"><b>0h46</b></span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | <ScoreCell value="0.951/0.884" sub="100% completion" /> | <ScoreCell value="51" pill="mendel-blind" /> | <span title="HumanEval+ 0h35 · Agent coding 0h10"><b>0h45</b></span> |
| <TableDisclosure group="3" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga, NVFP4, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.951/0.890" sub="100% completion" /> | <ScoreCell value="95" pill="mendel-blind" top /> | <span title="HumanEval+ 0h11 · Agent coding 0h35"><b>0h46</b></span> |
| <TableDisclosure group="3" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" top /> | 482k | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.939/0.878" sub="100% completion" /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h12 · Agent coding 0h24"><b>0h36</b></span> |
| <TableDisclosure group="4" class="dc-m-1 dc-s-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-Q4_K_XL, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.957/0.902" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h31 · Agent coding 0h23"><b>0h54</b></span> |
| <TableDisclosure group="4" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" top mark="serving" quiet /> | 193k | <TokCell shallow="93.8" deep="51.5" cap="mem" /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="92.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h33 · Agent coding 0h43">1h16</span> |
| <TableDisclosure group="5" class="dc-e-llama dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="69.30" deep="24.52" cap="mem" /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h38 · Agent coding 0h49">1h27</span> |
| <TableDisclosure group="5" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" top /> | 260k | <TokCell shallow="69.30" deep="24.52" cap="mem" /> | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | <ScoreCell value="91.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h39 · Agent coding 1h27">2h06</span> |
| <TableDisclosure group="6" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" top /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.951/0.884" sub="100% completion" /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h36 · Agent coding 0h34">1h10</span> |
| <TableDisclosure group="6" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-deep /> | <ScoreCell value="0.951/0.896" sub="100% completion" /> | <ScoreCell value="77.4" pill="mendel-guided" /> | <span title="HumanEval+ 0h35 · Agent coding 0h53">1h28</span> |
| <TableDisclosure group="11" label="Swift-Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ukisai, Q4_K_XL, int8 KV" /> | <ModelSpec base="Swift-Qwen4-35B-A3B" quant="Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" model-page="/models/swift-qwen4-35b-a3b" mark="best" /> | 201k | <TokCell shallow="105.26" deep="94.06" cap="mem" top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="89" pill="mendel-blind" top /> | <span title="HumanEval+ 0h27 · Agent coding 0h27"><b>0h54</b></span> |
| <TableDisclosure group="12" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-IQ3_S, int8 KV" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | 260k | <TokCell shallow="59.45" deep="72.5" cap="mem" /> | <ScoreCell value="0.957/0.909" sub="100% completion" top /> | <ScoreCell value="87.5" pill="mendel-blind" /> | <span title="HumanEval+ 0h34 · Agent coding 0h30">1h04</span> |
| <TableDisclosure group="13" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-Q4_K_M, f16 KV" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | 142k | <TokCell shallow="64.0" deep="75.0" cap="mem" /> | <ScoreCell value="0.970/0.915" sub="100% completion" top /> | <ScoreCell value="85.05" pill="mendel-guided" /> | <span title="HumanEval+ 0h38 · Agent coding 1h05">1h42</span> |
<!-- gen:model-compare:end -->

## Model files

<!-- gen:model-files:start -->
- [Swift-Qwen4-35B-A3B Q4_K_XL (ukisai, Strata)](/files/swift-qwen4-ukisai-q4kxl-strata) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
