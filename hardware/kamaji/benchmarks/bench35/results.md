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
