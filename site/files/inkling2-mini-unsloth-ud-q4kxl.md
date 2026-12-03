---
editLink: false
generated: true
---

# Inkling-2-Mini UD-Q4_K_XL (unsloth)

| Field | Value |
|---|---|
| Model | [Inkling-2-Mini](/models/inkling-2-mini) |
| Quant | `UD-Q4_K_XL` |
| Publisher | unsloth |
| Server | `llama-server` |
| Hugging Face Repo | [unsloth/Inkling-2-Mini-GGUF](https://huggingface.co/unsloth/Inkling-2-Mini-GGUF) |
| File | `Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file` |
| Pinned Revision | `8078d149286eec7193795413b9e0643da6d11fa1` |
| Tested On | [M1 Max 32 GB](/setups/m1-max-32gb/) |

## Served configurations

| Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-unsloth-ud-q4kxl" top /> | **pending** | <TokCell shallow="pending" deep="pending" cap="mem" /> | pending | <ScoreCell value="pending" /> | <ScoreCell value="pending" /> | — |

## Serve presets

Best served preset (M1 Max 32 GB, `llama-server`, pi id `inkling-2-mini-ud-q4kxl`):

```ini
[inkling-2-mini-ud-q4kxl]
hf-repo = unsloth/Inkling-2-Mini-GGUF
hf-file = Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file
no-mmproj = true
parallel = 1
n-gpu-layers = 999
fit = off
flash-attn = on
ctx-size = 131072
jinja = true
reasoning-budget = 8192
reasoning-budget-message = Thinking budget reached. Give the final answer now.
```

### Direct serve commands

M1 Max 32 GB (f16 KV):

```bash
llama-server -m "$(hf download unsloth/Inkling-2-Mini-GGUF Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file --revision 8078d149286eec7193795413b9e0643da6d11fa1)" \
  --alias inkling-2-mini-ud-q4kxl --no-mmproj --parallel 1 \
  -ngl 999 --fit off -fa on -c 131072 \
  --jinja --port 8080
```

## HumanEval+ runs

No EvalPlus run yet.

## Mendel runs

No Mendel run yet.
