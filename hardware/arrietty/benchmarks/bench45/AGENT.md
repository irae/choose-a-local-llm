# Run 45: EvalPlus and Mendel blind on the best Qwen4 configs

Owner approved Run 45 on 2026-12-10. It scores the two fastest Qwen4
configurations from Run 44, plus ISTA IQ3_XXS on Strata at 704K (owner,
2026-12-10), for the site rows: EvalPlus, then Mendel
blind, at `xhigh` first and `high` second. No Mendel guided. llama.cpp is
out of this run (owner: re-test it when its drafters land). The order is
tuned so the `xhigh` rows finish first and can be published while `high`
continues; never stop between blocks.

Do not start until the coordinator verifies Run 44's curves and launches
you. From the first action, arm a 20-minute heartbeat bound to your own T3
thread. **Launch every long job as a detached transient systemd user
unit** and end the turn. At each wakeup or step, check real output growth
and post **one short line** in your own thread
([status lines](../../../../docs/agents/status-lines.md)). Send the
coordinator only completed block receipts or blocking questions; send a
receipt the moment each Mendel blind attempt ends, so scoring and
publishing can run while you continue. Disable the heartbeat at close.

- basalt-evalplus-smoke
- basalt-evalplus-xhigh
- basalt-mendel-blind-xhigh
- strata-evalplus-xhigh
- strata-mendel-blind-xhigh
- ista-evalplus-xhigh
- ista-mendel-blind-xhigh
- basalt-evalplus-high
- basalt-mendel-blind-high
- strata-evalplus-high
- strata-mendel-blind-high
- ista-mendel-blind-high
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`
once. T3 binds your `run45` worktree: verify `git branch --show-current`
prints `run45`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run45`.
A fresh subdirectory per attempt under `$RUN_DIR/output/`. Nothing under
`/tmp`. Follow [Evidence retention](../../../../docs/agents/evidence-retention.md).
At each block close, update `state.md` and `results.md`, commit only
`hardware/arrietty/benchmarks/bench45/` on `run45`, and send the receipt.
Never push or publish; the coordinator scores and publishes.

## Configurations (fixed, from Run 44)

Read the chosen configs, limits and serving commands from
`hardware/arrietty/benchmarks/bench44/state.md` and `results.md` on
master. Do not change any setting; the rows must match the curves.

- **Basalt:** the installed Basalt, pack `jesdga/Qwen4-35B-A3B-Basalt`
  `Qwen4-35B-A3B-NVFP4.basalt` (revision `4fb875b2…`, path in
  `~/.cache/choose-a-local-llm/runs/run43/pack-path.txt`), `--drafter
  dflash2 --spec 6`, `--kv int8`, `--max-running 1`, `--ple-io direct`,
  every other setting as shipped (owner: defaults first, including
  `answer-room`; tweak only if scores are low, in a later run). Allocation
  `--max-context` = Run 44's `basalt_limit` allocation. Alias
  `qwen4-35b-a3b-basalt-nvfp4-df2`.
- **Strata:** Run 44's `strata_config` (MTP K5 unless Run 44 switched to
  DFlash2) on Unsloth `UD-Q4_K_XL` (snapshot `252c8a4e`), trunk
  `669b6a05…`, int8 KV, p2048, one slot, `--expert-cache 3391`,
  `STRATA_ROUTE_TAIL_SKIP=0` verified in the engine child environment.
  Allocation = Run 44's `strata_limit` allocation (196,608 for MTP K5).
  Alias `qwen4-35b-a3b-ud-q4xl-strata-<mtp5|df2kN>`.
- **ISTA (Strata, no drafter):** exactly Run 42's config, also used by
  Run 44's `ista-int8-gaps` (`ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF`
  `IQ3_XXS` at `57c1c9fe…`, `--expert-cache 2725`, `--kv int8`, p2048,
  no drafter, tail skip 0 verified), at allocation 704,512 (Run 42's
  limit). Pi `contextWindow` 704,512 (owner's dated override, Run 42).
  Alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`. Its EvalPlus `high` is
  done (Run 42: 0.957 base / 0.909 plus); reuse it as the gate for
  `ista-mendel-blind-high` and do not run it again. Two Strata trunks
  exist (ISTA and UD-Q4_K_XL); use each one's own trunk and pack.
- Engines: use the installed versions; record them. Do not install,
  upgrade or downgrade.
- **Pi `contextWindow`** per config: `floor(last_clean_prompt / 4096) *
  4096` from Run 44's limit rung. Record it in `state.md`. Keep Pi's
  default 20000 `keepRecentTokens`; set no `maxTokens` or `reserveTokens`.
  Mendel needs at least 46K.

Every server start: guard v6 alive beside it before the first request
(`observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, from
`~/.cache/choose-a-local-llm/runs/run43/tools/`), health and model id,
one discarded short warmup. Keep one scoped `benchmarks/run-watch.sh` per
scored attempt beside the guard. Keep at least 300 MiB free VRAM and zero
expert file reads. Memory backoff: name the competing processes, keep the
task queued, re-check every 10 minutes.

## EvalPlus blocks

Use [Quality](../../../../site/method/quality.md). The request is the
same for every engine: temperature 0, the block's effort, 8192 reasoning
budget, 16384 total output tokens (`EVALPLUS_MAX_NEW_TOKENS=16384`).
Verify on the first request and log that the engine applied the effort,
temperature 0, the budget and the cap; record the thinking budget the
engine reports (Basalt prints it in its log). A silent change is a
harness blocker.

Run `benchmarks/run-humaneval.sh` with `EVALPLUS_BASE_URL` set to the
loopback `/v1` endpoint, the effort in the extra body, and `RESULTS_BASE`
set to `$(realpath -m --relative-to="$PWD" "$RUN_DIR/output/<block>")`.
Verify 164 unique problems, run `benchmarks/thinking-budget.py` for
forced and empty counts, record base/plus scores and active wall time.

- **basalt-evalplus-smoke:** Basalt is a new engine for this project, so
  run `benchmarks/evalplus-smoke.py` (the fixed fast subset) at `xhigh`
  first. Pass: continue. Fail for a model or engine reason: stop the
  Basalt blocks, record why, and go on with the Strata blocks.
- **basalt-evalplus-xhigh**, **strata-evalplus-xhigh**,
  **ista-evalplus-xhigh**, **basalt-evalplus-high**,
  **strata-evalplus-high:** the full run above. No smoke for Strata or
  ISTA (Qwen4 tested).

Gate: a Mendel blind block runs only if the matching EvalPlus base score
is at least 0.800.

## Mendel blind blocks

`basalt-mendel-blind-xhigh`, `strata-mendel-blind-xhigh`,
`ista-mendel-blind-xhigh`, `basalt-mendel-blind-high`,
`strata-mendel-blind-high`, `ista-mendel-blind-high`.

Use [Agent Coding](../../../../site/method/agent-coding.md) and the
Mendel kit's `benchmark/run-worker.sh` and `PLAN.md` (Mendel worktrees
under the [resolved root](../../../../docs/agents/standing-rules.md#worktree-roots)).
`simulator(mendel)` blind v1.2 at base `5bc3d921`. Run `gh auth status`
and verify the base before launch. Build a run-local Pi config with
`tools/gen-pi-models.mjs`, using an existing Qwen4 Strata row only as the
provider and thinking-map template. For Basalt, point the provider at the
loopback OpenAI-compatible endpoint. Verify the alias, the effort mapping,
the no-key loopback route, the `contextWindow` above, default
compaction keep, and no `maxTokens`/`reserveTokens`. Set `CHOOSE_REPO` to
the run45 worktree, `MENDEL_CONTEXT_WINDOW` to the window, and
`MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` to distinct directories
under `$RUN_DIR/output/<attempt>/`.

Run `run-worker.sh "$ID" pi blind <effort>` under a 300-minute wall with
one scoped `run-watch.sh`. Do not retry model timeouts. Verify
`peak_context` with `benchmark/count-tool-calls.mjs`. Count failed tool
calls in the session (the video reports more on Strata). Keep task SHA,
prompt, raw session and tests for coordinator-routed top-tier scoring;
never score yourself. Send the receipt as soon as the attempt ends, then
start the next block.

## retry-sweep

Only items that needed the owner. Everything recoverable was retried
inside its block.

## Close

Release the GPU and port, stop only Run 45 units, disable the heartbeat,
commit, and send one receipt: per config and effort, EvalPlus base/plus,
forced/empty counts, wall time, Mendel attempt status, peak context,
failed tool calls and evidence paths.
