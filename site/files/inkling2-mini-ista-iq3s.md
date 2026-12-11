---
editLink: false
generated: true
---

# Inkling-2-Mini IQ3_S (ISTA GSQ-RCO)

| Field | Value |
|---|---|
| Model | [Inkling-2-Mini](/models/inkling-2-mini) |
| Quant | `IQ3_S` |
| Publisher | ISTA-DASLab |
| Server | `llama-server` |
| Hugging Face Repo | [ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF) |
| File | `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf` |
| Pinned Revision | `f0da1097633dd7c2f5733e4077cff861be122245` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab, IQ3_S" toggle /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" top mark="serving" /> | **128k** | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow top-deep /> | **14.1 GiB** | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h30 · Agent coding 0h41"><b>2h11</b></span> |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" top /> | **96k** | <TokCell shallow="66.48" deep="44.41" cap="mem" top-shallow top-deep /> | **14.5 GiB** | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | <ScoreCell value="86.5†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h37 · Agent coding 0h45"><b>2h21</b></span> |

## Serve presets

Best served preset (RTX 5060 Ti 16 GB, `llama-server`, pi id `inkling-2-mini-ista-iq3s-q8`):

```ini
[inkling-2-mini-ista-iq3s-q8]
hf-repo = ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
hf-file = Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 131072
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

### All presets for this file

#### `inkling-2-mini-ista-iq3s-q8` (RTX 5060 Ti 16 GB)

```ini
[inkling-2-mini-ista-iq3s-q8]
hf-repo = ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
hf-file = Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 131072
cache-type-k = q8_0
cache-type-v = q8_0
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

#### `inkling-2-mini-ista-iq3s` (RTX 5060 Ti 16 GB)

```ini
[inkling-2-mini-ista-iq3s]
hf-repo = ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
hf-file = Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 98304
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

### Direct serve commands

RTX 5060 Ti 16 GB (q8_0 KV):

```bash
llama-server -m "$(hf download ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf --revision f0da1097633dd7c2f5733e4077cff861be122245)" \
  --alias inkling-2-mini-ista-iq3s-q8 --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 131072 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --port 8888
```

RTX 5060 Ti 16 GB (f16 KV):

```bash
llama-server -m "$(hf download ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf --revision f0da1097633dd7c2f5733e4077cff861be122245)" \
  --alias inkling-2-mini-ista-iq3s --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 98304 \
  --jinja --port 8888
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab, IQ3_S" toggle /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | 1 budget | 14/164 | <TokCell shallow="67.84" deep="44.95" /> | 1h30 |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | 1 budget | 18/164 | <TokCell shallow="66.48" deep="44.41" /> | 1h37 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab, IQ3_S" toggle /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" mark="serving" /> | blind-v1.1 | 124k | **89** | 8/8/done | 41.1 | 13,054k | 111k | 1 | 238 | 18 |  |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | blind-v1.1 | 92k | **86.5** | 8/8/done | 44.5 | 12,571k | 79k | 3 | 260 | 17 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, ISTA-DASLab, IQ3_S" toggle /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" mark="serving" /> | guided-v3.0 | 124k | **93.5** | 8/8/done | 49.1 | 15,322k | 111k | 2 | 257 | 19 |  |
| <TableDisclosure group="1" class="dc-m-1 dc-s-0" /> | <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" model-page="/models/inkling-2-mini" /> | guided-v3.0 | 92k | **92** | 8/8/done | 48.4 | 10,486k | 77k | 3 | 209 | 22 |  |
