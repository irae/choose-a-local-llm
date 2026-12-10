# Run 45 state

## Coordinator notes (2026-12-10)

- Owner approved: Basalt xhigh (EvalPlus smoke, EvalPlus, Mendel blind),
  Strata xhigh (EvalPlus, Mendel blind), then the same at high. No Mendel
  guided, no llama.cpp. Basalt at its shipped defaults.
- ISTA IQ3_XXS int8 704K (Run 42 config, no drafter) added and
  interleaved (owner, 2026-12-10); its EvalPlus high is reused.
- Starts only after the coordinator verifies Run 44's curves have no
  gaps. The coordinator scores (top tier, across providers) and publishes
  the xhigh rows while high runs, then publishes again.

## Runner record

### Start (2026-12-10, 03:46 local)

Branch `run45`, worktree `run45-8c72aeff367d62e8`, master `adb655af`. Heartbeat `scheduled-task:414f17d4-b6c0-4217-8327-02ed9adbe684`, 20 min, bound to this thread; disable at close.

Scratch: `$HOME/.cache/choose-a-local-llm/runs/run45/` (tools/, output/). Guard v6 copied from run43 and SHA-256 verified `e663927b…c19a`.

Start values (RTX 5060 Ti 16 GB): GPU 2 MiB used, port 8888 free.

Preflight (`tools/preflight.sh`, exit 1). Not acted on: `ask apps`, `ask wired-limit`, `ask memory` and `fix login-items` are Mac-only lines; no machine file exists on arrietty (Linux). `fix pi-version`: pi stays 1.8.0, newest available from this machine's install channel (omarchy, pacman `pi-coding-agent`); npm 1.9.0 not installed (coordinator decision, 2026-12-10: a global npm install collides with pacman-owned files). The same 1.8.0 ran the earlier Qwen4 Mendel rows. Others ok (gh-auth ok, claude-auth 556 h, disk ok).

### basalt-evalplus-smoke — closed (pass)

Basalt 0.7.2 (`~/.local/share/basalt/releases/0.7.2`), pack `Qwen4-35B-A3B-NVFP4.basalt` rev `4fb875b2`, served alias `qwen4-35b-a3b-basalt-nvfp4-df2`. `--max-context 483328` (Run 44 basalt_limit allocation, 481,814 input). `--drafter dflash2 --spec 6`, `--kv int8`, `--ple-io direct`, `--expert-cache auto`, `--max-running 1`, defaults otherwise (answer-room auto). Request: temperature 0, `reasoning_effort` xhigh, `reasoning_budget_tokens` 8192, max_tokens `SMOKE_MAX_TOKENS` 16384.

Units: `run45-chain-basalt-smoke` (detached chain), `run45-srv-basalt-smoke`, `run45-guard-basalt-smoke`, `run45-watch-basalt-smoke`, `run45-evalplus-smoke-basalt`. Output: `$RUN_DIR/output/basalt-evalplus-smoke-a1/`.

Result: 4/4 passed (HumanEval/53, 45, 34, 129), 0 empty, 3,220 completion tokens, 35.7 s. Verdict: pass, gate open. Evidence: `$RUN_DIR/output/basalt-evalplus-smoke-a1/`.

Deviation: the budget message is not in Basalt's log per request. Applied budget is verified from the finish rows instead: max reasoning tokens 8,208 (budget 8,192), see the xhigh block.

### basalt-evalplus-xhigh — closed

Same server and config as the smoke. Attempt `$RUN_DIR/output/basalt-evalplus-xhigh/` (run name `basalt-evalplus-xhigh`; the watcher was pointed at a `-a1` path by mistake, it never saw output and was stopped at close; no scored row depends on it). Guard v6 `run45-guard-basalt-smoke` alive all run, no stop.

| metric | value |
|---|--:|
| problems | 164/164, 164 unique task ids |
| HumanEval base | 0.957 |
| HumanEval plus | 0.890 |
| empty | 0/164 |
| forced (reasoning at the 8,192 budget) | 5/164: HumanEval/32, 36, 145, 146 (8,208 reasoning tokens each) and HumanEval/116 (8,181) |
| completion tokens | 206,049 |
| active wall | 13 min 33 s |

Gate: base 0.957 is at least 0.800, so `basalt-mendel-blind-xhigh` runs.

Deviation: `thinking-budget.py count` needs a budget message Basalt does not print, so forced counts come from reasoning tokens at the budget ceiling, not from the tool.

### basalt-mendel-blind-xhigh — running (started 2026-12-10, 05:02)

Attempt `$RUN_DIR/output/mendel-basalt-xhigh-blind/`. Chain unit `run45-chain-basalt-mendel`, server `run45-srv-basalt-mendel` (Basalt 0.7.2, alloc 483328, alias `qwen4-35b-a3b-basalt-nvfp4-df2`), guard `run45-guard-basalt-mendel`, watcher `run45-watch-basalt-mendel2` on the events file (the first watcher pointed at an empty session.jsonl and was replaced in the same minute). Worker: `run-worker.sh qwen4-35b-a3b-basalt-nvfp4-df2 pi blind xhigh`, `MENDEL_CONTEXT_WINDOW=479232`, `MENDEL_SITE_ID` = pi id, pi 1.8.0, worker worktree `~/.cache/choose-a-local-llm/worktrees/mendel/mendel-bench-qwen4-35b-a3b-basalt-nvfp4-df2-xhigh`, base `5bc3d921`. Wall limit 300 min.

Budget: the pi harness sends no reasoning budget. Basalt logged `thinking budget 12272 tokens, output cap 16384 (answer-room auto)`. That is the engine's own default for this request, not the EvalPlus 8192. Recorded as the Mendel setting; not changed.

**Attempt 1 (`mendel-basalt-xhigh-blind-a1-pressure`): invalid, host RAM pressure.** Ran 05:02–05:10. Guard v6 stopped the engine at 05:06:49 (MemAvailable 597 MiB below 2048 MiB for 10 s; engine anon RSS 18.4 GB, engine VmSwap 1.9 GB, pswpin rising). The engine logged `RAM low` from 05:05:32 (down to 39 MiB free). The worker then got 10 ECONNREFUSED turns and ended `tooling_budget_exhausted`, with no model result. Competing processes on the host at the time (uncertain attribution): other T3 pi agents (`web-fe` pi started 05:00; `dotfiles` and `choose-a-local-llm` pi sessions were already up), and tool processes inside the Mendel checkout. Not stopped: unrelated workloads. Mendel branch `qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-a1-pressure`, final SHA `fb4c83ae`, checkout removed. Evidence kept in `mendel-basalt-xhigh-blind-a1-pressure/`. Owner-free failure, retried at once inside the block.

**Named reason (coordinator, 2026-12-10):** Basalt's auto expert tier takes all free host RAM above its 2 GiB reserve at load (Basalt RSS about 22.4 GB). With Mendel tooling (pnpm, node peaks) the host falls under the guard's 2 GiB MemAvailable line. Owner decision needed on Basalt's memory settings, not changed in this run.

**Rule:** if attempt 2 trips the guard, attempt 3 does not start. `basalt-mendel-blind-xhigh` is then blocked on host RAM and the queue continues with `strata-mendel-blind-xhigh`. If attempt 2 finishes, its receipt is sent as usual.

**Attempt 2 ended 05:33, invalid, host RAM again.** Guard v6 stopped the engine at about 05:30:39 (MemAvailable 827 MiB below 2048 MiB for 10 s). Worker `tooling_budget_exhausted` after 10 ECONNREFUSED turns, no model result. Per the coordinator rule, no attempt 3.

**`basalt-mendel-blind-xhigh`: BLOCKED** (host RAM: Basalt auto RAM tier plus Mendel tooling, owner decision needed). Evidence: `mendel-basalt-xhigh-blind-a1-pressure/` and `mendel-basalt-xhigh-blind-a2/`, branch `…-v1.2-issue-13-a1-pressure`, attempt 2 branch `…-v1.2-issue-13` (kept), checkout removed.

**`strata-mendel-blind-xhigh`: BLOCKED on pi entry (not started).** The Strata MTP K5 Q4_K_XL row (`qwen4-35b-a3b-ud-q4xl-strata-mtp5`) has no `pi` block in `data/setups/rtx-5060ti-16gb/models.json`, so the run-local config generator cannot find it. Window computed the runbook's way: Run 39 `creep-196608-N3391` speed cell, last clean prompt 193,431 tokens (recall 1/1), so `contextWindow` = floor(193431/4096) x 4096 = 192512. Requested from the coordinator.

### ista-evalplus-xhigh — closed (2026-12-10, 06:24)

Identical Run 42 `ctx704512` config (Strata 0.1.77, IQ3_XXS GSQ-RCO pack, expert cache 2725, int8 KV, no drafter, `--max-context 704512`), plus `STRATA_ROUTE_TAIL_SKIP=0` pinned and verified in the engine child env, and `effort` xhigh. Result: 164/164 unique, base 0.963, plus 0.902, 0 empty, 2 forced (HumanEval/36, 145 at 8,209 reasoning tokens), 185,699 completion tokens, wall 31 min 43 s. Guard v6 no stop. Gate 0.800 passed. Server and guard stopped at close; RTX free. Evidence `$RUN_DIR/output/ista-evalplus-xhigh/`. Deviation: the Run 42 config had no tail-skip key; pinned to 0 per rule 5.

### strata-mendel-blind-xhigh — closed, attempt a1 (2026-12-10, 07:05 to 07:48)

Worker exit 0, `end_reason` complete, no respawns, no loop or degenerate stop. Tool calls 245, assistant messages 206, peak context 176,449 of the 192,512 window. Guard v6 no stop. Task branch `qwen4-35b-a3b-ud-q4xl-strata-mtp5-xhigh-blind-v1.2-issue-13`, final SHA `9106087e`, checkout removed. Evidence `$RUN_DIR/output/mendel-strata-xhigh-blind-a1/`. Score: coordinator. Deviation: none. Config: Strata MTP K5 Q4_K_XL, alloc 196608, served name = pi id (model_name change only).

### strata-evalplus-high — closed (2026-12-10, 08:18 to 08:44)

Same Strata 0.1.77 MTP K5 Q4_K_XL config as xhigh (alloc 196608, int8, expert cache 3391, tail skip 0 verified in the engine child), effort `high` in the config copy and in the request (`reasoning_effort` high, budget 8192, max 16384). Server log: `thinking level: high`. Result: 164/164 unique, base 0.982, plus 0.921, 0 empty, 0 forced (max reasoning 5,824 tokens). Guard v6 no stop. Gate 0.800 passed. Evidence `$RUN_DIR/output/strata-evalplus-high/`.

### strata-mendel-blind-high — closed (2026-12-10, 08:45 to 09:02)

Worker exit 0, `end_reason` complete, no respawns, no loop or degenerate stop. Thinking level high (server log confirms). Tool calls 182, assistant messages 155, peak context 87,946 of 192,512. Loop check ok (thinking worst 0.77, toolcall 0.38). Guard v6 no stop. Task branch `qwen4-35b-a3b-ud-q4xl-strata-mtp5-high-blind-v1.2-issue-13`, final SHA `e64c7a87`, checkout removed. Evidence `$RUN_DIR/output/mendel-strata-high-blind-a1/`. Score: coordinator.

### ista-mendel-blind-high — running (2026-12-10, 09:05)

Gate: ISTA high EvalPlus was not re-run (rule: reuse). Run 42 measured 0.957 base / 0.909 plus, above 0.800. Config: Run 42 `ctx704512` with effort high (config copy), tail skip 0 verified, served name = pi id, pi `contextWindow` 704512. Attempt `$RUN_DIR/output/mendel-ista-high-blind-a1/`. Units `run45-chain-ista-mendel-high`, `run45-srv-ista-mendel-high`, `run45-guard-ista-mendel-high`, `run45-watch-ista-mendel-high`.

### strata-mendel-blind-high — running (2026-12-10, 08:45) [superseded]

Attempt `$RUN_DIR/output/mendel-strata-high-blind-a1/`. Config copy with effort high, served name = pi id. Pi `contextWindow` 192512. Units `run45-chain-strata-mendel-high`, `run45-srv-strata-mendel-high`, `run45-guard-strata-mendel-high`, `run45-watch-strata-mendel-high` (events file).

### ista-mendel-blind-high — closed (2026-12-10, 09:05 to 09:15)

Worker exit 0, `end_reason` complete, no respawns, no loop or degenerate stop. Thinking level high (server log). Tool calls 198, assistant messages 182, peak context 79,513 of 704,512. Loop check ok. Guard v6 no stop. Task branch `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-high-blind-v1.2-issue-13`, final SHA `850a073d`, checkout removed. Evidence `$RUN_DIR/output/mendel-ista-high-blind-a1/`.

### Run close (2026-12-10, 09:25)

All runnable blocks done. Blocked on host RAM: `basalt-mendel-blind-xhigh` (two attempts, guard stops) and `basalt-mendel-blind-high` (not run, same block); owner decision needed. Retry sweep: no owner-free item left; the Basalt RAM items are owner decisions. Units stopped; RTX 2 MiB; port 8888 free. Mendel checkouts for Run 45 removed, branches kept. Heartbeat disabled. Deviations recorded above (tail-skip pinned on Strata and ISTA configs; one Basalt RAM resume; Strata row hidden then unhidden per coordinator; watcher path fixes; pi 1.8.0 kept).

### basalt-evalplus-high — closed (2026-12-10, 08:01 to 08:17)

Result: 164/164 unique, base 0.957, plus 0.896, 0 empty, 0 forced (max reasoning 7,027 tokens, below the 8,192 budget at high). Gate: base 0.957 at least 0.800, so `basalt-mendel-blind-high` is eligible, but it stays blocked (host RAM, same as xhigh).

Deviation: host RAM stop. The guard stopped the server at 08:02:51 (MemAvailable 448 MiB for 10 s) at HumanEval/31 during the Basalt auto RAM tier load. One recoverable retry inside the block: the same server (`--max-context 483328`, same flags), guard v6 beside it, and resume from the 31 saved samples. The retry finished without a stop (guard stop-reason file is the first stop's; the retry guard stayed active). The resumed run wrote the remaining 133 problems. Rows and finish lines are unique (164). Evidence `$RUN_DIR/output/basalt-evalplus-high/`.

### basalt-evalplus-high — running (2026-12-10, 08:01) [superseded by the close above]

Basalt, same server and config as xhigh, `reasoning_effort` high, `reasoning_budget_tokens` 8192, max 16384. Output `$RUN_DIR/output/basalt-evalplus-high/`, watcher on `codegen.log`. Units `run45-chain-basalt-high`, `run45-srv-basalt-high`, `run45-guard-basalt-high`, `run45-watch-basalt-high`, `run45-evalplus-basalt-high`.

### strata-mendel-blind-xhigh — blocked, not run (2026-12-10, 06:25) [superseded]

Worker aborted at the pi config step (no model run, no session). `tools/gen-pi-models.mjs` skips rows with `hidden: true` (line 87). The Strata Q4_K_XL MTP K5 row `qwen4-ud-q4xl-strata-int8-mtp5` is hidden until scores land, so no run-local config could be built. Its worker worktree and branch from that abort were removed (branch was at base `5bc3d921`, no commits). Evidence: `$RUN_DIR/output/mendel-strata-xhigh-blind/`. Coordinator decision needed: unhide the row, or allow a run-local entry.

### Strata row unhidden (coordinator, 2026-12-10)

Master `662abaeb` (row `qwen4-ud-q4xl-strata-int8-mtp5`, `hidden: false`) cherry-picked onto run45 as `a734ee5b`. Next after `ista-mendel-blind-xhigh`: `strata-mendel-blind-xhigh` (fresh attempt dir, the blocked abort dir is moved aside), then the high blocks. `basalt-mendel-blind-high` stays blocked.

### ista-mendel-blind-xhigh — closed (2026-12-10, 06:27 to 06:58)

Worker exit 0, `end_reason` complete, no respawns, no loop or degenerate stop. Tool calls 198, assistant messages 151, peak context 191,369 tokens of the 704,512 window. Loop check ok (thinking worst ratio 0.27, toolcall 0.42). Guard v6 no stop. Task branch `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-xhigh-blind-v1.2-issue-13`, final SHA `15b3755e`, checkout removed. Evidence `$RUN_DIR/output/mendel-ista-xhigh-blind/`. Score: coordinator, top-tier scoring. Deviation: none.

### ista-mendel-blind-xhigh — running (started 2026-12-10, 06:27)

ISTA IQ3_XXS, Run 42 config (`ctx704512`, tail skip 0 verified in the engine child), served name = pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`, pi `contextWindow` 704512, effort xhigh, pi 1.8.0. Attempt dir `$RUN_DIR/output/mendel-ista-xhigh-blind/`. Units `run45-chain-ista-mendel`, `run45-srv-ista-mendel`, `run45-guard-ista-mendel`, `run45-watch-ista-mendel` (events file).

### strata-mendel-blind-xhigh — starting (2026-12-10, 06:26) [superseded by the block above]

Strata 0.1.77 MTP K5, UD-Q4_K_XL, alloc 196,608, int8 KV, expert cache 3391, tail skip 0. Served name changed to the pi id `qwen4-35b-a3b-ud-q4xl-strata-mtp5` (`model_name` only, the alias the runbook names; no engine argument changed). Pi entry `contextWindow` 192512 (Run 39 creep-196608 speed cell, last clean prompt 193,431 tokens, recall 1/1). Attempt dir `$RUN_DIR/output/mendel-strata-xhigh-blind/`.

**Pi entries (coordinator, 2026-12-10):** master `8e71c221` cherry-picked onto run45 as `e7615f91`. Strata Q4_K_XL MTP K5 row `qwen4-ud-q4xl-strata-int8-mtp5` (hidden until scores land) with pi id `qwen4-35b-a3b-ud-q4xl-strata-mtp5`, contextWindow 192512. ISTA row `qwen4-ista-iq3xxs-strata-int8-high` with pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`, contextWindow 704512.

**Queue after `ista-evalplus-xhigh`** (coordinator order): `strata-mendel-blind-xhigh`, `ista-mendel-blind-xhigh`, then the high blocks. Basalt high Mendel is skipped on the same RAM block (record as blocked when reached).

**Attempt 2 (`mendel-basalt-xhigh-blind-a2`), started 05:25.** Same server, alloc, window, pi 1.8.0, guard `run45-guard-basalt-mendel-a2`, watcher `run45-watch-basalt-mendel-a2` on the events file.

Not started earlier: Its prerequisites are in place: gate 0.957 at least 0.800, Mendel base `5bc3d921` verified, `gh auth` ok, Pi entry on run45 (cherry-pick of master `cae761ec` as `0f420dda`). The run-local config resolves: `strata` provider at `http://127.0.0.1:8888/v1`, `apiKey no-key` (loopback), xhigh maps to xhigh, `contextWindow` 479232, no `maxTokens` or `reserveTokens`, pi default keep. Note: the entry's display name is copied from a template row (`Qwen4 35B-A3B UD-IQ3_S`); the model is the Basalt NVFP4 pack. Cosmetic only, not a measurement.

Run next (coordinator order): after `strata-evalplus-xhigh`, Basalt server restarted at the same allocation 483328, then `run-worker.sh qwen4-35b-a3b-basalt-nvfp4-df2 pi blind xhigh` with `MENDEL_SITE_ID`, `MENDEL_CONTEXT_WINDOW=479232`, `CHOOSE_REPO` = this worktree, `MENDEL_RUNS_DIR`, `MENDEL_PI_CONFIG_DIR`, `MENDEL_WORKTREES_DIR` under `$RUN_DIR/output/`.

Sampling note: the generated pi config uses the Qwen4 sampler template (temperature 1, top_p 0.95, top_k 20). EvalPlus was temperature 0. Mendel is an agent run with the harness sampler, as Run 44 rows used.

### pi

pi 1.8.0 for the whole run (coordinator decision, 2026-12-10). Newest from this machine's install channel (omarchy, pacman `pi-coding-agent`). npm 1.9.0 not installed.

### strata-evalplus-xhigh — closed (2026-12-10, exited 04:57)

Result: 164/164 unique, base 0.970, plus 0.909, 0 empty, 3 forced (HumanEval/32, 116, 145; reasoning 8,209 tokens, at the 8,192 budget), 179,455 completion tokens, about 29 min wall. Guard v6 no stop. Gate 0.800 passed. Evidence: `$RUN_DIR/output/strata-evalplus-xhigh/`.

The 04:34 watcher correction is recorded below. Strata stopped at close; RTX free.

### strata-evalplus-xhigh — start (2026-12-10, 04:28)

Strata 0.1.77 control, MTP K5 (`qwen4_mtp_spec` 5), UD-Q4_K_XL, int8 KV, expert cache 3391, `--max-context 196608`, `--prefill 2048`, one slot. Config `$RUN_DIR/output/strata-evalplus-xhigh/config.json`: Run 44 `mtp-k5-fill-96k` config with the allocation changed and `STRATA_ROUTE_TAIL_SKIP=0` pinned. Run 44 served that config without the tail-skip key, so this is a recorded deviation from Run 44's env, made to meet rule 5. Engine child env verified `STRATA_ROUTE_TAIL_SKIP=0` before the first request.

Trunk `Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf` sha `669b6a05…` verified. PLE file in the Run 44 config is snapshot `85a51187`; the runbook names `252c8a4e` for the model. Kept the Run 44 config that produced the curves, so this is noted, not changed.

Budget: server log shows `thinking level: xhigh` and `budget 8192` applied. Finish rows at start: max reasoning 257 tokens, all `stop`.

Units: `run45-chain-strata-xhigh`, `run45-srv-strata-xhigh`, `run45-guard-strata-xhigh`, `run45-watch-strata-xhigh2` (the first watcher pointed at a doubled path and was replaced at 04:34), `run45-evalplus-strata-xhigh`. Output: `$RUN_DIR/output/strata-evalplus-xhigh/`.

Deviation: scoped watcher path error, corrected 04:34. No scored row depended on the bad watcher.
