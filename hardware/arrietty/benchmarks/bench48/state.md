# Run 48 state

## Coordinator notes (2026-12-10)

- **Approval:** the owner approved this run on 2026-12-10, to rerun the two
  flagged `qwen4-ista-iq3xxs-strata-f16` Mendel attempts in the sandbox.
- **Flagged attempts:**
  - Guided v3.1 at `xhigh` scored 96 on branch
    `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-xhigh-guided-v3.1-issue-13`
    (`691243d9`).
  - Blind v1.2 at `high` scored 90.5 on branch
    `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-blind-v1.2-issue-13`
    (`99c27aec`).
  - Keep both branches.
- **Sandbox:** reset and checked clean at the close of Run 46.

## Runner record

### Start (2026-12-10 20:37 UTC, runner)

- Branch `run48`, worktree `run48-4a4e0483852dc9e2`, HEAD `757ae1a9` at start. Heartbeat: 20 min, bound to this thread (scheduled task `a50a363a`).
- Host: Linux, RTX 5060 Ti 16 GB, 2 MiB used, 0% util, port 8888 closed. Starting numbers (`free -m`): MemAvailable 22674 MiB, swap used 3264 of 8191 MiB (zram). Judge swap by its growth.
- Preflight: no machine file; macOS checks (login items, wired limit, Little Snitch, LM Studio, reboot) not applicable. No sysctl touched. `tools/preflight.sh --disk-only` on run, output, worktree and evidence paths: all ok.
- Engine: Strata control `releases/0.1.77/control/bin/strata`, engine `releases/0.1.77/engine/strata` (sha256 `3add5eaa…ade0`), Strata v0.2.29 per Run 41 and Run 46. Host Pi 1.9.0. Nothing installed, upgraded or built.
- Guard v6: `observe-pressure-v6.py`, SHA-256 `e663927b…c19a` verified. Copy at `runs/run48/tools/` (same file as run43).
- Inputs: trunk `~/.local/share/strata/trunks/qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf` (15,051,128,128 bytes, same size as the Run 41 trunk); pack `~/.local/share/strata/packs/qwen4-35b-a3b-gsq-rco-iq3xxs` (the Run 44 and 46 pack; the Run 41 pack under `/mnt/models/run41` is gone); PLE `…blobs/7acac59c…` (40,960,917,696 bytes, checked); profile `expert-profile-40x256.bin` (81,944 bytes, as Run 41).
- Trunk count: two trunks are present (this ISTA trunk and a 24 GB UD-Q4_K_XL trunk). Nothing is built or switched in this run, so no eviction here. Recorded for the next build.
- Serving profile: the Run 41 `ctx385024` profile (`coding-smokes-v1/ctx385024/config.json`), which is the source of the site row's EvalPlus 0.976/0.915. KV fp16, `--max-context 385024`, `--expert-cache 2725`, `--prefill 2048`, `--ple-io direct`, `--no-prefill-borrow`, `--prompt-cache 1`, `--conversation-cache-mib 0`, one slot. Env: `STRATA_ARENA_PIN_GIB=0`, `STRATA_ARENA_RELEASE=0`, `STRATA_ARENA_RAM_FALLBACK=0`, `STRATA_ARENA_FALLBACK_RESIDENT=0`, `STRATA_ADAPT_FETCH=2`, `STRATA_ROUTE_TAIL_SKIP=0`. Drafting off.
- Deviation (profile): the site row's command text omits `--spec 2 --suffix-draft 0 --lookup-max-t 0`, which the Run 41 profile carries. The Run 41 profile is served because it produced the row's numbers. Verified at start: `drafting off`, `mtp_max 0`, `drafts_offered 0`.
- Start checks (server up on unit `run48-srv-guided-xhigh`): `/health` 200 with `max_context 385024`, `model` = pi id, `loaded true`. `/metrics` and `/v1/models` 401 without the key, 200 with it (`/metrics` 401 also with a wrong key). Engine child env `STRATA_ROUTE_TAIL_SKIP=0`. Engine metrics: `kv fp16`, `expert_slots 3115` (3512 MiB, 3.43 GiB), `arena_mib 11548` (11.28 GiB), `prefill_cap 2048`, `vram_free_mib 464` (above the 300 MiB floor). One discarded warmup: 26 prompt tokens, finish `length` at 16 tokens, `drafts_offered 0`.
- Deviation (auth): the runbook expects `/health` gated by the key. In this build `/health` answers 200 without the key, locally and on the LAN, and even with a wrong key. It returns status JSON only (model id, context, loaded). `/metrics` and `/v1/models` are gated (401). Recorded; not a blocker.
- Startup log line: `expert arena read through the file cache (buffered)`. This is the one-time arena load. `disk_read_mb` stayed at 0.04 after the warmup. Judged against the zero-fallback rule in the run41 review.
- Watcher: `runs/run48/tools/run-watch-run48.sh`, the canonical `benchmarks/run-watch.sh` plus one line (the keyed probe, `RUNWATCH_API_KEY_FILE`). Canonical hash `e40c7677…`. Fork hash in `output/mendel-guided-xhigh/fork-hashes.txt`. Probes queue behind a one-slot server; a failed probe alone does not kill anything. Exit 42 ends the watcher only, and the runner decides.
- Worker: `runs/run48/tools/run-worker-run48.sh`, the canonical `~/code/mendel-benchmark/benchmark/run-worker.sh` with three changes: fixed `BENCH_DIR`, branch suffix `-run48` on every attempt, and the strata `apiKey` written into the run-local `models.json` (the Run 46 pattern). The sandbox reaches the server by LAN (`192.168.1.216`). The key is never in git or a receipt.
- Sandbox clean-home check (block 1): strict SSH OK, home holds dotfiles only, pi 1.9.0, node v26.15.0. Tarball `mendel-guided-v3.1-470429fc.tar.zst` checked against its `.sha256`.
- Pi config: window 380928 from the row, keep default, no `maxTokens` or `reserveTokens`. Generator output confirmed by the worker log.
- Wall: the worker unit has `RuntimeMaxSec=18000` (300 min). The chain unit `run48-chain-guided-xhigh` stops the server and the watcher when the worker unit ends, and writes `output/mendel-guided-xhigh/chain-end.txt`.

### Block 1: mendel-guided-xhigh, closed (2026-12-10 20:42:53Z to 22:03:35Z)

`qwen4-ista-iq3xxs-strata-f16`: pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-f16`, effort `xhigh`, base `470429fc`, tarball `mendel-guided-v3.1-470429fc.tar.zst` (sha256 checked). Branch `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-xhigh-guided-v3.1-issue-13-run48` at `dc3bbc56`, bundle verified, worktree clean in the sandbox.

- End reason `complete`. Wall 81 min. Tool calls 308, failed tool results 11. Assistant messages 245.
- Peak context 282557 of window 380928. Compactions 0. Meta warns that the server context is unverified.
- Nudges: tooling 0, model 1 (21:26:40Z, TASKS unchecked and uncommitted files at a stop).
- Loop verdict `ok` (worst 0.28 on tool calls). TASKS 42 of 42 checked.
- History check: every git command in the session reads the task branch and its base. No `--all`, `reflog`, other branch, or `rev-list` read beyond HEAD.
- Not scored. Evidence: `~/.local/share/choose-a-local-llm/evidence/run48/mendel-guided-xhigh/` (9 allow-listed files, 360 KB, plus bundle and run files).
- Memory: suspend monitor 0 suspends. Guard v6 0 stops. Available RAM stayed above 2 GiB.
- Close: sandbox reset (clean), host key refreshed, strict SSH and clean home checked.

Deviation: none beyond the items above.

## 2026-12-10 22:08 UTC: block 2 start rejected twice (prefill fallback)

Block 2 `mendel-blind-high` (`qwen4-ista-iq3xxs-strata-f16`, pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-f16`) started on the same serving config as block 1, with the blind tarball (`mendel-blind-v1.2-5bc3d921`, sha256 checked). Neither start was used for a run. The engine logged `a 2048-token chunk's prompt buffers need 841 MiB on CUDA0, 1346 MiB free: 1536-token chunks`, and `/metrics` reported `prefill_cap 1536`. The fixed setting is `p2048`, so each start was rejected. Block 1 had `prefill_cap 2048` and no downgrade line.

- Start 1 (22:04 UTC): rejected on the prefill gate. Log kept as `output/mendel-blind-high/engine-start1-rejected-prefill1536.log`.
- Start 2 (22:10 UTC), same config after the GPU was free at 15909 MiB: rejected again, `prefill_cap 1536`. Log kept as `engine-start2-rejected-prefill1536.log`.
- Both servers are stopped. The GPU is free and port 8888 is closed. No worker ran, and the sandbox was not touched (it was reset and clean after block 1).
- Next: retry block 2 at the next heartbeat with the same settings. If the gate fails again, the cause must be found before any score.

Deviation: none to the config. This is a start failure, recorded here.

## 2026-12-10 22:09 UTC: block 2 start accepted on a clean GPU

Start 3, on a GPU with 2 MiB used (port 8888 closed), kept the fixed setting: `prefill_cap 2048`, no downgrade line in the engine log. Engine child `STRATA_ROUTE_TAIL_SKIP=0`. Auth: `/v1/models` 401 without the key, 200 with it, 401 on LAN without it. Discarded warmup answered. `vram_free_mib 464`. The two earlier rejections came from leftover GPU memory, not from the config.

Units: server `run48-srv-blind-high-r3`, guard v6 beside it, watcher `run48-watch-blind-high`, suspend monitor `run48-suspend-blind-high`, worker `run48-worker-blind-high` (300-minute cap), chain `run48-chain-blind-high`. Tarball `mendel-blind-v1.2-5bc3d921` (sha256 checked). Pi window 380928.

## 2026-12-10 23:00 UTC: block 2 closed, Run 48 closed

Block 2 `mendel-blind-high` for `qwen4-ista-iq3xxs-strata-f16` ended `complete` at 22:43:47Z, from 22:09:43Z. Branch `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-blind-v1.2-issue-13-run48` at `8b7469af`, bundle verified, 24 of 24 TASKS checked. Tool calls 199 (13 failed), peak context 163445, nudges 0 tool and 0 model, compactions 0, loop `ok` (worst 0.38). Not scored. Evidence: `~/.local/share/choose-a-local-llm/evidence/run48/mendel-blind-high/` (archived 10 files, 208 KB, plus bundle and run files, 300 KB total). The uncommitted patch (1131 bytes) is archived.

Close steps: sandbox reset with the coordinator's command, host key refreshed, strict SSH and clean home checked (dotfiles only). Server stopped, GPU at 15909 MiB free, port 8888 closed. No Run 48 unit or process remains. API key files deleted in both attempt folders. Scratch test folder removed. Heartbeat disabled at close.

Run 48 close summary:
- Block 1 `mendel-guided-xhigh`: complete, unscored.
- Block 2 `mendel-blind-high`: complete, unscored. Two starts were rejected on the prefill gate (1536 fallback) on a GPU still holding memory. The third start on a clean GPU kept 2048.
- Suspend monitor: 0 suspends in either block. Guard v6: 0 stops.
- Sandbox: reset and clean at close.
