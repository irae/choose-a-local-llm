# Run 35 results

## Reference: the best agent row on this Mac

Qwen3.8-27B Q4_K_M (bartowski), llama-server, f16 KV, no drafter,
xhigh. Source: `data/setups/m1-max-32gb/models.json`.

- Decode 12.4 tok/s shallow, 9.7 deep; ceiling 72K; 25.0 GB.
- EvalPlus base/plus 0.982/0.951.
- Simulator(mendel) blind 93; no guided score.

Outside report (not ours): unsloth UD-Q4_K_XL on an M1 Max 32 GB,
llama.cpp Metal, 128K, q8_0 KV: 20.1 tok/s decode, 203 tok/s prefill
at 3.3K.

## uq4-depth: f16 context comparison

`llama-benchy` 0.4.0, pp512/tg128, depth 4096, two runs per row,
verified llama.cpp build 12909, same model/tokenizer/corpus. Swap baseline
was 0.25 MB before the first row; that row grew it to 93.81 MB. Later
rows showed no additional swap growth.

| Server `-c` | KV | pp512 tok/s | tg128 tok/s | Swap delta | Decision |
|---:|---|---:|---:|---:|---|
| 131072 | f16 | 179.14 ± 0.24 | 7.32 ± 0.20 | +93.56 MB | Fail: swap grew |
| 32768 | f16 | 179.34 ± 0.26 | 7.12 ± 0.39 | 0 MB | Too small for a 46K window |
| 98304 | f16 | 178.50 ± 0.31 | 7.31 ± 0.09 | 0 MB | Largest tested non-swapping f16 context; select for >=46K window |
| 65536 | f16 | 178.88 ± 0.26 | 7.50 ± 0.02 (peak 8.00) | 0 MB | Recorded; no deeper cell per coordinator |

The similar ~7 tok/s decode at 32K and 96K was judged by the coordinator
to be an M1 llama.cpp engine limit, not a context-size effect. Selected
agent-row candidate: f16 KV, `-c 98304`, window 90112 (95% of context,
rounded down to 4096). q8_0 was not tested because this f16 config provides
the required window without further swap growth. Per coordinator direction,
no additional llama.cpp depth cells will run.

## oMLX speed — BF16 activations, no draft

Official oMLX 0.8.4 app; `mlx-community/Inkling-2-Mini-oQ4e-mtp`
(repo revision `3eea042`). `activation_fp16_enabled=false`,
`mtp_enabled=false`, 65,536 context cap; high thinking via
`reasoning_effort=high`; sampling temperature 1.0, top-p 1.0, top-k 0,
min-p 0.0. `llama-benchy` 0.4.0, pinned Inkling tokenizer, Mendel JS
corpus, pp512/tg128, two runs at 4096 and 32768, one run at 64512, all `--no-cache`.

The server's default balanced memory guard rejected the initial 4096
warmup by about 90 MB. Changed oMLX's live memory-guard tier to aggressive
(the system wired limit remains 25,000 MB); the retry passed. An earlier
successful attempt without `--no-cache` is excluded because prefix reuse
made its reported pp512 speed invalid.

| Depth | pp512 estimate | Effective prefill* | tg128 tok/s | e2e TTFT | Swap delta | Notes |
|---:|---:|---:|---:|---:|---:|---|
| 4096 | invalid (oMLX streaming timing) | ~369 tok/s | 40.87 ± 0.13 (peak 41.00) | 12,492.97 ± 186.44 ms | 0 MB | No draft; warmup and coherence passed |
| 32768 | invalid (oMLX streaming timing) | ~341 tok/s | 33.26 ± 0.11 (peak 34.00) | 97,682.51 ± 1,240.36 ms | 0 MB | No draft; warmup and coherence passed |
| 64512 | invalid (oMLX streaming timing) | ~337 tok/s | 29.90 ± 0.00 (peak 30.00) | 192,769.98 ms | No growth; used swap fell 3048.56 → 1205.75 MB | One no-draft run at 65536 cap; gate passed |

*Effective prefill is `(depth + 512) / e2e TTFT`; oMLX's OpenAI-compatible
stream sends an initial response before its first token, so benchy's pp512
estimate is not a valid prefill measurement for this server. At depth 64512,
`llama-benchy` completed one run at 29.90 tok/s, comfortably above the 8
tok/s gate; swap did not grow from the pre-cell baseline. Per coordinator
decision, `omlx_window = 61440`.

## oMLX tool-calling smoke gate — pass (unscored)

Tested model: canonical API ID `Inkling-2-Mini-oQ4e-mtp`, Pi thinking high,
61440 context window. The isolated Pi config resolved to
`http://127.0.0.1:8080/v1`; the site/evidence label remains
`inkling-2-mini-omlx-oq4e` and is not the API model ID. High effort used the
approved Inkling chat-template mapping. The API key was referenced only via
`${OMLX_API_KEY}` in the private launch environment. No `maxTokens` or
`reserveTokens` override was added. This smoke is a gate, not a scored Mendel
row.

```text
SMOKE-MENDEL model=Inkling-2-Mini-oQ4e-mtp level=high task=xtend window=61440 pi=1.8.0 calls=7 distinct=7 longest_run=1 loop=ok:1.00 compactions=0 splits=0 peak=5509 commits=1 clean=yes end=stop wall_s=42 verdict=pass
```

Authenticated Pi warmup returned `READY`; its session recorded the canonical
model and `thinking_level_change=high`. Swap remained 989.75 MB before/after
warmup and after smoke; wired limit remained 25000 MB. The block-started oMLX
server and watcher were stopped at close. Evidence:
`hardware/kamaji/benchmarks/bench35/results/omlx-tool-smoke-mac/`.
