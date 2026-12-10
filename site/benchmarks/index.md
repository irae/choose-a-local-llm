# Benchmarks & Compute Ledger

The ledger counts local EvalPlus and Mendel runs from structured data. The sidebar rounds the same local subtotal down to whole hours.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (71 runs) | 90.8h (45) | 139.2h (26) | **230.0h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *246.2h* |
| **Mendel local — structured JSON** (80 runs) | 38.3h (38) | 89.3h (42) | **127.6h** |
| **Verified JSON local subtotal (non-overlapping)** | **129.0h** | **228.5h** | **357.6h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 80 JSON runs: **836.1M** total tokens (**6.07M** output), **16,080** tool calls, **878** commits. Dataset catalog: **10** models, **35** model files, **48** active configs, **60** decode curves.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Spliced EvalPlus runs:** The net subtotal counts new work once. The gross total also includes wall time for earlier answers carried into a new run.
- **Diagnostics outside the ledger:** Six local Mendel diagnostics account for another 14.5 hours. The subtotal excludes speed probes, recall ladders, smokes, calibrations, forced-answer re-runs, and exploratory research.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves, usable context limits per machine, and a Qwen4 drafter sweep.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Tested weights, pinned revisions, and serve presets.
