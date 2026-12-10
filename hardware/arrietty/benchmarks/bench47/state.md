# Run 47 state

## Coordinator notes (2026-12-10)

- **Approval:** the owner approved this run after the sandbox was ready
  (pi and zstd in the image).
- **Scope:** Basalt Mendel blind at `xhigh`, then at `high`. The task runs
  in the sandbox, and only Basalt runs on this host.
- **Sandbox state:** the coordinator reset the sandbox before launch
  (2026-12-10 ~09:55 -03). Afterwards the home directory held only
  dotfiles. The sandbox has Pi 1.9.0 and zstd 1.5.7, and no global git
  identity.
- **First attempt:** do not reset the sandbox or delete anything from it.
  The coordinator verifies the evidence, resets, and then clears the
  runner to reset on its own.

## Runner record

### Preflight and Linux host record

The coordinator directed the Linux runner to record the missing machine file and the `apps`, macOS `login-items`, `wired-limit` and `memory` preflight lines as not applicable or replaced by Linux checks. I did not create a machine file, run `mac-services.sh` or change sysctls. The actual-path disk preflight passed. Before serving, Linux reported MemAvailable 25,362,812 kB, SwapTotal 8,388,604 kB, SwapFree 5,256,492 kB, 15,909 MiB free VRAM, no GPU compute process and port 8888 free. Host Pi is 1.8.0 (left unchanged); sandbox Pi is 1.9.0, Node v26.15.0, pnpm 11.11.0 and zstd 1.5.7. Sandbox authorized `/v1/models` returned the expected model; the request without a key returned HTTP 401. Its home initially contained only dotfiles. The blind tarball matched its SHA-256.

The first worker launch stopped before creating a checkout because Run 45 already owned the default return branch. The coordinator authorized `-run47` on the return branch only. Run 45 refs `4f20a2e4` and `fb4c83ae` remain unchanged. The retry used the same xhigh task and was not counted as another measured attempt.

### simulator(mendel-blind) qwen-4-35b-a3b basalt-nvfp4/int8/xhigh ctx 479232 — complete

Basalt 0.7.2, pack `Qwen4-35B-A3B-NVFP4.basalt` revision `4fb875b2d5464e9e0db9071a43d78f9786720b03`, alias `qwen4-35b-a3b-basalt-nvfp4-df2`; allocation 483,328, `--drafter dflash2 --spec 6 --kv int8 --max-running 1 --ple-io direct`, shipped defaults otherwise. Server listener changed only to `0.0.0.0:8888` with a fresh private API key. Pi window 479,232, xhigh map from the read-only Run 45 config template, default compaction keep, no `maxTokens` or `reserveTokens`. Blind v1.2 tarball base `5bc3d921`, tarball SHA-256 `261fa27964eb2b1c52ad873c9299e8c8d266caa4875b09eeeb8e1b11124090e6`. Issue snapshot SHA-256 `8602222af2288ee58dcbef331cf27edc8bacf2ef84b509a71fed4926f8d0f914`; prompt SHA-256 `479e09ab312d300946ea63162954240f4eb5c88a1279ecfe0e1651a3a67e983f`. Run started 2026-12-10 13:19:25Z and ended 13:46:07Z.

| Metric | Result |
|---|---:|
| Worker exit / end reason | 0 / complete |
| Tasks | 8/8 top-level; all 26 checkboxes complete |
| Tool calls / failed calls | 218 / 12 (10 bash, 2 edit) |
| Assistant messages | 173 |
| Peak context | 191,438 / 479,232 |
| Model / tooling nudges | 0 / 0 |
| Commits from base | 18 |
| Compactions / retries / respawns | 0 / 0 / 0 |
| Output-limit hits / reissue messages | 0 / 0 |
| Loop check | ok; worst ratio 0.40, tool-call shape |
| Full unit suite | exit 0 at checkpoints 5, 10, 15 and 18 |

Returned branch `qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-run47` points to `39a64abce3284445d91643aa0276c88cc3e8a1c2`, matching sandbox `master`. The Mendel working tree is clean. The worker and private run-scratch copy retained the sandbox checkout and harness after collection; do not reset or delete anything there before coordinator verification. The worker reported no result score; coordinator scoring remains pending.

Guard v6 SHA-256 is `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`. It stayed active beside Basalt. Across the guarded server interval, MemAvailable minimum was 2,431 MiB and free VRAM minimum was 773 MiB; host swap use peaked at 3,306 MiB (about 247 MiB above the recorded start); no guard stop occurred. The Basalt start log reported 0.0 GiB experts on SSD, and scored request logs reported `pcie=0.0%`. One scoped watcher ran and was stopped at block close. The server-context probe in the worker metadata could not verify Basalt's loaded context because its API has neither `/props` nor `/api/v0/models`; server startup logged context 483,328 and the private Pi config carried window 479,232. This is the worker's recorded warning.

Evidence remains under `$HOME/.cache/choose-a-local-llm/runs/run47/output/basalt-mendel-blind-xhigh/runs/`, including the raw session, event stream, runner log, `TASKS.md`, meta, worker record and verified attempt bundle. The sandbox checkout and harness remain under `~/mendel-bench/`. The server and guard remain active while waiting. Do not start high until the coordinator verifies, resets the sandbox and sends the handover.

### simulator(mendel-blind) qwen-4-35b-a3b basalt-nvfp4/int8/high ctx 479232 — complete

Started after the coordinator's xhigh verification, reset and handover. Same Basalt 0.7.2 serving as xhigh: pack `Qwen4-35B-A3B-NVFP4.basalt` revision `4fb875b2…`, alias `qwen4-35b-a3b-basalt-nvfp4-df2`, allocation 483,328, `--drafter dflash2 --spec 6 --kv int8 --max-running 1 --ple-io direct`, listener `0.0.0.0:8888` with a fresh private key. Pi window 479,232, `high` mapping from the Run 45 template, default compaction keep, no `maxTokens` or `reserveTokens`. Blind v1.2 tarball base `5bc3d921`, SHA-256 `261fa279…`. Run window 2026-12-10 14:57:17Z to 15:32:43Z (worker record ends 15:32:58Z).

Run-local worker copy changes, applied from kit commit `65143d58` only: the sandbox creates branch `issue-13` at the base before Pi starts, collection uses the sandbox `issue-13` tip, and the return branch keeps the `-run47` suffix. The cleanup message was reworded to say the sandbox is retained; cleanup removes nothing.

Before start: the return branch name was free on the host; the xhigh branch `39a64abc` was untouched; `master` in the sandbox was `5bc3d921` and the sandbox home held only dotfiles. Checks passed: Basalt health, model id and warmup; sandbox authorized `/v1/models` returned 200 and the request without a key returned 401; Guard v6 active beside the server; one scoped watcher; 0.0 GiB experts on SSD.

| Metric | Result |
|---|---:|
| Worker exit / end reason | 0 / complete |
| Tasks | 8/8 top-level; all 22 checkboxes (18 task items, 4 checkpoints) |
| Tool calls / failed calls | 246 / 9 (7 bash, 2 edit) |
| Assistant messages | 203 |
| Peak context | 175,407 / 479,232 |
| Model / tooling nudges | 0 / 0 |
| Commits from base | 18 |
| Compactions / retries / respawns | 0 / 0 / 0 |
| Output-limit hits / reissue messages | 0 / 0 |
| Loop check | ok; worst ratio 0.38, thinking |
| Output tokens / wall | 117,450 / 35.4 min (3,314 tok/min) |
| Test checkpoints | green at 5, 10, 15 and 18 commits (18/18 projects) per TASKS.md |

The server logged 7 responses that ended at the length limit while thinking. The worker recorded no nudge, retry or respawn for them. Server sampled requests show `pcie=0.0%`, and the start log shows 0.0 GiB experts on SSD.

Returned branch `qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run47` points to `d4997d340b1771adbd79748f3c21d2d94dd4883c` (sandbox branch `issue-13`). The bundle verifies, lists that head, and its base `5bc3d921` is an ancestor of the branch. The sandbox `master` stayed `5bc3d921`. The sandbox tree was clean; no uncommitted patch exists. The host repo's `master` is at `57242086`, which this run did not write to.

Guard v6 stayed active through the run. Across the run its MemAvailable minimum was 2,516 MiB and its free VRAM minimum was 773 MiB; host swap moved from 3,290.8 MiB to a peak of 3,364.5 MiB (about 74 MiB growth). The guard recorded no stop. The watcher logged no exit 42.

Evidence (`$HOME/.cache/choose-a-local-llm/runs/run47/output/basalt-mendel-blind-high/runs/`): the raw worker session copy (SHA-256 `0b423d1d…`); the runner-exported session `qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-session.jsonl` (SHA-256 `6e1f4e3d…`), which is the same 454 lines with home paths redacted (`/home/node/` to `~/`); events (`01509ea5…`, 34 MB, kept in run scratch); `TASKS.md` (`1d765328…`, same hash as the sandbox file); meta (`aa558c8e…`, the sandbox copy differs only by the `pi_version` key the wrapper adds); worker JSON; runner log (`43ab56a0…`); loop check; install log; plan before and after; bundle (`7294f62a…`); the sandbox git metadata archive (`qwen4-…-sandbox-git.tar.gz`, SHA-256 `88f168fc…`, 961 reachable commits, refs `master` and `issue-13`, 39 reflog entries); and the sandbox test archive (`…-sandbox-tests.tar.gz`, SHA-256 `84f1548a…`, 70 TAP reports with 0 `not ok` lines, plus the example coverage directory). Pi: sandbox 1.9.0; host 1.8.0, unchanged.

The high sandbox was retained for coordinator verification. Nothing was scored by the runner.

### Close (2026-12-10)

- Coordinator-authorized sandbox reset ran after the high receipt and archive checks. The reset replaced the container; the sandbox home then held only `.bash_logout`, `.bashrc` and `.profile`, with Pi 1.9.0, Node v26.15.0, pnpm 11.11.0 and zstd 1.5.7.
- Host key refresh: the new `ssh-ed25519` key was read from the host with `docker exec mendel-sandbox ssh-keygen -y`, the `[sheeta]:2204` entry was replaced, and strict SSH (`StrictHostKeyChecking=yes`) to `node@sheeta:2204` succeeded.
- Released: the high and xhigh server and guard units, the high watcher and worker units are inactive, and port 8888 is free. GPU shows 15,909 MiB free and no compute process.
- Removed both run-local API key files (`basalt-mendel-blind-xhigh/api-key` and `basalt-mendel-blind-high/api-key`).
- The high heartbeat (`Run 47 high heartbeat`) is disabled.
- Run 47 is closed. Scoring belongs to the coordinator.
