# Run 51 state

## Coordinator notes (2026-12-13)

- **Approval:** the owner approved Run 51 on 2026-12-13: Swift
  Qwen4-35B-A3B `Q4_K_XL` on Strata, `xhigh` only, one reading of every
  step of the new-model order, by the book.
- **Disk at planning:** root 40 GB free before the trunk eviction; the two
  old trunks and packs free about 41 GB more.
- **Downloads done by the coordinator:** the `Q4_K_XL/` folder (shard 2 is
  a hardlink of the Unsloth blob) and the small `tokenizer-compat/` files
  of `ukisai/Swift-Qwen4-35B-A3B` for `llama-benchy --tokenizer`.
- **Run-local tool:** `$RUN_DIR/tools/recall.py`, SHA-256 `38ad177f…7545`,
  checked against the Run 42 corpus before launch (calibration ok).
- **GPU and port 8888** free at planning; no other run active.

## Derived values

- `LARGEST=mtp5` (swift-scout-32k: MTP K5, 2,529 MiB free with everything loaded at 32,768).
- `PLACEMENT=3391` (coordinator overrule 2, prior art; the first study-rule pick of 4096 is superseded, see the overrule records).
- `F32=2529`, `F64=2111`, `SLOPE=0.012756` (MiB per token), `WINDOW=188416` at 3391 (swift-common-window-3391: check passed at 188,416; the 73,728 window of the 4096 run is superseded).
- `F32=985`, `F64=567`, `SLOPE=0.012756` (MiB per token), `WINDOW=73728` (swift-common-window: check passed at 73,728).

## Runner record

### Session start (2026-12-13, runner)

- Heartbeat: schedule `scheduled-task:2c3de053-9813-42c2-98fe-40db893dff7a`, 1,200,000 ms, bound to this thread. Webhook wake: `scheduled-task:f760eda8-3ee0-40e2-9a8d-707330f393df`, URL in `$RUN_DIR/wake-url` (mode 600, never in git); one test POST delivered.
- Versions: `llama-benchy 0.4.0`; Strata engine `0.1.77`; `pi 1.8.0` (`/usr/bin/pi`, pacman package); mendel-benchmark `f0bb51a5`; local-llm-eval-tools `204acec`.
- Preflight (Linux host, no machine file): `ok` for hf-cache, models-volume, disk-space (home 83%, models 86%, Strata 83% before eviction), evidence-bloat, gpu-free (no llama-server, no mlx_lm, no LM Studio, no Docker), little-snitch (port 8888 closed), reboot, gh-auth, claude-auth (487 h), llama-benchy. Not applicable on Linux, recorded and not acted on: apps (no machine file), login-items (macOS `mac-services.sh`), wired-limit (sysctl), memory sysctl page-size line.
- Preflight `fix pi-version`: `1.8.0 -> 1.10.0` via `npm install -g`. Not run: `/usr/bin/pi` is a root-owned pacman package and the npm prefix is `/usr`, so the command needs root and would bypass pacman. Owner or coordinator action. No block before Mendel uses pi; Mendel blocks wait for it. Non-blocking; the GPU queue goes on.
- Starting memory: MemAvailable 23,577,156 kB; swap 3,943 MiB used of 8 GiB (SwapFree 4,351,972 kB). Judged by growth.
- GPU at start: RTX 5060 Ti, 2 MiB used, 15,909 MiB free, 0 % util. Port 8888 closed.
- Deviation: none.

### swift-common-window — closed 2026-12-13

- LARGEST = MTP K5 (`mtp-rt`), PLACEMENT = 4096, `--kv int8`, no `--spec` change beyond the MTP config. Driver `run51-window`, wake `run51-wake-window`; cells in `output/swift-common-window/`.
- Math (`math.txt`): F32 = 985 MiB free loaded at `--max-context 32768`; F64 = 567 MiB at 65536. SLOPE = (985 − 567) / 32768 = **0.012756 MiB per token**. WINDOW = 65536 + floor((567 − 450) / 0.012756) = 74,707, rounded down to a multiple of 8,192 = **WINDOW = 73,728**.
- Check at 73,728: recall request (target 69,632, prompt 69,614 tokens), **pass on the first request**, verdict `pass`. Minimum free VRAM during the request 415 MiB (sampled every 2 s, floor 300 met). Swap free 2,726,040 → 2,725,864 kB (no growth). Expert reads during the recall request: 0.0 MB. The one non-zero expert-read line is the warmup request after the load (start-up population, as in placement).
- Host RAM: MemAvailable 9.3 GB before the check, 9.1 GB after (23.6 GB at session start). The server's pinned experts (about 12.7 GiB) account for the drop. Recorded for the coordinator.
- No back-off needed.
- Deviation: none.

### Coordinator overrule 3: DEEP=131072 and MTP climb continues past K4 (2026-12-13)

- **DEEP.** The runbook's list is 65,536, 98,304, 131,072, then 64K steps; DEEP is the largest of them at most WINDOW − 4,096 = 184,320. That is **131,072**. The runner's first reading (65,536) was wrong. The climb's decisions are re-made at depths 4,096, 32,768 and 131,072.
- **MTP K4 stop.** The repeat was not needed. K4 is faster than K3 at 4K (106.11 vs 98.01) and at 32K (109.75 vs 105.68); the deep cell decides the rule, not the stop. The MTP climb continues to K5, then K6 while it wins 2 of 3.
- **Reading of 'faster'.** Overrule 3 reads faster as a higher decode at a depth, with no 5% band. The 5% band applies to 'slower' only (below 0.95 at 2 of 3). Anything else is 'other' (repeat once, then mixed stops the family). The earlier runs used a 5% band for 'faster'; this record states the change.
- **Reuse.** Every 4K and 32K cell already measured is reused (rule 12). Only the 131K cell is added for the no-drafter reference, MTP K2, K3, K4 and DFlash2 K2, K3, at WINDOW 188,416 and PLACEMENT 3391. MTP K5 gets its three cells, K6 too if it wins.
- **Ceiling paused.** `swift-ceiling` rung 196,608 **passed** (recall 1 of 3 on the strict first request, then `--trials 3` passed 2 of 3 with 411 MiB minimum free; swap unchanged; expert reads only in the warmup). The driver had started rung 204,800; that rung was stopped unevaluated and is kept as `r204800/` with no verdict. `paused.txt` marks the pause. The search resumes from its last passing rung if the winner stays MTP K4, or restarts for a new winner from its own L0.
- Driver: `output/swift-drafter-climb/climb2_driver.py` (run `run51-climb4`), summary `summary2.json`, cells in `climb.jsonl`.

**Result of overrule 3** (WINDOW 188,416, PLACEMENT 3391, depths 4K / 32K / 131K; tg tok/s; 4K and 32K are means of the existing reps, 131K is one new cell):

| Candidate | 4K | 32K | 131K | Decision |
|---|--:|--:|--:|---|
| no drafter (ref) | 71.66 | 74.80 | 65.41 | reference |
| MTP K2 | 84.44 | 85.26 | 72.25 | faster |
| MTP K3 | 98.01 | 105.68 | 86.63 | faster |
| MTP K4 | 106.11 | 109.75 | 104.24 | faster (climb continues) |
| MTP K5 | 87.96 | 97.81 | 93.37 | slower; family stops at K4 |
| DFlash2 K2 | 81.50 | 92.57 | 73.70 | faster |
| DFlash2 K3 | 82.01 | 85.00 | 89.27 | faster (climb continues) |
| DFlash2 K4 | 87.77 | 89.44 | 99.43 | faster (climb continues) |
| DFlash2 K5 | 94.62 | 82.93 | 95.29 | mixed after repeat (K5 r2 131K 95.83); family stops at K4 |

- Family bests: MTP K4 (fastest at 4K and 32K); DFlash2 K4 (fastest at 32K and 131K, and 131K within 10% of MTP K4).
- Winner: **MTP K4** (ranked first, fastest at 3 of 3 depths; DFlash2 K4 is 4.6% behind at 131K and 21% behind at 4K, not within 5% at 2 of 3, so no tie rerun). The 10% deep veto at 131K does not drop DFlash2 K4 (95.4% of the top).
- The winner did not change, so `swift-ceiling` resumes from its paused position.
- Derived unchanged: `WINNER=mtp-k4`, `ALIAS=swift-qwen4-35b-a3b-q4xl-strata-mtp4`, drafter 1,082 MiB.
- Notes: the MTP K5 stop was a 131K cell and a 4K/32K cell both below K4. Single 131K cells carry about 10 to 15% noise (K2 and K3 each differ by about 10% from earlier attempts). The owner may re-check K5 later; this block records the rule as applied.

### swift-drafter-climb — closed 2026-12-13 (at PLACEMENT 3391, WINDOW 188,416)

- Driver `run51-climb3` (`output/swift-drafter-climb/climb_driver.py`), summary `summary.json`, cells `climb.jsonl`. Reference: no drafter at WINDOW (`--spec 2`). Depths 4096, 32768, 65536 (DEEP).
- K=1 refused by the engine for both families (native pack needs `--spec >= 2`); both start at K=2 (rule 1 of the runbook, and overrule 2).

| Candidate | 4K tg | 32K tg | 64K tg | Acceptance (4K / 64K) | Decision |
|---|--:|--:|--:|--:|---|
| no drafter (ref) | 71.66 | 74.80 | 73.50 | — | reference |
| MTP K2 | 84.44 | 85.26 | 83.92 | 0.79 / — | faster |
| MTP K3 | 98.01 | 105.68 | 100.97 | — | faster |
| MTP K4 (mean of 2 reps) | 106.11 | 109.75 | 92.95 | 0.76 / 0.64–0.67 | mixed after repeat; family stops |
| DFlash2 K2 | 81.50 | 92.57 | 84.18 | — | faster |
| DFlash2 K3 | 82.01 | 85.00 | 78.19 | — | slower; family stops |

- MTP K4 reps: r1 99.79 / 111.44 / 100.56; r2 112.42 / 108.07 / 85.34 (64K read 15% apart). The K=4 cells are noisy at 64K; the means decide.
- Family bests: MTP K4 (fastest at 4K and 32K); DFlash2 K2 (fastest at 32K and 64K).
- Winner: MTP K4 (ranked first, fastest at 3 of 3 depths, DEEP within 10% of the top). No tie rerun: MTP K4 and DFlash2 K2 differ by more than 5% at 2 of 3 depths.
- Stops: MTP → mixed at K4 (K5 not measured by the rule). DFlash2 → slower at K3.
- Memory: lowest sampled free VRAM 515 MiB for MTP K4 (loaded free 565 MiB), 1,365 MiB for DFlash2 K3 (floor 300 met everywhere).
- Derived: `WINNER=mtp-k4` (MTP K4), `ALIAS=swift-qwen4-35b-a3b-q4xl-strata-mtp4`, drafter 1,082 MiB.
- Deviation: none. The no-drafter reference and the MTP and DFlash2 K=2 results are from this run at the new window; the attempts at PLACEMENT 4096 (WINDOW 73,728) are superseded and kept as evidence.

### swift-common-window at PLACEMENT 3391 — closed 2026-12-13

- Driver `run51-window3391` (`output/swift-common-window-3391/`). LARGEST = MTP K5, `--expert-cache 3391`.
- Math: F32 2,529 MiB at 32,768 (same as the scout's reading), F64 2,111 MiB at 65,536. SLOPE 0.012756 MiB/token. WINDOW = 188,416.
- Check at 188,416: recall pass on the first request (target 184,320). Minimum sampled free 503 MiB (floor 300). Swap free 2,778,768 → 2,779,612 kB (no loss). Non-zero expert-read line: the warmup only (start-up population), as before.
- MemAvailable 7.8 GB before the check, 7.5 GB after (the 3391 cache and the longer context). Recorded for the coordinator.
- No back-off. Deviation: none.

### Close (2026-12-13)

- **swift-mendel-blind-xhigh a1: scored 89/100** (coordinator; scorer Claude Opus 5.5 High, 8/8 libraries). Receipt: `attempt-a1/score-receipt.md`; the scorer's own record matches this attempt (branch tip `f8810bba`, 186 tool calls, 8 failed, peak 131,795, 0 compactions).
- **swift-mendel-guided-xhigh: skipped: blind at least 87** (coordinator).
- **retry-sweep:** nothing pending. No row waited on a human, and no block needed a retry.
- **Evidence archived** (`tools/archive-evidence.sh`, closed and scored attempts only): `~/.local/share/choose-a-local-llm/evidence/run51/swift-blind-xhigh-a1/` (316 KB: receipt, scorer evidence and logs, session as gzip, meta, TASKS, uncommitted patch, runner and worker records, bundle, engine log tail). EvalPlus evidence: `evidence/run51/swift-evalplus-xhigh/` (220 KB).
- **Scratch removed:** the attempt's runs folder (events, session HTML, pi configs), the scoring clone (600 MB), the server folders, and the run's API key and wake URL. The Mendel branch `…-run51-a1` at `f8810bba` stays in `~/code/mendel-benchmark`.
- **Sandbox:** reset after verification; home clean (`.bash_logout .bashrc .profile`). The host key for `[sheeta]:2204` is refreshed from the container.
- **Stopped:** every `run51-*` unit (corpus server included), the GPU and port 8888 are free.
- **Scheduled tasks disabled:** the heartbeat and the webhook. The wake units have ended.
- **Kept:** the Swift trunk (`trunks/Swift-Qwen4-35B-A3B-Q4_K_XL-trunk40.gguf`) and pack (`packs/swift-qwen4-q4-k-xl`), for the coordinator to delete.
- **Derived final values:** PLACEMENT 3391 (overrule 2); WINDOW 188,416 at 3391; WINNER MTP K4 (`swift-qwen4-35b-a3b-q4xl-strata-mtp4`, drafter 1,082 MiB); LIMIT 204,800; PI_WINDOW 200,704; EvalPlus base 0.945, plus 0.896 (deterministic); toolcall smoke pass; Mendel blind a1 89/100.

### swift-mendel-blind-xhigh — attempt a1 ended, unscored (2026-12-13)

- Worker rc 0, end `complete` at 06:39:21Z (06:12:00Z start; 27.3 min of the 300-minute cap). Server stopped; GPU and port 8888 released.
- Identity: MTP K4 at `--max-context 204800` (placement 3391), normal config, Mendel blind v1.2 (base `5bc3d921`), tarball SHA-256 `261fa279…`, `MENDEL_CONTEXT_WINDOW=200704`, pi 1.10.0 (the worker's line), thinking `xhigh`. Harness thinking limit 12,288 of 16,384 with answer room (the pinned config).
- Branch: `swift-qwen4-35b-a3b-q4xl-strata-mtp4-xhigh-blind-v1.2-issue-13-run51-a1` at `f8810bba` in `~/code/mendel-benchmark` (bundle verified, imported back from the sandbox).
- Evidence on the host (not archived yet: the evidence rules archive closed, scored attempts only): `output/swift-mendel-blind-xhigh/attempt-a1/runs/` (bundle, session JSONL, events JSONL, TASKS, meta, worker record, runner log, loop check, uncommitted patch).
- Counts (`benchmark/count-tool-calls.mjs`): tool calls **186**, assistant messages 144, failed tool results 8 (of 186), **peak context 131,795** (window 200,704), compactions **0**, splits 0. Model nudges 1, tooling nudges 0, repetition loop ok (worst ratio 0.48 on tool call), wall-clock and turn timeouts none, respawns 0.
- TASKS: 26 checked, 0 unchecked at the end.
- Warning from the worker (recorded): the server exposes no `/props`, so the 200,704 window is unverified from the server; the window is the configured value.
- Scoring: by the coordinator. The next Mendel block (guided) runs only if the blind score is below 87.

### swift-mendel-blind-xhigh — running, attempt a1 (2026-12-13)

- Driver `run51-mendel-blind3` (`output/swift-mendel-blind-xhigh/mendel-blind-driver.sh`), wake `run51-wake-mendel-blind3`. Worker: run49 `run-worker.sh` with the branch suffix changed to `-run51-a1` only; tarball `mendel-blind-v1.2-5bc3d921.tar.zst` (SHA-256 check OK).
- Server: winner MTP K4 at 204,800, placement 3391, normal config (no deterministic settings), `0.0.0.0:8888`, `STRATA_API_KEY` from a fresh 32-byte key in `api-key` (mode 600; not in git or receipts). Check: local no-key `/v1/models` 401; sandbox with key 200, sandbox without key 401. Warmup done; 359 MiB free VRAM loaded.
- Pinned pi config: `gen-pi-models.mjs --run-dir ... --setup rtx-5060ti-16gb`, entry `reasoning: true`, window 200,704. Run from the worktree (the tool reads `data/setups` from the working directory).
- SSH host key for `[sheeta]:2204` refreshed: the sandbox container was recreated on 12 Dec 07:33, the key changed. The new key (`SHA256:xlF5…`) matches the container's own key file and the key the sandbox presents. Old ed25519 line replaced; backup `known_hosts.run51-bak`. Strict SSH checked.
- Wall cap 300 minutes; the server stops when the worker ends.

### Incident: `gen-pi-models.mjs --help` wrote the owner's `~/.pi/agent` at 03:04; reverted by the coordinator

- Coordinator revert: `~/.pi/agent/models.json` and `settings.json` are back to their correct state (only the `xai` provider; no `compaction.modelOverrides`). Neither file is touched again by this run. `models.json.pre-ondemand-*` is not restored: it is an old state with local models in it.
- Rule for this run: `tools/gen-pi-models.mjs` runs only with `--run-dir`, never without it.
- Evidence: the incident folder `output/incident-pi-agent-models-json/` (the file as it was after my call, and the 11 Dec backup).
- The Mendel blind attempt uses its own run-local config and is unaffected.

### Incident (owner config), 2026-12-13 03:04

- My call `node tools/gen-pi-models.mjs --help` ran WITHOUT `--run-dir`. It rewrote the owner's `~/.pi/agent/models.json` (now 1,848 bytes; providers `xai`, `llama`, `strata`). The runbook forbids this. Previous contents are not in any backup from today. Nearest backup: `models.json.pre-ondemand-20261211-112629` (7,127 bytes, same providers). Current and backup copies are in `output/incident-pi-agent-models-json/`.
- Nothing restored. Owner decision needed: restore the 11 Dec backup, or regenerate the strata rows in user mode. No further calls touch `~/.pi/agent`. Every later Pi config call passes `--run-dir`.

### swift-toolcall-smoke — closed 2026-12-13 (winner MTP K4, LIMIT 204,800, normal config)

- Smoke: `benchmarks/mendel-smoke.sh` (`xtend` task, xhigh, `SMOKE_MENDEL_CONTEXT_WINDOW=200704`), driver `run51-toolcall2`, output `output/swift-toolcall-smoke/smoke-pi110/`.
- Verdict **pass** on pi 1.10.0: 11 calls, 11 distinct, longest run 1, loop ok, 0 compactions, 0 splits, peak context 6,786, 1 commit, clean tree, end `stop`, 22 s.
- pi: the system `pi` is 1.8.0 (pacman, root-owned, not upgraded). The smoke was run on pi 1.10.0, the newest release, installed user-level at `~/.local/share/pi-1.10.0` (not `/usr`, not `~/.pi/agent`). An earlier run on 1.8.0 also passed (`smoke-pi1.8.0-superseded/`) and is kept as evidence; the 1.10.0 run is the record.
- Deviation: the preflight `pi-version` line is still `fix` for the system binary. The user-level install is the newest release; the owner may upgrade `/usr/bin/pi` later.

### swift-evalplus-xhigh — closed 2026-12-13 (winner MTP K4, LIMIT 204,800, PLACEMENT 3391, deterministic)

- Method: `benchmarks/run-humaneval.sh swift-evalplus-xhigh` (EvalPlus, 164 HumanEval+ problems), `EVALPLUS_MAX_NEW_TOKENS=16384`, `EVALPLUS_EXTRA_BODY={"reasoning_effort":"xhigh","reasoning_budget_tokens":8192}`. Driver `run51-evalplus` (`output/swift-evalplus-xhigh/evalplus-driver.sh`); watcher `run-watch.sh` beside it, no death signature.
- Server: Strata 0.1.77, `--max-context 204800`, `--expert-cache 3391`, int8 KV, MTP K4. `serve.sh` exports `STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0` (EvalPlus only) and `STRATA_ROUTE_TAIL_SKIP=0`; the engine child environment shows all three (`server/child-env.txt`).
- Effort and cap verified on the server log: 637 `thinking: N of budget 8192 (max 16384)` lines.

| Metric | Value |
|---|--:|
| HumanEval base pass@1 | **0.945** |
| HumanEval+ pass@1 | **0.896** |
| Completion (finish reason `stop`) | 164 / 164 |
| Empty completions | 0 / 164 |
| Forced (reasoning at or past the 8,192 budget) | 2 / 164 (counted from the finish log: reasoning tokens 8,192 and 8,209; the thinking-budget tool counts forced answers by a budget message, which this server does not write, so its count is 0) |
| Active wall time | 26.5 min (sum of request wall times 1,590 s) |
| Engine | build 0.1.77 (`strata --version` reports `0.2.29`, build 0.1.77) |
| Deterministic | true (both variables in the engine child environment) |

- Gate: base 0.945 is at least 0.800, so the Mendel blocks run.
- Deviation: none. The server was stopped after the run (the driver did not stop it; the coordinator sees it recorded here).

### swift-curve — closed 2026-12-13 (winner MTP K4 at --max-context 204800, PLACEMENT 3391, one server)

- Driver `run51-curve` (`output/swift-curve/curve_driver.py`), rows in `curve.jsonl`, summary `summary.json`. Speed cells: `llama-benchy 0.4.0`, `--pp 2048 --tg 128 --runs 1 --no-cache`. Recall once per depth (target = depth, alloc 204,800), except 200,704 (passed in swift-ceiling).

| Depth | tg tok/s | pp tok/s | Lowest free VRAM (MiB) | Acceptance | Recall |
|--:|--:|--:|--:|--:|---|
| 4,096 | 105.26 | 2,109.4 | 309 | 0.76 | pass |
| 24,576 | 99.74 | 2,510.6 | 309 | 0.68 | pass |
| 32,768 | 91.93 | 2,433.0 | 309 | 0.63 | pass |
| 65,536 | 98.20 | 2,390.3 | 309 | 0.71 | **1 of 3 (fail)** |
| 98,304 | 102.44 | 2,348.6 | 309 | 0.60 | pass |
| 131,072 | 99.70 | 2,322.5 | 309 | — | pass |
| 196,608 | 98.14 | 2,238.4 | 309 | — | pass |
| 200,704 | 94.06 | 2,324.7 | 309 | 0.62 | pass (ceiling rung) |

- Finding (recall at 65,536, strict verdict): the model returned the code inside prose (two trials) and inside a fenced block (third). 1 of 3 passes, so the recall fails at that depth. The curve rules do not stop on recall; the finding is recorded for the coordinator. The pass at 131K to 200K is clean.
- Speed gate: every point is at or above 8 tok/s. **PI_WINDOW = LIMIT − 4,096 = 200,704** (rounded down to 4,096: 200,704).
- Memory: lowest sampled free VRAM 309 MiB at every point (floor 300). MemAvailable about 7 GB during the curve (the 3391 cache and 204,800 context).
- Mendel task gate (46K): PI_WINDOW 200,704 passes, so the Mendel blocks run after the EvalPlus gate.

### swift-ceiling — closed 2026-12-13 (winner MTP K4, PLACEMENT 3391)

- L0 = WINDOW + floor((FW − 450) / SLOPE) = 188,416 + floor((565 − 450) / 0.012756) = 197,430, rounded down to 8,192 = **196,608**.
- Rungs (`output/swift-ceiling/rungs.tsv`, one folder each):

| Rung | Verdict | Recall | Min free (sampled) | Swap | Expert reads | Prefill chunk |
|--:|---|---|--:|---|--:|--:|
| 196,608 | pass | 1 of 3 strict, then `--trials 3` passed 2 of 3 | 411 MiB | unchanged | warmup only | 2,048 |
| 204,800 | pass | first request, pass | 309 MiB | 2,848,776 → 2,858,076 kB | warmup only | 2,048 |
| 212,992 | fail-mem | pass | 203 MiB | 2,858,084 → 2,858,116 kB | warmup only | 2,048 |

- **LIMIT = 204,800**, bracketed by the failing rung 212,992 (one step up). The pass at 204,800 has 309 MiB minimum free, only 9 MiB above the floor.
- The paused rung (`r204800-paused-unevaluated/`) was stopped before any verdict. It is evidence only; the verdict is from the resumed rung.
- Deviation: none beyond the overrule 3 pause and resume.

### Coordinator overrules (2026-12-13)

**Coordinator overrule 1: placement recheck (noise on single 24K cells).** The first pick (4096, study rule) rested on single 24K cells. 3391's 24K decode (65.72) looked low against its 4K decode (70.88). One recheck pair was run at `--expert-cache` 3391 and 4096, no drafter, `--max-context 32768`, same `llama-benchy` command, depths 24576 and 4096.

| value | 24K pp, original / recheck / mean | 24K tg, original / recheck / mean | 4K pp, original / recheck / mean | 4K tg, original / recheck / mean |
|--:|--:|--:|--:|--:|
| 3391 | 2,394.7 / 2,395.0 / **2,394.9** | 65.72 / 73.23 / **69.5** | 2,039.7 / 2,124.5 / 2,082.1 | 70.88 / 74.66 / 72.8 |
| 4096 | 2,600.9 / 2,566.0 / **2,583.5** | 76.04 / 64.50 / **70.3** | 2,241.8 / 2,257.1 / 2,249.5 | 71.01 / 82.27 / 76.6 |

- Rule on the means: 3391 keeps 92.7% of the best 24K prefill and 98.9% of the best 24K decode, so it passes. 2725 (single readings, 88.8% on prefill) and 2048 fail. The study rule would pick **3391**.
- Each value's 24K decode moved by about 11 to 15% between its two readings, so one cell is noise-sized. The means are the only numbers used.
- Recheck evidence: `output/swift-placement-recheck/` (`recheck-driver.sh`, both cells rc 0, min sampled free 3,623 MiB for 3391 and 2,079 MiB for 4096).

**Coordinator overrule 2: PLACEMENT=3391 by prior art (owner intent); overrule 1 recheck superseded.** `PLACEMENT=3391`, the prior-art value of Unsloth `UD-Q4_K_XL` on Strata (Runs 39, 44, 45), the same quant family. The placement curve stays in the record as information only, with no study-rule pick. Overrule 1's recheck is superseded: it was not used for the pick. Its cells are kept as evidence.

- Re-measure at 3391 for the window: F32 2,529 MiB (the scout's MTP K5 at 32,768 with 3391 read the same, 2,529 MiB; the window driver re-measured it and got the same value). F64 2,111 MiB at 65,536. SLOPE 0.012756 MiB per token. Math: 65,536 + floor((2,111 − 450) / 0.012756) = 195,743, rounded down to 8,192 = 188,416.
- The window check at 188,416 runs in `output/swift-common-window-3391/` (driver `run51-window3391`). Result below when it closes.
- The climb restarts after the window closes: no-drafter reference first, then MTP and DFlash2 from K=2 (K=1 refused by the engine, as recorded), at the new WINDOW and PLACEMENT=3391. The first climb attempt (PLACEMENT 4096, WINDOW 73,728) is kept in `output/swift-drafter-climb/attempt1-killed/` and `attempt2-stopped-placement-recheck/`.

### swift-placement — closed 2026-12-13

| expert-cache | engine slots | free VRAM loaded | min sampled free | 4K pp / tg (tok/s) | 24K pp / tg (tok/s) |
|--:|--:|--:|--:|--:|--:|
| 2048 | 2,258 | 6,615 MiB | 6,565 MiB | 2,145.5 / 42.07 | 2,151.7 / 53.8 |
| 2725 | 3,003 | 5,133 MiB | 5,083 MiB | 2,331.6 / 55.01 | 2,295.1 / 64.31 |
| 3391 | 3,738 | 3,673 MiB | 3,623 MiB | 2,039.7 / 70.88 | 2,394.7 / 65.72 |
| **4096** | 4,514 | 2,129 MiB | 2,079 MiB | 2,241.8 / 71.01 | **2,600.9 / 76.04** |

- Pick rule (study, Method item 3): smallest value with 24K prefill and 24K decode both at least 90% of the best measured, and at least 300 MiB free. Best 24K prefill 2,600.9, so 90% = 2,340.8. Best 24K decode 76.04, so 90% = 68.4. Only 4096 clears both. 3391 clears prefill (2,394.7) but its decode is 65.72 (86.4% of the best).
- **`PLACEMENT=4096`.** Prior art (3391 on Unsloth `UD-Q4_K_XL`, Runs 39, 44, 45) is not followed: the rule decides the pick. The decode numbers are one run per depth. The owner may change this pick later.
- Cells: `llama-benchy 0.4.0`, `--pp 2048 --tg 128 --runs 1 --no-cache`, depths 4096 and 24576; all eight cells rc=0. Reused prompt tokens: 0 in every cell.
- Observation for the coordinator (not a failure): on each candidate the first request after load (the 29-token warmup) read the experts from storage, 4.7 to 9.4 GB of expert data, to fill the host RAM cache. Every benchmark request after that read 0.0 MB of expert data (engine line `file tier I/O this request`). Read as start-up population, so the cells count as zero expert file reads. Recorded, not a failure.
- Deviation: none beyond the observation above.

- Driver `run51-placement` (`output/swift-placement/placement-driver.sh`), wake `run51-wake-placement`. Values 2048, 2725, 3391, 4096; no drafter; `--max-context 32768`; cells at depth 4096 and 24576.
- Corpus server 8089 (`run51-corpus`) from run42 `int8-depth-sweep-v1`; `corpus-ext-v1.txt` checked: SHA-256 begins `4a3c5da5`.
- **llama-benchy first-cell check (rule 13), ec2048 depth 4096:** `llama-benchy 0.4.0`, command as the runbook. Engine log: the 6,144-token prompt had 0 reused tokens, read in full. Decode 42.1 tok/s from the engine (`decode_tok_s`), 42.07 tok/s from llama-benchy. Agree. No expert file reads (`file_mb` 0). Tool accepted; not a gate.
- Engine slot counts: ec2048 gives 2,258 expert slots (4.39 GiB); the mapping differs from the Run 49 `3391 -> 3738` count, so the log count is what this block records.

### swift-scout-32k — closed 2026-12-13

| Candidate | Start at 32,768 | Free VRAM loaded | Smoke (EvalPlus fast, xhigh) | Result |
|---|---|--:|---|---|
| nodraft (`--spec 2`, drafting off) | pass (after `--spec 2` fix) | 3,673 MiB | 4/4, 0 empty, 63 s | pass |
| MTP K5 (`mtp-rt`) | pass | 2,529 MiB | 4/4, 0 empty, 46 s | pass |
| DFlash2 K6 | pass | 3,135 MiB | 4/4, 0 empty, 41 s | pass |

- Smoke method: `benchmarks/evalplus-smoke.py` (SMOKE 4/4 passed, `max_tokens` 16384, effort `xhigh`, think 8192). The smoke verdict is a comparison against the row served today; no comparison row exists for Swift yet, so this block records passed and empty counts only.
- Engine: `--expert-cache 3391` gives 3,738 expert slots (7.27 GiB) on this pack; the same count as Run 49.
- Route tail: `STRATA_ROUTE_TAIL_SKIP=0` in the child environment in every candidate.
- Failed attempt kept: `nodraft-try1-no-spec/` (`EngineDied` at weight load, the native pack needs `--spec >= 2`).
- Derived: `LARGEST` = the passing drafter candidate with the least free VRAM = **MTP K5** (2,529 MiB). DFlash2 K6 has 3,135 MiB, so it is not `LARGEST`.
- Deviation: none beyond the `--spec 2` engine requirement above.

- Driver `run51-scout` (`output/swift-scout-32k/scout-driver.sh`); configs from `make_config.py` (Run 49 profile with the Swift pack, trunk, PLE and profile; `--expert-cache 3391`, `--max-context 32768`). Wake `run51-wake-scout`.
- Decision 1: `nodraft` needs `--spec 2`. The first start died with `EngineDied` and the engine said a native pack needs `--spec T` with T >= 2 even for plain decode (control `qwen4_family.py`). Added `--spec 2` with `drafting` off and no `--draft*` argument. The failed attempt is kept in `nodraft-try1-no-spec/`. Retry queued as `run51-scout-retry`.
- Decision 2: `nodraft` keeps `--mtp-max-t 0` from the Run 49 profile and drops `--spec-min-p 0.5` (MTP-only); `df2k6` drops `--spec-min-p 0.5` too.
- `mtp5` loaded at 32K: free VRAM 2529 MiB with everything loaded; `STRATA_ROUTE_TAIL_SKIP=0` in the child environment; smoke running.

### swift-prep — closed 2026-12-13

- Identity: Swift-Qwen4-35B-A3B `Q4_K_XL` (`ukisai/Swift-Qwen4-35B-A3B-GGUF` rev `660ec6cb…`), split by `qwen4_split_gguf.py` and packed by `iq_pack.py --compat-bf16` from Control 0.1.77. Profile by `write_uniform_profile`. Job `run51-prep`, exit 0. Output: `$RUN_DIR/output/swift-prep/`.
- Values:

| Item | Value |
|---|---|
| Trunk | `~/.local/share/strata/trunks/Swift-Qwen4-35B-A3B-Q4_K_XL-trunk40.gguf`, 24,125,225,984 bytes, SHA-256 `c94074c4b09912922a6efeeffd3f17af52443f8bfaa6ba57cb73e703ba1ed1e6` |
| Pack | `~/.local/share/strata/packs/swift-qwen4-q4-k-xl`, 782 MB |
| Profile | `~/.local/share/strata/profiles/swift-qwen4-q4-k-xl-40x256.bin`, 81,944 bytes, SHA-256 `2d2b771dcf90d3a9d56b0ebb4180717eade94adbf4392308dfe90782040a292c` |
| Source shards | both match the table |
| MTP runtime `ud-q4-k-xl-dec7/mtp-rt` | 5 of 5 files OK |
| Trunk eviction | old trunks and packs deleted; models dir kept |

- Pack log: 1021 tensors in the trunk, 252 served natively; 382 tensors converted (80 exact, 302 rounded, max error 0.00781); compat-bf16 302 tensors, 0.65 GiB.
- Strata disk after prep: 76% used.
- Tools: `qwen4_split_gguf.py`, `iq_pack.py`, `write_uniform_profile` from Control 0.1.77; sha256sum (coreutils).
- Deviation: none for this block. `pi 1.8.0` upgrade is pending (see Session start).

- Eviction (owner, 2026-12-13): deleted both old trunks and both old packs. Before and after listings: `output/swift-prep/eviction-before.txt`, `eviction-after.txt`. Strata disk 83% then 67%.
- Source SHA-256: both shards match the table (`output/swift-prep/sha256-sources.txt`).
- MTP runtime `ud-q4-k-xl-dec7/mtp-rt`: 5 of 5 files OK against `runtime.sha256`.
- Build: detached unit `run51-prep` (`output/swift-prep/prep.sh`, log `prep.log`); wake unit `run51-wake-prep`.
- Deviation: none.
