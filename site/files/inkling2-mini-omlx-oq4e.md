---
editLink: false
generated: true
---

# Inkling-2-Mini oQ4e (mlx-community, oMLX)

| Field | Value |
|---|---|
| Model | [Inkling-2-Mini](/models/inkling-2-mini) |
| Quant | `oQ4e` |
| Publisher | mlx-community |
| Server | `omlx` |
| Hugging Face Repo | [mlx-community/Inkling-2-Mini-oQ4e-mtp](https://huggingface.co/mlx-community/Inkling-2-Mini-oQ4e-mtp) |
| File | `(MLX folder)` |
| Pinned Revision | `3eea042751cd296b7266628a8342c1749242e1fe` |
| Tested On | [M1 Max 32 GB](/setups/m1-max-32gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-m-1 dc-s-1" label="Inkling-2-Mini, M1 Max 32 GB, omlx, mlx-community, oQ4e" /> | <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" top serving /> | **64k** | <TokCell shallow="40.87" deep="29.90" cap="mem" top-shallow top-deep /> | pending | <ScoreCell value="not run" /> | <ScoreCell value="64.8" pill="mendel-guided" top /> | <span title="HumanEval+ — · Agent coding 2h12">2h12†</span> |

## Serve presets


### Direct serve commands

M1 Max 32 GB (f16 KV):

```bash
# oMLX 0.8.4 app (official release), model mlx-community/Inkling-2-Mini-oQ4e-mtp @ 3eea042
# settings: activation_fp16_enabled=false (BF16; FP16 breaks on M1 Max), mtp_enabled=false,
#   context 65536, memory_guard_tier=aggressive, max-concurrent-requests 1, port 8080
# request: chat_template_kwargs reasoning_effort=high, temp 1.0, top-p 1.0, top-k 0, min-p 0
```

## HumanEval+ runs

No EvalPlus run yet.

## Agent coding runs

Guided test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-m-1 dc-s-1" label="Inkling-2-Mini, M1 Max 32 GB, omlx, mlx-community, oQ4e" /> | <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" model-page="/models/inkling-2-mini" serving /> | guided-v3.0 | 60k | **72** | 8/8/done | 131.8 | 10,579k | 54k | 6 | 294 | 16 |  |
