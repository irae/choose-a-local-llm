# Run 34: Inkling 2 Mini on arrietty

## Wakeup

Two wake paths, both bound to this thread:

- **Monitor (primary).** At your first action create a T3
  `schedule_task` of type `webhook`, bound to this thread; record its
  URL in `state.md` as `HOOK`. Every long job ends by calling it:
  `<job>; curl -s -X POST "$HOOK" -d "{\"job\":\"<name>\",\"rc\":$?}"`.
  The run watcher does the same on exit (exit 42 is a dead server). A
  crash, a stall or a finished job wakes you at once.
- **Heartbeat (backup).** A T3 `schedule_task`, interval 1200000 ms. At
  each wakeup check real output growth and post the short status line
  (`docs/agents/status-lines.md`).

End the turn while a job runs; never `sleep` to wait. Disable both at
close.

## Essentials

- First action: `git worktree add ../choose-a-local-llm-run34 -b run34 master`
  from the main checkout, then `cd` there; every later command runs in
  it. Record the path in `state.md`. The main worktree stays on
  `master`.
- Read once per session: `CONVENTIONS.md`, `state.md`,
  `docs/agents/checklist.md`, `docs/agents/status-lines.md`. Each block
  names the rest. Where the checklist says `ScheduleWakeup`, use the
  Wakeup section above.
- Long jobs (servers, sweeps, EvalPlus, simulator rows) run as
  `systemd-run --user --unit=run34-<block> --collect --same-dir <cmd>`,
  so an interrupted agent turn kills nothing.
- Report to the coordinator only at a block push, a gate or a stop:
  `t3_thread_send`, thread `26a66917-1353-4468-a65b-bdf3d60807c5`, with
  block, result line, the daily driver's matching number from
  `results.md` ("Reference"), commit and branch. Then go on with the
  next block.
- Commit only this run folder. Push the run branch at each block close.
  Never merge or push `master`, never edit shared files or
  `~/.pi/agent/models.json`, never publish.
- Fixed values are identity: a mismatch is stop and ask. Derived values
  live in `state.md` as `NAME = value (source)`; the newest measurement
  under the same fixed values wins.
- A recoverable failure is retried inside its block. A model loop is a
  result; no prompt or sampler rescue. Never delete a model file; ask
  for disk. No artifact under `/tmp`.

## Order

Owner decision, 2026-12-02: the pinned config gets its simulator(mendel)
rows first, done by morning; EvalPlus follows.

- `machine-setup`
- `ista-tool-smoke`
- `ista-guided`
- `ista-blind`
- `uq3-quality-high`
- `ista-quality-high`
- `uq3-tool-smoke`
- `uq3-guided`
- `uq3-blind`
- `retry-sweep`

## Fixed identity

| field | `ista` | `uq3` |
|---|---|---|
| repository | `ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF` | `unsloth/Inkling-2-Mini-GGUF` |
| revision | `f0da1097633dd7c2f5733e4077cff861be122245` | `8078d149286eec7193795413b9e0643da6d11fa1` |
| file | `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf` | `Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file` |
| bytes | 11425259648 | 13631779296 |
| SHA-256 | `8a3515374c3cd9b65a1677b17e805bb1e32df8e98756e5f0d2fe1837d62aa4cb` | `e2d03e8c92ac21cff0e3309b95f40dfd27d1825184f0d2bc09db249797273639` |
| pi id | `inkling-2-mini-ista-iq3s` | `inkling-2-mini-ud-q3kxl` |

Both candidates:

| field | value |
|---|---|
| tokenizer | `thinkingmachines/Inkling-2-Mini` at `fcd43a4241eb71e9f56f5f4d4bb125438cc613d9` |
| runtime | official llama.cpp build 12909, commit `04586184c`, the single mise install: `~/.local/share/mise/installs/llama-cpp/12909/llama-server` |
| thinking | `high` (template value 0.9), the published default |
| agent sampling | temperature 1.0, top-p 1.0, top-k 0, min-p 0 (vendor) |
| vision | off |
| slots, flash attention | 1, on |

All files are in the HF cache. The `uq3` file keeps its `.gguf_file`
name; llama-server loads it as is. Use no other binary or model file.

## Serving

Planning evidence: `results/dry-run.md` and `results/sweeps/README.md`.
The coordinator writes each candidate's serving values into `state.md`
before the run, KV picked by the sweeps' EvalPlus smokes: `<cand>_kv` (and any `-ot`, `-ub`),
`<cand>_spec` (drafter flags or none), `<cand>_c`, `<cand>_window`.

Rule from the dry run: **experts of loop layers 6 to 17 stay on the
GPU.** Any `-ot` lists only layers 18 to 23 or 0 to 5.

Serve on port 8888 with a run-owned preset `results/router.ini`
(`tools/llama-router.sh serve`, as run 33 did), one log per config, PID
recorded. Stop the idle official router first
(`bash tools/llama-router.sh stop`); restore it at close (`start`).
Each preset section carries: `model`, `no-mmproj = true`,
`parallel = 1`, `n-gpu-layers = 999`, `fit = off`, `flash-attn = on`,
`cache-ram = 0`, `jinja = true`, the vendor sampling keys, the state's
serving values, `reasoning-budget = 8192` and its fixed message.

After each load check the resolved arguments in the log, a real warmup
completion, and `nvidia-smi`. **Fits** means it loads, answers a real
benchy cell at the deepest depth, and leaves at least 1024 MiB VRAM free
at peak (the desktop shares the card).

## `machine-setup`

Run `bash tools/preflight.sh` and save it; macOS-only checks are
recorded as not applicable. Record GPU memory and its processes,
`MemAvailable`, swap, disk, `gh auth status`, pi and llama-benchy
versions. Verify the binary's `--version` and both SHA-256 values. A
GPU process outside the desktop (Hyprland, quickshell, Xwayland) is
reported to the coordinator, never killed.

```bash
export KIT=hardware/arrietty/benchmarks/bench34
export BIN=~/.local/share/mise/installs/llama-cpp/12909/llama-server
export BUDGET_MSG="Thinking budget reached. Give the final answer now."
export EVALPLUS_PYTHON="$(head -1 "$(command -v evalplus.codegen)" | sed 's/^#!//; s/ -E$//')"
```

## `<cand>-tool-smoke`

Read `site/method/agent-coding.md` ("The smoke"). The coordinator puts
both pending rows and pi entries on `master` before the run; merge
`origin/master` into the run branch once, at the first smoke, and record
the commit. Then:

```bash
SMOKE_MENDEL_OUT="$PWD/$KIT/results/<cand>-tool-smoke" \
  SMOKE_MENDEL_SITE_ID=<pi id> \
  SMOKE_MENDEL_CONTEXT_WINDOW=<cand>_window \
  bash benchmarks/mendel-smoke.sh <pi id> high
```

Use the run watcher (checklist). Record the full SMOKE-MENDEL line.
A fail skips that candidate's guided and blind blocks only.

## `<cand>-quality-high`

Full EvalPlus, 164 problems, `site/method/quality.md` fast mode
(thinking budget 8192, output cap 16384, temperature 0), watcher on.
Serve `<cand>_spec` (lossless at temperature 0).

```bash
RESULTS_BASE="$KIT/results" EVALPLUS_MAX_NEW_TOKENS=16384 \
  bash benchmarks/run-humaneval.sh <cand>-quality-high <pi id> \
  '{"chat_template_kwargs":{"reasoning_effort":"high"}}'
python3 benchmarks/thinking-budget.py count "$KIT/results/<cand>-quality-high" --message "$BUDGET_MSG"
```

Report base/plus, empty and forced counts, and active minutes. Never
report a partial score. The vendor warns of reasoning loops, and issue
32836 says the budget can re-arm on a new thinking block: record any
sample that ends at the output cap with its task id.

## `<cand>-guided` and `<cand>-blind`

Gate per candidate: tool smoke passed and `<cand>_window` at least
46K. EvalPlus does not gate here (owner decision above). Otherwise
record the failed gate and skip both.

Read `site/method/agent-coding.md`, then
`~/code/mendel-benchmark/benchmark/PLAN.md` and its worker
instructions. Run as run 33's simulator section did, with the
candidate's pi id, level `high`, `MENDEL_CONTEXT_WINDOW =
<cand>_window`, TEST `guided` (v3.0) or `blind` (v1.1). Verify
`gh auth status` before each row and peak context with
`benchmark/count-tool-calls.mjs` after it. Archive the session events
under this run's results. The runner does not score.

## `retry-sweep` and close

Retry only blocks that waited on a human. Archive evidence with
`tools/archive-evidence.sh hardware/arrietty/benchmarks/bench34/results run34`.
Stop the run's units; restore the official router; disable the wakeup.
Write the handing-over section in `state.md`, commit, push, and report
the close.
