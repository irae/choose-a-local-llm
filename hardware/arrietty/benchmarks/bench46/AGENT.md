# Run 46: `qwen4-ista-iq3xxs-strata-int8` with a drafter

The owner approved Run 46 on 2026-12-10. On quality, the owner counts
`qwen4-ista-iq3xxs-strata-int8` and `qwen4-basalt-nvfp4-df2-s6` as a tie
(95.15 vs 95.35). ISTA keeps the deepest context (704K) and leaves host
RAM free for the coding agent on the same machine, so ISTA gets the speed
work that the best config gets.

The run finds the fastest drafter for ISTA-DASLab Qwen4-35B-A3B
`IQ3_XXS` on Strata with int8 KV, then does four things on that one
config:
1. finds its new context limit
2. measures a full curve
3. scores EvalPlus at xhigh and high
4. scores Mendel blind at xhigh and high

The no-drafter config stays published as it is.

The coordinator launches you. From the first action, arm a 20-minute
heartbeat bound to your own T3 thread. **Launch every long job as a
detached transient systemd user unit** and end the turn. At each wakeup:
- **When a job ended**, close its block at once: commit, send the
  receipt, and start the next block in the same wakeup. A loaded idle
  server and growing guard logs are not benchmark work. Check the job's
  own unit and its exit status.
- **When a job is still running**, check real output growth and post
  **one short line** in your own thread
  ([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed block receipts or blocking questions.
Name the config by its short id in every receipt. Disable the heartbeat
at close.

- drafter-scout
- ceiling
- curve
- evalplus-xhigh
- mendel-blind-xhigh
- evalplus-high
- mendel-blind-high
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`
once. T3 binds your `run46` worktree: verify `git branch --show-current`
prints `run46`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run46`.
Use a fresh subdirectory per block and per attempt under
`$RUN_DIR/output/`, and put nothing under `/tmp`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md). At
each block close, update `state.md` and `results.md`, commit only
`hardware/arrietty/benchmarks/bench46/` on `run46`, and send the receipt.
Never push or publish; the coordinator scores and publishes.

**Preflight on this Linux host:** `tools/preflight.sh` reads a machine
file that does not exist here and has macOS-only checks. Record those
lines as not applicable. Do not create a machine file and do not touch
sysctls. Then check these yourself before the first server start:
- Linux MemAvailable and swap use
- free VRAM, and that the GPU and port 8888 are free
- `tools/preflight.sh --disk-only` on the real output paths

Host Pi stays as installed; record its version.

## Base configuration (from Runs 42 and 44)

Take the serving profile from the site row `qwen4-ista-iq3xxs-strata-int8-xhigh`
(`data/setups/rtx-5060ti-16gb/models.json`, `command`) and from
`hardware/arrietty/benchmarks/bench42/` and `bench44/` state and results.
- Model: `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` `IQ3_XXS` at revision
  `57c1c9fe…`. Use the existing ISTA trunk and pack in
  `~/.local/share/strata/`.
- Settings: `--kv int8`, `--expert-cache 2725`, `--prefill 2048`, one
  slot, `--ple-io direct`, `--no-prefill-borrow`, `--prompt-cache 1`,
  `--conversation-cache-mib 0`, and the four `STRATA_ARENA_*` settings
  from the row.
- Pin `STRATA_ROUTE_TAIL_SKIP=0`, and verify it in the engine child's
  environment at every start.
- Use the installed Strata (control 0.2.29, engine 0.1.77 today) and
  record it. Do not install, upgrade, downgrade or build.
- The no-drafter baseline already exists at a 262,144 allocation (Run 44
  `ista-int8-gaps`): 32K **93.3** tok/s and 128K **94.7** tok/s. The
  limit is 704,512 allocated, with 357 MiB free VRAM.

**Drafters.** Strata supports both on ISTA GGUFs; neither has been run on
ISTA.
- **MTP:** the ISTA GGUF carries the MTP layer. Prepare its MTP runtime
  as Strata's `docs/QWEN4_35B.md` describes. The existing
  `models/qwen4-35b-a3b/ud-q4-k-xl-dec7/mtp-rt` belongs to UD-Q4_K_XL
  and must not be reused.
- **DFlash2:** use the installed pack in `~/.local/share/strata/dflash2/`.

**Trunks.** Keep at most one trunk at a time. If a drafter needs a new
or rebuilt trunk, stop and ask the coordinator before you evict anything.
Two trunks exist today (ISTA and UD-Q4_K_XL), and the owner kept both.

Every server start needs these checks:
- **Guard v6 alive beside it before the first request:**
  `observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, from
  `~/.cache/choose-a-local-llm/runs/run43/tools/`.
- **Health:** health, the model id, and one discarded short warmup.
- **Limits:** at least 300 MiB free VRAM, and zero expert file reads
  (file-tier expert blobs 0).
- **Memory backoff:** name the competing processes, keep the task
  queued, and re-check every 10 minutes.

## drafter-scout

Measure at a 262,144 allocation with the same 32K and 128K prompt files as
Run 44 `ista-int8-gaps`, 128 output tokens. Run one speed probe per cell
and record every cell.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.
- **Fit check per drafter:** at 262,144, start from `--expert-cache 2725`.
  Lower it only if free VRAM falls below 300 MiB or experts are read
  from file, and record the value used.
- **MTP width sweep:** start at K=3 and go up one at a time while the
  128K decode improves. Stop at the first width that is not faster. If
  K=3 is slower than the no-drafter baseline, also try K=2 once.
- **DFlash2 width sweep:** start at width 4 and go up the same way.
- **Repeats:** if the top two configs are within 3% at 128K, give each one
  extra probe at 128K, and decide on the mean.
- **The winner is the fastest config at 128K.** It must beat 94.7 tok/s by
  more than 5% (at least 99.5), and must not be more than 5% slower than
  93.3 at 32K.

If nothing wins, record that ISTA stays without a drafter, skip every
other block, close the run and report. Otherwise record the chosen
config in `state.md`. That config is fixed for the rest of the run;
never change it mid-curve.

## ceiling

Search the chosen config's limit, using the allocation as the rung and a
prompt of allocation minus 4,096 tokens from the Run 42 deep corpus.
- **Starting point:** predict the largest allocation that leaves at least
  300 MiB free VRAM. Use the free VRAM at 262,144 and the KV per token
  from the start log. Round down to a multiple of 8,192, and never go
  above 704,512.
- **Per rung:** one speed probe and one strict recall trial. If recall
  fails, run two more trials; the rung passes on 2 of 3 strict.
  > **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.
- **A rung passes** when recall passes, free VRAM stays at least 300 MiB,
  there are zero expert file reads, and swap does not grow. Swap growth
  fails the rung.
- **Search:** on a failure, step down 32,768 until a rung passes. Then go
  up in 8,192 steps until one fails.
- **The limit** is the highest passing rung, bracketed within 8,192 by a
  failing rung, or at 704,512. Record the bracket.

## curve

At allocation = the new limit, measure one speed probe at each depth:
4K, 24K, 32K, 64K, 96K and 128K, then every 64K (192K, 256K and so on)
up to the limit. Use the Run 44 and Run 42 prompt files, so the
no-drafter curve compares point for point. Record prefill, decode, free
VRAM, MemAvailable and draft acceptance at every point.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

## Quality blocks

These blocks run in order: `evalplus-xhigh`, `mendel-blind-xhigh`,
`evalplus-high`, `mendel-blind-high`. All of them use the chosen config
at the new limit.

**EvalPlus:** follow [Quality](../../../../site/method/quality.md).
- Request: temperature 0, the block's effort, an 8192 reasoning budget,
  and 16384 total output tokens.
- On the first request, verify that the server applied the effort, the
  budget and the cap.
- Run `benchmarks/run-humaneval.sh` against the loopback endpoint, then
  `benchmarks/thinking-budget.py` for the forced and empty counts.
- Record base and plus, the forced and empty counts, and the active wall
  time.

**Gate:** each Mendel block runs only if its EvalPlus base score is at
least 0.800.

**Mendel blind, in the standard sandbox.** Use the Mendel kit's sandbox
mode. Read the "Sandbox runs from a tarball" section of `benchmark/PLAN.md`
and the header of `benchmark/run-worker.sh`. The blind tarball is
`~/.local/share/choose-a-local-llm/mendel-tarballs/mendel-blind-v1.2-5bc3d921.tar.zst`;
check it against its `.sha256`.
- **Server:** Strata listens on `--host 0.0.0.0 --port 8888` with
  `--api-key` set from a fresh random key in
  `$RUN_DIR/output/<attempt>/api-key` (mode 600).
  - The key goes only into the private run-local Pi config, never into
    git or a receipt.
  - From the sandbox, check that `/v1/models` answers with the key and
    returns 401 without it.
- **Pi config:** use a one-model, run-local config from
  `tools/gen-pi-models.mjs --run-dir <dir> --id <pi id>`. Never write
  `~/.pi/agent`.
  - Pi `contextWindow` = `floor(last_clean_prompt / 4096) * 4096` at the
    new limit rung. Keep Pi's default compaction keep, and set no
    `maxTokens` or `reserveTokens`.
  - Use a run-only Pi id, for example `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-<drafter>`.
    Write it with `--as`, so the published no-drafter entry stays
    unchanged.
- **Worker variables:**
  - `MENDEL_TARBALL` and `MENDEL_SANDBOX=ssh://node@sheeta:2204`
  - `MENDEL_SANDBOX_MODEL_HOST=192.168.1.216`
  - `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` under the attempt folder
- **Branches:** the worker creates `issue-13` in the sandbox from the base
  and imports it under the usual attempt name. If that name already
  exists in `~/code/mendel`, add `-run46` to the imported branch name
  only.
- **Run:** `run-worker.sh "$ID" pi blind <effort>` under a 300-minute
  wall, with one scoped `benchmarks/run-watch.sh` and guard v6. Do not
  retry model timeouts.
- **When the attempt ends, verify that everything is back on the host:**
  - the bundle and the imported branch, matching the sandbox branch
  - the session, events, runner log, `TASKS.md`, meta and worker record
  - any uncommitted patch
  - archives of the sandbox Git metadata and TAP reports
- **Reset:** the coordinator sends the private reset command. Reset only
  after that verification, then refresh the sandbox host key and check
  strict SSH and a clean home. One verified reset between the two Mendel
  blocks counts as both. Never commit the reset command.
- **Receipt:** verify `peak_context` with `benchmark/count-tool-calls.mjs`
  and count the failed tool calls. Commit, then send the receipt the
  moment the block closes. Never score yourself.

## retry-sweep

Only items that needed the coordinator or the owner. Retry everything
recoverable inside its block.

## Close

Close out the run:
- Release the GPU and port 8888, and stop only Run 46 units.
- Delete the API key file.
- Leave the sandbox reset and clean.
- Disable the heartbeat and commit.

Then send one receipt with these items:
- the chosen drafter
- the scout table
- the limit and its bracket
- the curve
- EvalPlus base and plus, forced and empty counts, and wall time, at
  each effort
- each Mendel attempt's status, tool calls (total and failed), peak
  context and evidence path
- Strata and Pi versions
