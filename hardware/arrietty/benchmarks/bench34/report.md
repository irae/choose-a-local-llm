# Run 34 report: Inkling 2 Mini on the RTX 5060 Ti

2026-12-02 to 2026-12-03. Runtime: official llama.cpp builds 12900
(planning sweeps) and 12909 (everything else). Thinking `high`, vendor
sampling for agent rows, EvalPlus fast mode. Agent rows scored by
Claude Opus 5.5 (high). Record: `state.md`, `results.md`, `results/`.

## Results

| Config | Ctx | tg 4K → deepest | EvalPlus | Guided | Blind |
|---|---|---|---|---|---|
| ISTA IQ3_S, f16 KV | 96K | 66.5 → 44.4 | 0.970 / 0.933¹ | **92** (3 compactions, 48 min) | 86.5 (3, 45 min) |
| ISTA IQ3_S, q8_0 KV | 128K | 67.8 → 45.0 | **0.982 / 0.945**² | 79.5 (2, 52 min) | **89** (1, 41 min) |
| unsloth UD-Q3_K_XL, q8_0 KV | 64K | 58.4 → 47.4 | 0.963 / 0.927 | 84.5 (27, 213 min) | 83 (6, 56 min) |
| Qwen3.8-27B ISTA (daily driver) | 64K | 29.4 → 21.1 | 0.976 / 0.933 | 85 | 91 |

¹ Problems 0–90 at `-c 98304`, the rest at 32768. ² At `-c 32768`.

## Findings

- **Inkling 2 Mini decodes about twice as fast as the daily driver** at
  every depth, all on the GPU, and matches or beats it on EvalPlus and
  guided. The daily driver keeps the best blind score (91).
- **ISTA IQ3_S beats unsloth UD-Q3_K_XL on every test.** The unsloth
  file fits only 64K at q8_0 and its guided row needed 27 compactions.
- **q8_0 against f16 on ISTA is not settled by one run each.** q8_0 fits
  128K, compacts less and scores higher on EvalPlus and blind; f16 scores
  higher on guided. The 12.5-point guided gap is one trap: q8_0 missed
  the async-glob trap A, f16 caught it; on blind the roles flipped on
  trap B. The four-problem EvalPlus smoke tied.
- **Loop-core experts must stay on the GPU.** Any expert of layers 6–17
  in host RAM fails the load on a 3.4–3.9 GiB compute buffer (dry run,
  `--n-cpu-moe 11`, any `-ub`). The video flags (`-ub 32`, q4_0 KV, fit
  on) do not load the 4-bit files here and cut prefill to a third on the
  3-bit files.
- **DSpark does not pay on this card:** no gain at 4K–32K, slower at
  64K, +1.4 GB VRAM; with f16 it does not load at 64K. n-gram
  speculation is within 2%.
- **Thinking cap:** 6 of 492 EvalPlus answers reached the 16,384 output
  cap past the 8,192 budget (open llama.cpp issue 32836, budget re-arm).

## Process notes

- The scout came late: queues 1–3 ran in the evening and the KV pin was
  applied by rule (tie → f16) before full EvalPlus existed.
- No webhook wake path (no T3 Connect); runners used the 20-minute
  heartbeat only.
- Five new `score.mjs` defects are listed in the score reports
  (`scratchpad`, coordinator side) and wait for the benchmark repo.
