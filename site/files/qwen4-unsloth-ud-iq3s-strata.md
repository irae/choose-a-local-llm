---
editLink: false
generated: true
---

# Qwen4-35B-A3B UD-IQ3_S (unsloth, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `UD-IQ3_S` |
| Publisher | unsloth |
| Server | `strata` |
| Hugging Face Repo | [unsloth/Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) |
| File | `UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf` |
| Pinned Revision | `85a51187d937d87d799be9a10fa30732ee31432c` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" top /> | **260k** | <TokCell shallow="59.45" deep="72.5" cap="mem" top-shallow top-deep /> | **11.9 GB** | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="87.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h31 · Agent coding 0h30"><b>1h01</b></span> |

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (int8 KV):

```bash
strata serve --config qwen4-strata.json --port 8888 --parallel 1
# engine args (trunk view + pack built per Strata docs/QWEN4_35B.md):
#   --kv int8 --max-context 262144 --expert-cache 3072 --prefill 2048
#   --mmap-experts --resident-budget-gib 6 --ple-io direct
#   --no-prefill-borrow --conversation-cache-mib 0
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **87.5** | 8/8/done | 30.1 | 19,100k | 177k | 0 | 254 | 19 |  |
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.1 | 240k | **80.5** | 8/8/done | 23.5 | 11,478k | 117k | 0 | 194 | 19 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.0 | 240k | **87** | 8/8/done | 54.1 | 38,436k | 227k | 0 | 347 | 17 |  |
