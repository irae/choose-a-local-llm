# Run 41: ISTA Qwen4 cache curve, FP16 ceiling, and coding quality

Owner approved Run 41 on 2026-12-08. Do not download or start Run 41 jobs
until the Run 39 pause and GPU release are verified. From the runner's
first action, arm a 20-minute heartbeat bound to the runner's own T3
thread. Run 39 forwarded scheduled child completions to the coordinator,
so use a **top-level runner**. **Always launch long-running benchmark
jobs in the background** (transient user systemd unit or background task)
and end the turn immediately after arming the wakeup; never block the
turn in the foreground, or the runner cannot receive heartbeats or user
messages. At each wakeup or step boundary, check real output growth, not
just process liveness, and post **one short line** in the runner thread
only. Stop the timer on close.

- pinned-inputs
- expert-cache-curve
- fp16-depth-sweep
- coding-smokes
- evalplus-full
- mendel-blind
- mendel-guided
- evalplus-high
- mendel-blind-high
- mendel-guided-high
- retry-sweep

## Handoff and fixed controls

After approval, the coordinator pauses Run 39 at a checkpoint. Do not
start a new Run 39 cell while pausing. Finish the in-flight sweep cell, or
stop EvalPlus at its next verified problem checkpoint. Pause a Mendel
attempt only at an audited resume point; otherwise let that attempt
finish. Never discard a resumable attempt.
Save the completed cells, job status, evidence paths and exact next action;
commit the checkpoint in Run 39, disarm its continuation timer, and stop
only its owned processes. Verify release of the RTX and port 8888 before
starting Run 41. Preserve Run 39's worktree, files and configuration. It
stays paused until the coordinator hands the GPU back.

Verify the assigned clean `run41` worktree. For a manual start, use
`git worktree add -b run41 ../choose-a-local-llm-run41 master` after the
kit is committed, then `cd` into it. Read [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md), [common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`.
Run preflight first there. Use transient user systemd jobs outside T3's
scope, with bounds, logged exit status, and a fresh evidence directory per
attempt. One RTX server on `127.0.0.1:8888`. No Mac, unrelated jobs,
router changes, sudo, work in the owner's Mendel checkout, or files in
`/tmp`. Commit only this kit at each block close. No push or publication.
Send the coordinator completed results or actionable gates, not progress.

Fixed for this run: Strata **FP16 K and V in VRAM**, one slot, text only,
`p2048`, no prefill borrowing, one prompt checkpoint, conversation cache
off, no KV grow/offload, no drafter (including suffix/lookup), and the BF16
n-gram direct from SSD. FP16 is the owner's quality-first test arm, not a
KV format shootout. Full host arena means **every routed expert stays
resident and pinned in RAM**, including those duplicated in the fixed-size
adaptive GPU cache. No partial complement, expert mmap/file fallback,
expert re-quantization or KV substitution. Use the native arena without
`--resident-experts`, `--resident-budget-gib` or `--mmap-experts`; set
`STRATA_ARENA_PIN_GIB=0`, `STRATA_ARENA_RELEASE=0`,
`STRATA_ARENA_RAM_FALLBACK=0` and `STRATA_ARENA_FALLBACK_RESIDENT=0`.
Record the effective adaptive refill policy and keep it fixed. Verify
whole-arena CUDA registration, live resident bytes before and after each
probe, zero expert-file fallback, actual FP16 K/V, effective cache bytes
and `p2048`, no active speculation, and direct PLE reads. Do not infer
placement from requested flags or aggregate SSD read counts.

Use Linux guard v6 from Run 37 (`observe-pressure-v6.py` under
`/mnt/models/bench37-recovery-20261206-095546-uXnb/`, verify policy):
`MemAvailable` strictly below 2 GiB for 10 continuous seconds. Do not
inherit an 8 GiB RAM startup reserve. Log peak VRAM in prefill and decode,
MemAvailable, process swap, global paging deltas, PSI and expert/PLE I/O.
Keep at least 300 MiB measured VRAM free on the final serving config.
Host OOM, GPU Xid/reset, or SSD I/O faults stop the run; do not count
these as a cache-size or context limit. Record and reject fallback or
prefill changes. After each server start check health/model ID and send
one discarded short warmup. Do not add a separate workload-sized gate
on a configuration that has a matching sweep result. Use exactly one
scoped `benchmarks/run-watch.sh` per smoke or scored attempt; point it to
the live server log, growing output and NVIDIA process. Keep the v6
safety guard distinct. Sweeps use their own liveness evidence.

## pinned-inputs

Use `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` at
`57c1c9fe6aeb68330d48cbe970f17e514896ba88`. The BF16 n-gram is the exact
checkpoint table [ISTA used](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF).
Verify both sizes and SHA-256 hashes before use:

| Path | Bytes | SHA-256 |
|---|---:|---|
| `Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf` | 15,537,914,144 | `6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033` |
| `ngram/Qwen4-35B-A3B-ngram-BF16.gguf` | 40,960,917,696 | `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49` |

Run `tools/preflight.sh --disk-only` with actual worktree, cache, temporary
staging, output and dependency-store paths. Budget 56.50 GB for the two
inputs in the default Hugging Face cache, 15.05 GB for the trunk, about
1.8 GB for the pack, release assets and their extraction, and a 10 GiB
reserve. Always fetch with plain `hf download <repo> <file> --revision <rev>`
(never pass `--cache-dir`, `--local-dir`, or `HF_HOME` overrides). Recheck
projected utilization (at most 95%) and reserve on each filesystem. If the
default cache filesystem lacks space, stop and report rather than routing
model downloads elsewhere. A hash-identical cache hit is reusable. Do not
delete prior evidence or use a smaller PLE to make this fit. On ENOSPC,
stop and report.

Stage [Strata v0.2.29](https://github.com/Niko1221/Strata/releases/tag/v0.2.29)
Control 0.1.77 and Linux x86-64 CUDA 13 engine 0.1.77 separately from the
handoff install. Verify release asset digests and record executable hashes,
resolved config and CUDA device. Use the [GSQ-RCO recipe](https://github.com/Niko1221/Strata/blob/v0.2.29/docs/QWEN4_35B.md#14-ista-das-gsq-rco-files-iq2_s-iq3_xxs-iq3_s):
`qwen4_split_gguf.py --gguf "$SHARD1" --out "$TRUNK"`,
`iq_pack.py --gguf "$TRUNK" --out "$PACK" --compat-bf16`, then
`make_profile.py --no-base --n-layer 40 --n-expert 256 --out "$PROFILE"`.
Use the release tools and byte-exact expert layout. Serve with `--pack
$PACK --native $TRUNK --native-dense-gguf $TRUNK --ple-gguf $PLE
--ple-io direct --expert-profile $PROFILE --expert-cache $SLOTS --kv fp16
--max-context $CTX --prefill 2048 --no-prefill-borrow --prompt-cache 1
--conversation-cache-mib 0 --suffix-draft 0 --lookup-max-t 0` through
Control with `drafting: off`. Verify the release's effective no-draft
settings, do not rely on `--spec` alone. Set `ID` to
`qwen4-35b-a3b-gsq-iq3xxs-strata-f16` and use that alias throughout.

## expert-cache-curve

Use the [tiered placement method](../../../../site/method/speed-and-memory.md#tiered-placement-and-gpu-cache-sizing)
and the prior full-arena run's real-code corpus and probe procedure in
`/mnt/models/strata-full-ram-gap-20261206-195038-MoYE/`. Record corpus hash
and probe/tool revision. Freeze the allocation at 262144 and prompt target
at 260096 for this curve; only GPU cache size changes. If this does not
qualify at 1 GiB for a CUDA capacity reason, restart the curve at 131072
allocated / 129024 target, then 65536 / 63488 if necessary. Keep attempts
at different depths in separate series. Speed requests: 128 generated
tokens, zero prefix reuse, fixed seed, `xhigh`, preserved thinking,
temperature 1, top-p 0.95, top-k 20, min-p 0. `xhigh` matches ISTA's
quality evaluation; verify the rendered Qwen4 header and the resolved
request, not just the requested effort. Do not silently use `high`.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

1. Start at 1 GiB and take every additional 1 GiB step that fits. Derive
   requested slots from this pack; plot **actual allocated GPU expert
   bytes**. Measure prefill and decode separately plus TTFT and minimum
   free VRAM. Do not use the old Unsloth slot counts or rates as targets.
2. When peak free VRAM reaches 1.5 GiB or the next 1 GiB step would cross
   the headroom floor, switch to approximately **100 MiB actual** steps.
   Record rounding and skip duplicate allocations. If a coarse step hits
   a limit first, fill the gap above the last safe coarse point in fine
   steps where safe. Keep the measured drop separately from unmatched
   boot failures and prefill downgrades. At most one clean CUDA allocation
   OOM per sizing axis; after it, stop upward probing on that axis. If
   there is no speed cliff before the capacity stop, report that, not a
   guessed cliff.
3. Use only matched points with at least 300 MiB peak free. Compute each
   point's prefill and decode fractions of their respective safe peaks.
   Select the smallest measured cache at or above **90% in both**. If none
   qualifies, take the point with the highest lower fraction, breaking
   ties toward the smaller cache. Exclude cliff, fallback and unsafe
   points. This makes **3.0 GiB a hypothesis, not a target to force**.
   Save the full-range plot and upper-edge zoom, plus the chosen point,
   both peak rates, and any cliff bracket. Mark boot limits and invalid
   cells separately from the speed lines.

## fp16-depth-sweep

Lock the curve's selected actual GPU cache and keep full pinned RAM and
FP16 K/V. Measure cold speed and a separate thinking-off/64-token exact
sentinel on real code at 4K, 16K, 32K, 64K, 96K, 128K and in 32K increments
above that, with output/template headroom. Pull the sweep tool once and
record its hash as the checklist specifies. If the allocation, input and
all fixed settings match the cache curve, reuse its speed receipt, not a
second near-limit speed request. Verify exact recall separately.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

If the selected cache passes at its reference allocation, raise explicit
FP16 allocation in 32K steps and test cold speed plus recall near each
new upper bound. Cap growth at the lower of the GGUF's advertised context
and the release's supported allocation; no custom RoPE settings. At the
first memory, recall or speed stop, refine between the last clean and
first failed targets in 8K steps if safe. Mark declines, HTTP window limits
and device-memory failures separately. A clean depth needs zero prefix
reuse, no fallback, exact recall, at least 8 decode tok/s and at least
300 MiB free at peak. Record allocation separately from actual cold input.
Preserve valid lower rungs. Keep the largest verified usable allocation
and derive the Pi window from the last clean rung with output/template
headroom and the method's rounding and keep budget; no Pi `maxTokens` or
`reserveTokens` overrides. Do not resize cache or change KV to grow context.

## coding-smokes

Use [Quality](../../../../site/method/quality.md) and
[Agent Coding](../../../../site/method/agent-coding.md). Keep one selected
configuration through smokes and scores. Run the fixed four-problem
`benchmarks/evalplus-smoke.py` with `SMOKE_OUT` set outside the repo, then
`benchmarks/mendel-smoke.sh` on `xtend` in an isolated fixture. Verify the
API really uses greedy temperature 0 for EvalPlus, `xhigh` reasoning, a
server-side 8192 reasoning budget and 16384 total output tokens. Confirm
the forced-answer path with a small diagnostic cap before scoring. Treat
an ineffective cap or silent effort/temperature change as a harness
blocker. The four-problem subset is a smoke, not a score or substitute for
full EvalPlus. A model-caused `xtend` failure blocks Mendel, not EvalPlus.
No scored work starts if its preconditions fail.

## evalplus-full

Run `benchmarks/run-humaneval.sh` with the same alias,
`EVALPLUS_MAX_NEW_TOKENS=16384`, `EVALPLUS_BASE_URL` set to the loopback
`/v1` endpoint, explicit `xhigh` in the extra body, and `RESULTS_BASE`
set to the path of the external evidence directory relative to the
worktree (the script prepends the repo root). Verify 164 unique problems
and digest the outputs. Record base/plus, empty IDs and causes, forced
count and active wall time.
`benchmarks/thinking-budget.py` audits the two counts. No score reuse from
another model, KV, PLE or backend.

## mendel-blind

For both Mendel rows, require valid EvalPlus base at least 0.800, the
passed `xtend` smoke, and a clean Pi window at least 46K. Use
`~/code/mendel-benchmark/benchmark/run-worker.sh` and its `PLAN.md`.
For blind, run `run-worker.sh "$ID" pi blind xhigh` for v1.2 at base
`5bc3d921`. Verify the effective base and repeat `gh auth status` before
each row. Use the generator with
a run-local dataset overlay for the new alias, or use the existing Qwen4
Strata row solely as a config template via `SMOKE_MENDEL_SITE_ID` /
`MENDEL_SITE_ID` when its provider and effort mapping validate. Verify the
actual alias, `xhigh` mapping, loopback route and derived window. Set
`CHOOSE_REPO`, `MENDEL_CONTEXT_WINDOW`, `MENDEL_RUNS_DIR` and
`MENDEL_PI_CONFIG_DIR` to the appropriate run-local locations. Use the
300-minute wall per attempt and do not retry model timeouts. Verify the
peak context with `count-tool-calls.mjs`. Keep task SHA, prompt, raw session,
events and tests for independent coordinator-routed best-tier scoring.

## mendel-guided

Use the same setup and gates as `mendel-blind` with independent evidence
and a new task checkout. Run `run-worker.sh "$ID" pi guided xhigh` for
v3.1 at base `470429fc`. A blind model failure does not block this row.

## evalplus-high

After the `xhigh` blocks are completed or recorded as blocked, use the same
selected configuration and change only reasoning effort to `high`. Retain
the cache, FP16 K/V, BF16 PLE, allocation, Pi window, sampling, budgets
and no-draft policy. Do not repeat either smoke or the speed/depth sweep
(owner, 2026-12-08). Verify the resolved request and the rendered `high`
template header. Use the full `evalplus-full` procedure with `high` in
its extra body and a distinct results directory. Do not reuse `xhigh`
answers or scores. Keep results labeled by effort.

## mendel-blind-high

Use the `mendel-blind` procedure at `high` with the same context, prompt
and base. Use the `high` EvalPlus 0.800 gate and the original `xtend`
verdict; do not run another smoke. Verify Pi resolves to `high`, then run
`run-worker.sh "$ID" pi blind high` in a fresh isolated task checkout.

## mendel-guided-high

Use the `mendel-guided` procedure at `high` with the same context, prompt
and base. Apply the same gates as `mendel-blind-high` and use distinct
evidence. Run `run-worker.sh "$ID" pi guided high` in a fresh isolated
task checkout.

## retry-sweep

Preserve interrupted work, fix recoverable infrastructure faults in place,
and continue independent work rather than wait. At `retry-sweep`, revisit
only cleared external blockers. Archive the evidence and report the cache
curve, ceiling, gates and completed scores. Stop only Run 41 units and
release the RTX. Do not restart Run 39 or promote the ISTA service; the
coordinator owns the handback.
