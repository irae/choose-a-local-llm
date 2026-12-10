# Run 47: Basalt Mendel blind in the sandbox

The owner approved Run 47 on 2026-12-10. It finishes the two Mendel blind
results Run 45 could not get for `qwen4-basalt-nvfp4-df2-s6`. Both Basalt
Mendel attempts in Run 45 were stopped by guard v6 on host RAM: Basalt's
auto RAM tier (~22 GB) plus the task's own `pnpm run unit` overflowed this
host. Now the Mendel task runs in the remote sandbox, and only Basalt runs
here. Run 46 stays reserved for a conditional ISTA run.

The coordinator launches you. From the first action, arm a 20-minute
heartbeat bound to your own T3 thread. **Launch every long job as a
detached transient systemd user unit** and end the turn. At each wakeup,
check real output growth and post **one short line** in your own thread
([status lines](../../../../docs/agents/status-lines.md)). Send the
coordinator only completed block receipts or blocking questions. Disable
the heartbeat at close.

- sandbox-check
- basalt-mendel-blind-xhigh
- basalt-mendel-blind-high
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`
once. T3 binds your `run47` worktree: verify `git branch --show-current`
prints `run47`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run47`.
Use a fresh subdirectory per attempt under `$RUN_DIR/output/`, and put
nothing under `/tmp`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md). At
each block close, update `state.md` and `results.md`, commit only
`hardware/arrietty/benchmarks/bench47/` on `run47`, and send the receipt.
Never push or publish; the coordinator scores and publishes.

## Configuration (fixed, from Runs 44 and 45)

Use exactly Run 45's Basalt config: the
[bench45 runbook](../bench45/AGENT.md) "Configurations" section, plus the
serving command and Pi entry from Run 45's Basalt attempts
(`~/.cache/choose-a-local-llm/runs/run45/output/mendel-basalt-xhigh-blind-a2/`).

- The pack is `Qwen4-35B-A3B-NVFP4.basalt` at revision `4fb875b2…`, with
  `--drafter dflash2 --spec 6`, `--kv int8`, `--max-running 1` and
  `--ple-io direct`.
- Allocation `--max-context 483328`. Every other setting stays at its
  shipped default, including `answer-room`. Alias
  `qwen4-35b-a3b-basalt-nvfp4-df2`, Pi window 479,232.
- **The only change: the network listener.** Basalt listens on
  `--host 0.0.0.0 --port 8888` with `--api-key-file` pointing to a fresh
  random key in `$RUN_DIR/output/<attempt>/api-key` (mode 600), because
  the sandbox reaches this host over the LAN at `192.168.1.216`. The key
  goes into the run-local Pi provider config as its API key. Never commit
  it, and never print it in a receipt.
- Use the installed engine and record its version. Do not install,
  upgrade or downgrade anything.

Every server start needs these checks:
- Guard v6 is alive beside it before the first request
  (`observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, from
  `~/.cache/choose-a-local-llm/runs/run43/tools/`).
- Health, the model id and one discarded short warmup.
- One scoped `benchmarks/run-watch.sh` per scored attempt.
- At least 300 MiB free VRAM and zero expert file reads.

Memory backoff: name the competing processes, keep the task queued, and
re-check every 10 minutes.

## Sandbox

The sandbox is `ssh -p 2204 node@sheeta`, run through the Mendel kit's
sandbox mode. Read the "Sandbox runs from a tarball" section of the kit's
`benchmark/PLAN.md` and the header of `benchmark/run-worker.sh` (kit
commit `12ad37f8`).
- **It always starts clean:** no checkout, no pnpm store.
- **Pi:** it has the newest Pi from npm, not this host's 1.8.0. Record
  both versions in `state.md` and the receipt.
- **Image fixes go to the coordinator.** If the image lacks something, or
  is otherwise wrong, stop and tell the coordinator. Never install
  anything on the sandbox host.
- **Resets:** the coordinator gives reset instructions separately; they
  are not in git. Until the coordinator says otherwise, do not reset the
  sandbox, and do not delete anything from it after an attempt. The
  coordinator checks the first attempt there before resetting.
- **After every reset the SSH host key changes.** Run
  `ssh-keygen -R '[sheeta]:2204'`, then connect once with
  `-o StrictHostKeyChecking=accept-new`.

### sandbox-check

Run these checks before the first attempt:
1. SSH works.
2. Record `pi --version`, `node --version`, `pnpm --version` and
   `zstd --version` in the sandbox.
3. The home directory holds only dotfiles.
4. Basalt's `/v1/models` works from the sandbox with the key, and fails
   without it (`curl` from the sandbox to `http://192.168.1.216:8888`).
5. The local tarball `mendel-blind-v1.2-5bc3d921.tar.zst` in
   `~/.local/share/choose-a-local-llm/mendel-tarballs/` matches its
   `.sha256`. If the file is missing, rebuild it with the kit's
   `benchmark/build-tarballs.sh blind`.

## Mendel blind blocks

The blocks are `basalt-mendel-blind-xhigh`, then
`basalt-mendel-blind-high`. Both are gated by Run 45's Basalt EvalPlus
(0.957 at both efforts, above 0.800); do not run EvalPlus again.

Use [Agent Coding](../../../../site/method/agent-coding.md): blind v1.2
at base `5bc3d921`. As in Run 45, build a run-local Pi config with
`tools/gen-pi-models.mjs`. Verify:
- the alias, the effort mapping and the API key route
- window 479,232 and the default compaction keep
- no `maxTokens` or `reserveTokens`

Set these variables:
- `CHOOSE_REPO` to the run47 worktree.
- `MENDEL_CONTEXT_WINDOW=479232`.
- `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` to separate folders under
  `$RUN_DIR/output/<attempt>/`.
- `MENDEL_TARBALL` to the blind tarball.
- `MENDEL_SANDBOX=ssh://node@sheeta:2204`.
- `MENDEL_SANDBOX_MODEL_HOST=192.168.1.216`.

Run `run-worker.sh "$ID" pi blind <effort>` under a 300-minute wall, with
one scoped `run-watch.sh` and guard v6 beside Basalt. Do not retry model
timeouts. If the worker exits before the sandbox run finishes, the remote
run keeps going: check the sandbox before you do anything else.

When the attempt ends, check that everything is back:
- The branch is in `/home/irae/code/mendel` and matches the sandbox
  `master`.
- The bundle, patch, `TASKS.md`, meta, sessions and runner log are in
  `MENDEL_RUNS_DIR`.

Then:
- Verify `peak_context` with `benchmark/count-tool-calls.mjs`, and count
  the failed tool calls.
- Keep the task SHA, prompt, raw session and tests for coordinator-routed
  top-tier scoring. Never score yourself.
- Commit, then send the receipt the moment the attempt ends.

**After the first attempt (`xhigh`), stop and wait.** The coordinator
checks the evidence, resets the sandbox, and gives you reset
instructions. Start `basalt-mendel-blind-high` only after that message.
Basalt may keep running while you wait.

## retry-sweep

Only items that needed the owner. Retry everything recoverable inside its
block.

## Close

Close out the run:
- Release the GPU and port 8888, stop only Run 47 units, and remove the
  API key file.
- Reset the sandbox if the coordinator has cleared you to, and record it.
- Disable the heartbeat and commit.

Then send one receipt covering each effort:
- attempt status and end reason
- tool calls, failed tool calls and peak context
- Pi versions (sandbox and host)
- evidence paths
