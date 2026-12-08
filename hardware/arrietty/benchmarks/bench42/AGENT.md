# Run 42: ISTA Qwen4 `int8` KV depth ceiling and coding quality

Owner planned Run 42 on 2026-12-08 as the `int8` KV follow-up to Run 41.
Do not start Run 42 jobs until Run 41 closes and releases the RTX 5060 Ti
and port 8888. From the runner's first action, arm a 20-minute heartbeat
bound to the runner's own T3 thread. Use a **top-level runner** so timer
wakeups stay inside the runner thread. **Always launch long-running
benchmark jobs (sweeps, EvalPlus, `simulator(mendel)`) in the background**
(transient user systemd unit or background task) and end the turn
immediately after arming the wakeup; never block the turn in the
foreground, or the runner cannot receive heartbeats or user messages. At
each wakeup or step boundary, check real output growth, not just process
liveness, and post **one short line** in the runner thread only. Stop the
timer on close.

- verify-staged-inputs
- int8-depth-sweep
- evalplus-high
- mendel-blind-high
- mendel-guided-high
- evalplus-xhigh
- mendel-blind-xhigh
- mendel-guided-xhigh
- retry-sweep

## Handoff and fixed controls

Confirm Run 41 closed cleanly and stopped all Run 41 systemd units before
starting any Run 42 server. Verify RTX 5060 Ti has no active compute
process, 0% utilization, and port 8888 is closed. Do not stop or modify
any Run 39 or Run 41 worktree or evidence.

Verify the assigned clean `run42` worktree under the configured worktrees
root (never in `~/code/`). For a manual start, run
`git worktree add -b run42 "${CHOOSE_WORKTREES_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/worktrees}/run42" master`
after the kit is committed, then `cd` into it. Read [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md), [common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`.
Run preflight first in the run worktree. Use transient user systemd jobs
outside T3's scope, with bounds, logged exit status, and a fresh working
directory per attempt under `~/.cache/choose-a-local-llm/runs/run42/`
(archiving canonical evidence to `~/.local/share/choose-a-local-llm/evidence/run42/`
via `tools/archive-evidence.sh` on close). One RTX
server on `127.0.0.1:8888`. No Mac, unrelated jobs, router changes, sudo,
work in the owner's Mendel checkout, or files in `/tmp`. Commit only this
kit at each block close. Never push a run branch or publish. Report to the
coordinator only at block closes, gates, or stop-and-ask events.

**Fixed parameters (identity):**

- Weights: `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` at revision
  `57c1c9fe6aeb68330d48cbe970f17e514896ba88` (shard 1 `IQ3_XXS` and BF16
  `ngram` PLE), reused from Run 41's verified staged files.
- Runtime: Strata v0.2.29 Control 0.1.77 and Linux x86-64 CUDA 13 engine
  0.1.77 in Strata's own default location (`~/.local/share/strata/`, never
  inside `choose-a-local-llm`, `bench-evidence/`, or `/mnt/models`).
- KV cache: Strata **`int8` K and V in VRAM** (`--kv int8`).
- GPU expert cache: fixed to Run 41's selected allocation (owner,
  2026-12-08; no cache curve). Pass `--expert-cache 2725` and verify
  **3,115 actual slots / 3,682,951,168 expert bytes (3.430 GiB)**.
- Host expert arena: full resident pinned RAM, including experts cached
  on GPU. Do not pass `--resident-experts`, `--resident-budget-gib` or
  `--mmap-experts`. Set `STRATA_ARENA_PIN_GIB=0`,
  `STRATA_ARENA_RELEASE=0`, `STRATA_ARENA_RAM_FALLBACK=0` and
  `STRATA_ARENA_FALLBACK_RESIDENT=0`.
- Serving controls: one slot, text only, `p2048`, `--no-prefill-borrow`,
  `--prompt-cache 1`, `--conversation-cache-mib 0`, no KV grow/offload,
  no drafter (`drafting: off`, `--suffix-draft 0 --lookup-max-t 0`), and
  direct SSD PLE (`--ple-io direct`).
- Run ID / API alias: `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`.
- Coding smokes: **skipped** (owner, 2026-12-08). Go directly from the
  verified `int8` context ceiling to full EvalPlus and `simulator(mendel)`.
- Effort pair: `high` first (EvalPlus, blind, guided), then `xhigh`
  (EvalPlus, blind, guided) on the same verified configuration (owner,
  2026-12-08; owner may drop `xhigh` depending on timing and Run 41
  results).

**Derived parameters (measured in this run):**

- Max clean `--max-context` allocation and prompt target: measured in
  `int8-depth-sweep`, recorded in `state.md`.
- Pi `contextWindow`: `floor(last_clean_prompt_target / 4096) * 4096`,
  derived in `int8-depth-sweep` and recorded in `state.md`. Keep Pi's
  default 20000 `keepRecentTokens`; set no `maxTokens` or `reserveTokens`.
- EvalPlus 0.800 base gates: measured in `evalplus-high` (gates `high`
  Mendel rows) and `evalplus-xhigh` (gates `xhigh` Mendel rows).

Verify whole-arena CUDA registration, live resident bytes before and after
each probe, zero expert-file fallback, actual `int8` K/V, effective cache
bytes, positive effective `p2048` (`tools/placement_study_prefill_gate.py`),
no active speculation, and direct PLE reads.

Use Linux guard v6 (`~/.cache/choose-a-local-llm/strata/observe-pressure-v6.py`,
SHA-256 `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`):
`MemAvailable` strictly below 2 GiB for 10 continuous seconds. Do not
inherit an 8 GiB RAM startup reserve. Keep at least 300 MiB measured free
VRAM on the final serving config. Host OOM, GPU Xid/reset, or SSD I/O
faults stop the run; do not count them as a context or recall limit. After
each server start, check health/model ID and send one discarded short
warmup. Do not add a separate workload-sized gate after `int8-depth-sweep`.
Use one scoped `benchmarks/run-watch.sh` per scored attempt; keep the v6
guard separate.

## verify-staged-inputs

Fixed: `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` weights from the default
Hugging Face cache and Strata v0.2.29 in its own default location
(`~/.local/share/strata/`). Derived: disk free space and GPU release state.

Verify GPU release (`nvidia-smi` shows no compute process, port 8888
closed) and run `tools/preflight.sh --disk-only` on the worktree and
`~/.cache/choose-a-local-llm/runs/run42` (preflight checks the default HF/llama
caches and client env overrides automatically). Retain the 10 GiB home
reserve and stop before any projected write crosses 95% utilization.
**Never pass storage/path override flags or env vars to `hf`, `llama-server`,
or `strata` unless explicitly instructed by the owner (never inferred), and
never place runs, derived trunks, runtimes, evidence, or worktrees on the
models storage volume** (owner rules, 2026-12-08).

**Preflight Strata trunk eviction & `~/bench-evidence/` retirement (mandatory before building/serving):**
Once Run 41 has closed, archive Run 41's canonical logs to
`~/.local/share/choose-a-local-llm/evidence/run41/` (and Run 39's compact
checkpoint logs to `~/.local/share/choose-a-local-llm/evidence/run39/`),
then delete **all** legacy/other Strata trunks and the entire legacy
`~/bench-evidence/` folder — including `~/bench-evidence/`,
`/mnt/models/run41`, `/mnt/models/bench37-20261205`,
`/mnt/models/bench37-recovery-20261206-095546-uXnb`,
`/mnt/models/run39-q4xl-strata-20261207`, and any non-`IQ3_XXS` trunk under
`~/.local/share/strata/` — so `/mnt/models` holds only model caches,
`~/bench-evidence/` is gone, and at most one Strata trunk exists. Let Strata
prepare/create the `IQ3_XXS` trunk, pack, and profile in **Strata's own
default location** (`~/.local/share/strata/`) without custom path override
flags.

Reuse the pinned weights from the default Hugging Face cache via plain
`hf download` (never pass `--cache-dir` or `--local-dir`, and never
override `HF_HOME` / `HF_HUB_CACHE`). Verify sizes and SHA-256 digests
match Run 41 receipts before serving:

- Shard 1: `$(HF_HUB_OFFLINE=1 hf download ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf --revision 57c1c9fe6aeb68330d48cbe970f17e514896ba88)`
  (`15,537,914,144` bytes,
  `6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033`)
- PLE: `$(HF_HUB_OFFLINE=1 hf download ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF ngram/Qwen4-35B-A3B-ngram-BF16.gguf --revision 57c1c9fe6aeb68330d48cbe970f17e514896ba88)`
  (`40,960,917,696` bytes,
  `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49`)
- Trunk, pack, profile, and runtime: Strata v0.2.29 (Control 0.1.77, engine
  0.1.77) in Strata's own default `~/.local/share/strata/` directory.

Serve through Control with `drafting: off` and engine flags:
`--pack $PACK --native $TRUNK --native-dense-gguf $TRUNK --ple-gguf $PLE
--ple-io direct --expert-profile $PROFILE --expert-cache 2725 --kv int8
--max-context $CTX --prefill 2048 --no-prefill-borrow --prompt-cache 1
--conversation-cache-mib 0 --suffix-draft 0 --lookup-max-t 0`.
Record all verified digests and paths in `state.md` and commit.

## int8-depth-sweep

Fixed: `--expert-cache 2725` (3,115 actual slots / 3.430 GiB), `--kv int8`,
full pinned host arena, `p2048`, direct PLE, no drafts. Derived: max clean
allocation, prompt target, speed/recall table, and Pi `contextWindow`.

Use the pinned Strata tokenizer and real-code corpus builder archived from
Run 41 (`prepare-corpora.py`). Preserve the pinned 260,096-token real-code
prefix. When a target depth exceeds the current stdlib file list length,
append deterministic Python stdlib modules from `/usr/lib/python3.14` in
sorted order and record the file list and SHA-256 of each generated corpus
under `~/.cache/choose-a-local-llm/runs/run42/output/int8-depth-sweep-v1/`.

**Rung schedule (owner, 2026-12-08):**

1. **Start at 256K** (`262,144` allocated / `260,096` prompt target). Do
   not run 4K–224K rungs.
2. **Climb in 64K (`65,536`) allocation steps**: `262,144`, `327,680`,
   `393,216`, `458,752`, `524,288`, `589,824`, `655,360`, `720,896`, etc.,
   with prompt target `alloc - 2048`. Cap growth at the lower of the
   1,048,576 GGUF/runtime limit and the 300 MiB VRAM safety floor. From
   two clean rungs, compute the measured `int8` KV VRAM slope; do not
   launch an allocation whose projected free VRAM is below 300 MiB. At
   most one clean CUDA allocation OOM is allowed on the climb; never retry
   it.
3. **Per-rung speed probe:** one cold `xhigh` request (128 generated
   tokens, zero prefix reuse, fixed seed, preserved thinking, temperature
   1, top-p 0.95, top-k 20, min-p 0). Verify positive effective `p2048`,
   zero draft tokens, zero cached prompt tokens, `int8` K/V, unchanged
   arena bytes, at least 8 decode tok/s, and at least 300 MiB free VRAM.
4. **Per-rung multi-trial recall check (pass threshold: at least 2 of 3):**
   Run up to **3 independent cold thinking-off, 64-token exact-sentinel
   requests** at `alloc - 2048`. Each trial must use a **distinct nonce,
   distinct sentinel code, and distinct needle depth** (trial 1 near 15%,
   trial 2 near 50%, trial 3 near 85% of the corpus) with zero prefix
   reuse (`cached_prompt_tokens == 0`).
   - Run trial 1 and trial 2 first.
   - If both pass (`2/2`), the 2/3 threshold is met; mark recall **pass**
     and skip trial 3.
   - If both fail (`0/2`), the 2/3 threshold cannot be met; mark recall
     **fail** and skip trial 3.
   - If one passes and one fails (`1/2`), run trial 3 to decide `2/3`
     (**pass**) vs `1/3` (**fail**).
   - Record every trial's needle position, sentinel, exact response,
     input tokens, cached tokens, and pass/fail verdict.
5. **Binary search on first stop:** when a rung fails recall (`0/2` or
   `1/3`), hits a speed cliff (`<8` decode tok/s), fails VRAM headroom, or
   the next 64K step projects below 300 MiB free VRAM, binary search
   between `last_clean_alloc` and `first_failed_alloc` (or the first
   projected-unsafe allocation) on an **8K (`8,192`)** allocation grid.
   At each midpoint `mid = floor(((lo + hi) / 2) / 8192) * 8192`:
   - If projected free VRAM is below 300 MiB, set `hi = mid` without
     launching.
   - Otherwise run the full per-rung speed probe and 2/3 recall check.
   - If clean (speed, VRAM ≥300 MiB, recall ≥2/3), set `lo = mid`; else
     set `hi = mid`.
   - Stop when `hi - lo <= 8,192`.

Record the full sweep table (allocation, prompt target, actual cold input,
prefill/decode tok/s, recall score `k/n`, min free VRAM, MemAvailable,
PSI, paging deltas, stop reason) in `results.md` and `state.md`. Set the
selected serving profile to `lo`, derive
`Pi contextWindow = floor((lo - 2048) / 4096) * 4096`, record both in
`state.md`, and commit.

## evalplus-high

Fixed: `high` reasoning, temperature 0, 8192 reasoning budget, 16384
total output tokens, alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`.
Derived: selected `--max-context` from `int8-depth-sweep` in `state.md`.

Use [Quality](../../../../site/method/quality.md). Because coding smokes
are skipped for Run 42, verify on the first request/log of this run that
the API applies greedy temperature 0, `high` reasoning (rendered `high`
template header), 8192 reasoning budget, 16384 total output tokens, and
positive effective `p2048`. Treat an ineffective cap or silent
effort/temperature change as a harness blocker.

Run `benchmarks/run-humaneval.sh` with `EVALPLUS_MAX_NEW_TOKENS=16384`,
`EVALPLUS_BASE_URL` set to the loopback `/v1` endpoint, explicit `high`
in the extra body, and `RESULTS_BASE` pointing to the external evidence
directory relative to the worktree under
`~/.cache/choose-a-local-llm/runs/run42/output/evalplus-high/`. Keep one scoped
`benchmarks/run-watch.sh` running beside the v6 guard. Verify 164 unique
problems, run `benchmarks/thinking-budget.py` for forced/empty counts,
record base/plus scores and active wall time in `results.md` and
`state.md`, and commit.

## mendel-blind-high

Fixed: `high` reasoning, `simulator(mendel)` blind v1.2 at base
`5bc3d921`, alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`. Derived:
`MENDEL_CONTEXT_WINDOW` from `int8-depth-sweep` in `state.md` (must be at
least 46K), and `high` EvalPlus base score from `evalplus-high` (must be
at least 0.800). No `xtend` smoke gate (owner, 2026-12-08).

Use [Agent Coding](../../../../site/method/agent-coding.md),
`~/code/mendel-benchmark/benchmark/run-worker.sh`, and its `PLAN.md`.
Run `gh auth status` and verify base `5bc3d921` before launch. Generate the
run-local Pi config via `tools/gen-pi-models.mjs` using the existing
Qwen4 Strata row only as a provider/thinking-map template; verify the
actual alias, `high` mapping, loopback no-key route, derived window,
default 20000 compaction keep, and zero `maxTokens`/`reserveTokens`
overrides. Set `CHOOSE_REPO`, `MENDEL_CONTEXT_WINDOW`, `MENDEL_RUNS_DIR`
and `MENDEL_PI_CONFIG_DIR` to Run 42 paths. Run
`run-worker.sh "$ID" pi blind high` under a 300-minute wall with one
scoped `run-watch.sh`. Do not retry model timeouts. Verify `peak_context`
with `benchmark/count-tool-calls.mjs`. Keep task SHA, prompt, raw
session, and tests for independent coordinator-routed best-tier scoring;
keep `*-events.jsonl` only until scoring completes, then drop it per
`docs/agents/evidence-retention.md`. Record in `results.md` and `state.md`
and commit.

## mendel-guided-high

Fixed: `high` reasoning, `simulator(mendel)` guided v3.1 at base
`470429fc`, alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`. Derived:
`MENDEL_CONTEXT_WINDOW` from `int8-depth-sweep` and `high` EvalPlus
0.800 gate from `evalplus-high`. A blind model failure does not block
this row.

Use the `mendel-blind-high` setup in a fresh isolated task checkout and
distinct evidence directory. Run `gh auth status`, verify base `470429fc`,
and run `run-worker.sh "$ID" pi guided high`. Verify `peak_context` with
`count-tool-calls.mjs`, retain all scoring evidence, record in
`results.md` and `state.md`, and commit.

## evalplus-xhigh

Fixed: `xhigh` reasoning on the same verified `int8` configuration.
Derived: selected `--max-context` from `int8-depth-sweep` in `state.md`.

Change only reasoning effort from `high` to `xhigh`. Keep the 3.430 GiB
actual expert cache, `int8` K/V, BF16 PLE, allocation, Pi window,
sampling, budgets, and no-draft policy. Verify the resolved request and
rendered `xhigh` header. Run the `evalplus-high` procedure with `xhigh`
in the extra body and a distinct results directory under
`~/.cache/choose-a-local-llm/runs/run42/output/evalplus-xhigh/`. Do not reuse
`high` answers or scores. Record in `results.md` and `state.md` and
commit.

## mendel-blind-xhigh

Fixed: `xhigh` reasoning, `simulator(mendel)` blind v1.2 at base
`5bc3d921`. Derived: `MENDEL_CONTEXT_WINDOW` from `int8-depth-sweep` and
`xhigh` EvalPlus 0.800 gate from `evalplus-xhigh`.

Use the `mendel-blind-high` procedure at `xhigh` in a fresh isolated task
checkout. Verify Pi resolves to `xhigh`, run `gh auth status`, and run
`run-worker.sh "$ID" pi blind xhigh`. Verify `peak_context`, retain
evidence, record in `results.md` and `state.md`, and commit.

## mendel-guided-xhigh

Fixed: `xhigh` reasoning, `simulator(mendel)` guided v3.1 at base
`470429fc`. Derived: `MENDEL_CONTEXT_WINDOW` from `int8-depth-sweep` and
`xhigh` EvalPlus 0.800 gate from `evalplus-xhigh`.

Use the `mendel-guided-high` procedure at `xhigh` in a fresh isolated
task checkout with distinct evidence. Verify Pi resolves to `xhigh`, run
`gh auth status`, and run `run-worker.sh "$ID" pi guided xhigh`. Verify
`peak_context`, retain evidence, record in `results.md` and `state.md`,
and commit.

## retry-sweep

Preserve interrupted work, retry recoverable infrastructure faults inside
their own block, and continue independent work rather than wait. At
`retry-sweep`, revisit only cleared external blockers. Archive evidence
with `tools/archive-evidence.sh`, write a clean handing-over section in
`state.md`, and report the `int8` ceiling, recall trials, gates, and
completed scores. Stop only Run 42 systemd units and release the RTX and
port 8888. Do not restart Run 39 or promote any service; the coordinator
owns close-out and handback.
