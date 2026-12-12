---
editLink: false
generated: true
---

# Qwen4-35B-A3B IQ3_XXS-GSQ-RCO (ISTA-DASLab, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `IQ3_XXS-GSQ-RCO` |
| Publisher | ISTA-DASLab |
| Server | `strata` |
| Hugging Face Repo | [ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) |
| File | `Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf` |
| Pinned Revision | `57c1c9fe6aeb68330d48cbe970f17e514896ba88` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top mark="serving" /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | **15.6 GB** | <ScoreCell value="0.963/0.896" sub="100% completion" top /> | <ScoreCell value="97" pill="mendel-blind" top /> | <span title="HumanEval+ 0h20 · Agent coding 0h28"><b>0h48</b></span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | **15.6 GB** | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h32 · Agent coding 0h31">1h02</span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top mark="serving" quiet /> | **659k** | <TokCell shallow="123.9" deep="104.8" cap="mem" top-shallow top-deep /> | **15.6 GB** | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | <ScoreCell value="89.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h19 · Agent coding 0h25"><b>0h44</b></span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | **702k** | <TokCell shallow="84.8" deep="60.8" cap="mem" /> | **15.6 GB** | <ScoreCell value="0.957/0.909" sub="100% completion" /> | <ScoreCell value="51" pill="mendel-blind" /> | <span title="HumanEval+ 0h29 · Agent coding 0h10"><b>0h40</b></span> |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | **15.5 GB** | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h38 · Agent coding 0h34">1h11</span> |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 383k | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | **15.5 GB** | <ScoreCell value="0.951/0.896" sub="100% completion" /> | <ScoreCell value="77.4" pill="mendel-guided" /> | <span title="HumanEval+ 0h29 · Agent coding 0h53">1h22</span> |

At the pinned revision, pair shard 1 (`15,537,914,144` bytes, SHA-256 `6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033`) with the BF16 auxiliary shard `ngram/Qwen4-35B-A3B-ngram-BF16.gguf` (`40,960,917,696` bytes, SHA-256 `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49`). See the [placement study](/studies/qwen4-experts-placement) for the f16 and int8 recall limits and [the model page](/models/qwen4-35b-a3b#decode-speed-vs-context-depth) for the curves.

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (int8 KV, dflash2/4):

```bash
STRATA_ADAPT_FETCH=0 strata serve --config qwen4-ista-iq3xxs-int8-df2.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md; config "drafting": "manual"):
#   --kv int8 --max-context 663552 --expert-cache 2725 --prefill 2048
#   --draft dflash2 --draft-model ~/.local/share/strata/dflash2/qwen4-35b-a3b-dflash2.q4_0-selq4.pack
#   --draft-tap block-input --draft-fallback none --mtp-draft-vocab <strata control>/data/draft_vocab.bin
#   --spec 4 --draft-cap 4 --draft-conf 0.35 --suffix-draft 0 --lookup-max-t 0
#   --ple-io direct --no-prefill-borrow --prompt-cache 1 --conversation-cache-mib 0
#   STRATA_ARENA_PIN_GIB=0 STRATA_ARENA_RELEASE=0 STRATA_ARENA_RAM_FALLBACK=0 STRATA_ARENA_FALLBACK_RESIDENT=0
#   STRATA_ROUTE_TAIL_SKIP=0
```

RTX 5060 Ti 16 GB (int8 KV):

```bash
STRATA_ADAPT_FETCH=0 strata serve --config qwen4-ista-iq3xxs-int8.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md):
#   --kv int8 --max-context 704512 --expert-cache 2725 --prefill 2048
#   --spec 2 --suffix-draft 0 --lookup-max-t 0 (drafting off)
#   --ple-io direct --no-prefill-borrow --prompt-cache 1 --conversation-cache-mib 0
#   STRATA_ARENA_PIN_GIB=0 STRATA_ARENA_RELEASE=0 STRATA_ARENA_RAM_FALLBACK=0 STRATA_ARENA_FALLBACK_RESIDENT=0
#   STRATA_ROUTE_TAIL_SKIP=0
```

RTX 5060 Ti 16 GB (f16 KV):

```bash
strata serve --config qwen4-ista-iq3xxs-fp16.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md):
#   --kv fp16 --max-context 385024 --expert-cache 2725 --prefill 2048
#   --ple-io direct --no-prefill-borrow --prompt-cache 1 --conversation-cache-mib 0
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h38 |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.951/0.896" sub="100% completion" /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h29 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 4/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h19 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="84.8" deep="60.8" /> | 0h32 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.963/0.896" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h20 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.957/0.915" sub="100% completion" /> | none | 2/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h16 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.957/0.909" sub="100% completion" /> | none | — | <TokCell shallow="84.8" deep="60.8" /> | 0h29 |
| <TableDisclosure group="3" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" /> | none | 0/164 | <TokCell shallow="123.9" deep="104.8" /> | 0h19 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" /> | blind-v1.2 | 640k | **97** | 8/8/done | 28.2 | 11,522k | 157k | 0 | 179 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 688k | **94** | 8/8/done | 30.5 | 16,019k | 191k | 0 | 198 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 640k | **92.5** | 8/8/done | 38.5 | 22,320k | 219k | 0 | 255 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 640k | **92.5** | 8/8/done | 34.0 | 16,652k | 218k | 0 | 181 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 640k | **89.5** | 8/8/done | 25.2 | 8,763k | 105k | 0 | 207 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 640k | **89** | 8/8/done | 28.2 | 14,320k | 183k | 0 | 220 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 640k | **84.5** | 8/8/done | 30.4 | 16,557k | 178k | 0 | 209 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 688k | **51** | 8/8/done | 10.4 | 6,635k | 80k | 0 | 198 | 11 |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 372k | **92** | 8/8/done | 33.5 | 13,534k | 162k | 0 | 208 | 18 |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 372k | <span class="ms-pill cs-cheat">cheat</span> **90.5** | 8/8/done | 28.1 | 12,935k | 158k | 0 | 198 | 18 |  |
| <TableDisclosure group="5" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 372k | **75** | 8/8/done | 34.1 | 12,619k | 163k | 0 | 199 | 17 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, ISTA-DASLab, IQ3_XXS-GSQ-RCO, f16 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 372k | <span class="ms-pill cs-cheat">cheat</span> **96** | 8/8/done | 52.1 | 23,823k | 233k | 0 | 219 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 372k | **87** | 8/8/done | 80.7 | 37,516k | 283k | 0 | 308 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 372k | **86** | 8/8/done | 53.2 | 28,384k | 235k | 0 | 299 | 19 |  |
