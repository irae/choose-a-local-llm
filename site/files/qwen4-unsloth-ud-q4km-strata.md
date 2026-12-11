---
editLink: false
generated: true
---

# Qwen4-35B-A3B UD-Q4_K_M (unsloth, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `UD-Q4_K_M` |
| Publisher | unsloth |
| Server | `strata` |
| Hugging Face Repo | [unsloth/Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) |
| File | `UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf` |
| Pinned Revision | `85a51187d937d87d799be9a10fa30732ee31432c` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" top /> | **142k** | <TokCell shallow="64.0" deep="75.0" cap="mem" top-shallow top-deep /> | **14.8 GB** | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | <ScoreCell value="85.05" pill="mendel-guided" top /> | <span title="HumanEval+ 0h40 · Agent coding 1h05"><b>1h45</b></span> |

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (f16 KV):

```bash
strata serve --config qwen4-q4km-fp16.json --port 8888 --parallel 1
# engine args (trunk view + pack built per Strata docs/QWEN4_35B.md):
#   --kv fp16 --max-context 147456 --expert-cache 3200 --prefill 2048
#   --resident-experts --ple-io direct --no-prefill-borrow --conversation-cache-mib 0
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 1/164 | <TokCell shallow="64.0" deep="75.0" /> | 0h40 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 128k | **77.5** | 8/8/done | 26.2 | 8,580k | 83k | 0 | 246 | 15 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-strata dc-t-1" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, strata, unsloth" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 128k | **94.5** | 8/8/done | 64.6 | 18,680k | 115k | 2 | 330 | 18 |  |
