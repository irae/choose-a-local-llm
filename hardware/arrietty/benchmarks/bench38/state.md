# Run 38 state

Phase 1 complete. EvalPlus full and Mendel blind v1.2 + guided v3.1 are done and unscored. The Q4 cell was later stopped for the Trap-A retries below. Port 8888 is free and the GPU is idle.

## Checkout and machine

- Assigned checkout stayed `/home/irae/code/choose-a-local-llm` on `master` (`a96d10f3`). A new `run38` worktree was not created because this phase's notes were already untracked on that checkout. Deviation from the checklist's worktree step.
- Disk preflight (`tools/preflight.sh --disk-only`) exit 0. HF hub resolves to `/mnt/models/huggingface/hub`. At start: 136 GiB free on `/mnt/models`, about 13 GiB MemAvailable, swap already 2.1 GiB.
- Evidence root: `/mnt/models/bench38-20261206/`.

## Known-good IQ3_S restore (preserved before taking 8888)

The live server was not the systemd unit (`strata-qwen4.service` was inactive). It was controller pid 1433386 with config `/mnt/models/bench37-recovery-20261206-095546-uXnb/512k-sweep-restore2-XHEc/config.json` (IQ3_S, `--kv int8`, `--max-context 262144`, `--expert-cache 3072`, `--resident-budget-gib 6`, `--ram-keep-gib 8`, `STRATA_RESIDENT_HEADROOM_GIB=8`). Copies: `iq3s-restore-config.json`, `iq3s-restore-unit.txt` in the evidence root. Stopped that controller and its v6 watchdog before the Q4 launch.

## Weights

Unsloth `UD-Q4_K_M` at `85a51187d937d87d799be9a10fa30732ee31432c`.

| file | bytes | sha256 |
|---|---:|---|
| shard 1 | 23664328800 | `e726deb276e49404c7f4c9f9b095755f658504fc7a2debd81c23f50be45f7d76` |
| shard 2 | 11520258240 | `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` |

Shard 2 is the same inode as IQ3_S shard 2 (cache reuse). Trunk, `--compat-bf16` pack, and `--no-base` profile: `derived/` under the evidence root (1021 trunk tensors, pack arena 0.75 GiB, profile 10240 pairs).

## Selected serve (left running)

Cell `/mnt/models/bench38-20261206/fp16-147456-cache3200`. User units `strata-qwen4` and `strata-qwen4-guard` (watchdog v6). Model id `qwen4-35b-a3b-ud-q4km-fp16`.

Flags: `--kv fp16 --max-context 147456 --expert-cache 3200 --prefill 2048 --ple-io direct --resident-experts --prompt-cache 1 --no-prefill-borrow --conversation-cache-mib 0`, no `--ram-keep-gib`, no SSD expert streaming. Env: `STRATA_RESIDENT_PIN=1`, `STRATA_RESIDENT_HEADROOM_GIB=2`, `STRATA_NO_ARENA_THP=1`, RTX UUID `GPU-78e9ed4f-7011-e4ea-2c45-c214964efcda`.

Actual: expert cache **3744 slots / 6.86 GiB**; pinned host complement **11.91 GiB** (page-locked); load-time free VRAM **1274 MiB**. Sweep minimum sampled free VRAM **1209 MiB**. Per-request expert file blob reads stayed 0 after the initial fill (7366.8 MB file bytes are the startup copy). The boot log still prints an `--mmap-experts` banner before the resident-RAM lines; requests did not fall back to file experts.

Earlier try `--expert-cache 1600` (actual 1872 slots / 3.43 GiB, 4780 MiB free) was stopped without a scored row. No CUDA OOM.

Host during the selected cell: MemAvailable minimum about **7434 MiB** (floor is 2048 MiB / 10 s; watchdog did not stop). SwapTotal in use started at 3538 MiB and ended at 3103 MiB. `pswpin` rose by about 98k pages. Engine `VmSwap` stayed 0 in the pressure samples. No OOM, Xid, or ENOSPC.

## Phase 2

Partial v1.1 blind (`qwen4-35b-a3b-ud-q4km-fp16-high-issue-13` at `9320919c`, base `2652ed6c`) was removed: worktree, branch, and `mendel-runs`/`mendel-pi-config` blind artifacts. No leftover karma/pi processes. Bases confirmed: blind `5bc3d921`, guided `470429fc`. `strata-qwen4` and `strata-qwen4-guard` stayed active; `/health` ok on 8888 for `qwen4-35b-a3b-ud-q4km-fp16`.

`evalplus-full` was not re-run. HumanEval 164/164, codegen wall **0:40:21**, then evaluate finished in the same log (`=== done: q4km-fp16 ===`, results date 2026-12-06 23:27). **HumanEval pass@1 0.945. HumanEval+ pass@1 0.896.** No MBPP dataset in this full run (`benchmarks/run-humaneval.sh` is HumanEval only). Evidence: `/mnt/models/bench38-20261206/evalplus-full/q4km-fp16/`.

`mendel-xtend-smoke` left in place. Mendel rows used `run-worker.sh`, `CHOOSE_REPO=/mnt/models/bench38-20261206/scratch-kit` (temporary site id), `MENDEL_RUNS_DIR=/mnt/models/bench38-20261206/mendel-runs`, `MENDEL_PI_CONFIG_DIR=/mnt/models/bench38-20261206/mendel-pi-config`, `MENDEL_CONTEXT_WINDOW=131072`, `MENDEL_SITE_ID=qwen4-35b-a3b-ud-q4km-fp16`, thinking `high`. Generator printed `keep=default` (window is not under 131072). pi 1.8.0. `gh` auth ok. Loop checks ok (blind worst ratio 0.42, guided 0.32, both on tool call). Not scored here.

| row | branch | base | head | commits | wall | worktree |
|---|---|---|---|---:|---:|---|
| blind v1.2 | `qwen4-35b-a3b-ud-q4km-fp16-high-blind-v1.2-issue-13` | `5bc3d921` | `94666d56` | 15 | 1572.547 s (2026-12-07T02:38:16.795Z–03:04:29.342Z) | `/home/irae/code/mendel-bench-qwen4-35b-a3b-ud-q4km-fp16-high` |
| guided v3.1 | `qwen4-35b-a3b-ud-q4km-fp16-high-guided-v3.1-issue-13` | `470429fc` | `a0c9ca42` | 18 | 3877.757 s (2026-12-07T03:10:04.467Z–04:14:42.224Z) | `/home/irae/code/mendel-bench-guided-qwen4-35b-a3b-ud-q4km-fp16-high` |

Run files: `/mnt/models/bench38-20261206/mendel-runs/qwen4-35b-a3b-ud-q4km-fp16-high-blind-*` and `...-guided-*`. Both `end_reason=complete`.

## Trap-A retries (2026-12-07)

Evidence: `/mnt/models/mendel-retries-20261207/`. No scoring. GPU idle at close (2 MiB used, port 8888 free, no llama-server or strata unit).

Run A, Qwen4 UD-IQ3_S Strata int8, blind v1.2, thinking `high`, window 245760. Known-good IQ3_S config restored on `strata-qwen4` (max context 262144, `--kv int8`), then stopped after the row. `end_reason=complete`. Loop worst ratio 0.38 on tool call.

| | |
|---|---|
| branch | `qwen4-35b-a3b-ud-iq3s-strata-int8-high-blind-v1.2-issue-13` |
| base | `5bc3d921` |
| head | `d4ab7576` |
| commits | 19 |
| wall | 1808.848 s (2026-12-07T04:29:00.307Z–04:59:09.155Z) |
| worktree | `/home/irae/code/mendel-bench-qwen4-35b-a3b-ud-iq3s-strata-int8-high` |
| runs | `/mnt/models/mendel-retries-20261207/runs/qwen4-35b-a3b-ud-iq3s-strata-int8-high-blind-*` |

The site row's provider is `strata`, which `gen-pi-models.mjs` does not give an API. The run used a scratch copy at `/mnt/models/mendel-retries-20261207/scratch-kit` with a `strata` router block (openai-completions, port 8888). Owner Pi config and the Mendel checkout were not edited. An earlier empty worktree at the same path was `git worktree move`d to `...-prior-v1`.

Run B, Qwen3.8-27B ISTA-DASLab IQ3_S-mtp via `llama-server` (`--alias qwen3.8-27b-ista-q8`, `q8_0` KV, `-c 65536`, no drafter), guided v3.1, thinking `xhigh`, window 61440 (`keep=8192`). Pi id `qwen3.8-27b-ista-q8` (site row `qwen38-ista-xhigh`). Owner stopped it unfinished at 11:32 local. No third attempt.

| | |
|---|---|
| branch | `qwen3.8-27b-ista-q8-xhigh-guided-v3.1-issue-13` |
| base | `470429fc` |
| head | `c9387dd1` |
| commits | 5 |
| start | 2026-12-07T10:00:26.060Z |
| stopped | 2026-12-07T14:32:26Z |
| end_reason | none (killed; meta never closed) |
| worktree | `/home/irae/code/mendel-bench-guided-qwen3.8-27b-ista-q8-xhigh` |

TASKS.md at stop: done uuid, xtend, urlsafe-base64, rimraf, glob. Open: chalk, tmp, shasum. Last commit 10:35:19 -0300. Uncommitted `mendel-pipeline` edits saved as `qwen3.8-27b-ista-q8-xhigh-guided-uncommitted.patch`. A prior attempt killed by a wait timeout is branch `...-interrupted-timeout` at `0a692e30` (4 commits) with logs under `runs/interrupted-timeout/`.

## Not done

Mendel scoring (coordinator). Guided ISTA retry was stopped unfinished; do not relaunch it.
