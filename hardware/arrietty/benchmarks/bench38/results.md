# Run 38: results

Phase 1 placement plus EvalPlus and completed Mendel rows. Owner override: **FP16 KV** (`--kv fp16`), not the runbook's int8, at a 147456 context allocation. Mendel rows are unscored.

## Placement

Selected cell `/mnt/models/bench38-20261206/fp16-147456-cache3200`, model id `qwen4-35b-a3b-ud-q4km-fp16`.

- Weights: Unsloth `UD-Q4_K_M` pin `85a51187d937d87d799be9a10fa30732ee31432c`. Shard 2 reused the IQ3_S PLE blob (same inode). PLE stays on NVMe with `--ple-io direct`.
- KV: native `--kv fp16`, `--max-context 147456`, one slot, `--prompt-cache 1`, no KV offload.
- Experts: requested `--expert-cache 3200`, engine **3744 slots, 6.86 GiB** VRAM. Non-GPU complement `--resident-experts` with `STRATA_RESIDENT_PIN=1` and `STRATA_RESIDENT_HEADROOM_GIB=2`: **11.91 GiB pinned**. No `--ram-keep-gib`. Decode exchanges hit RAM (thousands of swaps per deep request) and **0 file blob reads** per request.
- Load free VRAM 1274 MiB. Minimum sampled free VRAM across the sweep **1209 MiB** (above the 300 MiB headroom target). Host MemAvailable minimum about 7434 MiB. Swap did not grow (3538 → 3103 MiB); some swap-in pages occurred.

Sampling matches Strata Run 37: temp 1, top_p 0.95, top_k 20, min_p 0, preserve thinking. Speed is `reasoning_effort=high`, cap 128. Exact recall is thinking off, cap 64, sentinel `DUNE-3145-EMBER`. Corpus is the Run 37 stdlib pool. The 140000 row is a prefix of the 163840 corpus so cold input clears 131072 tokens inside this context.

## Speed (high, 128 cap)

| target | prompt_n | prefill tok/s | decode tok/s |
|---:|---:|---:|---:|
| 4096 | 4081 | 1616.7 | 64.0 |
| 16384 | 16381 | 1900.2 | 65.4 |
| 32768 | 32751 | 1875.1 | 65.3 |
| 65536 | 65525 | 1835.6 | 71.5 |
| 98304 | 98291 | 1798.6 | 68.4 |
| 131072 | 131063 | 1764.1 | 72.6 |
| 140000 | 141929 | 1746.4 | 75.0 |

Cold depth that clears 128K is the **141929** prompt (target label 140000), not the 131072 corpus (prompt_n **131063**, nine tokens short of 131072).

Run 37 IQ3_S reference at a 128K-class cold probe was **1222.4 prefill / 56.2 decode** with a 6 GiB pageable pool, not this full pinned complement. This Q4 FP16 row is faster than that reference and faster than the ~80% split target (~980 / ~45), but placement is not the same, so it is not a weights-only comparison.

## Exact recall (off, cap 64)

| target | prompt_n | sentinel_ok |
|---:|---:|---|
| 4096 | 4088 | true |
| 16384 | 16368 | true |
| 32768 | 32756 | true |
| 65536 | 65528 | true |
| 98304 | 98297 | true |
| 131072 | 131066 | true |
| 140000 | 141930 | true |

Per-depth JSON: `/mnt/models/bench38-20261206/fp16-147456-cache3200/sweep2/`.

## EvalPlus (not re-run)

HumanEval only, greedy, 164/164. Codegen wall **0:40:21**. Log ends `=== done: q4km-fp16 ===` (2026-12-06 23:27).

| set | pass@1 |
|---|---:|
| humaneval | 0.945 |
| humaneval+ | 0.896 |

`/mnt/models/bench38-20261206/evalplus-full/q4km-fp16/`.

## Mendel (high, window 131072, unscored)

| row | branch | base | head | commits | wall | worktree |
|---|---|---|---|---:|---:|---|
| blind v1.2 | `qwen4-35b-a3b-ud-q4km-fp16-high-blind-v1.2-issue-13` | `5bc3d921` | `94666d56` | 15 | 1572.547 s | `/home/irae/code/mendel-bench-qwen4-35b-a3b-ud-q4km-fp16-high` |
| guided v3.1 | `qwen4-35b-a3b-ud-q4km-fp16-high-guided-v3.1-issue-13` | `470429fc` | `a0c9ca42` | 18 | 3877.757 s | `/home/irae/code/mendel-bench-guided-qwen4-35b-a3b-ud-q4km-fp16-high` |

Evidence prefix `/mnt/models/bench38-20261206/mendel-runs/qwen4-35b-a3b-ud-q4km-fp16-high-{blind,guided}-*`. Both `end_reason=complete`. Loop verdict ok.
