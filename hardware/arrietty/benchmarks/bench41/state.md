# Run 41 state

Run closed at `c7ba7a63`. The RTX and port 8888 are free. See the
[archive index](./results/README.md) for current evidence paths; the old
scratch paths in this log are historical. Guided `high` scoring is on hold.

Owner approved the [runbook](./AGENT.md) on 2026-12-08 and authorized the
Run 39 pause. Run the scored `xhigh` blocks first, then full EvalPlus and
both Mendel modes at `high` on the same configuration. Do not repeat the
smokes. Confirm the Run 39 checkpoint and GPU release before starting
Run 41 jobs.

## 2026-12-08 06:32 -03 — pinned inputs staged

Managed worktree verified at branch `run41`, commit
`6d15fa7842b2e3cbbc1309ca5991e3783d888cc9`; clean before this checkpoint.
Run 39 pause commit `ac4a77a43bb4c0734af8cb1750e629358ecae601` is clean.
Run 39 transient units are inactive; RTX 5060 Ti is 2 MiB used / 15,909
MiB free, 0% utilization, and port 8888 is closed. No Run 39 process or
GPU allocation was stopped by this runner.

The full preflight reported a false-positive GPU server match on its own
shell and generic macOS checks because this Linux machine has no machine
file. The NVIDIA compute list, process list, port check and user services
confirmed the Linux handoff was clear. `gh auth status` and Pi 1.8.0 pass.
Disk-only preflight passed for the worktree, cache, staging, output and
dependency paths. The files are split across filesystems: BF16 PLE and
trunk on home; shard 1, runtime and pack on `/mnt/models`. At checkpoint,
both filesystems report 95% used with more than 14 GB available; retain
the runbook's 10 GiB home reserve and stop before any projected write
crosses the 95% limit.

Pinned repo `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF`, revision
`57c1c9fe6aeb68330d48cbe970f17e514896ba88`, passed size and SHA-256 checks:
PLE 40,960,917,696 bytes, `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49`;
shard 1 15,537,914,144 bytes,
`6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033`.
Receipts: `/home/irae/bench-evidence/run41/pinned-inputs.*`. No alternate
weights were used.

Staged Strata v0.2.29 Control 0.1.77 (commit
`c6957016d3345de2c4e1c8121cbf5f11dc6e0250`) and Linux x86-64 CUDA 13
engine 0.1.77 separately from the handoff install. GitHub release digests
match the assets; every engine component matches `engine-component.json`.
Executable hashes and release metadata are under
`/home/irae/bench-evidence/run41/`. `strata doctor` reports terminal CLI
and monitor TUI ok. The RTX is PCI `00000000:01:00.0`, compute capability
12.0, NVIDIA driver 620.73.04; the release supports this architecture and
its minimum driver is 580.65.

Prepared with the release Control Python tools. Trunk is 15,051,128,128
bytes (1,021 tensors; 40 layers and 320 splits). The IQ3_XXS pack has
1,868,714,496-byte dense data and 1.74 GiB of expert arena; compatibility
BF16 converted 241 projections (0.63 GiB, max error 0.0156), leaving
expert and PLE bytes unchanged. The 40x256 profile is 81,944 bytes,
10,240 pairs. Control 0.1.77 omits the runbook's `make_profile.py`, so
used its bundled `write_uniform_profile` API to emit the STRP v1 profile.
The official v0.2.29 split and pack tools completed successfully. Prep
log and output hashes: `/home/irae/bench-evidence/run41/prep-v1.log` and
`prep-v1.exit`.

## 2026-12-08 07:30 -03 — expert-cache curve complete

The v6 guard source hash is
`e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`; it
was armed before each server and enforced `<2048 MiB` MemAvailable for 10
continuous seconds. The real-code speed corpus is the prior full-arena
file, SHA-256
`3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`;
probe source SHA-256 is
`8ff19b80f26e978cceec842ce4bc129d862cfd59f80ffa347e6b67eca79436d0`,
tool repository HEAD `204acec2eac642de14cbe8f0216dc807906014a4`.

Eight matched points completed at allocation 262144 / prompt target 260096.
The engine counted 260082 input tokens in each, generated 128 tokens at
`xhigh`, used zero cached prompt tokens and reported zero draft tokens. The
rendered Qwen4 header says `Reasoning effort is set to xhigh`; the request
and model alias were resolved and saved per cell. Actual cache points range
from 1.144 to 6.011 GiB; the selected point is 3.430 GiB actual
(3115 slots / 3,682,951,168 expert bytes), the smallest matched point at
90% or more of both safe peaks. Peak prefill/decode were 1913.4 / 94.8
tok/s; selected rates were 1809.2 / 91.5 with 2989 MiB minimum free.
Every cell passed the effective-p2048 gate. No fallback or speed cliff was
observed. The next ~100 MiB actual step was projected below the runbook's
300 MiB headroom floor and was not launched; no capacity-failure cell was
attempted.

Guard traces recorded scope swap peak 0 and engine VmSwap 0 on every point;
global host paging deltas, PSI, MemAvailable, process RSS and VRAM minima
are in `cache-curve.tsv`. Do not read this as zero global paging: host
`pswpin`/`pswpout` changed during some cells. The first two Control
profiles accidentally shared an engine-log destination; the combined
original, isolated per-cell logs and extraction provenance are retained.

Added `tools/placement_study_prefill_gate.py` and tests. It recognizes the
pre-allocation `a 2048-token chunk's prompt buffers need ...: N-token chunks`
line and checks later engine/Control request logs; downgraded or missing
positive effective prefill is `unmatched`, with raw diagnostics retained.
Six unit tests pass. Code commits: `30389eef84cface1afc5fcfe8b3e552714256262`
and `1c0cd76776ec6a10cd89e17db3470f304807de18`.

Evidence: `/home/irae/bench-evidence/run41/output/expert-cache-curve-v1/`.

## 2026-12-08 09:22 -03 — FP16 depth sweep complete

Kept the selected actual cache fixed at 3115 slots / 3,682,951,168 expert
bytes (3.430 GiB; 2725 requested slots), FP16 K/V and effective `p2048`.
Only `--max-context` changed between allocation profiles. The 1,048,576-token
GGUF/runtime context limit was not reached; the sweep stopped at the measured
VRAM floor instead.

Validated 16 depth targets from 4096 through 382976. All 16 thinking-off,
64-token sentinels returned exact `DUNE-3145-EMBER`; all 31 newly probed
speed/recall requests plus the reused 260096 speed receipt were matched at
positive effective prefill 2048. Every request had zero prompt reuse and
zero draft tokens, FP16 K/V, and unchanged whole-arena live VMA
12,110,307,328 bytes. Direct speed points used `xhigh` and 128 output tokens;
the 260096 speed receipt was reused from the matching cache-curve profile,
not repeated. The final clean point was allocation 385024 / target 382976:
382965 actual speed-input tokens, 1696.7 prefill / 85.8 decode tok/s,
382959 sentinel-input tokens, and 407 MiB minimum free VRAM.

The 8K refinement showed allocation 376832 / target 374784 at 579 MiB free,
then 385024 / target 382976 at 407 MiB free. The next planned allocation,
393216, projected 269 MiB free from the measured KV slope, below the 300 MiB
floor, so it was not started; no failure cell or OOM was attempted. This is
a headroom stop, not a model window or recall failure. Minimum measured host
`MemAvailable` was 10134.789 MiB, max full PSI avg10 was 4.58%, and both
scope swap and engine `VmSwap` stayed at zero. Global host paging deltas were
nonzero and are retained per request; the largest paired `pswpout` delta was
1402 pages. See the TSV rather than interpreting this as zero host paging.

The sweep tool repository is pinned at `204acec`; its `slow-context-creep`
runner reads macOS `vm_stat`, so the Linux sweep used the pinned Run 41 probe,
v6 guard, and per-request memory/arena snapshots. The failed remote
`/apply-template` attempt (HTTP 404) is retained; corpus preparation then
used the pinned local Strata tokenizer and template. Helper-source hashes,
allocation estimates, raw requests/responses, gate receipts, snapshots and
logs are retained under `/home/irae/bench-evidence/run41/output/fp16-depth-sweep-v1/`.
Aggregated results are `depth-sweep.tsv`; the offline verifier is
`summarize-depth-sweep.py`, with result `depth-sweep-validation.json`.

All depth-sweep server and guard units are stopped; NVIDIA reports no compute
process, 0% utilization, 2 MiB used, and port 8888 is closed. `/home` has
13 GiB free and `/mnt/models` 14 GiB free at 95% use; the 10 GiB home reserve
is preserved.

The coding smokes are complete; their configuration, outcomes and evidence
are recorded below. Next is full `xhigh` EvalPlus. Do not repeat the
completed depth sweep or coding smokes.

## Coding-smokes configuration — 2026-12-08

Selected server profile: the verified `ctx385024/config.json` (same 3.430-GiB actual cache, FP16 K/V, full host arena, `p2048`, direct PLE, no drafts). The clean depth is 382976 actual prompt tokens at allocation 385024. Strata preallocates the requested context, so the dynamic-allocation 5% margin does not apply. Round 382976 down to a 4096-token step: Pi `contextWindow=380928`. At this size compaction keep remains Pi's default 20000; do not set `maxTokens` or `reserveTokens`. Run ID/API alias: `qwen4-35b-a3b-gsq-iq3xxs-strata-f16`; use the existing `qwen4-35b-a3b-ud-iq3s-strata-int8` row only as a run-local Strata provider/thinking-map template. No site or data files are changed.

## 2026-12-08 — coding smokes complete

The 32-token xhigh reasoning diagnostic reached the cap; Control logged
`thinking budget reached (32 tokens): wrapping up the thinking`, and the
model emitted answer content. Its separate 1024-token total output cap
ended at `finish_reason=length`; this was not scored. The fixed four-problem
EvalPlus smoke then used temperature 0, xhigh, an 8192 reasoning budget and
16384 total output tokens. HumanEval/53, /45, /34 and /129 all passed base
and plus tests. It produced 2632 completion tokens, zero empty answers, and
all four responses ended with `stop` (50.5 s total). This subset is a smoke,
not a score; no paired baseline was run.

The isolated `xtend` Mendel smoke passed at xhigh. It made 7 distinct tool
calls, had no repeats, compactions or split turns, reached peak context 5019,
committed one clean change, and ended with the model's stop after 11 s. The
actual Pi config used the run-local alias, Strata loopback URL, xhigh map,
and window 380928. The provider route preflight returned `OK`.

The run-local Pi generator first omitted Strata's configured `api` and
`baseUrl`; Pi also required a key for the keyless local server. Updated
`tools/gen-pi-models.mjs` to copy only non-secret provider connection fields
and to add `no-key` for the local loopback Strata route. Fixed the fake
Mendel test setup path and hardware identity. `bash tests/test-mendel-smoke.sh`
now passes 79 checks; `node --check tools/gen-pi-models.mjs` passes. The
final server log still passes the positive effective-p2048 gate.

The v6 guard measured 407 MiB minimum free VRAM and 6916.68 MiB minimum
host `MemAvailable`; neither safety floor was crossed. Global host `pswpout`
increased by 1923 pages; scope and per-request memory evidence is retained.
Run-watch journals, guard traces, configs, requests, responses and smoke
outputs are under `/home/irae/bench-evidence/run41/output/coding-smokes-v1/`.
The Run 41 server and guard remain active for the next block; port 8888 is
listening and the GPU has 407 MiB free.

## 2026-12-08 — full xhigh EvalPlus complete

Full HumanEval+ at the same profile scored 160/164 base (reported pass@1
0.976) and 150/164 plus (reported pass@1 0.915). All 164 task IDs are unique.
No answer was empty. Active request time was 2174.4 s.

HumanEval/118 finished `length` at 16384 completion tokens with 257 reasoning
tokens: the total output cap cut the answer, not the 8192 reasoning budget.
It failed base tests. The rendered wrap-up sentence marked HumanEval/103,
/116 and /145 as forced. /103 and /116 passed plus; /145 failed base. The
remaining base failures are /32 and /108. Plus-only failures are /55, /63,
/76, /91, /99, /124, /132, /134, /141 and /151.

`benchmarks/thinking-budget.py count` confirms 164 answers, 3 forced and 0
empty. The final effective-prefill gate stayed matched at 2048. The run-watch
unit was stopped after success. Evidence is
`/home/irae/bench-evidence/run41/output/evalplus-xhigh-full/`.

Base 0.976 and the passed `xtend` smoke clear the Mendel gates. The verified
blind base is `5bc3d92151b171a493beea060d3f8c62f768369e`; the guided base is
`470429fc3c6c0b839ce08a6b9d1f5d625790decd`. `gh auth status` is valid for
`irae`.

## 2026-12-08 — blind xhigh Mendel complete

The worker finished with `end_reason=complete` from 13:44:35Z to 14:18:03Z.
The unit exited 0. The task worktree
`/home/irae/code/mendel-bench-qwen4-35b-a3b-gsq-iq3xxs-strata-f16-xhigh` is
clean at `f2bb8ebecfe8`, 18 commits after `5bc3d921`. All 8 library sections
in `TASKS.md` are checked. `count-tool-calls.mjs` reports 208 tool calls, 149
assistant messages, and peak context 162012. There were no compactions, no
turn timeout, and no repetition loop. Model nudges were 2; tooling nudges were
0. The loop check passed at a worst thinking ratio of 0.32. No score was
written. Evidence is
`/home/irae/bench-evidence/run41/output/mendel-blind-xhigh/`. Next is guided
`xhigh` Mendel.

## 2026-12-08 — guided xhigh stopped by the host guard

Guided v3.1 started at base `470429fc` and reached task 7/8 (`tmp`) with a
197,004-token prompt. At 15:04:24Z guard v6 stopped
`run41-coding-smokes-server.service` with status 120. Its stop reason was
`MemAvailable` 227.2 MiB strictly below 2048 MiB for 10.04 s. The guided unit
peaked at 9.0G RAM beside Strata at 17.1G. The last successful turn was
`toolUse` at 15:04:09Z, 233 tokens. Pi then got `ECONNREFUSED` until all 10
tooling nudges were spent. The worker exited 0 at 15:07:32Z with
`tooling_budget_exhausted`. The GPU was idle and port 8888 was closed. The
interrupted checkout and branch stay in place. The snapshot is
`/home/irae/.local/share/choose-a-local-llm/evidence/run41-stall-snapshot-20261208-121100/`.

The watch stayed active after the death because `RUNWATCH_GPU_PROCESS` was
`python3.12` and `RUNWATCH_OUTPUT` was `worker.log`, which does not grow
during the run. The retry uses `strata` and the live events file. One retry
only. A second guard stop moves the run to `evalplus-high`.

## 2026-12-08 17:07 -03 — evalplus-high resumed

Segment 1 stays intact: HumanEval/0 through /48, 49 answers, active
`wall_s` 424.8 s. The 12:29–17:06 pause is not part of the score time.
Final active time is the sum of `wall_s` over all 164 finish rows.
Resume started at HumanEval/49. Samples and `finish.jsonl` were not
truncated. `codegen.part1.log` keeps the first segment.

## 2026-12-08 — watcher change needs review

`benchmarks/run-watch.sh` now adopts the compute process that actually
holds the GPU when the configured name holds none, and it follows a
sibling `*-events.jsonl` when the output file is `worker.log`. The live
guided resume watcher was swapped to this script with the old wrong name
`python3.12`, so the new path is what is running. This change needs a
later code review by the coordinator or another high-tier model. It is
not a scored result.

## 2026-12-08 17:25 -03 — guided xhigh resume complete

The reopened session ended `complete` at 20:25:59Z. Eight library boxes
are checked, the tip is `691243d9636d`, and the tree is clean. Peak
context is 232679. The loop check passed. The stall is excluded. Next is
the preserved EvalPlus `high` partial, 108 answers, active wall 908.9 s.

## 2026-12-08 — runner rule

Keep the GPU busy and do not let a job die unnoticed. Report each partial
or completed block with the standard line from `docs/agents/status-lines.md`.
Report every completed block or blocker to the coordinator. This comes
before notes and cleanup.

## 2026-12-08 17:55 -03 — evalplus high complete

164 problems, base 156/164 (0.951), plus 147/164 (0.896), 0 empty, 3
forced. Active `wall_s` is 1718.9 s. The pause is excluded. Blind `high`
Mendel was already running when this was checked, so no second copy was
started.

## 2026-12-08 — guided xhigh retry stopped by the host guard

The one allowed retry started at 12:13:41-03 on base `470429fc` with a fresh
`-retry` checkout. Guard v6 stopped `run41-coding-smokes-server.service`
with status 120 at 12:14:26-03. A restart at 12:14:37-03 was stopped again
at 12:15:23-03, status 120. `stop-reason.txt` (mtime 12:15:22-03) reads
`MemAvailable` 1464.6 MiB strictly below 2048 MiB for 10.04 s. Run-watch
exited 42 at 12:14:31-03 because Strata held 0 MiB of VRAM. The events file
froze at 1,392,546 bytes and 3794 lines at 12:18:16-03. The worker then
exited after `tooling_budget_exhausted` (`ECONNREFUSED`, loop verdict ok,
worst text ratio 1.00). The task checkout is still `470429fc` with no
commits. GPU idle, port 8888 closed. Evidence stays at
`/home/irae/bench-evidence/run41/output/mendel-guided-xhigh-retry/`. Next is
`evalplus-high` on the same serving config.

## 2026-12-08 — blind xhigh Mendel attempt complete, unscored

`run-worker.sh qwen4-35b-a3b-gsq-iq3xxs-strata-f16 pi blind xhigh` finished
`complete` at 14:18:03Z. Base tag `benchmark-blind-base` resolved to
`5bc3d92151b171a493beea060d3f8c62f768369e`. The task branch tip is
`f2bb8ebecfe8cdc2ad153589a6bb6e73258266cd`. Loop verdict `ok` (worst ratio
0.32 on thinking). Pi 1.8.0 used `xhigh`, window 380928, keep default, and
the Strata loopback alias. Peak context was 162012. The session had 208 tool
calls, 149 assistant messages, 2 model nudges, 0 compactions, and 91344
output tokens over 33.5 min. `TASKS.md` marks every issue-13 item and the
final suite checkpoint done. This runner does not score the row. Evidence is
`/home/irae/bench-evidence/run41/output/mendel-blind-xhigh/`. Next is guided
`xhigh` Mendel on base `470429fc`.

## 2026-12-08 17:55 -03 — evalplus-high complete

`run41-evalplus-high.service` exited after `=== done: run41-high ===`.
All 164 finish rows remain. Sum of `wall_s` is 1718.9 s. The 12:29–17:06
stall is excluded. pass@1 is 0.951 base (156/164) and 0.896 plus
(147/164). No sample was empty; every finish reason was `stop`. HumanEval
jsonl and `finish.jsonl` were not deleted. Evidence is
`/home/irae/bench-evidence/run41/output/evalplus-high-full/run41-high/`.
Next is blind `high` Mendel. The server, guard and port 8888 stay up.

## 2026-12-08 18:36 -03 — blind high Mendel complete, unscored

The blind worker completed from base `5bc3d921` at 21:36:40Z. All 8/8
library items are checked. Branch
`qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-blind-v1.2-issue-13` is 18
commits after base at `99c27aec8f10`; the worktree is clean. The session
has 198 tool calls, peak context 157825/380928, no compactions or nudges,
and loop verdict `ok` (worst ratio 0.42 on tool calls). Active time was
28.1 minutes. This attempt is unscored. Evidence is
`/home/irae/bench-evidence/run41/output/mendel-blind-high/`.

The worker exited successfully while its scoped watcher remained active.
The watcher had adopted the events JSONL and answered three real-completion
probes; no failed probes or death signature occurred. At discovery, Strata
was still healthy but idle at 0% GPU. The stale blind watcher was stopped,
and guided `high` was started immediately; its fresh watcher and the v6
guard are active. Guided worker reached the Pi RPC startup, and the events
JSONL is growing. No duplicate worker was started.

## 2026-12-08 20:13 -03 — guided high complete; retry-sweep closed

The guided `high` worker exited 0 (`run-worker.sh` journal says `done`),
with `end_reason=complete`. Events JSONL grew to 46,371,815 bytes and 3,925
lines, ending in `agent_settled` with `aborted=false`; its session JSONL and
HTML, metadata, plans, runner log, task checklist and worker JSON are
preserved. All eight library sections are checked in `TASKS.md`. The task
branch `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-guided-v3.1-issue-13` is
clean at `5fadccfc765aeb816cb6dd1b493d038cc45fbe00`. Count tool reports 299
tool calls, 246 assistant messages and peak context 235092/380928. The loop
verdict is `ok` (worst ratio 0.28 on tool calls). This run is unscored; no
score is claimed. Evidence was archived to
`/home/irae/.local/share/choose-a-local-llm/evidence/mendel-guided-high/`.
The scoped watcher exited cleanly with status 0 after close. Guard v6 source
hash remains `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`.

At retry-sweep, no external blocker was cleared for another attempt, and
there is no queued independent GPU job. The interrupted guided-xhigh rows
remain preserved and unscored; this heartbeat did not duplicate or retry a
worker. The block is closed and Run 41 is closed. No site or data files
were changed.
