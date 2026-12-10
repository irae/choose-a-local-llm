# Benchmarks & Compute Ledger

Every headline number on this site is computed directly from structured JSON under `data/` and `benchmarks/mendel/`. The sidebar proof badge (`348h+ benchmarked`) is the exact non-overlapping lower bound computed from structured JSON at build time.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | RTX 5060 Ti 16 GB | M1 Max 32 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (64 runs) | 88.2h (38) | 139.2h (26) | **227.4h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *243.6h* |
| **Mendel local — structured JSON** (73 runs) | 34.9h (31) | 89.3h (42) | **124.2h** |
| **Verified JSON local subtotal (non-overlapping)** | **123.1h** | **228.5h** | **351.6h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 73 JSON runs: **731.1M** total tokens (**5.28M** output), **14,538** tool calls, **761** commits. Dataset catalog: **10** models, **33** model files, **41** active configs, **55** decode curves, **30** executed benchmark runs.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Zero splice double-counting:** Nine fast-mode HumanEval+ runs carried over 119–154 unchanged problems from earlier budgeted runs (`16.2h` of carry-over wall). The ledger sums each run's incremental `ownWall` (`226.9h` net) instead of gross effective wall (`243.1h`).
- **Additional documented compute (`+14.5h` → `363.4h` total):** Six local diagnostic Mendel runs (testing an `8192` thinking budget across 5 models on M1 Max) are documented in run logs outside `results*.json`.
- **Unaggregated compute excluded:** Depth curves, context-ceiling ladders, tool-calling smokes, calibrations, forced-answer re-runs (`3.2h`), and 5 exploratory research runs are not included in the `348h+` lower bound.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves, usable context limits per machine, and a Qwen4 drafter sweep.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Auto-generated catalog of all 33 tested model files, pinned revisions, and serve presets.
