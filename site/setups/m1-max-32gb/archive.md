# M1 Max 32 GB archive and retired builds

::: warning Historical and retired data
The entries on this page are **retired or replaced**. Do not use them for current model picks. Use [M1 Max 32 GB](/setups/m1-max-32gb/) instead. The full raw run logs stay in git under `hardware/` on [GitHub](https://github.com/irae/choose-a-local-llm).
:::

## Archived models

- **[Qwen3.6-35B-A3B](/models/qwen3.6-35b-a3b)** is archived because the Qwen4 generation replaced it. On the M1 Max it scored **83%**† guided and **63%**† blind at `82k`. Its model page keeps the full data.
- **[Ternary-Bonsai-27B](/models/bonsai-27b)** is the first-generation 27B ternary model. It reached only **37.5%**† blind on MLX and **31.5%**† guided on PrismML. [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) replaced it.

## LM Studio, retired {#lm-studio}

LM Studio (`lms`, `mlx-engine 1.10.1`) entered testing as the only way to run MLX weights with parallel slots on [Gemma-4-12B](/models/gemma-4-12b-it). I retired it on 2026-09-07 for four blocking defects.

1. **Zero agent commits in three runs.** Blind high (15 calls), guided high (21 calls) and guided low (130 calls, 72 of them identical failing calls) all ended `model-failed`, with newline floods on the thinking channel. The model entry was `google/gemma-4-12b`, which the LM Studio store later removed.
2. **Lower coding quality on the same model.** With thinking off, HumanEval+ scored **89.0%** on LM Studio MLX 4-bit, against **95.7%** on `llama-server` GGUF Q4_K_XL.
3. **A context window I could not pin.** Automatic fit ignored every CLI flag (`lms load -c`, `--context-length`), REST load key and per-model config file, and it loaded at `158,464` for any input. Thinking could not be turned on for the replacement entry (`gemma-4-12b-it-mlx`).
4. **Unstable background behavior.** Just-in-time loading and 20-minute idle unloads changed windows mid-run without notice. The disk prompt cache thrashed at depth, and the desktop app held GPU memory until it quit.

Its one real strength, 34.2 tok/s shallow and 23.2 tok/s at `131k` in `17.2 GB`, never turned into working agent code.

## Gemma-4-26B-A4B MLX, retired {#gemma-4-26b-a4b-mlx}

I retired it on 2026-09-12. `mlx-community/gemma-4-26b-a4b-it-4bit` on `mlx_lm.server` decoded 49.3 tok/s shallow and 23.4 tok/s at `64k`, but it had two problems.

- **It failed the agent tool smoke** with a `65,536` window. It made zero commits after six tool calls, when the server cut off a tool call mid-generation. The server did not run out of memory or crash.
- **Low single-turn completion.** HumanEval+ before fast mode scored 78.0%, with `31/164` empty answers. MLX does not enforce server thinking budgets.

The GGUF `UD-Q4_K_XL` build of the same model completes agent coding cleanly, at 47.5%† blind and 57%† guided, and reaches `197k` of context.

## Superseded measurement eras

Newer methods replaced earlier M1 Max numbers.

- **Wired limits of `27000`, `22000` and `24000`.** `27000` was too unstable for normal use, and `22000` was a retired shared-desktop mode. The standing `iogpu.wired_limit_mb=25000` limit replaced them. It expanded Qwen3.6 `q8_0` from `41k` to `82k` and `f16` from `33k` to `41k`.
- **Context ramps that only allocated, and fast sweeps.** Early ramps used 256-token probes without filling the KV cache or pausing between steps. They overstated MLX ceilings by 10K to 25K. My slow-creep tool and then [llama-benchy](https://github.com/eugr/llama-benchy) real-text depth curves replaced them.
- **HumanEval+ runs without a budget or with a 3072-token cap.** The early fixed 3072-token caps caused 30% to 38% empty answers on reasoning models. [Fast-mode HumanEval+](/benchmarks/evalplus), with an `8192` thinking budget and a `16384` output cap, replaced them.
- **Agent coding runs before blind v1.1 and guided v3.0.** These are under [older prompt versions](/benchmarks/mendel#older-prompt-versions).
