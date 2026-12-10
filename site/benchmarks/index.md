# Benchmarks & Compute Ledger

The ledger counts local EvalPlus and Mendel runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (72 runs) | 91.1h (46) | 139.2h (26) | **230.3h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *246.5h* |
| **Mendel local — structured JSON** (81 runs) | 38.7h (39) | 89.3h (42) | **128.0h** |
| **Verified JSON local subtotal (non-overlapping)** | **129.8h** | **228.5h** | **358.3h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 81 JSON runs: **844.8M** total tokens (**6.13M** output), **16,287** tool calls, **895** commits. Dataset catalog: **10** models, **35** model files, **49** active configs, **60** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Spliced EvalPlus runs:** The net subtotal counts new work once. The gross total also includes wall time for earlier answers carried into a new run.
- **Diagnostics outside the ledger:** Six local Mendel diagnostics account for another 14.5 hours. The subtotal excludes speed probes, recall ladders, smokes, calibrations, forced-answer re-runs, and exploratory research.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves, usable context limits per machine, and a Qwen4 drafter sweep.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Tested weights, pinned revisions, and serve presets.
