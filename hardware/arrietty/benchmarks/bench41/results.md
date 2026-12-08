# Run 41 results

## Expert-cache curve — fixed allocation 262144 / target 260096

Strata v0.2.29 / engine 0.1.77; full pinned host arena, FP16 K/V,
`p2048`, direct PLE, no active drafts, `xhigh`, preserved thinking,
128 output tokens and zero prompt reuse. All eight tested cells passed the
prefill gate with positive effective `2048`; the parser found no startup or
later request-log downgrade. The common real-code corpus hash is
`3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`.
The target was 260096; the engine counted 260082 input tokens in every cell.

| Actual GPU cache | Requested / actual slots | Actual expert bytes | Prefill / decode tok/s | TTFT (s) | Min free VRAM (MiB) | Gate |
|---:|---:|---:|---:|---:|---:|---|
| 1.144 GiB | 909 / 1039 | 1,228,464,128 | 1672.9 / 74.9 | 155.52 | 5323 | matched p2048 |
| 2.287 GiB | 1817 / 2077 | 2,455,724,032 | 1739.3 / 83.7 | 149.62 | 4161 | matched p2048 |
| 3.430 GiB | 2725 / 3115 | 3,682,951,168 | 1809.2 / 91.5 | 143.88 | 2989 | matched p2048 |
| 4.572 GiB | 3632 / 4152 | 4,909,039,616 | 1841.1 / 91.3 | 141.38 | 1821 | matched p2048 |
| 5.716 GiB | 4541 / 5191 | 6,137,503,744 | 1902.3 / 93.4 | 136.83 | 649 | matched p2048 |
| 5.816 GiB | 4620 / 5281 | 6,244,671,488 | 1908.5 / 94.3 | 136.39 | 547 | matched p2048 |
| 5.913 GiB | 4698 / 5371 | 6,349,512,704 | 1911.6 / 94.8 | 136.17 | 447 | matched p2048 |
| 6.011 GiB | 4776 / 5460 | 6,454,722,560 | 1913.4 / 93.1 | 136.04 | 347 | matched p2048 |

The selected cache is **3.430 GiB actual** (3115 slots, 3,682,951,168
expert bytes): the smallest matched point above 90% of both safe peaks
(1913.4 prefill / 94.8 decode tok/s). The 90% floors are 1722.1 / 85.3
tok/s; the selected point reaches 1809.2 / 91.5 with 2989 MiB minimum free.
No p2048 speed cliff or downgrade was observed. The next ~100 MiB actual
step was projected below the 300 MiB headroom floor and was not launched.
No capacity-failure cell was attempted.

Host/scope memory, paging deltas, PSI, exact cache bytes, request timings and
prefill-gate receipts are in
`/home/irae/bench-evidence/run41/output/expert-cache-curve-v1/cache-curve.tsv`.
The full-range plot, upper-edge zoom and selection receipt are alongside it.
The first two Control profiles accidentally shared an engine log destination;
the original combined log and per-cell extraction provenance are retained in
their evidence directories. All remaining per-cell logs are isolated.

## FP16 depth sweep — selected cache, escalating allocation

Locked the selected 3.430 GiB actual cache (3115 slots / 3,682,951,168
expert bytes), full host arena, FP16 K/V, direct PLE and `p2048`. Only
`--max-context` changed across allocations. Speed probes used `xhigh`, 128
tokens and zero prompt reuse; each depth had a separate thinking-off,
64-token exact sentinel. The 260096 speed point reuses the matching cache
curve receipt at allocation 262144. All 16 sentinels returned
`DUNE-3145-EMBER`; every direct request passed the effective-p2048 gate,
reported zero cached prompt tokens and zero draft tokens, and kept the arena
VMA at 12,110,307,328 bytes.

| Allocation / target | Actual speed prompt | Prefill / decode tok/s | Sentinel prompt | Exact | Min free VRAM (MiB) |
|---:|---:|---:|---:|:---:|---:|
| 262144 / 4096 | 4082 | 1349.2 / 98.9 | 4086 | yes | 2989 |
| 262144 / 16384 | 16380 | 2098.8 / 104.4 | 16384 | yes | 2989 |
| 262144 / 32768 | 32751 | 2075.5 / 100.8 | 32754 | yes | 2989 |
| 262144 / 65536 | 65529 | 2034.7 / 99.5 | 65533 | yes | 2989 |
| 262144 / 98304 | 98287 | 1981.2 / 101.1 | 98290 | yes | 2989 |
| 262144 / 131072 | 131072 | 1942.6 / 97.8 | 131061 | yes | 2989 |
| 262144 / 163840 | 163840 | 1913.3 / 99.5 | 163827 | yes | 2989 |
| 262144 / 196608 | 196591 | 1873.0 / 97.9 | 196598 | yes | 2989 |
| 262144 / 229376 | 229375 | 1849.3 / 95.9 | 229361 | yes | 2989 |
| 262144 / 260096 | 260082 | 1809.2 / 91.5 | 260087 | yes | 2989 |
| 294912 / 292864 | 292847 | 1778.7 / 86.5 | 292850 | yes | 2299 |
| 327680 / 325632 | 325616 | 1748.4 / 86.7 | 325622 | yes | 1611 |
| 360448 / 358400 | 358396 | 1716.1 / 84.9 | 358388 | yes | 923 |
| 368640 / 366592 | 366591 | 1710.4 / 82.7 | 366572 | yes | 751 |
| 376832 / 374784 | 374778 | 1707.3 / 84.7 | 374782 | yes | 579 |
| 385024 / 382976 | 382965 | 1696.7 / 85.8 | 382959 | yes | 407 |

The final 8K refinement stopped at allocation 385024 / target 382976 with
407 MiB minimum free VRAM and 85.8 decode tok/s. The next allocation,
393216, was not started: the pinned FP16 KV slope projected only 269 MiB
free, below the 300 MiB floor. This is a safety stop, not a measured OOM,
recall failure, speed cliff, or model-window limit. The 1,048,576-token
advertised context limit was not reached.

Across the requests, minimum `MemAvailable` was 10134.789 MiB; maximum full
PSI avg10 was 4.58%. Scope swap and engine `VmSwap` remained zero, while
host paging deltas were nonzero (largest paired `pswpout`: 1402 pages).
Per-request host paging, PSI, RSS, PLE I/O, corpus hashes, actual cold input,
cache, arena, request, gate, and memory evidence is retained in
`/home/irae/bench-evidence/run41/output/fp16-depth-sweep-v1/depth-sweep.tsv`
and its per-cell directories. The offline verifier passed all 16 points:
`depth-sweep-validation.json`.

## Coding smokes — xhigh, selected profile

Used the selected cache, full BF16 PLE arena, FP16 K/V, effective `p2048`,
no drafts, and allocation 385024. The last clean prompt was 382976; the
run-local Pi window is 380928 (floor to a 4096-token step). Pi keeps its
default 20000-token compaction budget and has no `maxTokens` or
`reserveTokens` override. The final post-smoke gate remained matched at
positive effective `p2048`.

The reasoning-cap diagnostic used xhigh with a 32-token reasoning budget.
Control logged `thinking budget reached (32 tokens): wrapping up the
thinking` and the model emitted answer content. The diagnostic's separate
1024-token total output limit ended with `finish_reason=length`; it was not a
score. The four-problem EvalPlus smoke then used temperature 0, xhigh,
8192 reasoning tokens and 16384 total output tokens. All four problems
passed both base and plus tests, with no empty outputs and `stop` finishes:

| Problem | Completion tokens | Reasoning tokens | Base / plus |
|---|---:|---:|---|
| HumanEval/53 | 610 | 121 | pass / pass |
| HumanEval/45 | 208 | 23 | pass / pass |
| HumanEval/34 | 369 | 39 | pass / pass |
| HumanEval/129 | 1445 | 370 | pass / pass |

The smoke produced 2632 completion tokens in 50.5 s. It is a smoke, not a
score, and has no paired baseline verdict. Mendel's isolated `xtend` smoke
passed: 7 distinct tool calls, no repeated call, no compaction or split,
peak context 5019, one clean commit, and model stop in 11 s. It used the
run-local alias `qwen4-35b-a3b-gsq-iq3xxs-strata-f16`, xhigh mapping, the
loopback Strata route, and Pi window 380928.

The run-local generator initially omitted the custom Strata provider's
`api` and `baseUrl`; Pi then required an API key even though Control reports
`api_key=false`. `tools/gen-pi-models.mjs` now copies only the provider's
non-secret connection fields and adds the local `no-key` placeholder for
this loopback route. The Pi route preflight returned `OK`. The existing
Mendel smoke test fixture also used the wrong setup path and omitted its
hardware identity; the fixture now matches the generator. `bash tests/test-mendel-smoke.sh`
passes all 79 checks, and `node --check tools/gen-pi-models.mjs` passes.
No site or data files changed.

The v6 guard recorded 407 MiB minimum free VRAM and 6916.68 MiB minimum
host `MemAvailable`; it did not reach the 300 MiB VRAM or 2048 MiB host
floor. Global `pswpout` rose by 1923 pages during the server lifetime; this
is retained in the guard snapshots, not interpreted as zero host paging.
Evidence is under
`/home/irae/bench-evidence/run41/output/coding-smokes-v1/`, including
both smoke logs, Pi config/session, request/response, guard snapshots,
run-watch journals, and the final prefill-gate receipt.

## EvalPlus full — xhigh

Same selected server profile and alias, temperature 0, explicit `xhigh`,
8192 reasoning tokens and 16384 total output tokens. The run covered all
164 HumanEval+ problems once. Reported pass@1 is **0.976 base** (160/164)
and **0.915 plus** (150/164). Active generation time was 2174.4 s; the
service wall was 37 min 51 s, including evaluation.

No sample was empty. Finish reasons were 163 `stop` and one `length`:
HumanEval/118 reached the 16384 total-output cap after only 257 reasoning
tokens, so the answer itself exhausted the cap. It failed the base tests.
The thinking-budget audit, using the rendered wrap-up sentence, found three
forced answers: HumanEval/103, /116 and /145. All three stopped after the
wrap-up. /103 and /116 still passed plus tests; /145 failed base tests.
The other base failures are /32 and /108. Plus-only failures are /55, /63,
/76, /91, /99, /124, /132, /134, /141 and /151.

The final server log remained matched at effective prefill 2048. Evidence:
`/home/irae/bench-evidence/run41/output/evalplus-xhigh-full/run41-xhigh/`.

## Mendel guided xhigh — guard stop, unscored

The first guided attempt is not a score. Guard v6 stopped Strata at
15:04:24Z because host `MemAvailable` stayed under 2048 MiB for 10.04 s.
The worker then exhausted 10 connection-refused tooling nudges and ended
`tooling_budget_exhausted` at 15:07:32Z. The checkout, branch, and evidence
stay at `/home/irae/bench-evidence/run41/output/mendel-guided-xhigh/`. A
snapshot is
`/home/irae/.local/share/choose-a-local-llm/evidence/run41-stall-snapshot-20261208-121100/`.

## Mendel guided xhigh retry — second guard stop, unscored

The single retry is not a score. Guard v6 stopped Strata twice during it
(12:14:26-03 and 12:15:23-03, both status 120). The recorded stop reason is
host `MemAvailable` 1464.6 MiB under 2048 MiB for 10.04 s. The worker ended
`tooling_budget_exhausted` at 12:18:16-03. The checkout stayed at
`470429fc` with no task commits. Evidence is
`/home/irae/bench-evidence/run41/output/mendel-guided-xhigh-retry/`.

## Mendel guided xhigh — resumed, unscored

The stalled session was reopened on the same checkout. It ended
`complete` at 20:25:59Z. All 8 library boxes are checked. The branch tip
is `691243d9636d`, 18 commits after `470429fc`. The worktree is clean.
Peak context on the original session is 232679 of 380928. Tool calls are
219. The loop check passed. The stall from 15:04Z to 20:17Z is not
counted. Active time is about 51 minutes. No score is claimed. Evidence is
`/home/irae/bench-evidence/run41/output/mendel-guided-xhigh-resume/`.

## EvalPlus full — high

Same selected server profile and alias, temperature 0, explicit `high`,
8192 reasoning tokens and 16384 total output tokens. The run covered all
164 HumanEval+ problems once. Reported pass@1 is **0.951 base** (156/164)
and **0.896 plus** (147/164). Active generation time is the sum of
`wall_s` over 164 finish rows: **1718.9 s**. The 12:29–17:06 pause is not
included. No sample was empty. Every finish reason was `stop`.

Base failures are /32, /93, /97, /108, /110, /118, /145 and /163.
Plus-only failures are /55, /76, /91, /99, /124, /132, /134, /141 and
/151. Samples and `finish.jsonl` were not truncated across the resume.
Evidence:
`/home/irae/bench-evidence/run41/output/evalplus-high-full/run41-high/`.

## Mendel blind high — unscored

The blind worker ended `complete` at 21:36:40Z from base
`5bc3d92151b171a493beea060d3f8c62f768369e`, with all eight library items
checked. The task branch is `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-blind-v1.2-issue-13`, 18 commits after base. Peak context was 157825/380928, with 198 tool calls and no nudges. The loop check passed (worst ratio 0.42). Active run time was 28 minutes. No score is claimed. Evidence:
`/home/irae/bench-evidence/run41/output/mendel-blind-high/`.

## Mendel blind xhigh, unscored

The isolated task checkout started at `benchmark-blind-base`
(`5bc3d921`). The worker exited 0 after 33.5 minutes. `TASKS.md` records
all eight dependency replacements and a final green suite. Raw session,
events, prompt, and tests stay under
`/home/irae/bench-evidence/run41/output/mendel-blind-xhigh/` for
coordinator-routed scoring. No Mendel points are claimed in this file.

## Mendel guided high — unscored

The guided worker completed from base `470429fc` with all eight library
sections checked. Its clean task branch is
`qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-guided-v3.1-issue-13` at
`5fadccfc765aeb816cb6dd1b493d038cc45fbe00`. The session contains 299 tool
calls, peak context 235092/380928, 246 assistant messages, and loop verdict
`ok` (worst ratio 0.28 on tool calls). It is unscored; no score is claimed.
Evidence, including events JSONL, session JSONL/HTML, metadata, task list,
plans, runner log and worker JSON, is archived at
`/home/irae/.local/share/choose-a-local-llm/evidence/mendel-guided-high/`.
Run-watch stopped cleanly after worker completion. At retry-sweep, no
external blocker was cleared for retry and no independent GPU job remained
queued. The guided-xhigh interrupted attempts remain preserved; no retry
worker was duplicated or started. Run 41 is closed.
