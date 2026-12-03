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

| Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" top /> | **128k** | <TokCell shallow="66.23" deep="44.95" cap="mem" top-shallow top-deep /> | **14.4 GiB** | <ScoreCell value="pending" /> | <ScoreCell value="pending" /> | — |

## Serve presets

Best served preset (RTX 5060 Ti 16 GB, `llama-server`, pi id `inkling-2-mini-ista-iq3s`):

```ini
[inkling-2-mini-ista-iq3s]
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

### Direct serve commands

RTX 5060 Ti 16 GB (q8_0 KV):

```bash
llama-server -m "$(hf download ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf --revision f0da1097633dd7c2f5733e4077cff861be122245)" \
  --alias inkling-2-mini-ista-iq3s --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 131072 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --port 8888
```

## HumanEval+ runs

No EvalPlus run yet.

## Mendel runs

No Mendel run yet.
