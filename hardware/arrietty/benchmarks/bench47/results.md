# Run 47 results

## Basalt Mendel blind — xhigh

**Complete; coordinator scoring pending.** The isolated Mendel worker exited 0 with `end_reason: complete`. All 8 top-level tasks and 26 task checkboxes are complete. The sandbox `master` returned on branch `qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-run47` at `39a64abce3284445d91643aa0276c88cc3e8a1c2`, 18 commits above base `5bc3d921`. The local branch matches the sandbox commit and has a clean tree.

| Metric | Result |
|---|---:|
| Tool calls | 218 |
| Failed tool calls | 12 (10 bash, 2 edit) |
| Assistant messages | 173 |
| Peak context | 191,438 / 479,232 |
| Model nudges / tooling nudges | 0 / 0 |
| Compactions / retries / respawns | 0 / 0 / 0 |
| Output-limit hits / reissue messages | 0 / 0 |
| Loop check | ok; worst ratio 0.40, tool-call shape |
| Full unit suite | exit 0 at 5, 10, 15 and 18 commits |

Basalt 0.7.2 served `Qwen4-35B-A3B-NVFP4.basalt` revision `4fb875b2d5464e9e0db9071a43d78f9786720b03`, DFlash2 spec 6, int8 KV, one slot, direct PLE, allocation 483,328 and alias `qwen4-35b-a3b-basalt-nvfp4-df2`. Pi used xhigh and a 479,232 window. The sandbox used Pi 1.9.0, Node v26.15.0, pnpm 11.11.0 and zstd 1.5.7; host Pi is 1.8.0 and was left unchanged. A fresh API key protected the LAN listener. The sandbox's authenticated `/v1/models` request passed; the request without a key returned 401.

The server log reported 0.0 GiB experts on SSD and scored requests reported `pcie=0.0%`. Guard v6 remained active; its interval minimum was 2,431 MiB MemAvailable and 773 MiB free VRAM; host swap use peaked at 3,306 MiB, about 247 MiB above the recorded start. No guard stop occurred. The worker warned that it could not verify the loaded server context because Basalt exposes neither `/props` nor `/api/v0/models`; startup logged context 483,328. No score is recorded here; scoring belongs to the coordinator.

Evidence: `$HOME/.cache/choose-a-local-llm/runs/run47/output/basalt-mendel-blind-xhigh/runs/` contains the raw session, events, runner log, `TASKS.md`, meta, worker record and attempt bundle. The sandbox checkout and harness remain intact under `~/mendel-bench/` for coordinator verification.

## Basalt Mendel blind — high

**Complete; coordinator scoring pending.** The isolated worker exited 0 with `end_reason: complete`. All 8 top-level tasks and 22 checkboxes are complete. The returned branch `qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run47` points to `d4997d340b1771adbd79748f3c21d2d94dd4883c`, 18 commits above base `5bc3d921`. It was created on the sandbox `issue-13` branch, not on `master`.

| Metric | Result |
|---|---:|
| Tool calls | 246 |
| Failed tool calls | 9 (7 bash, 2 edit) |
| Assistant messages | 203 |
| Peak context | 175,407 / 479,232 |
| Model nudges / tooling nudges | 0 / 0 |
| Compactions / retries / respawns | 0 / 0 / 0 |
| Output-limit hits / reissue messages | 0 / 0 |
| Loop check | ok; worst ratio 0.38, thinking |
| Output tokens / wall | 117,450 / 35.4 min |

Basalt served the same build, pack, alias, allocation and flags as xhigh. Pi used `high` and a 479,232 window. Sandbox Pi was 1.9.0; host Pi remained 1.8.0. Guard v6 stayed active, with a MemAvailable minimum of 2,516 MiB and a free VRAM minimum of 773 MiB. Its recorded stop count is zero. The server logged 7 responses that ended at the length limit while thinking; the worker recorded no nudge, retry or respawn for them.

Evidence: `$HOME/.cache/choose-a-local-llm/runs/run47/output/basalt-mendel-blind-high/runs/`, including the session, events, runner log, `TASKS.md`, meta, worker record, verified bundle, and the sandbox git and test archives. The sandbox checkout and harness are being reset after this receipt, under coordinator direction. No score is recorded here. Run 47 is closed: the sandbox was reset after this receipt, the run's server, guard and watcher are stopped, the API key files are deleted, and the heartbeat is disabled.