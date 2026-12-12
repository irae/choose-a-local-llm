# Run 49 state

## Coordinator notes (2026-12-11)

- **Approval:** the owner approved this run on 2026-12-11 (about 01:30
  -03): Mendel blind on four Qwen4 configs, one attempt each, then repeat
  rounds through the night to measure score variance. The owner may
  average the attempts or keep the best per config later.
- **Configs:** `qwen4-basalt-nvfp4-df2-s6-high` and
  `qwen4-ista-iq3xxs-strata-int8-df2-s4` (the two serving configs),
  `qwen4-ud-q4xl-strata-int8-mtp5` (best Unsloth Q4 on Strata: blind 92.5
  `xhigh`, against UD-Q4_K_M f16 at 77.5), and
  `qwen4-ud-iq3s-q8-moecache8g` (fastest llama.cpp curve: 69.3 tok/s at
  4K to 24.5 at 260K, against the UD-Q4_K_XL MTP K2 curve at 39.4 to
  35.8 limited to 81,920).
- **Sandbox:** reset and clean at the close of Run 48; check a clean home
  before the first attempt.
- **Host at planning:** GPU idle (2 MiB used), port 8888 free.

## Runner record

### RUN 49 CLOSED (2026-12-12, 02:40 -03)

- Last attempt closed: `ista-df2` high a2, `done` at 05:33:22Z, loop ok (0.42), no nudges, no compactions, no RAM kills. Branch `…-high-a2` at `c830118c`, bundle ok, session `thinkingLevel: high`. 209 tool calls, 8 failed, peak 177,511 of 655,360. Archived to `~/.local/share/choose-a-local-llm/evidence/run49/ista-df2-high-a2` (220 KB). Key cleared, Strata stopped, sandbox reset, strict SSH OK.
- Phase 2 is complete. Each config and effort now has three valid attempts in the coordinator's ledger. Basalt high was skipped (already three, owner list). Phase 2 attempts run: basalt xhigh a2, llama high a3, llama xhigh a3, q4xl high a2 (try2), ista high a2.
- Incidents this stretch: (1) q4xl high a2 try1: systemd-oomd killed the Strata server at 01:33 (host memory pressure during a 66k-token prompt). Failed try kept in `q4xl-mtp5-high-a2/try1/`; sandbox reset before the retry. (2) Basalt xhigh a1: host RAM kill during a `tap` test run, recorded above. (3) Two stuck `journalctl` mirror units needed a second stop; checked before each start.
- Close steps done: all Run 49 units stopped (none running, 0 failed). Heartbeat `scheduled-task:5f3b10b4-73a5-406e-8d33-ab1aa0b62b69` disabled. Wake webhook `scheduled-task:787d132d-db8a-42a8-bca3-89eb39927cc4` disabled. `runs/run49/wake-url` deleted. GPU 2 MiB, port 8888 closed. No `api-key` file left under `runs/run49/output`. `apiKey` is `<removed>` in every closed `pi-agent` config.
- Scores: none added by the runner. Every counted attempt is `pending` until the coordinator scores it.
- Final table: `results.md`.

### q4xl-mtp5 high a2 close (2026-12-12, 02:01 -03, try2) and ista-df2 high a2 start

- try2 worker ended `done` at 04:59:59Z (exit 0). Wall about 23 min. Loop ok (0.28). No nudges, no compactions, no RAM kills in try2.
- Verified: bundle ok, branch `-run49-high-a2` at `f178c82b` matches. Session logs `thinkingLevel: high` (174 changes). 208 tool calls, 5 failed, 0 compactions, peak 139,076 of 192,512.
- Archived try2 to `~/.local/share/choose-a-local-llm/evidence/run49/q4xl-mtp5-high-a2` (180 KB). Scan found no key field. Strata stopped, key deleted, `apiKey` set to `<removed>`. Sandbox reset, strict SSH OK, home clean.
- Attempt-level result: the try1 incident above is recorded; the scored attempt is try2.
- ista-df2 high a2 started 02:02 -03. Folder `ista-df2-high-a2`. Strata server from the ista high a1 `serve.sh` with the folder changed, same config, new key. Engine env `STRATA_ROUTE_TAIL_SKIP=0`, prefill 2048. Warmup 200. Memory before start: 24.8 GB available. Pi config from the ista xhigh a1 `models.json` (reasoning true, map, window 655360). Worker suffix `-run49-high-a2`. Units `run49-ista-df2-high-a2`, `run49-worker-ista-df2-high-a2`, `run49-watch-ista-high-a2`, `run49-wake-ista-high-a2`, `run49-serverlog-ista-high-a2`, `run49-events-mirror-ista-high-a2`.
- This is the last phase 2 attempt.

### q4xl-mtp5 high a2 FAILED try1 (2026-12-12, 01:35 -03): server killed by systemd-oomd; retry try2 started

- Incident: the Strata server (unit `run49-q4xl-mtp5-high-a2`) was killed at 01:33 with `oom-kill`. `systemd-oomd` killed 86 processes in the unit. Its memory peak was 23.3 GB. It was reading a 66,160-token prompt at the time. The guard saw `free 1356 MB` at 01:33:23. Before the kill, host MemAvailable was about 7.6 GB. The other host processes were the operator's Pi and T3 sessions (about 160 MB, 140 MB and 670 MB). I did not stop them.
- Sandbox Pi run kept going with `ECONNREFUSED` (tool errors). It was not finished, so it is not a finished Pi session. I stopped the failed try's units, copied its evidence to the host (events 33 MB, meta, runner log, session jsonl 980 KB, all byte-matched), then reset the sandbox.
- Kept in `q4xl-mtp5-high-a2/try1/`: `sandbox-out/` (meta, runner log and session, gzipped; the raw events file was dropped), host logs and the pi config (key set to `<removed>`). The raw events dump, 33 MB, is not kept, per evidence-retention.
- try2 started 01:43 -03. Same server script and config, new key, same worker suffix `-run49-high-a2` (no branch exists yet). Memory before start: 22.9 GB available. At try2 start: 7.1 GB available, the engine RSS 23.6 GB (14.5 GB shared). I am watching MemAvailable each wakeup.
- Units: `run49-q4xl-mtp5-high-a2-try2`, `run49-worker-q4xl-mtp5-high-a2-try2`, `run49-watch-q4xl-high-a2-try2`, `run49-wake-q4xl-high-a2-try2`, `run49-serverlog-q4xl-high-a2-try2`, `run49-events-mirror-q4xl-high-a2-try2`.
- Memory backoff rule: the only host consumer that is ours is the engine. No competing run process. Watch PSI and MemAvailable; if the server dies again, record try3 as the same retry rule.

### llama-iq3s xhigh a3 close (2026-12-12, 01:10 -03): llama config complete; q4xl-mtp5 high a2 start

- Worker ended `done` at 04:04:51Z (exit 0). Wall about 86 min. Loop ok (0.35). One compaction (the first in this run). No nudges.
- Verified: bundle ok, branch `-run49-xhigh-a3` at `2bda18a8` matches. Session logs `thinkingLevel: xhigh` (219 changes). 257 tool calls, 4 failed, 1 compaction, peak 229,635 of 245,760.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-xhigh-a3` (308 KB). Scan found no key field.
- Keys: both llama `api-key` files deleted (high a3 and xhigh a3). `apiKey` set to `<removed>` in the xhigh a3 `pi-agent`. The llama server (`run49-llama-iq3s-high-a3`) stopped. GPU 2 MiB, port 8888 closed. Sandbox reset, strict SSH OK.
- llama-iq3s has three valid attempts in each effort: high a1, a2, a3 and xhigh a1, a2-redo, a3.
- q4xl-mtp5 high a2 started 01:10 -03. Folder `q4xl-mtp5-high-a2`. Strata server (fresh, same config as q4xl high a1, `--spec-min-p 0.5` in args). Engine env `STRATA_ROUTE_TAIL_SKIP=0`, prefill 2048. Warmup 200. Pi config from the q4xl xhigh a1 `models.json` (reasoning true, map, window 192512). First session logs `thinkingLevel: high` (27 changes). Worker suffix `-run49-high-a2`. Units `run49-q4xl-mtp5-high-a2`, `run49-worker-q4xl-mtp5-high-a2`, `run49-watch-q4xl-high-a2`, `run49-wake-q4xl-high-a2`, `run49-serverlog-q4xl-high-a2`, `run49-events-mirror-q4xl-high-a2`.

### llama-iq3s high a3 close (2026-12-11, 23:40 -03) and llama-iq3s xhigh a3 start

- Worker ended `done` at 02:36:48Z (2026-12-12 UTC). Wall 44 min 36 s. Loop ok (0.42). One model nudge at 02:34:48Z (stop with TASKS.md unchecked; the runner sent the continue message, the model finished). No tooling nudges, no RAM errors.
- Verified: bundle ok, branch `-run49-high-a3` at `40f1c589` matches. Session logs `thinkingLevel: high` (179 changes). 206 tool calls, 5 failed, 0 compactions, peak 140,929 of 245,760.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-high-a3` (208 KB). Scan found no key field. The `apiKey` in `pi-agent` is `<removed>`. Sandbox reset, strict SSH OK, home clean.
- Deviation, units: the mirror, watcher and log units did not stop on the first `systemctl stop`. A second stop worked. All run49 units are checked again before each start.
- Server: the llama-server stays up (same config). Its key file is the high a3 `api-key`, and a copy is in the xhigh a3 folder. Both are deleted when xhigh a3 closes, and the server then stops.
- llama-iq3s xhigh a3 started 23:40 -03. Folder `llama-iq3s-xhigh-a3`. Worker suffix `-run49-xhigh-a3`. Pi config from the llama xhigh a1 `models.json` (reasoning true, map, window 245760). First session logs `thinkingLevel: xhigh` (32 changes). Units `run49-worker-llama-iq3s-xhigh-a3`, `run49-watch-llama-xhigh-a3`, `run49-wake-llama-xhigh-a3`, `run49-serverlog-llama-xhigh-a3`, `run49-events-mirror-llama-xhigh-a3`.

### basalt xhigh a2 close (2026-12-11, 22:50 -03) and llama-iq3s high a3 start

- Worker ended `done` at 01:48:39Z (2026-12-12 UTC). Wall about 17 min. Loop ok (0.38). Tooling nudges 0, model nudges 0, no RAM errors.
- Verified: bundle ok, branch `-run49-xhigh-a2` at `4bf3b10a` matches. Session logs `thinkingLevel: xhigh` (159 changes). 194 tool calls, 8 failed, 0 compactions, peak 123,288 of 479,232.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/basalt-xhigh-a2` (184 KB). Scan found no key field. Basalt stopped, key deleted, `apiKey` set to `<removed>`. Sandbox reset, strict SSH OK, home clean. Two leftover `journalctl` / event mirror units stopped at close.
- llama-iq3s high a3 started 22:50 -03. Folder `llama-iq3s-high-a3`. Server from the high a1 `serve.sh` with the folder changed (the a2 folder has no `serve.sh`, it reused the a1 server). Same llama-server build 13007 and row flags. Warmup 200. Worker suffix `-run49-high-a3`. Pi config from the llama xhigh a1 `models.json` (reasoning true, map, window 245760). First session logs `thinkingLevel: high` (30 changes). Units `run49-llama-iq3s-high-a3`, `run49-worker-llama-iq3s-high-a3`, `run49-watch-llama-high-a3`, `run49-wake-llama-high-a3`, `run49-serverlog-llama-high-a3`, `run49-events-mirror-llama-high-a3`. The server stays up for `llama-iq3s` xhigh a3 next.
- Host RAM at start: 21 GB available, 0.2 GB free, 23.8 GB cache.

### RESUMED for phase 2 (2026-12-11, 22:31 UTC / 19:31 -03, owner order)

- Owner: resume and run phase 2 to three valid attempts per config and effort, then close the run.
- Phase 2 list now: basalt xhigh a2 (running), llama high a3, llama xhigh a3, q4xl high a2, ista high a2. Basalt high is skipped: it already has three valid attempts (95, 94.5, 85.5).
- Heartbeat `scheduled-task:5f3b10b4-73a5-406e-8d33-ab1aa0b62b69` re-enabled. Wake webhook recreated as `scheduled-task:787d132d-db8a-42a8-bca3-89eb39927cc4`, URL in `$RUN_DIR/wake-url` (mode 600), test POST 202. The old webhook task (`f819a36f`) is deleted.
- Pi config rule: each attempt's `models.json` is copied from the a1 config of its config (`reasoning: true`, thinking map) and the key is set by the worker key step. Verified in each first session.
- basalt xhigh a2 started 19:31 -03. Folder `basalt-xhigh-a2`. Server `run49-basalt-xhigh-a2` (key file new). Worker suffix `-run49-xhigh-a2`. First session logs `thinkingLevel: xhigh` (49 changes). Warmup 200.
- Host RAM at start: 3.9 GB available, 0.2 GB free, swap in use. The Basalt guard floor is 1 GB. The earlier RAM kill came from a tap/Mendel test run. Watch at each wakeup.

### PAUSED for owner review after phase 1 (2026-12-11, 18:50 -03)

- Paused for owner review after phase 1 (two valid attempts of every config and effort). Phase 2 is not started. The owner will say when to resume, and may cancel phase 2.
- Heartbeat `scheduled-task:5f3b10b4-73a5-406e-8d33-ab1aa0b62b69` disabled. Wake webhook `scheduled-task:f819a36f-b3a7-49ed-95f7-546390859fb5` disabled.
- `runs/run49/pi-template/` and `runs/run49/wake-url` deleted (after the webhook task was disabled).
- Units: stopped the eight leftover `run49-serverlog-*` (`journalctl -f`) mirrors. No Run 49 unit is running. Reset 9 failed unit records. GPU 2 MiB, port 8888 closed.
- Key check: no `api-key` file remains under `runs/run49/output`. The `apiKey` value is `<removed>` in every closed `pi-agent` config.

### basalt-xhigh a1 close (2026-12-11, 18:46 -03): phase 1 complete, run paused for owner review

- Worker ended `done` at 21:44:55Z (exit 0). Wall 23 min 39 s. Loop ok (0.38). Model nudges 0. Tooling nudges 4, all from the RAM stream errors above.
- Verified: bundle ok, branch `-run49-xhigh-a1` at `48322290` matches. Session logs `thinkingLevel: xhigh` (146 changes). 191 tool calls, 8 failed, 0 compactions, peak 190,823 of 479,232.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/basalt-xhigh-a1` (236 KB). Scan found no key field. Basalt stopped. Key deleted, `apiKey` set to `<removed>`. Sandbox reset, strict SSH OK.
- Phase 1 is now complete for every config and effort: basalt high 2, basalt xhigh 1, ista xhigh 2, ista high 1, q4xl xhigh 2, q4xl high 1, llama xhigh 2 (one redo), llama high 2. Counts are valid attempts only.
- Next: owner review. The owner ordered phase 2 held (see below).

### basalt-xhigh a1 host RAM event (2026-12-11, 18:26 -03)

- 18:25:23 to 18:25:44: a `tap` test run (pid 720231, `wait-for-mendel-socket.sh`) and its five `Mendel Daemon` children took about 3.7 GB host RAM. Basalt answered `RAM critical (0 MiB free)` and its engine was killed by SIGTERM (the Basalt RAM guard). Pi got stream errors on those turns. The engine restarted itself (weights placed again at 18:25:37, GPU 14.8 GB). Pi resumed at 21:26 UTC: 5,467 events in 60 s, `end=stop`.
- The watch unit exited 42 (basalt at 0 MiB, under 1 GB). The wake unit fired on that. Restarted one watcher, `run49-watch-basalt-xhigh-a1b`, and a new wake unit, `run49-wake-basalt-xhigh-a1b`.
- The `tap` run and `Mendel Daemon` processes are not Run 49 units. Not touched. Memory backoff: re-check every 10 minutes (available RAM now 9.7 GB, swap free 3.5 GB).

### llama-iq3s high a2 close (2026-12-11, 18:33 -03) and basalt-xhigh a1 start

- Worker ended `done` at 21:18:17Z (exit 0). Wall 51 min 41 s. Loop ok (0.42). One model nudge at 21:12:45Z (stop with uncommitted typescript changes, 716 output tokens). Pi continued.
- Verified: bundle ok, branch `-run49-high-a2` at `0a371ad0` matches. Session logs `thinkingLevel: high` (176 changes). 214 tool calls, 11 failed, 0 compactions, peak 172,714 of 245,760.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-high-a2` (224 KB). Scan found no key field.
- Keys: llama server stopped (the last llama attempt on this config). Both `llama-iq3s-high-a1/api-key` and `llama-iq3s-high-a2/api-key` deleted. `apiKey` set to `<removed>` in a2 `pi-agent`. Sandbox reset (coordinator command), strict SSH OK.
- basalt-xhigh a1 started 18:33 -03. Folder `basalt-xhigh-a1`. Server from the basalt a2 `serve.sh` with the folder changed. Warmup 200. Worker suffix `-run49-xhigh-a1` (the first try failed on my sed of the suffix, before the server started). Fixed models from `basalt-high-a1` pi config (reasoning true, map, window 479,232). Engine check: session logs `thinkingLevel: xhigh` (44 changes so far). Units `run49-basalt-xhigh-a1`, `run49-worker-basalt-xhigh-a1`, `run49-watch-basalt-xhigh-a1`, `run49-wake-basalt-xhigh-a1`.
- Basalt high a1: the run49 `basalt-high-a1` folder has the key cleaned already (checked in the cleanup entry below).

### Key cleanup (2026-12-11, 17:45 -03, coordinator order)

- Closed attempts: the `apiKey` value in `pi-agent/**/models.json` is now `"<removed>"` in 12 closed attempt folders (basalt high a1 and a2, ista xhigh a1 and a2, ista high a1, q4xl xhigh a1 and a2, q4xl high a1, llama xhigh a1, a2 and a2-redo, llama high a1). The running folder `llama-iq3s-high-a2` is not touched.
- `api-key` files: all closed folders have none. `llama-iq3s-high-a1/api-key` stays until the llama high a2 close. The live server reads that file. The a2 folder has its own copy.
- Evidence archive: 22 files hold 64-hex strings. They are the tarball SHA-256 and pnpm package digests. No file has an `apiKey` or `api-key` field.
- Pause step, not yet done: delete `runs/run49/pi-template/` (its llama `apiKey` is the literal `no-key`, checked) and `runs/run49/wake-url` after the webhook task is disabled.
- From now on, every attempt close also replaces `apiKey` in its `pi-agent/**/models.json` and deletes its `api-key`.

### llama-iq3s high a1 close (2026-12-11, 17:30 -03) and llama-iq3s high a2 start

- Worker ended `done` at 20:25:15Z (exit 0). Wall 50 min 19 s. Loop ok (0.42).
- Verified: bundle ok, branch `-run49-high-a1` at `30e16fab` matches. Session logs `thinkingLevel: high` (190 changes). 237 tool calls, 13 failed, 0 compactions, peak 156,354 of 245,760.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-high-a1` (224 KB). Scan found no key text. Sandbox reset, strict SSH OK.
- Deviation, server kept: the llama-server stays up between high a1 and high a2 (same config, runbook server lore). Its key is the same file. The a2 folder holds a copy of it (mode 600). Both key copies are deleted at the a2 close.
- llama-iq3s high a2 started 17:30 -03. Folder `llama-iq3s-high-a2`. Worker suffix `-run49-high-a2`. Units `run49-worker-llama-iq3s-high-a2`, `run49-watch-llama-high-a2`, `run49-wake-llama-high-a2`, `run49-serverlog-llama-high-a2`, `run49-events-mirror-llama-high-a2`.

### llama-iq3s xhigh a2-redo close (2026-12-11, 16:40 -03) and llama-iq3s high a1 start

- Worker ended `done` at 19:33:10Z (exit 0). Wall 58 min 57 s. Loop ok (0.38).
- Verified: bundle ok, branch `-run49-xhigh-a2-redo` at `e34b6937` matches. Session logs `thinkingLevel: xhigh` (202 changes). 239 tool calls, 4 failed, 0 compactions, peak 195,152 of 245,760.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-xhigh-a2-redo` (268 KB). Scan found no key text. llama-server stopped, key deleted. Sandbox reset, strict SSH OK.
- llama-iq3s high a1 started 16:40 -03. Folder `llama-iq3s-high-a1`. Same llama-server build 13007 and row flags, fresh key. Warmup 200. Pi config from the llama a1 `models.json`. Worker suffix `-run49-high-a1`. Units `run49-llama-iq3s-high-a1`, `run49-worker-llama-iq3s-high-a1`, `run49-watch-llama-high-a1`, `run49-wake-llama-high-a1`.

### q4xl-mtp5 high a1 close (2026-12-11, 15:36 -03) and llama-iq3s xhigh a2-redo start

- Worker ended `done` at 18:31:35Z (exit 0). Wall 31 min 19 s. Loop ok (0.38).
- Verified: bundle ok, branch `-run49-high-a1` at `460ab267` matches. Session logs `thinkingLevel: high` (189 changes). 229 tool calls, 16 failed, 0 compactions, peak 149,420 of 192,512.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/q4xl-mtp5-high-a1`. Scan found no key text. Strata stopped, key deleted. Sandbox reset, strict SSH OK.
- llama-iq3s xhigh a2-redo: folder `llama-iq3s-xhigh-a2-redo`, llama-server build 13007, same row flags, fresh key. Pi config from the llama a1 `models.json` (`reasoning: true`, thinking map, window 245760). Worker suffix `-run49-xhigh-a2-redo`.
- Deviation, script: the first redo server start failed. My path edit doubled the folder suffix (`-redo-redo`). Fixed in `serve.sh`, nothing reached the sandbox. Retry unit `run49-llama-iq3s-xhigh-a2-redo2`, with `run49-worker-llama-iq3s-xhigh-a2-redo2` and its watch, wake, mirror and serverlog units. One sandbox Pi process only.

### ista-df2 high a1 close (2026-12-11, 15:00 -03) and q4xl-mtp5 high a1 start

- Worker ended `done` at 17:57:19Z (exit 0). Wall 26 min 50 s. Loop ok (0.28).
- Verified: bundle ok, branch `-run49-high-a1` at `507721ed`. Session logs `thinkingLevel: high` (174 changes). 220 tool calls, 11 failed, 0 compactions, peak 183,028 of 655,360.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/ista-df2-high-a1` (228 KB). Scan found no key text. Strata stopped, key deleted. Sandbox reset, strict SSH OK.
- q4xl-mtp5 high a1 started 15:00 -03. Folder `q4xl-mtp5-high-a1`. Config from the q4xl a2 `config.json` (log path fixed, `--spec-min-p 0.5`). `serve.sh` from q4xl a2 with the new folder. Warmup 200. `STRATA_ROUTE_TAIL_SKIP=0` in the engine child. Worker copy with `MENDEL_FIXED_MODELS` from q4xl xhigh a1 `models.json`. Units `run49-q4xl-mtp5-high-a1`, `run49-worker-q4xl-mtp5-high-a1`, `run49-watch-q4xl-mtp5-high-a1`, `run49-wake-q4xl-mtp5-high-a1`.

### basalt-high a2 close (2026-12-11, 14:31 -03) and ista-df2 high a1 start

- Worker ended `done` at 17:26:13Z (exit 0). Wall 23 min 11 s. Loop ok (0.38).
- Verified: bundle ok, branch `-run49-a2` at `8de0ab69` matches. Session logs `thinkingLevel: high` (141 changes). 187 tool calls, 9 failed, 0 compactions, peak 147,201 of 479,232.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/basalt-high-a2`. Scan found no key text. Basalt stopped, key deleted. Sandbox reset, strict SSH OK.
- ista-df2 high a1 started 14:31 -03. Fresh Strata server (same config, same `serve.sh` shape, new key). Engine env `STRATA_ROUTE_TAIL_SKIP=0`, prefill 2048, warmup 200. Worker copy uses the ista xhigh a1 `models.json` (`reasoning: true`, thinking map). First session logs `thinkingLevel: high`. Branch suffix `-run49-high-a1`. Units `run49-ista-df2-high-a1`, `run49-worker-ista-df2-high-a1`, `run49-watch-ista-df2-high-a1`, `run49-wake-ista-df2-high-a1`.

### Owner message (14:30 -03): ista xhigh a2 done, high next

- `ista-df2` xhigh a2 is done (closed at 14:01). The owner asked to finish it first, so this is recorded.
- The owner asked for `ista-df2` high a1 on the same server, with no restart. The GPU holds one server. The ista server is stopped and Basalt high a2 is running (`run49-basalt-high-a2`). So ista high a1 starts a fresh Strata server with the same config and pi config, after basalt a2 ends.
- `ista-df2-high-a1` folder is prepared: `config.json` (copied from xhigh a2, engine log path fixed), `serve.sh`, and `run-worker.sh` (suffix `-run49-high-a1`, effort `high`). Its api key is created at start.
- Basalt high a2 is on phase 2 of the order. It is already running and it finishes normally.
- First-event check for high: the session must log `thinkingLevel: high`.

### Order change (owner, 14:01 -03, commit e8dc94d6)

- The rounds are replaced. Target: three valid scored blind v1.2 attempts per config and effort, then stop. Phase 1 next: ista high a1, q4xl high a1, llama xhigh a2-redo, llama high a1, llama high a2, basalt xhigh a1. Phase 2: basalt xhigh a2, basalt high a2, llama high a3, llama xhigh a3, q4xl high a2, ista high a2. Basalt high a2 is running now (it is on phase 2; it finishes first).
- Effort folders: `<block>-<effort>-a<N>`. For `high`, the same server and the same pi config as `xhigh`; only the worker effort changes.

### ista-df2-xhigh a2 close (2026-12-11, 14:01 -03) and basalt-high a2 start

- Worker ended `done` at 17:00:04Z (exit 0). Wall 28 min 16 s. Loop ok (0.37).
- Verified: bundle ok, branch `-run49-a2` at `8a250748` matches. Session logs `thinkingLevel: xhigh` (138 changes). 179 tool calls, 7 failed, 0 compactions, peak 157,400 of 655,360.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/ista-df2-xhigh-a2`. Scan found no key text. Strata stopped, key deleted. Sandbox reset, strict SSH OK.
- basalt-high a2 started 13:58 -03. Basalt `serve.sh` copied from a1 with the a2 folder and a new key. Worker copy from ista a2 (`MENDEL_FIXED_MODELS` from basalt a1 `models.json`, `-run49-a2`). Warmup 200. Units `run49-basalt-high-a2`, `run49-worker-basalt-high-a2`, `run49-watch-basalt-high-a2`, `run49-wake-basalt-high-a2`.

### q4xl-mtp5-xhigh a2 close (2026-12-11, 13:28 -03) and ista-df2-xhigh a2 start

- a2 worker ended `done` at 16:26:58Z (exit 0), try2 (try1 failed before Pi started on the owner file). Wall 26 min 39 s. Loop ok (0.38).
- Verified: bundle ok, branch `-run49-a2-try2` at `658f6c42` matches. Session logs `thinkingLevel: xhigh`. 210 tool calls, 12 failed, 0 compactions, peak context 163,399 of 192,512.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/q4xl-mtp5-xhigh-a2`. Scan found no key text. Strata server stopped, key deleted. Sandbox reset, strict SSH OK.
- Deviation, config: the run-worker copy now copies the a1 `models.json` (`MENDEL_FIXED_MODELS`) over the generated one. It aborts unless `reasoning` is true and the thinking map is present. The same a1 source is in `ista-df2-xhigh-a2` and will be in later attempts.
- ista-df2-xhigh a2 first worker aborted on the `-run49-a1` branch check. Retry unit `run49-worker-ista-df2-xhigh-a2b` with `-run49-a2`. First try kept in `ista-df2-xhigh-a2/try1/`.
- Wake: `run49-wake-ista-df2-xhigh-a2b` armed. The first wake unit fired on the failed try, as designed.

### Coordinator fixes (2026-12-11, 13:05 -03)

- Wake: T3 webhook task `scheduled-task:f819a36f-b3a7-49ed-95f7-546390859fb5` bound to this thread. URL in `$RUN_DIR/wake-url` (mode 600). Test POST returned 202. Per-attempt wake unit `run49-wake-<block>-a<N>` runs `$RUN_DIR/wake.sh` (run-local copy of the runbook loop).
- `llama-iq3s-xhigh` a2: VOID for the variance set. Its pi config was generated after 11:26 without `reasoning` and without the thinking map. Its session logged `thinkingLevel: off` in all 192 changes. Its evidence stays in `output/llama-iq3s-xhigh-a2/`. Its server is stopped and its key deleted. Redo queued: `llama-iq3s-xhigh-a2-redo` at the end of round 2, after `basalt-high` a2.
- `qwen4-ud-q4xl-strata-int8-mtp5` a2: NOT voided. Its pi config is identical to a1 apart from the key (checked 13:04: `reasoning: true`, thinking map, window 192512, alias). Its session logs `thinkingLevel: xhigh`. Premise check does not hold for this config. Coordinator decision needed only if it still wants the void. Run continues.
- Deviation, pi config: the run-local worker copy now passes `--target` to a read-only copy of the pre-11:26 owner file (`$RUN_DIR/pi-template/models.json`). `~/.pi/agent` was not written. The copy holds the same `strata` and `llama` entries a1 used. The run-local attempt config is the output of that copy, not the owner file.
- Deviation, branch suffix: the q4xl a2 retry uses `-run49-a2-try2`. The first try (`try1/`, unit `a2`) failed on the sandbox `pi` provider config (no `strata` in the owner file). Its branch at `5bc3d921` (no work) stays.
- Secret note: in one check I printed the llama provider key from the old owner config (in a run-local pi config). It is not in git and not in a receipt. The owner may rotate it.

### Resume (2026-12-11, 09:21 -03)

- Decision: the stop rule passed at 09:00 while the run was stopped. The coordinator resumed the run at 09:30. Rounds continue, so I started `ista-df2-xhigh` a1 at once.
- Heartbeat: scheduled task `scheduled-task:5f3b10b4-73a5-406e-8d33-ab1aa0b62b69` was updated to the new GPU rule. It stays on a 20-minute interval.
- `basalt-high` a1: closed on the host. Archived to `~/.local/share/choose-a-local-llm/evidence/run49/basalt-high-a1` (228 KB, no key text found). Score 94.5 from the coordinator. The sandbox was already clean. No reset was needed before ista a1.
- Measured from the session: 236 tool calls, 5 failed, 0 compactions, peak context 174,459 tokens, wall 23 min 39 s (04:33:44Z to 04:57:23Z). Loop verdict ok (worst ratio 0.45).
- Basalt scratch: the API key file was already gone. The Basalt units are inactive. The GPU was free at 09:20.

### ista-df2-xhigh a1 close (2026-12-11, 10:17 -03)

- Worker ended `done` at 12:57:58Z (exit 0). Wall 34 min 10 s. Loop verdict ok (worst ratio 0.32).
- Verified: bundle okay. Branch `…-run49-a1` at `1ac46b96` matches the worker record.
- Measured: 181 tool calls, 7 failed, 0 compactions, peak context 217,821 tokens. Window 655,360.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/ista-df2-xhigh-a1` (264 KB). Scan found no API key text.
- Sandbox reset with the coordinator command after evidence check. Strict SSH works and the home is clean. Host key refreshed into `~/.ssh/known_hosts`. Sandbox Pi is now 1.9.1.
- Deviation: none beyond the run-worker copy and watcher notes already recorded.
- Ista server stopped. Its key file is deleted.

### q4xl-mtp5-xhigh a1 close (2026-12-11, 10:58 -03)

- Worker ended `done` at 13:39:56Z (exit 0). Wall 26 min 39 s. Loop verdict ok (worst ratio 0.32).
- Verified: bundle ok. Branch at `9f03161f` matches the worker record.
- Measured: 239 tool calls, 8 failed, 0 compactions, peak context 141,309 tokens. Window 192,512.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/q4xl-mtp5-xhigh-a1` (204 KB). Scan found no API key text.
- Strata server stopped. Its key file is deleted. The GPU was free.
- Sandbox reset with the coordinator command. Strict SSH works and the home is clean. Host key refreshed.

### llama-iq3s-xhigh a1 close (2026-12-11, 11:52 -03)

- Worker ended `done` at 14:36:39Z (exit 0). Wall 42 min 57 s. Loop verdict ok (worst ratio 0.37).
- Verified: bundle ok. Branch at `36bbd642` matches the worker record.
- Measured: 210 tool calls, 4 failed, 0 compactions, peak context 167,249 tokens. Window 245,760.
- The server log has 4 `unauthorized` lines. They come from the watcher probe, which sends no key. Deviation noted, no effect on the run.
- Archived to `~/.local/share/choose-a-local-llm/evidence/run49/llama-iq3s-xhigh-a1` (212 KB). Scan found no API key text.
- Server stopped, key file deleted. Sandbox reset with the coordinator command. Strict SSH works and the home is clean.

### llama-iq3s-xhigh a2 (`qwen4-ud-iq3s-q8-moecache8g`, pi id `qwen4-35b-a3b-ud-iq3s-q8`, effort xhigh), started 12:05 -03

- Folder: `$RUN_DIR/output/llama-iq3s-xhigh-a2/`. Same llama-server build 13007, same row flags, fresh key. Guard v6 beside it. Warmup 200, discarded.
- Deviation, server: I restarted the server for a2 instead of keeping a1's up. Its key file belonged to the closed a1 folder.
- Deviation, branch suffix: the first start aborted on the local branch check with `-run49-a1`. The run-local worker copy now uses `-run49-a2` (the only change). The first unit failed with no sandbox work. The retry is unit `run49-worker-llama-iq3s-xhigh-a2b`.
- Units: `run49-llama-iq3s-xhigh-a2`, `run49-worker-llama-iq3s-xhigh-a2b`, `run49-watch-llama-iq3s-xhigh-a2`, `run49-serverlog-llama-a2`, `run49-events-mirror-llama-a2`.

### llama-iq3s-xhigh a1 (`qwen4-ud-iq3s-q8-moecache8g`, pi id `qwen4-35b-a3b-ud-iq3s-q8`, effort xhigh)

- Folder: `$RUN_DIR/output/llama-iq3s-xhigh-a1/`. llama-server build 13007 (`/home/irae/.local/share/mise/installs/llama-cpp/13007/llama-server`). The row flags are unchanged, with `--host 0.0.0.0` and the attempt key file. The GGUF is the cached `UD-IQ3_S` first shard (no download). Unit `run49-llama-iq3s-xhigh-a1`. Guard v6 beside it. The 2 GiB pressure threshold is in force.
- Pi window 245,760. Warmup 200, discarded.
- Units: `run49-worker-llama-iq3s-xhigh-a1`, `run49-watch-llama-iq3s-xhigh-a1`, `run49-serverlog-llama-a1`, `run49-events-mirror-llama-a1`.

### q4xl-mtp5-xhigh a1 (`qwen4-ud-q4xl-strata-int8-mtp5`, pi id `qwen4-35b-a3b-ud-q4xl-strata-mtp5`, effort xhigh)

- Folder: `$RUN_DIR/output/q4xl-mtp5-xhigh-a1/`. Config from the run 45 `cfg/config.json`, with the log path changed and `--spec-min-p 0.5` added to args. The run 45 engine line carried `--spec-min-p 0.5`. Serve path is the control `strata serve --profile`, with `--host 0.0.0.0` and the attempt key. Unit `run49-q4xl-mtp5-xhigh-a1`.
- Env: `STRATA_ROUTE_TAIL_SKIP=0` verified in the engine child (pid 76278). Warmup 200, discarded.
- Pi window 192,512.
- Deviation: the config adds `--spec-min-p 0.5` in args, not in the profile keys. It matches run 45's engine command line.
- Units: `run49-worker-q4xl-mtp5-xhigh-a1`, `run49-watch-q4xl-mtp5-xhigh-a1`, `run49-serverlog-q4xl-a1`, `run49-events-mirror-q4xl-a1`.

### ista-df2-xhigh a1 (`qwen4-ista-iq3xxs-strata-int8-df2-s4`, pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, effort xhigh)

- Folder: `$RUN_DIR/output/ista-df2-xhigh-a1/`.
- Server: Strata 0.1.77 control `strata serve --profile config.json` (engine 0.2.29, from the run46 config). Unit `run49-ista-df2-xhigh-a1`. Guard v6 (sha `e663927b…`) beside it. Host IP 192.168.1.216 and port 8888, with the API key file.
- Config from run46 `config.json` (`--kv int8 --max-context 663552 --expert-cache 2725 --prefill 2048`, DFlash2 `--spec 4 --draft-cap 4 --draft-conf 0.35`). Only the engine log path changed.
- Env: `STRATA_ROUTE_TAIL_SKIP=0` and `STRATA_ADAPT_FETCH=0`. Verified in the engine child environment (pid 16831).
- Pi window 655,360 (site row). Health: unauthenticated request 401. Warmup returned 200 and was discarded.
- Prefill: the engine log shows `prefill 2048`.
- Deviation, run-worker: same run-local copy as basalt a1 (key step added, branch `-run49-a1`).
- Deviation, watcher: the events mirror first used a glob that matched nothing. I restarted it with a wait loop (unit `run49-events-mirror-ista-a1b`). The watcher probe still sends no key. `RUNWATCH_GPU_PROCESS=strata`.
- Units: `run49-worker-ista-df2-xhigh-a1`, `run49-watch-ista-df2-xhigh-a1`, `run49-serverlog-ista-a1`, `run49-events-mirror-ista-a1b`.