# Benchmarks and compute ledger

The ledger counts local HumanEval+ and agent coding runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **HumanEval+, net active GPU time** (75 runs) | 91.8h (49) | 139.2h (26) | **231.0h** |
| *HumanEval+, gross effective wall time with spliced carry-over* | — | — | *247.2h* |
| **Agent coding, local, structured JSON** (101 runs) | 51.4h (59) | 89.3h (42) | **140.7h** |
| **Verified JSON local subtotal (non-overlapping)** | **143.2h** | **228.5h** | **371.7h** |
| Cloud agent coding baselines (25 runs) | — | — | 17.5h |

Local agent coding telemetry across 101 JSON runs: **1171.7M** total tokens (**8.16M** output), **20,640** tool calls, **1246** commits. Dataset catalog: **10** models, **35** model files, **50** active configs, **60** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting rules

- **Spliced HumanEval+ runs.** The net subtotal counts new work once. The gross total also includes the wall time of earlier answers carried into a new run.
- **Diagnostics outside the ledger.** Six local agent coding diagnostics took another 14.5 hours. The subtotal leaves out speed probes, recall ladders, smokes, calibrations, forced-answer re-runs and exploratory research.

## Explore the benchmarks

- [Decode speed vs context depth](/benchmarks/decode-speed) has real-text decode curves, usable context limits per machine and a Qwen4 drafter sweep.
- [HumanEval+ in fast mode](/benchmarks/evalplus) is the single-turn coding quality gate under an `8192` thinking budget.
- [Agent coding](/benchmarks/mendel) is the end-to-end multi-file repository task, scored for local configs and cloud baselines.
- [Model files](/files/) lists the tested weights, pinned revisions and serve presets.
