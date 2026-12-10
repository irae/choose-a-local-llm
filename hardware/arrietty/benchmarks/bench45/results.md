# Run 45 results

Basalt 0.7.2, Strata 0.1.77 control (Strata 0.2.29 as reported), Official pi 1.8.0 (newest on this machine's channel). All EvalPlus rows: temperature 0, 8192 reasoning budget, 16384 max tokens, 164/164 unique, base/plus from `evalplus.evaluate`. Mendel rows: Mendel blind v1.2 at base `5bc3d921`, pi thinking as listed. Scores are for the coordinator's top-tier scoring and publishing. The `old` column is `—` on every row: the coordinator pairs the old row when it scores.

## Quality (EvalPlus)

| old/new | config | effort | base | plus | empty | forced | wall |
|---|---|---|--:|--:|--:|--:|--:|
| new | Basalt, DFlash2 6, int8, alloc 483,328 | xhigh | 0.957 | 0.890 | 0/164 | 5/164 | 13 min 33 s |
| new | Basalt, DFlash2 6, int8, alloc 483,328 | high | 0.957 | 0.896 | 0/164 | 0/164 | about 16 min (one RAM stop, resumed) |
| new | Strata MTP K5, int8, alloc 196,608 | xhigh | 0.970 | 0.909 | 0/164 | 3/164 | 29 min |
| new | Strata MTP K5, int8, alloc 196,608 | high | 0.982 | 0.921 | 0/164 | 0/164 | about 26 min |
| new | ISTA IQ3_XXS, int8, alloc 704,512 | xhigh | 0.963 | 0.902 | 0/164 | 2/164 | 31 min 43 s |
| reuse | ISTA IQ3_XXS, int8, alloc 704,512 | high | 0.957 | 0.909 | — | — | Run 42 (not re-run) |

Forced = reasoning at the 8,192 budget ceiling (count from `finish.jsonl` reasoning tokens; `thinking-budget.py count` needs a budget message the engines do not print). Basalt smoke: 4/4 pass before the xhigh block.

## Mendel blind (v1.2)

| old/new | config | effort | status | tool calls | peak context | branch final SHA |
|---|---|---|---|--:|--:|---|
| new | Basalt, window 479,232 | xhigh | blocked: attempt a1 and a2 stopped by host RAM guard (no model result) | — | — | `fb4c83ae` (a1), `4f20a2e4` (a2) |
| new | Strata MTP K5, window 192,512 | xhigh | complete | 245 | 176,449 | `9106087e` |
| new | ISTA IQ3_XXS, window 704,512 | xhigh | complete | 198 | 191,369 | `15b3755e` |
| new | Basalt, window 479,232 | high | blocked: same RAM block, not run | — | — | — |
| new | Strata MTP K5, window 192,512 | high | complete | 182 | 87,946 | `e64c7a87` |
| new | ISTA IQ3_XXS, window 704,512 | high | complete | 198 | 79,513 | `850a073d` |

Every completed row: `end_reason` complete, no respawns, no loop or degenerate stop, loop check ok. Guard v6 no stop on any completed row. Failed tool calls: the `count-tool-calls` summary here reports total tool calls only; failed-call counts are not in this run's output and are not reported.

## Blocked rows and why

- **Basalt Mendel (xhigh and high):** host RAM. The Basalt auto expert tier takes free RAM above its 2 GiB reserve at load (RSS about 22 GB); with Mendel tooling (pnpm, node peaks) the host falls under the guard's 2 GiB MemAvailable line. Two attempts at xhigh ended this way with no model result; attempt 3 was not started. Owner decision needed on Basalt memory settings. The settings were not changed, to keep the curve.
- **Basalt EvalPlus high** had one host RAM stop during load (HumanEval/31). The one retry in the block resumed from the 31 saved samples with the same flags and finished without a stop.

## Gates

| gate | model | config | result | verdict |
|---|---|---|---|---|
| evalplus smoke | Basalt | xhigh | 4/4, 0 empty | pass |
| evalplus threshold | Basalt | xhigh / high | base 0.957 | pass |
| evalplus threshold | Strata | xhigh / high | base 0.970 / 0.982 | pass |
| evalplus threshold | ISTA | xhigh / high (Run 42) | base 0.963 / 0.957 | pass |

## Evidence

Scratch: `$HOME/.cache/choose-a-local-llm/runs/run45/output/` (one directory per attempt). Mendel worker branches are in `~/code/mendel-benchmark` under the attempt names above; checkouts removed.
