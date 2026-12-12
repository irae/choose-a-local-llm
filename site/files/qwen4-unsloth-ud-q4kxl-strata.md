---
editLink: false
generated: true
---

# Qwen4-35B-A3B UD-Q4_K_XL (unsloth, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `UD-Q4_K_XL` |
| Publisher | unsloth |
| Server | `strata` |
| Hugging Face Repo | [unsloth/Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) |
| File | `UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf` |
| Pinned Revision | `252c8a4e6592fd0e6e9a603f0230eb55eddcbe5c` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-Q4_K_XL, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" top mark="serving" /> | **193k** | <TokCell shallow="93.8" deep="51.5" cap="mem" top-shallow top-deep /> | — | <ScoreCell value="0.982/0.921" sub="100% completion" top /> | <ScoreCell value="94" pill="mendel-blind" top /> | <span title="HumanEval+ 0h23 · Agent coding 0h23"><b>0h46</b></span> |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" top mark="serving" quiet /> | **193k** | <TokCell shallow="93.8" deep="51.5" cap="mem" top-shallow top-deep /> | — | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="92.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h29 · Agent coding 0h43"><b>1h12</b></span> |

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (int8 KV, mtp/5):

```bash
strata serve --config qwen4-ud-q4xl-int8-mtp5.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md):
#   --kv int8 --max-context 196608 --expert-cache 3391 --prefill 2048
#   --mtp <Dec 7 MTP runtime> --spec 5 --spec-min-p 0.5 --mtp-max-t 0
#   --suffix-draft 0 --lookup-max-t 0 --ple-io direct --resident-experts
#   STRATA_ROUTE_TAIL_SKIP=0
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-Q4_K_XL, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.982/0.921" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h25 |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.982/0.921" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h23 |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h29 |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" quiet /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" /> | none | 3/164 | <TokCell shallow="93.8" deep="51.5" /> | 0h26 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth, UD-Q4_K_XL, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" /> | blind-v1.2 | 188k | **94** | 8/8/done | 22.5 | 12,848k | 139k | 0 | 208 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 188k | **92.5** | 8/8/done | 43.2 | 17,250k | 176k | 1 | 245 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 188k | **90.5** | 8/8/done | 26.7 | 14,304k | 163k | 0 | 210 | 18 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 188k | **90** | 8/8/done | 26.6 | 15,126k | 141k | 0 | 239 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 188k | **86.5** | 8/8/done | 16.6 | 7,117k | 88k | 0 | 182 | 17 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="serving" quiet /> | blind-v1.2 | 188k | **81.5** | 8/8/done | 31.1 | 14,772k | 149k | 0 | 229 | 17 |  |
