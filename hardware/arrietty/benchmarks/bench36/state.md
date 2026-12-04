# Run 36 state

Owner request: run one same-config Inkling guided repeat, then close the Arete and S5-nano agent gaps. Keep all evidence for both Inkling attempts. Runs 31 and 32 come last if time allows. No benchmark has started at planning time.

See [AGENT.md](./AGENT.md) for the queue, gates, and model identities. Record block start and end, derived parameters, deviations and evidence paths here.

## machine-setup — 2026-12-04

The runner is in the authorized worktree `/home/irae/code/.worktrees/choose-a-local-llm/c5e63302-335f6468088ae250`. Plan commit `0f8088c` was cherry-picked as `b34f302`; no other commits were brought in. Linux preflight reports Pi `1.8.0`, llama-server b12909 (`04586184c`), CUDA UMD 13.4, and successful `gh auth status`. NVIDIA reports 16,311 MiB total VRAM, 14,532 MiB free before the run. RAM is 31 GiB total / 17 GiB available; zram swap is 31.1 GiB total / 7.6 GiB used. `/home` has 9.8 GiB free (96% used). Do not clean up; escalate if space blocks an eligible row.

The official router is active. Its Inkling child is sleeping; no generation was active. The child is not stopped. Preflight's `gpu-free` line sees the sleeping server process; the missing machine file, macOS-only wired-limit/memory checks, and unreadable Claude auth are recorded as environment limitations, not acted on. The service's existing models are used; no binaries or model files are changed. `gh auth` and the 8888 router health check passed.

The clean guided Inkling companion was moved to `~/code/mendel-bench-guided-inkling-2-mini-ista-iq3s-q8-high-run34` and its branch renamed with `-run34`; original commit `ff020565acc6a4055fa189459626febbb29a0af4` is preserved. Run-36 transient files will use `~/.local/share/choose-a-local-llm/run-36/`.

The original 20-minute heartbeat `scheduled-task:16802992-085a-400d-bdb5-820864210e01` was not present in the scheduled-task list at 08:37Z. Created replacement `scheduled-task:766405d8-3279-4e8c-ae91-b45ee1aed3f2`, interval 20 minutes, bound to this runner thread; T3 listing confirms `boundThreadId` and next run 2026-12-04T09:01:03Z. Its continuation prompt checks the active S5 Q8 blind worker and advances the gated queue at block close. Disable the replacement at close. No T3 event callback is available, so shell watcher logs are the completion signal and cannot message autonomously.

## inkling-q8-guided-repeat — closed 2026-12-04

Start 2026-12-04. Current router alias `inkling-2-mini-ista-iq3s-q8` serves pinned `ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF` revision `f0da1097633dd7c2f5733e4077cff861be122245`, file `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf`. This is the Run 34 frozen q8_0 KV repeat: context 131072, harness window 126976, generated keep budget (expected 16384); high reasoning, one slot, Jinja, flash attention, full GPU offload, fit off, no projector or drafter, reasoning budget 8192. Router reports the expected `-ctx-size`, `-cache-type-k/v q8_0`, `-flash-attn on`, `-fit off`, `-n-gpu-layers 999`, and `-parallel 1` args on official llama.cpp b12909.

Warmup completed through the official router with 8212 prompt tokens and one generated token; `props` reports alias and `n_ctx=131072`. VRAM after load is 14757 MiB used / 1182 MiB free. GitHub auth passed immediately before the worker. Output and pinned config roots: `~/.local/share/choose-a-local-llm/run-36/runs/` and `~/.local/share/choose-a-local-llm/run-36/pi-config/`. The worker uses `MENDEL_SITE_ID=inkling-2-mini-ista-iq3s-q8`, `MENDEL_CONTEXT_WINDOW=126976`, and `CHOOSE_REPO=/home/irae/code/choose-a-local-llm`. Watcher log and server journal paths are under `run-36/`.

Closed 2026-12-04T04:19:02Z. Worker meta: complete; 8/8; 257 tool calls; 258 assistant messages; 2 compactions; no nudges; loop-check ok (worst tool-call shape ratio 0.35). `count-tool-calls.mjs` reports peak context 111022 / 126976. Score not assigned; coordinator will score both guided attempts under the unchanged rubric.

Evidence: `~/.local/share/choose-a-local-llm/run-36/runs/inkling-2-mini-ista-iq3s-q8-high-guided-{events.jsonl,session.jsonl,session.html,meta.json,worker.json,loop.txt,install.log,runner.log,plan-before.json,plan-after.json}`; memory `~/.local/share/choose-a-local-llm/run-36/inkling-memory.log`. Task branch `inkling-2-mini-ista-iq3s-q8-high-guided-v3-issue-13`, HEAD `14496b81`. The attempted server-journal capture is empty; the `/models` and `/props` outputs were observed before the run but not saved as raw JSON. The original worker session and output files above remain available.

Deviation: `run-pi-rpc.mjs` could not query context through router port 8888 and marked the window unverified. Before the row, the loaded child on port 51873 reported `n_ctx=131072` and the router resolved args showed the same context. This is a router-props discovery limitation, not a serving-context mismatch; preserve the warning in raw metadata.

## inkling-sampling-audit — 2026-12-04

Run 36 loaded the official router preset file `/home/irae/code/choose-a-local-llm/hardware/arrietty/models.ini`, section `[inkling-2-mini-ista-iq3s-q8]`. Its live `/v1/models` args confirmed b12909, `--ctx-size 131072`, q8_0 K/V, Jinja, flash attention on, fit off, `-ngl 999`, one slot, no projector, and reasoning budget 8192 with the fixed message. The args did not include temperature, top-p, top-k, min-p, or cache-ram. The preset also omits those values.

The retained Run 34 q8_0 server log explicitly sets `--temperature 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 --cache-ram 0`; it used the older alias `inkling-2-mini-ista-iq3s`. Before Run 36, the direct child `/props` showed server `default_generation_settings` of temperature 1.0, top-k 50, top-p 1.0, min-p 0.0, and repeat penalty 1.0. These are observed defaults, not a retained per-request payload. Run 36's pinned `models.json` contains no `samplingParams`; the RPC metadata and saved session do not record the outgoing request body. Therefore the effective per-request sampler cannot be reconstructed exactly, and the server defaults cannot be asserted as the Pi request values. This is a sampling/configuration deviation from Run 34, especially `top_k=50` observed in defaults versus Run 34's explicit `top_k=0`. No Inkling model was loaded again and no new experiment was run.

Run 34 Pi was 1.7.0; Run 36 Pi was 1.8.0. Their generated context windows both equal 126976. Coordinator-reported independent score for the Run 36 repeat: 93.5.

## arete-fit-gate — passed 2026-12-04

The unchanged Run 33 allocation (`ctx-size=65536`, q8_0, full GPU offload) failed twice during model load. The first failure was a 440422656-byte CUDA compute-buffer allocation. The pinned GGUF was verified by SHA-256 against Run 33: `b3059ba64a9171cc6e3b8d18f3e1f71e1d9efe06cf0ef074bdbab2ee6947e4c6`. The coordinator authorized a run-owned preset fallback with `ubatch-size=256`. That preset still failed at 65536 in the flash-attention occupancy kernel with CUDA OOM.

Using the same run-owned preset at `ctx-size=57344`, with `ubatch-size=256` and all other serving settings unchanged, the model loaded and passed a real warmup. The loaded child `/props` reported `n_ctx=57344`; resolved args confirmed q8_0 K/V, flash attention, fit off, `-ngl 999`, one slot, no projector, reasoning budget 8192. The selected harness window is 53248, a deviation from planned 61440. A 52263-prompt-token, 32-output-token depth/fit check passed at 21.01 decode tok/s (prompt 726.14 tok/s); total 52295 fits inside the 53248-token window. No allocation failure occurred during this check.

Run-owned presets: `~/.local/share/choose-a-local-llm/run-36/arete-q3km-ubatch256.ini` and `.../arete-q3km-ubatch256-c57344.ini`. Fit evidence: `~/.local/share/choose-a-local-llm/run-36/arete-load-attempt-1/`, `arete-load-attempt-2/`, `arete-ubatch256-check/`, and `arete-ubatch256-check-c57344/`. The official router was stopped only after confirming the Arete model was unloaded; a run-owned b12909 router serves the fallback config. The coordinator was informed at each failed attempt. No S5 row was active.

Deviation: Arete uses 57344 serving context / 53248 harness window and ubatch 256 instead of the planned 65536 / 61440 and default ubatch. Full GPU offload, weights, KV, effort, prompt, rubric and all other parameters are unchanged.

## arete-blind — closed 2026-12-04

Started 2026-12-04T04:29:39Z on the same pinned Arete GGUF and xhigh setup. This row uses the coordinator-authorized run-owned preset `~/.local/share/choose-a-local-llm/run-36/arete-q3km-ubatch256-c57344.ini`: q8_0, full GPU offload, no projector, one slot, Jinja, flash attention, fit off, reasoning budget 8192, serving context 57344, ubatch 256. Pi window 53248, generated keep 8192. Warmup and 52263-token fit check passed before the row. No scoring or site edit.

Ended 2026-12-04T06:05:34Z. Worker meta: complete; all 8 libraries checked off; 236 tool calls; 196 assistant messages; 6 compactions; no nudges; loop-check ok (worst tool-call shape ratio 0.38). `count-tool-calls.mjs` reports peak context 37178 / 53248. Score pending coordinator.

Worker worktree `/home/irae/code/mendel-bench-arete-27b-q3km-xhigh`, branch `arete-27b-q3km-xhigh-issue-13`, HEAD `7869e318`. Evidence `~/.local/share/choose-a-local-llm/run-36/runs/arete-27b-q3km-xhigh-blind-{events.jsonl,session.jsonl,session.html,meta.json,worker.json,loop.txt,install.log,runner.log,plan-before.json,plan-after.json}`; server `~/.local/share/choose-a-local-llm/run-36/arete-ubatch256-c57344-router.log`; memory `~/.local/share/choose-a-local-llm/run-36/arete-blind-memory.log`.

Deviation: worker metadata cannot discover context through router port 8888, but the loaded child `/props` returned 57344 and the full-context fit check passed.

## arete-guided — closed partial 2026-12-04

Started 2026-12-04 after blind close, without waiting for scoring. Same pinned Arete Q3_K_M/q8_0/xhigh identity and run-owned serving preset: context 57344, ubatch 256, one slot, full GPU offload, flash attention, fit off, reasoning budget 8192. Pi window 53248, generated keep 8192. `gh auth status` passed; live `/models` args and child `/props` still match; a 16440-token warmup completed before the worker.

Evidence path: `~/.local/share/choose-a-local-llm/run-36/runs/arete-27b-q3km-xhigh-guided-*`; server log `~/.local/share/choose-a-local-llm/run-36/arete-ubatch256-c57344-router.log`; warmup `~/.local/share/choose-a-local-llm/run-36/arete-guided-warmup.json`.

Deviation: same 57344 / 53248 and ubatch 256 fallback as Arete blind. The row did not reach a verifiable completion; no score is assigned.

### Guided-run stall diagnosis — 2026-12-04 08:25Z

The runner log records two tooling watchdog aborts: 07:57:38.839Z and 08:07:39.372Z, each explicitly `no events for 10 min, turn aborted`. Worker metadata records both as tooling nudges with zero output tokens; no model nudges, retries, or Pi respawns. The event stream has `compaction_start` markers at both times; metadata records 7 completed threshold compactions through 07:57:38Z. The run-watcher's 600-second silence probe answered, identifying the server as alive and thinking, not dead. No server error/OOM was observed.

This was consistent with a tooling/event-stream stall while the server continued long decode, near compaction; the underlying cause of the missing Pi events is not established. Do not call those watchdog events a server death or automatic model failure. No ad hoc prompt/sampler change was made. After the second watchdog abort, event activity resumed at 08:15:45Z and subsequent turns continued normally for a time, including server tasks 291634, 306052 and 307575. At 08:35:58.183Z the events file recorded a new `turn_start` after two `write` tool calls; no later completion or `agent_end` event exists.

At 08:37Z no guided `run-worker.sh`, `run-pi-rpc.mjs`, Pi RPC or llama-server process remained. Server log shows task 307575 completed, then task 308548 was cancelled during server shutdown; the server exited status 0 and unloaded Arete. This does not establish that the agent row completed: meta still has `end=null`, no `worker.json`, session export, loop verdict or plan-after file exists, and the events stream ends with a pending turn. The runner/controller's exact termination cause is unknown. The only available partial trace is `arete-27b-q3km-xhigh-guided-events.jsonl` (last event 08:35:58.183Z). The guided Mendel worktree `/home/irae/code/mendel-bench-guided-arete-27b-q3km-xhigh` remains on branch `arete-27b-q3km-xhigh-guided-v3-issue-13`, HEAD `1ae72a48`, with two untracked test files from the interrupted agent; preserve it and do not clean or relaunch it.

The Mendel runbook's dead-Pi respawn is an in-process recovery only. The runner/controller is gone, there is no retained session log or documented offline resume command, and `run-worker.sh` refuses the existing branch/worktree. Per instruction, do not create a duplicate row. Classify Arete guided as partial/blocked with no score, preserve all evidence, and proceed to S5 Q8 smoke.

## s5-q8-tool-smoke — passed 2026-12-04

Arete's owned router exited and unloaded its model after the guided controller disappeared. At 08:37Z no server process remained, the official `llama-router.service` was inactive, port 8888 was down, and the GPU was idle (1016 MiB used / 14923 MiB free). Restored the official router and used only its `[s5-nano-q8]` preset in `hardware/arrietty/models.ini`.

Use the pinned S5 Nano Q8 file from revision `5fd041274829d60aeeba1e2edc4aabb621a432e4`: 4,610,580,032 bytes, SHA-256 `f82c0edcb4fa74dc2db7246ef0532f23288943f9f88ec4066b77b1cba307354f`; it was already cached, so no download was needed. Matching runbook values: serving context 262144, harness window 258048, q8_0 K/V, one slot, full GPU offload, flash attention, Jinja and 8192 reasoning budget. `gh auth status` passed. Pre-block `/home` free space was 9.1 GiB; `MemAvailable` 24454180 kB; `SwapFree` 21375024 kB.

Smoke started 2026-12-04T08:47:14Z with `SMOKE_MENDEL_SITE_ID=s5-nano-q8`, `SMOKE_MENDEL_CONTEXT_WINDOW=258048`, model `s5-nano-q8`, level `high`, task `xtend`. The first 8-token load request ended `length` with no answer; a subsequent normal warmup returned `READY` with `finish_reason=stop`. Resolved router args confirmed `--ctx-size 262144`, q8_0 K/V, `--flash-attn on`, `--fit off`, `-ngl 999`, and `--parallel 1`. The smoke completed at 08:47:31Z: `SMOKE-MENDEL model=s5-nano-q8 level=high task=xtend window=258048 pi=1.8.0 calls=10 distinct=7 longest_run=1 loop=ok:1.00 compactions=0 splits=0 peak=4200 commits=1 clean=yes end=stop wall_s=17 verdict=pass`. The Q8 gate passed; both full S5 Q8 rows are eligible.

Evidence is retained under `~/.local/share/choose-a-local-llm/run-36/s5-q8-tool-smoke/` (warmups, resolved args, pinned Pi config, stdout and session JSONL, watcher/memory/router logs). The watcher and journal follower were stopped after the smoke. No output directory was removed. Prior S5 smoke failures were fixture Git/clean-tree failures, not model results.

## s5-q8-blind — closed partial/blocked 2026-12-04

The authorized S5 Q8 blind worker started at 2026-12-04T08:51:01.967Z with `s5-nano-q8`, high, `MENDEL_SITE_ID=s5-nano-q8`, window 258048, and the official router's 262144-context q8_0 configuration. The existing worker, watcher, and journal follower PID files are retained. At this wake the three recorded PIDs were no longer alive, and no worker/controller process remained. The official router and its S5 Q8 child remain active; they are not a substitute for a live worker.

The events JSONL stopped growing at 2026-12-04T08:52:38.258Z, size 2112039 bytes / 5981 lines. The final recorded activity is an assistant edit attempt in the Mendel worktree. Its tracked file `packages/mendel-core/tree-hash-walker.js` is modified; preserve `/home/irae/code/mendel-bench-s5-nano-q8-high`, branch `s5-nano-q8-high-issue-13`, and all output without cleanup or relaunch. The run metadata has `end=null`; no session export, worker summary, loop verdict, plan-after file, or completion event exists. The runner log contains only startup and the router-context-unverified warning. The watcher/memory log ends at 05:52:27 local time and records sampled GPU use; no watcher completion verdict was retained. This row is partial/blocked with no score. Do not infer tool counts, peak context, loop verdict, task completion, or a model failure from the incomplete event trace. Do not rerun this blind row as a duplicate.

Evidence paths: `~/.local/share/choose-a-local-llm/run-36/runs/s5-nano-q8-high-blind-{events.jsonl,meta.json,runner.log,install.log,plan-before.json}`; watcher and memory: `~/.local/share/choose-a-local-llm/run-36/s5-q8-blind-watcher.log` and `s5-q8-blind-memory.log`; partial Mendel worktree as above. The event trace and dirty worktree are preserved.

## s5-q8-guided — running

The Q8 tool-smoke pass opens this row. Started 2026-12-04T08:51:01.967Z. Benchmark checkout `/home/irae/code/mendel-benchmark` is at pinned runner commit `053e1164`; blind v1.1 uses the worker's pinned `benchmark-blind-base`. The existing S5-Q8 blind branch and worktree were absent before launch, so no row is being duplicated. Start with model `s5-nano-q8`, thinking `high`, `MENDEL_SITE_ID=s5-nano-q8`, `MENDEL_CONTEXT_WINDOW=258048`, and run-owned output/config roots under `~/.local/share/choose-a-local-llm/run-36/`. Before launch `gh auth status` passed, file SHA matched, official router status was loaded, and a real warmup returned `READY` with `finish_reason=stop`; resolved args still matched context 262144, q8_0 K/V, full GPU offload, flash attention, fit off, Jinja and one slot. Warmup: `~/.local/share/choose-a-local-llm/run-36/s5-q8-blind-warmup.json`. Worker, watcher and journal-follow PIDs are recorded in `~/.local/share/choose-a-local-llm/run-36/s5-q8-blind-{worker,watcher,journal}.pid`; latest confirmed events were streaming at 08:51:53Z with 13 tool starts and no nudges/compactions. Watcher log and memory are `s5-q8-blind-watcher.log` and `s5-q8-blind-memory.log` under the run-36 root.
