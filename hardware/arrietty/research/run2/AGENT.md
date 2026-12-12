# Research run 2: EvalPlus determinism

You are the researcher. Work the items in [index.md](./index.md) in order.
Each item's file says what to find out.

## Rules

- **Worktree:** work only in `~/.cache/choose-a-local-llm/worktrees/research2`
  (branch `research2`). Start every bash command with that `cd`. Commit
  only `hardware/arrietty/research/` files, by explicit path. Push the
  `research2` branch at each milestone. Never commit or push master,
  never publish, never edit `data/` or `site/`.
- **Storage:** scratch and raw outputs under
  `~/.cache/choose-a-local-llm/runs/research2/`, nothing under `/tmp`.
  Follow [Evidence retention](../../../../docs/agents/evidence-retention.md).
- **Hardware:** the GPU is yours for this run; one server at a time, on
  `127.0.0.1:8888`, with guard v6 (`observe-pressure-v6.py`, SHA-256
  `e663927b…c19a`, from `~/.cache/choose-a-local-llm/runs/run43/tools/`)
  beside it. Use the installed engines; install, upgrade or build nothing,
  and keep both Strata trunks. Keep `STRATA_ROUTE_TAIL_SKIP=0`. Run no
  test suite or other heavy job beside a loaded server (systemd-oomd
  kills a Strata server near 23 GB of host RAM).
- **Long jobs** run as detached transient systemd user units; end the turn
  and let a 20-minute heartbeat bound to your own thread bring you back.
  A heartbeat action is never "wait". Never let the GPU sit idle while
  tests remain.
- **Web research** is allowed and expected (docs, source, issue
  trackers). Cite the source of each claim.
- Read `CONVENTIONS.md` before writing; short, plain sentences.

## Output

- `results.md` in this folder: per engine, what was tested, the outputs
  compared, and the finding.
- At the top of `results.md`, a **summary for the owner** (at most 15
  lines): for each engine either the exact config that repeats
  byte-identically (flags, env, request fields) and its cost, or why it
  cannot repeat; and whether earlier llama.cpp/Qwen3.8 runs were really
  identical on repeat.
- `state.md` with a short record of what ran.
- Tick the item in `index.md`, commit, push `research2`.

When done, send the coordinator one message with the summary and a yes or
no: does a stable config exist for all three engines?
