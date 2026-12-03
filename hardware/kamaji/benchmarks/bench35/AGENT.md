# Run 35: Inkling 2 Mini on kamaji

## Wakeup

Two wake paths, both bound to this thread:

- **Monitor (primary).** At your first action create a T3
  `schedule_task` of type `webhook`, bound to this thread; record its
  URL in `state.md` as `HOOK`. Every long job ends by calling it:
  `<job>; curl -s -X POST "$HOOK" -d "{\"job\":\"<name>\",\"rc\":$?}"`.
  The run watcher does the same on exit (exit 42 is a dead server).
- **Heartbeat (backup).** A T3 `schedule_task`, interval 1200000 ms. At
  each wakeup check real output growth and post the short status line
  (`docs/agents/status-lines.md`).

End the turn while a job runs; never `sleep` to wait. Disable both at
close.

## Essentials

- First action, in the Mac checkout: `git fetch origin`, then
  `git worktree add ../choose-a-local-llm-run35 origin/run35 -b run35`, then
  `cd` there; every later command runs in it. Record the path in
  `state.md`.
- Read once per session: `CONVENTIONS.md`, `state.md`,
  `docs/agents/checklist.md`, `docs/agents/status-lines.md`. Where the
  checklist says `ScheduleWakeup`, use the Wakeup section above.
- Long jobs run under `nohup`, PID in `state.md`, so an interrupted
  agent turn kills nothing.
- Report to the coordinator only at a block push, a gate or a stop:
  `t3_thread_send`, thread `26a66917-1353-4468-a65b-bdf3d60807c5`, with
  block, result line, the Mac reference from `results.md`, commit and
  branch. Then go on with the next block.
- The coordinator supervises: make only simple fixes; escalate any
  binary, model, sudo or disk change.
- Commit only this run folder. Push the run branch at each block close.
  Never merge or push `master`, never edit shared files or
  `~/.pi/agent/models.json`, never publish, never `sudo`.
- Derived values live in `state.md` as `NAME = value (source)`.
- A recoverable failure is retried inside its block. A model loop is a
  result; no prompt or sampler rescue. No artifact under `/tmp`.

## Order

Owner decision, 2026-12-02: simulator(mendel) rows first, done by
morning; EvalPlus follows.

- `machine-setup`
- `uq4-depth`
- `uq4-tool-smoke`
- `uq4-guided`
- `uq4-blind`
- `uq4-quality-high`
- `retry-sweep`

## Fixed identity

| field | value |
|---|---|
| weights | `unsloth/Inkling-2-Mini-GGUF` `Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file` |
| bytes, SHA-256 | 17629760736, `e64276656f072e9b2197a61723667cbdb71da66a716ffd966e572c21088f3cd3` |
| tokenizer | `scratchpad/run35-setup/tokenizer/` (from `thinkingmachines/Inkling-2-Mini` at `fcd43a4241eb71e9f56f5f4d4bb125438cc613d9`) |
| runtime | official llama.cpp build 12909, `~/.local/share/choose-a-local-llm/llama.cpp-b12909/` |
| pi id | `inkling-2-mini-ud-q4kxl` |
| KV | f16 (owner: f16 suits M1; q8_0 only if f16 cannot reach 46K) |
| thinking | `high` (template value 0.9), the published default |
| agent sampling | temperature 1.0, top-p 1.0, top-k 0, min-p 0 (vendor) |
| vision, drafter | off, none (DSpark loses on M1 Max llama.cpp) |
| wired limit | 25000, set by the owner; read with `sysctl -n iogpu.wired_limit_mb` |
| port | 8080 |

Why this file: the only Inkling file with an M1 Max 32 GB report
(128K, 20 tok/s), 1 GB under bartowski Q4_K_M. Setup evidence:
`scratchpad/run35-setup/setup.md` on the Mac.

## Serving

```bash
$LLAMA/llama-server -m <cached file> --alias inkling-2-mini-ud-q4kxl \
  --no-mmproj --parallel 1 -ngl 999 -fa on -c <uq4_c> --cache-ram 0 \
  --jinja --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 \
  --reasoning-budget 8192 \
  --reasoning-budget-message "Thinking budget reached. Give the final answer now." \
  --chat-template-kwargs '{"reasoning_effort":"high"}' --port 8080
```

After each load: resolved arguments in the log, a real warmup
completion, `vm_stat` and swap. **Fits** means it loads, answers a real
benchy cell at the deepest depth, and swap does not grow
(`site/method/speed-and-memory.md`).

## `machine-setup`

`PREFLIGHT_PROBE_PORT=8080 bash tools/preflight.sh`, saved. The wired
limit must read 25000; if not, report the owner's command
(`sudo sysctl iogpu.wired_limit_mb=25000`) and stop. Record free memory,
swap, disk, `gh auth status`, pi and llama-benchy versions.

```bash
export KIT=hardware/kamaji/benchmarks/bench35
export LLAMA=~/.local/share/choose-a-local-llm/llama.cpp-b12909
export BUDGET_MSG="Thinking budget reached. Give the final answer now."
export EVALPLUS_PYTHON="$(head -1 "$(command -v evalplus.codegen)" | sed 's/^#!//; s/ -E$//')"
```

## `uq4-depth`

Try `-c` 131072, then 98304, then 65536; take the first that fits as
`uq4_c`. Read 4096, 32768, 65536 and `-c` minus 1024 with run 33's
"Short speed readings" `llama-benchy` command (run 4 corpus, pp 512,
tg 128, 2 runs under 64K, 1 at or above, the pinned tokenizer folder).
Stop extending when tg falls under 8 or swap grows. Record `uq4_clean`
and `uq4_window` (clean depth minus 5%, rounded down to 4096). Then run
the EvalPlus smoke while loaded (`site/method/quality.md`):

```bash
SMOKE_BASE=http://127.0.0.1:8080 SMOKE_OUT="$PWD/$KIT/results/uq4-smoke" \
  "$EVALPLUS_PYTHON" benchmarks/evalplus-smoke.py uq4-smoke inkling-2-mini-ud-q4kxl \
  '{"chat_template_kwargs":{"reasoning_effort":"high"}}'
```

## `uq4-tool-smoke`, `uq4-guided`, `uq4-blind`, `uq4-quality-high`

As the blocks of the same names in
`hardware/arrietty/benchmarks/bench34/AGENT.md`, with port 8080, this
run's `KIT`, pi id `inkling-2-mini-ud-q4kxl` and `uq4_window`. The same
gates apply.

## `retry-sweep` and close

Retry only blocks that waited on a human. Archive evidence with
`tools/archive-evidence.sh hardware/kamaji/benchmarks/bench35/results run35`.
Stop the run's servers; disable both wake paths. Write the handing-over
section in `state.md`, commit, push, and report the close.
