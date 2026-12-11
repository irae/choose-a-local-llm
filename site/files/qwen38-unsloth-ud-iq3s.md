---
editLink: false
generated: true
---

# Qwen3.8-27B UD-IQ3_S (unsloth)

| Field | Value |
|---|---|
| Model | [Qwen3.8-27B](/models/qwen3.8-27b) |
| Quant | `UD-IQ3_S` |
| Publisher | unsloth |
| Server | `llama-server` |
| Hugging Face Repo | [unsloth/Qwen3.8-27B-GGUF](https://huggingface.co/unsloth/Qwen3.8-27B-GGUF) |
| File | `Qwen3.8-27B-UD-IQ3_S.gguf` |
| Pinned Revision | `4ca7207` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/), [M1 Max 32 GB](/setups/m1-max-32gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth, UD-IQ3_S" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-unsloth-ud-iq3s" top serving /> | **147k** | <TokCell shallow="13.60" deep="7.97" cap="speed" top-shallow top-deep /> | **25.5 GB** | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="90.5" pill="mendel-blind" top /> | <span title="HumanEval+ 6h29 · Agent coding 3h05"><b>9h34</b></span> |
| <TableDisclosure group="2" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-unsloth-ud-iq3s" top /> | **65k** | <TokCell shallow="29.36" deep="20.92" cap="mem" top-shallow top-deep /> | **14.2 GB** | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | <ScoreCell value="71.1†" note="88%" pill="mendel-guided" top /> | <span title="HumanEval+ 3h08 · Agent coding 4h46"><b>7h54</b></span> |

## Serve presets

Best served preset (M1 Max 32 GB, `llama-server`, pi id `qwen3.8-27b-iq3s-f16`):

```ini
[qwen3.8-27b-iq3s-f16]
hf = unsloth/Qwen3.8-27B-GGUF:UD-IQ3_S
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 188416
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

### All presets for this file

#### `qwen3.8-27b-iq3s-f16` (M1 Max 32 GB)

```ini
[qwen3.8-27b-iq3s-f16]
hf = unsloth/Qwen3.8-27B-GGUF:UD-IQ3_S
no-mmproj = true
parallel = 1
n-gpu-layers = 999
flash-attn = on
ctx-size = 188416
cache-type-k = f16
cache-type-v = f16
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

#### `qwen3.8-27b-iq3s-q8` (RTX 5060 Ti 16 GB)

```ini
[qwen3.8-27b-iq3s-q8]
hf-repo = unsloth/Qwen3.8-27B-GGUF
hf-file = Qwen3.8-27B-UD-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 65536
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

### Direct serve commands

M1 Max 32 GB (f16 KV):

```bash
llama-server -hf unsloth/Qwen3.8-27B-GGUF:UD-IQ3_S \
  --alias qwen3.8-27b-iq3s-f16 --no-mmproj --parallel 1 \
  -ngl 999 -fa on -c 188416 \
  --cache-type-k f16 --cache-type-v f16 \
  --jinja --port 8081
```

RTX 5060 Ti 16 GB (q8_0 KV):

```bash
llama-server -m "$(hf download unsloth/Qwen3.8-27B-GGUF Qwen3.8-27B-UD-IQ3_S.gguf)" \
  --alias qwen3.8-27b-iq3s-q8 --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 65536 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --port 8888
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth, UD-IQ3_S" toggle /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-unsloth-ud-iq3s" serving /> | 8192 | 16384 | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | none | 17/164 | <TokCell shallow="13.60" deep="7.97" /> | 6h29 |
| <TableDisclosure group="1" class="dc-m-5 dc-s-1" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-unsloth-ud-iq3s" serving /> | —† | 20000 | <ScoreCell value="0.945/0.927" sub="95% completion" /> | 8 budget | — | <TokCell shallow="13.60" deep="7.97" /> | 13h36 |
| <TableDisclosure group="2" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S" toggle /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.963/0.921" sub="100% completion" top /> | none | 8/164 | <TokCell shallow="29.36" deep="20.92" /> | 3h08 |
| <TableDisclosure group="2" class="dc-m-5 dc-s-1" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-unsloth-ud-iq3s" /> | —† | 19000 | <ScoreCell value="0.957/0.921" sub="98% completion" /> | † unproven | — | <TokCell shallow="29.36" deep="20.92" /> | 4h50 |

† not fast mode: a thinking budget other than 8192, or none. Kept for the record; only fast-mode rows compare across models.

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth, UD-IQ3_S" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" serving /> | blind-v1.1 | 144k | **90.5** | 8/8/done | 185.4 | 15,060k | 143k | 1 | 240 | 19 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-IQ3_S" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" /> | guided-v3.0 | 60k | **79** | 7/8/partial | 285.9 | 11,327k | 58k | 35 | 332 | 7 |  |
| <TableDisclosure group="2" class="dc-m-5 dc-s-1" label="Qwen3.8-27B, M1 Max 32 GB, llama-server, unsloth, UD-IQ3_S" /> | <ModelSpec base="Qwen3.8-27B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen3.8-27B-GGUF" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/qwen38-unsloth-ud-iq3s" model-page="/models/qwen3.8-27b" serving /> | guided-v3.0 | 144k | **62.5** | 5/8/partial | 300.0 | 16,902k | 143k | 1 | 243 | 5 |  |
