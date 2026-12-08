# Benchmarks & Compute Ledger

Every headline number on this site is computed directly from structured JSON under `data/` and `benchmarks/mendel/`. The sidebar proof badge (`341h+ benchmarked`) is the exact non-overlapping lower bound computed from structured JSON at build time.

## Compute Ledger

<!-- gen:compute-ledger:start -->
| Category | M1 Max 32 GB | RTX 5060 Ti 16 GB | Total |
|---|--:|--:|--:|
| **EvalPlus — net active GPU time** (63 runs) | 139.2h (26) | 87.7h (37) | **226.9h** |
| *EvalPlus — gross effective wall (incl. spliced carry-over)* | — | — | *243.1h* |
| **Mendel local — structured JSON** (69 runs) | 89.3h (42) | 32.1h (27) | **121.5h** |
| **Verified JSON local subtotal (non-overlapping)** | **228.5h** | **119.8h** | **348.4h** |
| Cloud Mendel baselines (25 runs) | — | — | 17.5h |

Local Mendel telemetry across 69 JSON runs: **652.4M** total tokens (**4.78M** output), **13,614** tool calls, **688** commits. Dataset catalog: **10** models, **33** model files, **51** active configs, **55** decode curves, **30** executed benchmark runs.
<!-- gen:compute-ledger:end -->

## Accounting Rules

- **Zero splice double-counting:** Nine fast-mode HumanEval+ runs carried over 119–154 unchanged problems from earlier budgeted runs (`16.2h` of carry-over wall). The ledger sums each run's incremental `ownWall` (`224.4h` net) instead of gross effective wall (`240.7h`).
- **Additional documented compute (`+14.5h` → `355.7h` total):** Six local diagnostic Mendel runs (testing an `8192` thinking budget across 5 models on M1 Max) are documented in run logs outside `results*.json`.
- **Unaggregated compute excluded:** Depth curves, context-ceiling ladders, tool-calling smokes, calibrations, forced-answer re-runs (`3.2h`), and 5 exploratory research runs are not included in the `341h+` lower bound.

## Explore the Benchmarks

- [Decode Speed vs Context Depth](/benchmarks/decode-speed) — Real-text decode curves and usable context limits per machine.
- [HumanEval+ (Fast Mode)](/benchmarks/evalplus) — Single-turn coding quality gate under an `8192` thinking budget.
- [Mendel (Agent Coding)](/benchmarks/mendel) — End-to-end multi-file repository task scored against local configs and cloud baselines.
- [Model Files](/files/) — Auto-generated catalog of all 25 tested model files, pinned revisions, and serve presets.
