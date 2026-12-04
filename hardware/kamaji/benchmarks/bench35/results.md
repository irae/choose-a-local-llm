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

## oMLX guided v3.0, 2026-12-04

**72/100.** Inkling 2 Mini `oQ4e` on oMLX 0.8.4, BF16 activations,
no draft, high effort, server cap 65,536, and Pi window 61,440. The
worker completed in 131.8 minutes with 294 calls, six compactions, one
tooling timeout and zero model nudges. Blind did not start.

The agent handled async glob. It left the legacy rimraf references and
added an exit hook that deleted the debug manifest it reported.
It also ran dependency removals in the main Mendel checkout before
repeating them in its worker checkout. The scorer verified the task
branch independently. Do not treat a Git worktree as filesystem isolation.

Task: `Inkling-2-Mini-oQ4e-mtp-high-guided-v3-issue-13`, tip
`a96d450adb4cbd06a58bcb0b3d89f01f7c9c9ef7`. The Mac retains the evidence
under `~/.local/share/mendel-benchmark/run35-guided/`. The sibling Mendel
`benchmark` branch carries the score and criterion matrix. The main
Mendel checkout was left unchanged after the isolation failure was found.
