# Arete-27B

Dense 27B reasoning model, `NousResearch_Arete-27B` in bartowski `Q3_K_M`, measured on the RTX 5060 Ti 16 GB with llama.cpp.

## Verdict

- **Strong quality gate and the lowest forced-answer rate among 27Bs.** Fast-mode HumanEval+ at `xhigh`, with an `8192` thinking budget and a `16384` output cap, scored **96.3%** with `0` empty answers. Only **7/164** answers were forced, the lowest forced rate of any 27B reasoning model tested.
- **Earlier speed sweep.** On b12110, `q8_0` KV with no drafter at `-c 65536` held **27.60 tok/s** shallow and **20.07 tok/s** at `64,512` tokens, at `15.4 GiB` peak VRAM.
- **91%† blind, 8 of 8 libraries.** On b12909, the 64K allocation ran out of GPU memory before the agent coding run. The blind run used `-c 57344`, `-ub 256` and a **53,248-token Pi window**. It caught the async-glob bug but left legacy rimraf references. The guided run was interrupted and has no score.

## Configurations

<!-- gen:model-configs:start -->
| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-3 dc-s-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski, Q3_K_M" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" top /> | **64k** | <TokCell shallow="27.60" deep="20.07" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-blind" top /> | <span title="HumanEval+ 3h24 · Agent coding 1h36"><b>5h00</b></span> |
<!-- gen:model-configs:end -->

## Decode speed vs context depth

<!-- gen:model-curves:start -->
<DecodeChart model="arete-27b" />

| <span class="visually-hidden">Row variants</span> | arm | 4K | 24K | 32K | 64K |
|---|---|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-3 dc-s-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski, Q3_K_M" /> | rtx-5060ti-16gb, bartowski, Q3_K_M, q8_0 KV, no drafter, alloc 64K | <CurveCell value="27.6" served /> | <CurveCell value="24.49" served /> | <CurveCell value="23.4" served /> | <CurveCell value="20.07" served /> |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-3 dc-s-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski, Q3_K_M" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" /> | 8192 | 16384 | <ScoreCell value="0.976/0.951" sub="100% completion" top /> | none | 7/164 | <TokCell shallow="27.60" deep="20.07" /> | 3h24 |
<!-- gen:model-evalplus:end -->

## Agent coding runs

<!-- gen:model-mendel:start -->
Blind test:

| <span class="visually-hidden">Row variants</span> | Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|---|--:|--:|--:|--:|--:|---|---|
| <TableDisclosure group="1" class="dc-m-3 dc-s-0" label="Arete-27B, RTX 5060 Ti 16 GB, llama-server, bartowski, Q3_K_M" /> | <ModelSpec base="Arete-27B" quant="Q3_K_M" server="llama-server" publisher="bartowski" repo="bartowski/NousResearch_Arete-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/arete-bartowski-q3km" /> | <ScoreCell value="91" top /> | **96 min** | <span class="ctxuse">**52k**†<br><TokCell shallow="27.60" deep="20.07" top-shallow top-deep /></span> | <span class="ctxuse">116k<br><span class="ms-pill cs-pill cs-pill-gray">5.2M</span></span> | <span class="ctxuse">**670%**<br><span class="ms-pill cs-pill cs-pill-yellow">6 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">5 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 236/22</span> <span class="ms-pill cs-pill cs-pill-gray">commits 17</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 196</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 74%</span></span> |

Older prompt versions of these runs are on [the agent coding page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model files

<!-- gen:model-files:start -->
- [Arete-27B Q3_K_M (bartowski)](/files/arete-bartowski-q3km) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
