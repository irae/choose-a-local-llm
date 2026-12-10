---
editLink: false
generated: true
---

# Qwen4-35B-A3B IQ3_XXS (ISTA-DASLab, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `IQ3_XXS` |
| Publisher | ISTA-DASLab |
| Server | `strata` |
| Hugging Face Repo | [ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) |
| File | `Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf` |
| Pinned Revision | `57c1c9fe6aeb68330d48cbe970f17e514896ba88` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top /> | **383k** | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | **15.5 GB** | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="EvalPlus 0h38 · Mendel 0h34"><b>1h11</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" top /> | **383k** | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | **15.5 GB** | <ScoreCell value="0.951/0.896" sub="100% completion" top /> | <ScoreCell value="90.5" pill="mendel-blind" top cheat /> | <span title="EvalPlus 0h29 · Mendel 0h28"><b>0h57</b></span> |

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (f16 KV):

```bash
strata serve --config qwen4-ista-iq3xxs-fp16.json --port 8888 --parallel 1
# engine args (trunk + pack built per Strata v0.2.29 docs/QWEN4_35B.md):
#   --kv fp16 --max-context 385024 --expert-cache 2725 --prefill 2048
#   --ple-io direct --no-prefill-borrow --prompt-cache 1 --conversation-cache-mib 0
```

## HumanEval+ runs

| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h38 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.951/0.896" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h29 |

## Mendel runs

Blind test:

| config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 372k | **92** | 8/8/done | 33.5 | 13,534k | 162k | 0 | 208 | 18 |  |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 372k | <span class="ms-pill cs-cheat">cheat</span> **90.5** | 8/8/done | 28.1 | 12,935k | 158k | 0 | 198 | 18 |  |

Guided test:

| config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 372k | <span class="ms-pill cs-cheat">cheat</span> **96** | 8/8/done | 52.1 | 23,823k | 233k | 0 | 219 | 18 |  |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" model-page="/models/qwen4-35b-a3b" /> | guided-v3.1 | 372k | **86** | 8/8/done | 53.2 | 28,384k | 235k | 0 | 299 | 19 |  |
