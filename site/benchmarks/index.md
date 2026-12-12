# Benchmarks and compute ledger

The ledger counts local HumanEval+ and agent coding runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **HumanEval+, net active GPU time** (72 runs) | 91.1h (46) | 139.2h (26) | **230.3h** |
| *HumanEval+, gross effective wall time with spliced carry-over* | — | — | *246.5h* |
| **Agent coding, local, structured JSON** (100 runs) | 50.9h (58) | 89.3h (42) | **140.2h** |
| **Verified JSON local subtotal (non-overlapping)** | **141.9h** | **228.5h** | **370.5h** |
| Cloud agent coding baselines (25 runs) | — | — | 17.5h |

Local agent coding telemetry across 100 JSON runs: **1155.1M** total tokens (**8.06M** output), **20,431** tool calls, **1229** commits. Dataset catalog: **10** models, **35** model files, **50** active configs, **60** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting rules

- **Spliced HumanEval+ runs.** The net subtotal counts new work once. The gross total also includes the wall time of earlier answers carried into a new run.
- **Diagnostics outside the ledger.** Six local agent coding diagnostics took another 14.5 hours. The subtotal leaves out speed probes, recall ladders, smokes, calibrations, forced-answer re-runs and exploratory research.

## Explore the benchmarks

- [Decode speed vs context depth](/benchmarks/decode-speed) has real-text decode curves, usable context limits per machine and a Qwen4 drafter sweep.
- [HumanEval+ in fast mode](/benchmarks/evalplus) is the single-turn coding quality gate under an `8192` thinking budget.
- [Agent coding](/benchmarks/mendel) is the end-to-end multi-file repository task, scored for local configs and cloud baselines.
- [Model files](/files/) lists the tested weights, pinned revisions and serve presets.
