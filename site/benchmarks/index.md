# Benchmarks & Compute Ledger

The ledger counts local EvalPlus and Mendel runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (72 runs) | 91.1h (46) | 139.2h (26) | **230.3h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *246.5h* |
| **Mendel local — structured JSON** (82 runs) | 40.0h (40) | 89.3h (42) | **129.4h** |
| **Verified JSON local subtotal (non-overlapping)** | **131.1h** | **228.5h** | **359.6h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 82 JSON runs: **882.3M** total tokens (**6.32M** output), **16,595** tool calls, **912** commits. Dataset catalog: **10** models, **35** model files, **49** active configs, **60** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Spliced EvalPlus runs:** The net subtotal counts new work once. The gross total also includes wall time for earlier answers carried into a new run.
- **Diagnostics outside the ledger:** Six local Mendel diagnostics account for another 14.5 hours. The subtotal excludes speed probes, recall ladders, smokes, calibrations, forced-answer re-runs, and exploratory research.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves, usable context limits per machine, and a Qwen4 drafter sweep.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Tested weights, pinned revisions, and serve presets.
