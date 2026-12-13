---
editLink: false
generated: true
---

# Qwen4-35B-A3B Swift-Q4_K_XL (ukisai, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `Swift-Q4_K_XL` |
| Publisher | ukisai |
| Server | `strata` |
| Hugging Face Repo | [ukisai/Swift-Qwen4-35B-A3B-GGUF](https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-GGUF) |
| File | `Q4_K_XL/Swift-Qwen4-35B-A3B-Q4_K_XL-00001-of-00002.gguf` |
| Pinned Revision | `660ec6cb76afef682697c24d03c331ee2d9c0d05` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="Swift-Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" top mark="best" /> | **201k** | <TokCell shallow="105.26" deep="94.06" cap="mem" top-shallow top-deep /> | **15.6 GB** | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | <ScoreCell value="89" pill="mendel-blind" top /> | <span title="HumanEval+ 0h27 · Agent coding 0h27"><b>0h54</b></span> |

Swift is a fine-tune of Qwen4-35B-A3B by UkisAI. Strata serves this file from a trunk and pack built from shard 1. Shard 2, the n-gram embedding table, is the same file as in the Unsloth Qwen4 upload. The MTP drafter is the Dec 7 Qwen4 MTP head, which Swift ships unchanged.

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (int8 KV, mtp/4):

```bash
strata serve --config swift-qwen4-q4xl-int8-mtp4.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md from the Swift Q4_K_XL GGUF):
#   --kv int8 --max-context 204800 --expert-cache 3391 --prefill 2048
#   --mtp <Dec 7 Qwen4 MTP runtime> --spec 4 --spec-min-p 0.5 --mtp-max-t 0
#   --suffix-draft 0 --lookup-max-t 0 --lookup-chain 0 --ple-io direct --resident-experts
#   --no-prefill-borrow --prompt-cache 1 --conversation-cache-mib 0 --vram-reserve-mib 512
#   STRATA_ROUTE_TAIL_SKIP=0
```

## HumanEval+ runs

| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="Swift-Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" mark="best" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="105.26" deep="94.06" /> | 0h27 |

## Agent coding runs

Blind test:

| config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="Swift-Q4_K_XL" server="strata" publisher="ukisai" repo="ukisai/Swift-Qwen4-35B-A3B-GGUF" drafter="mtp/4" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/swift-qwen4-ukisai-q4kxl-strata" model-page="/models/qwen4-35b-a3b" mark="best" /> | blind-v1.2 | 196k | **89** | 8/8/done | 27.4 | 9,577k | 132k | 0 | 186 | 18 |  |
