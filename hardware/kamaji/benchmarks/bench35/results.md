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
