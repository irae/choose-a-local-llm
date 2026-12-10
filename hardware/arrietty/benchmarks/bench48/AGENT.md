# Run 48: rerun the two flagged `qwen4-ista-iq3xxs-strata-f16` Mendel attempts

The owner approved Run 48 on 2026-12-10. Two earlier Mendel attempts on
`qwen4-ista-iq3xxs-strata-f16` carry a cheat flag: their transcripts read
other benchmark branches through git history before the sandbox existed.
- **Guided v3.1 at `xhigh`:** scored 96, flagged.
- **Blind v1.2 at `high`:** scored 90.5, flagged.

The standard sandbox holds only the base history, so a model cannot cheat
this way there. This run repeats both attempts in the sandbox, on exactly
the same serving config. It runs no other block, and does not rerun
EvalPlus: the existing EvalPlus results gate both blocks.

The coordinator launches you. From the first action, arm a 20-minute
heartbeat bound to your own T3 thread. **Launch every long job as a
detached transient systemd user unit** and end the turn. At each wakeup:
- **When a job ended**, close its block at once: verify the evidence,
  reset the sandbox, commit, send the receipt, and start the next block
  in the same wakeup. A loaded idle server and growing guard logs are not
  benchmark work; check the job's own unit and its exit status.
- **When the job is still running**, check real output growth and post
  **one short line** in your own thread
  ([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed block receipts or blocking questions.
Name the config by its short id in every receipt. Disable the heartbeat
at close.

- mendel-guided-xhigh
- mendel-blind-high
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`
once. T3 binds your `run48` worktree: verify `git branch --show-current`
prints `run48`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run48`.
Use a fresh subdirectory per attempt under `$RUN_DIR/output/`, and put
nothing under `/tmp`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md).

At each block close:
- update `state.md` and `results.md`
- commit only `hardware/arrietty/benchmarks/bench48/` on `run48`
- push `run48` (that is not publishing)
- send the receipt

Never score yourself and never publish.

**Preflight on this Linux host:** the machine file is missing, and
`tools/preflight.sh` has macOS-only checks. Record those lines as not
applicable; do not create a machine file and do not touch sysctls. Then
check these yourself:
- Linux MemAvailable and swap use
- free VRAM, and that the GPU and port 8888 are free
- `tools/preflight.sh --disk-only` on the real output paths

## Configuration (fixed; must match the flagged attempts)

Serve exactly the site row `qwen4-ista-iq3xxs-strata-f16`
(`data/setups/rtx-5060ti-16gb/models.json`, `command`).
- Model: ISTA-DASLab Qwen4-35B-A3B-GSQ-RCO `IQ3_XXS`, using the existing
  ISTA trunk and pack.
- Settings: `--kv fp16`, `--max-context 385024`, `--expert-cache 2725`,
  `--prefill 2048`, `--ple-io direct`, `--no-prefill-borrow`,
  `--prompt-cache 1`, `--conversation-cache-mib 0`, one slot.
- Memory: full pinned RAM (11.28 GiB) and a 3.43 GiB GPU cache, as in
  Run 41. Take the profile from `hardware/arrietty/benchmarks/bench41/`
  state and results.
- Pin `STRATA_ROUTE_TAIL_SKIP=0`, and verify it in the engine child
  environment at every start.
- Use the installed Strata and record it. Do not install, upgrade or
  build. Keep the existing trunks.

For the sandbox, Strata listens on `--host 0.0.0.0 --port 8888` with
`--api-key` set from a fresh random key in
`$RUN_DIR/output/<attempt>/api-key` (mode 600). Strata gates `/health` and
`/metrics` with the key too.
- The key goes only into the private run-local Pi config, never into git
  or a receipt.
- From the sandbox, check that `/v1/models` answers with the key and
  returns 401 without it.

Every server start needs these checks:
- **Guard v6 alive beside it:** `observe-pressure-v6.py`, SHA-256
  `e663927b…c19a`, from `~/.cache/choose-a-local-llm/runs/run43/tools/`.
- **Health:** health, the model id, and one discarded short warmup.
- **Limits:** at least 300 MiB free VRAM, and zero expert file reads.
- **Memory backoff:** name the competing processes, requeue, and re-check
  every 10 minutes.

**Pi config:** use a one-model, run-local config from
`tools/gen-pi-models.mjs --run-dir <dir> --id qwen4-35b-a3b-gsq-iq3xxs-strata-f16`
with `CHOOSE_REPO` set to this worktree.
- Window 380,928, from the row. Keep the default compaction keep, and set
  no `maxTokens` or `reserveTokens`.
- Never write `~/.pi/agent`.
- Serve under the same alias.

## Sandbox

Use the Mendel kit's sandbox mode. Read the "Sandbox runs from a tarball"
section of `/home/irae/code/mendel-benchmark/benchmark/PLAN.md` and the
header of `benchmark/run-worker.sh`.
- **Tarballs** are in `~/.local/share/choose-a-local-llm/mendel-tarballs/`:
  `mendel-guided-v3.1-470429fc.tar.zst` for the guided block and
  `mendel-blind-v1.2-5bc3d921.tar.zst` for the blind block. Check each
  against its `.sha256`.
- **Worker variables:**
  - `MENDEL_TARBALL`
  - `MENDEL_SANDBOX=ssh://node@sheeta:2204`
  - `MENDEL_SANDBOX_MODEL_HOST=192.168.1.216`
  - `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` under the attempt folder
- **Branches:** the worker creates `issue-13` in the sandbox and imports it
  on the host under the usual attempt name. The flagged attempts' branches
  already exist in `~/code/mendel`, along with several other branches for
  this config.
  - Add `-run48` to the imported branch name only.
  - Never move, delete or overwrite an existing branch.
- **Reset command:** the coordinator sends it privately. Never commit it,
  and never put it in a receipt.
  - The sandbox was reset and checked clean at the close of Run 46, so
    the first block needs only a clean-home check.
  - Reset only after an attempt's evidence is verified on the host.
  - After each reset, refresh the host key from the authenticated host:
    `docker exec mendel-sandbox ssh-keygen -y -f /var/lib/ssh-hostkeys/ssh_host_ed25519_key`
    into `~/.ssh/known_hosts` as `[sheeta]:2204`. Then check strict SSH
    and a clean home.

## mendel-guided-xhigh

The gate is the existing EvalPlus xhigh result, 0.976 / 0.915. Run
`run-worker.sh qwen4-35b-a3b-gsq-iq3xxs-strata-f16 pi guided xhigh` in
sandbox mode, under a 300-minute wall, with one scoped
`benchmarks/run-watch.sh` and guard v6. Do not retry model timeouts.

## mendel-blind-high

The gate is the existing EvalPlus high result, 0.951 / 0.896. Run
`run-worker.sh qwen4-35b-a3b-gsq-iq3xxs-strata-f16 pi blind high` the same
way.

## When an attempt ends

1. **Verify on the host:**
   - the bundle and the imported branch, matching the sandbox branch
   - the session, events, runner log, `TASKS.md`, meta and worker record
   - any uncommitted patch
2. **Archive** the allow-listed evidence.
3. **Measure:** verify `peak_context` with `benchmark/count-tool-calls.mjs`,
   count the failed tool calls, and note any git commands that read
   history beyond `HEAD`.
4. **Reset** the sandbox and check that it is clean.
5. **Commit, push and send the receipt.**

## retry-sweep

Only items that needed the coordinator or the owner.

## Close

Close out the run:
- Release the GPU and port 8888, and stop only Run 48 units.
- Delete the key files.
- Leave the sandbox reset and clean.
- Disable the heartbeat, commit and push.

Then send one receipt with these items for each attempt:
- status and end reason
- tool calls, total and failed
- peak context
- nudges
- branch and SHA
- evidence path
- Strata and Pi versions
