---
editLink: false
generated: true
---

# Qwen4-35B-A3B UD-IQ3_S (unsloth)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `UD-IQ3_S` |
| Publisher | unsloth |
| Server | `llama-server` |
| Hugging Face Repo | [unsloth/Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) |
| File | `UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf` |
| Pinned Revision | `85a51187d937d87d799be9a10fa30732ee31432c` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" top /> | **260k** | <TokCell shallow="69.30" deep="24.52" cap="mem" top-shallow top-deep /> | **14.9 GB** | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h38 · Agent coding 0h49"><b>1h27</b></span> |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" top /> | **260k** | <TokCell shallow="69.30" deep="24.52" cap="mem" top-shallow top-deep /> | **14.9 GB** | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | <ScoreCell value="91.5" pill="mendel-blind" top /> | <span title="HumanEval+ 0h39 · Agent coding 1h27"><b>2h06</b></span> |

## Serve presets

Best served preset (RTX 5060 Ti 16 GB, `llama-server`, pi id `qwen4-35b-a3b-ud-iq3s-q8`):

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
```

### Direct serve commands

RTX 5060 Ti 16 GB (q8_0 KV):

```bash
llama-server -m "$(hf download unsloth/Qwen4-35B-A3B-GGUF UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf)" \
  --alias qwen4-35b-a3b-ud-iq3s-q8 --no-mmproj --parallel 1 \
  -ngl 999 --fit off --cpu-moe --moe-cache-mib 8192 -fa on -c 262144 \
  --load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --port 8888
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h37 |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h39 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S, q8_0 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **92** | 8/8/done | 49.3 | 16,639k | 156k | 0 | 237 | 17 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **91.5** | 8/8/done | 86.6 | 21,848k | 230k | 1 | 257 | 18 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **90** | 8/8/done | 44.6 | 12,719k | 141k | 0 | 206 | 17 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **89.5** | 8/8/done | 57.0 | 20,976k | 195k | 0 | 239 | 17 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **88** | 8/8/done | 43.0 | 16,286k | 167k | 0 | 210 | 19 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 240k | **82.5** | 8/8/done | 51.7 | 16,271k | 173k | 0 | 214 | 17 |  |
| <TableDisclosure group="1" class="dc-e-llama dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | blind-v1.1 | 240k | **75.5** | 8/8/done | 24.7 | 6,046k | 80k | 0 | 162 | 17 |  |

Guided test:

| config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" model-page="/models/qwen4-35b-a3b" /> | guided-v3.0 | 240k | **91** | 8/8/done | 58.3 | 14,605k | 141k | 0 | 244 | 18 |  |
