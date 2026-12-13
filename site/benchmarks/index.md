# Benchmarks and compute ledger

The ledger counts local HumanEval+ and agent coding runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **HumanEval+, net active GPU time** (79 runs) | 94.1h (53) | 139.2h (26) | **233.3h** |
| *HumanEval+, gross effective wall time with spliced carry-over* | — | — | *249.5h* |
| **Agent coding, local, structured JSON** (102 runs) | 51.8h (60) | 89.3h (42) | **141.2h** |
| **Verified JSON local subtotal (non-overlapping)** | **145.9h** | **228.5h** | **374.5h** |
| Cloud agent coding baselines (25 runs) | — | — | 17.5h |

Local agent coding telemetry across 102 JSON runs: **1181.3M** total tokens (**8.24M** output), **20,826** tool calls, **1264** commits. Dataset catalog: **11** models, **36** model files, **51** active configs, **61** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting rules

- **Spliced HumanEval+ runs.** The net subtotal counts new work once. The gross total also includes the wall time of earlier answers carried into a new run.
- **Diagnostics outside the ledger.** Six local agent coding diagnostics took another 14.5 hours. The subtotal leaves out speed probes, recall ladders, smokes, calibrations, forced-answer re-runs and exploratory research.

## Explore the benchmarks

- [Decode speed vs context depth](/benchmarks/decode-speed) has real-text decode curves, usable context limits per machine and a Qwen4 drafter sweep.
- [HumanEval+ in fast mode](/benchmarks/evalplus) is the single-turn coding quality gate under an `8192` thinking budget.
- [Agent coding](/benchmarks/mendel) is the end-to-end multi-file repository task, scored for local configs and cloud baselines.
- [Model files](/files/) lists the tested weights, pinned revisions and serve presets.
