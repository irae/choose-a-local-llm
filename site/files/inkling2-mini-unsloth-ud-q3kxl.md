---
editLink: false
generated: true
---

# Inkling-2-Mini UD-Q3_K_XL (unsloth)

| Field | Value |
|---|---|
| Model | [Inkling-2-Mini](/models/inkling-2-mini) |
| Quant | `UD-Q3_K_XL` |
| Publisher | unsloth |
| Server | `llama-server` |
| Hugging Face Repo | [unsloth/Inkling-2-Mini-GGUF](https://huggingface.co/unsloth/Inkling-2-Mini-GGUF) |
| File | `Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file` |
| Pinned Revision | `8078d149286eec7193795413b9e0643da6d11fa1` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-2" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-Q3_K_XL" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" top /> | **64k** | <TokCell shallow="58.40" deep="47.40" cap="mem" top-shallow top-deep /> | **15.1 GiB** | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | <ScoreCell value="83†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h46 · Agent coding 0h56"><b>2h42</b></span> |

## Serve presets

Best served preset (RTX 5060 Ti 16 GB, `llama-server`, pi id `inkling-2-mini-ud-q3kxl`):

```ini
[inkling-2-mini-ud-q3kxl]
hf-repo = unsloth/Inkling-2-Mini-GGUF
hf-file = Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file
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

RTX 5060 Ti 16 GB (q8_0 KV):

```bash
llama-server -m "$(hf download unsloth/Inkling-2-Mini-GGUF Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file --revision 8078d149286eec7193795413b9e0643da6d11fa1)" \
  --alias inkling-2-mini-ud-q3kxl --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 65536 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --port 8888
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-2" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-Q3_K_XL" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | 8192 | 16384 | <ScoreCell value="0.963/0.927" sub="98% completion" top /> | 4 budget | 12/164 | <TokCell shallow="58.40" deep="47.40" /> | 1h46 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-1 dc-s-2" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-Q3_K_XL" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | blind-v1.1 | 60k | **83** | 8/8/done | 56.2 | 8,245k | 46k | 6 | 260 | 18 |  |

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-1 dc-s-2" label="Inkling-2-Mini, RTX 5060 Ti 16 GB, llama-server, unsloth, UD-Q3_K_XL" /> | <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" model-page="/models/inkling-2-mini" /> | guided-v3.0 | 60k | **84.5** | 8/8/done | 212.9 | 21,871k | 58k | 27 | 639 | 11 |  |
