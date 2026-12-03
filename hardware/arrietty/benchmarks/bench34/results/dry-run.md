# Planning dry run, 2026-12-02

The coordinator ran this before planning. It is planning data, not a
result row. Logs and the serve script are in `dry-run/`.

- File: `ggml-org/Inkling-2-Mini-GGUF` `Inkling-2-Mini-NVFP4.gguf`,
  revision `0bdc580634ceac4c4d921f452777bf44228de9af`, SHA-256 in
  `dry-run/nvfp4.sha256`.
- Runtime: official llama.cpp build 12900, commit `441d04598`, mise.
- Server: one slot, flash attention on, no projector, `--cache-ram 0`,
  `--fit off`, `-ngl 999`, `-c 131072` unless noted. Desktop running:
  919 MiB used before load.
- Speed: `llama-benchy`, run 4 Mendel corpus, pp 512, tg 128, one run.

## Expert layout

Expert tensors per layer: layers 0 to 19 are 0.534 GiB (NVFP4), layers
20 to 23 are 1.009 GiB (Q8_0). Non-expert weights are 1.693 GiB.
Layers 6 to 17 are the loop core and run three times per token.

| config | KV | VRAM used | tg 4K | tg 32K | pp 4K |
|---|---|---|---|---|---|
| experts 18-23 on CPU | q8_0 | 15678 MiB | 37.6 | 35.1 | 607 |
| experts 0-5, 18-23 on CPU | q8_0 | 12542 MiB | 30.9 | | 435 |
| experts 18-23 on CPU | q4_0 | 14594 MiB | 34.8 | | 611 |
| experts 18-23 on CPU, `-c 65536` | f16 | 15466 MiB | 37.8 | | 614 |
| `--n-cpu-moe 11` (layers 0-10) | q8_0 | load fails | | | |
| `--n-cpu-moe 11 -ub 32` | q8_0 | load fails | | | |
| video flags, fit on, `-fitt 64` | q4_0 | load fails | | | |

Findings for the plan:

- **Loop-core experts on the CPU break the load.** With any loop layer
  on the CPU, the compute buffer asks 3.4 to 3.9 GiB and fails, even at
  `-ub 32`. Upstream reports the same buffer (issue 32910, open PR
  32777). Offload only layers outside the loop core, with `-ot`.
- The video's flag set fails to load here: fit on with a 64 MiB margin
  still OOMs on the compute buffer.
- q4_0 KV saves about 1.1 GiB at 128K and costs about 7% decode.
- `--reasoning-budget 256` stopped thinking and the model then
  answered. A 4344-token prompt gave a correct answer (issue 32778
  does not reproduce on this build).
