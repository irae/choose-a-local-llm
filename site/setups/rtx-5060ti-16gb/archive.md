# RTX 5060 Ti 16 GB archive and retired builds

::: warning Historical and retired data
The entries on this page are **retired or dropped**. Do not use them for current model picks. Use [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) instead. The full raw run logs stay in git under `hardware/` on [GitHub](https://github.com/irae/choose-a-local-llm).
:::

## Archived models

- **[Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b)** is archived because [Qwen4-35B-A3B](/models/qwen4-35b-a3b) beat it. Qwen4 is faster, at 98.9 tok/s shallow and 85.8 tok/s deep against 61.16 and 45.42 tok/s. It has more context, `702k` against `97k`. It also scores higher on agent coding, 94% blind and 94.5% guided against 48.5%† guided, partial.

## Archived experiments

- **[Qwen4 repeat runs, first version (2026-12-12)](/setups/rtx-5060ti-16gb/archive/qwen4-repeat-runs-v1)** is a frozen copy of the first repeat-run results for Qwen4-35B-A3B.

## Qwen3.8-27B OBLITERATED, retired {#qwen3-8-27b-obliterated}

I retired it on 2026-09-20. Both GGUF files of `OBLITERATUS/Qwen3.8-27B-OBLITERATED` (revision `a58c3b5`) failed the usability and agent gates, so I removed them.

- **`Q3_K_M` (`12.57 GiB`, `q8_0` KV, `65k` window)**
  - **It cannot run agent tasks.** Its agent tool smoke ended in 9 seconds with zero tool calls. The file's embedded chat template has no `tools` and `tool_call` handling, so `--jinja` has nothing to parse, and tool calls print as plain text.
  - **It has the lowest coding quality on the card.** Under a one-time override to medium effort (`think=3986`, `budget=6034`), HumanEval+ scored **82.0%** with `3/164` empty answers caused by the model. `5/164` answers were forced, and all four forced failures stayed wrong at `30000`. The 3-bit [Qwen3.8-27B](/models/qwen3.8-27b) builds score 96.3% to 97.6% on the base tests.
  - It decoded 22.67 tok/s shallow and 16.74 tok/s at `65k`, about 23% slower than the 3-bit builds.
- **`Q4_K_M` (`15.66 GiB`, `q8_0` KV, `-ngl 45/64`, `64k` window)**
  - **It is below the 8 tok/s usability floor at every depth.** With 19 of 64 dense layers in host RAM under a `13,811 MiB` VRAM cap, it decoded **5.13 tok/s** at 4K, **3.49** at 24K, **2.67** at 49K and **2.31 tok/s** at `64.5k`. That is about 4.4× slower than `Q3_K_M` fully on the card.
  - Halving the context to `32k` frees only about 4 layers (`1,088 MiB`), which is still far below the floor. It stopped at the speed gate, with no HumanEval+ or agent coding run.

## Dropped community repacks

- **`michaelw9999/Qwen3.6-35B-A3B-NVFP4-GGUF`** ([file page](/files/qwen36-michaelw9999-nvfp4)) failed to load in `llama-server` with `wrong number of tensors; expected 1101, got 1079`, at any `-c` or `--n-cpu-moe`. I dropped it for the mainstream `unsloth/Qwen3.6-35B-A3B-MTP-GGUF:UD-Q4_K_XL`.
