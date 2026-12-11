# S5-nano

Compact 4B-class reasoning model, `maritaca-ai/S5-nano-GGUF`, measured on the RTX 5060 Ti 16 GB with llama.cpp. It decodes quickly at long context. It has no completed agent score yet.

## Verdict

- **`Q8_0` passed the latest tool smoke.** The blind run was interrupted, and the guided setup ran out of disk before the agent started. `BF16` still has no passing smoke. Neither has an agent coding score.
- **High speed and deep context.** `Q8_0` with `q8_0` KV reaches the full `261k` context cap (`-c 262144`, Pi window `258,048`). It decodes **77.37 tok/s** shallow and **30.59 tok/s** deep in `10.9 GiB` of VRAM. `BF16` with `f16` KV reaches `203,776` clean tokens (`-c 204800`, window `200,704`). It decodes **45.68 tok/s** shallow and **26.41 tok/s** deep in `15.5 GiB` of VRAM, and it is `37%` slower at 32K than `Q8_0` with `q8_0` KV.
- **Single-turn coding quality.** With thinking on, it passes the 80% base gate. `Q8_0` scores **76.8%** on HumanEval+, with `26/164` forced answers. `BF16` with `f16` KV scores **80.8%**, with `31/164` forced, measured at `-c 65536`. With thinking off, `Q8_0` Instruct drops to **67.7%**, with `0` forced. Thinking helps even at the 4B scale.

## Configurations

<!-- gen:model-configs:start -->
| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-2 dc-s-0" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, BF16" /> | <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" /> | **204k** | <TokCell shallow="45.68" deep="26.41" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.841/0.774" sub="100% completion" top /> | <ScoreCell value="0" note="0%" pill="failed-smoke" /> | <span title="HumanEval+ 3h42 · Agent coding —">3h42†</span> |
| <TableDisclosure group="2" class="dc-m-2 dc-s-1" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, Q8_0" /> | <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-q8" top /> | **261k** | <TokCell shallow="77.37" deep="30.59" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.811/0.726" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 1h56 · Agent coding —">1h56†</span> |
<!-- gen:model-configs:end -->

## Decode speed vs context depth

<!-- gen:model-curves:start -->
<DecodeChart model="s5-nano" />

| <span class="visually-hidden">Row variants</span> | arm | 4K | 24K | 32K | 64K | 128K | 192K | 240K | 256K |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-2 dc-s-1" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, Q8_0" /> | rtx-5060ti-16gb, maritaca-ai, Q8_0, q8_0 KV, no drafter, alloc 256K | <CurveCell value="77.37" served /> | <CurveCell value="69.0" served /> | <CurveCell value="66.01" served /> | <CurveCell value="56.76" served /> | <CurveCell value="44.29" served /> | <CurveCell value="36.16" depth="192.0K" served /> | <CurveCell value="31.76" served /> | <CurveCell value="30.59" served /> |
| <TableDisclosure group="2" class="dc-m-2 dc-s-0" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, BF16" /> | rtx-5060ti-16gb, maritaca-ai, BF16, f16 KV, no drafter, alloc 200K | <CurveCell value="45.68" /> | <CurveCell value="42.46" /> | <CurveCell value="41.35" /> | <CurveCell value="37.31" /> | <CurveCell value="31.23" /> | <CurveCell value="26.41" depth="199.0K" /> |  |  |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-2 dc-s-0" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, BF16" /> | <ModelSpec base="S5-nano" quant="BF16" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="f16" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-bf16" /> | 8192 | 16384 | <ScoreCell value="0.841/0.774" sub="100% completion" top /> | none | 31/164 | <TokCell shallow="45.68" deep="26.41" /> | 3h42 |
| <TableDisclosure group="2" class="dc-m-2 dc-s-1" label="S5-nano, RTX 5060 Ti 16 GB, llama-server, maritaca-ai, Q8_0" toggle /> | <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="on" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-q8" /> | 8192 | 16384 | <ScoreCell value="0.811/0.726" sub="100% completion" top /> | none | 26/164 | <TokCell shallow="77.37" deep="30.59" /> | 1h56 |
| <TableDisclosure group="2" class="dc-m-2 dc-s-1" /> | <ModelSpec base="S5-nano" quant="Q8_0" server="llama-server" publisher="maritaca-ai" repo="maritaca-ai/S5-nano-GGUF" kv="q8_0" effort="off" hardware="rtx-5060ti-16gb" page="/files/s5-nano-maritaca-q8" /> | none | 16384 | <ScoreCell value="0.720/0.634" sub="100% completion" /> | none | 0/164 | <TokCell shallow="77.37" deep="30.59" /> | 0h26 |
<!-- gen:model-evalplus:end -->

## Agent coding runs

<!-- gen:model-mendel:start -->
No agent run yet.
<!-- gen:model-mendel:end -->

## Model files

<!-- gen:model-files:start -->
- [S5-nano Q8_0 (Maritaca AI)](/files/s5-nano-maritaca-q8) — RTX 5060 Ti 16 GB
- [S5-nano BF16 (Maritaca AI)](/files/s5-nano-maritaca-bf16) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
