# Benchmarks & Compute Ledger

The ledger counts local EvalPlus and Mendel runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (68 runs) | 89.9h (42) | 139.2h (26) | **229.1h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *245.3h* |
| **Mendel local — structured JSON** (75 runs) | 36.1h (33) | 89.3h (42) | **125.5h** |
| **Verified JSON local subtotal (non-overlapping)** | **126.0h** | **228.5h** | **354.6h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 75 JSON runs: **764.3M** total tokens (**5.61M** output), **14,981** tool calls, **796** commits. Dataset catalog: **10** models, **35** model files, **45** active configs, **59** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Spliced EvalPlus runs:** The net subtotal counts new work once. The gross total also includes wall time for earlier answers carried into a new run.
- **Diagnostics outside the ledger:** Six local Mendel diagnostics account for another 14.5 hours. The subtotal excludes speed probes, recall ladders, smokes, calibrations, forced-answer re-runs, and exploratory research.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves, usable context limits per machine, and a Qwen4 drafter sweep.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Tested weights, pinned revisions, and serve presets.
