# Run 50: EvalPlus retry on the four Run 49 Qwen4 configs

The owner approved Run 50 on 2026-12-11. It retries fast-mode EvalPlus
(HumanEval+) once at `high` and once at `xhigh` on the four configs Run 49
tested for agent coding. That is 8 runs. The owner wants to see whether
EvalPlus repeats the earlier scores. No agent coding, no speed work.

| Config id | Engine | Earlier EvalPlus high | Earlier EvalPlus xhigh |
|---|---|---|---|
| `qwen4-basalt-nvfp4-df2-s6` | Basalt | 0.957/0.896 | 0.957/0.890 |
| `qwen4-ista-iq3xxs-strata-int8-df2-s4` | Strata | 0.963/0.902 | 0.951/0.890 |
| `qwen4-ud-q4xl-strata-int8-mtp5` | Strata | 0.982/0.921 | 0.970/0.909 |
| `qwen4-ud-iq3s-q8-moecache8g` | llama.cpp | 0.970/0.909 | none |

Each block is new work: a second reading at the same config, by owner
request. The earlier result stays; this run adds one.

## The GPU must never sit idle (owner, 2026-12-11)

- **A heartbeat action is never "wait".** At every wakeup, check the
  block's own unit and its output. If the block ended, close it and start
  the next block in the same wakeup. If it is running, check real output
  growth (`codegen.log`, the samples file). If it is stuck or dead, fix or
  retry it now.
- **You are allowed to decide.** Any operational choice that keeps the GPU
  working is yours: retry, restart a server, fix a run-local script. Record
  each decision in one line in `state.md`.
- **Wake the coordinator** only when you truly cannot continue (a fixed
  parameter is wrong, an owner-only action). Then start the next runnable
  block anyway.

From the first action, arm a 20-minute heartbeat bound to your own T3
thread. **Also arm an event wake:** create a T3 webhook scheduled task
bound to your own thread (`schedule_task`, `schedule: {type: "webhook"}`,
`bindToCurrentThread: true`), with the prompt "Run 50 event wake: a block
ended or its server died. Act now." Save the URL in `$RUN_DIR/wake-url`
(mode 600), never in git. Per block, start a detached
`run50-wake-<block>` unit that loops `systemctl --user is-active -q` on
the EvalPlus unit, the watcher and the server (`sleep 15`) and POSTs one
JSON line to the URL the moment any of them leaves `active`. Launch every
long job as a detached transient systemd user unit and end the turn.
Post one short status line per wakeup in your own thread
([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed block receipts or blocking questions.
Name each block by config short id and effort.

## Round 3: Basalt third EvalPlus run (owner, 2026-12-12 evening; read first)

Rounds 1 and 2 are closed and merged. Basalt cannot run EvalPlus
deterministically (research run 2), so under the adoption rule
(`docs/agents/common-rules.md`, rule 14) it runs EvalPlus **3 times per
effort and the site keeps the lowest**. Round 1 ran it twice per effort
(the earlier reading plus `basalt-xhigh`/`basalt-high`). Round 3 adds the
third run.

Blocks, in order (folders `$RUN_DIR/output/r3-<block>/`):

- r3-basalt-xhigh
- r3-basalt-high
- retry-sweep

Settings: exactly the round 1 Basalt serve script and flags (the row's
`command`, loopback, no key), the round 1 request fields with the block's
effort. Start each block on a fresh server with the same warmup. Records:
a "Round 3" section in `results.md` and `state.md`. Message the coordinator
only when both blocks are done (one table) or if a block cannot run.

## Round 2: deterministic configs (owner, 2026-12-12; read first)

Round 1 (above) is closed and merged. Research run 2
(`../../research/run2/results.md` on branch `research2`, and
`../../research/evalplus-determinism-online.md`) found settings that make
EvalPlus repeat byte for byte on the smoke set for three configs. The owner
ordered a new round with them. **These readings replace every earlier
EvalPlus score of these configs on the site.** Basalt is out of this round.

Blocks, in order (folders `$RUN_DIR/output/r2-<block>/`):

- r2-ista-df2-xhigh
- r2-ista-df2-xhigh-b
- r2-ista-df2-high
- r2-q4xl-mtp5-xhigh
- r2-q4xl-mtp5-high
- retry-sweep

**Owner change (2026-12-12 ~16:00):** only the ISTA `xhigh` pair proves the
full suite repeats. Every other combination runs once.

**Owner change (2026-12-12 15:45):** llama is out of round 2: its row
already repeats (research run 2), so it proves nothing new. Each Strata
config and effort runs **twice** (`-b` is the second run, on a fresh
server, same settings). The goal is to prove the full suite repeats: in
each pair compare the raw samples file byte for byte, the base/plus, and
the forced and empty counts, and record "identical" or where they differ.

**Deterministic settings (fixed; a mismatch is stop and ask):**
- `qwen4-ista-iq3xxs-strata-int8-df2-s4`: the round 1 serve script and
  profile, plus `export STRATA_DETERMINISTIC=1` (`STRATA_ADAPT_FETCH=0`
  is already set). Verify both in the engine child environment.
- `qwen4-ud-q4xl-strata-int8-mtp5`: the round 1 serve script and profile,
  plus `export STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0`. Verify both in
  the engine child environment.
- `qwen4-ud-iq3s-q8-moecache8g`: the round 1 llama-server command,
  unchanged (it already repeats), with `--reasoning-budget 8192`.
- The research scripts that produced the proof are in
  `~/.cache/choose-a-local-llm/runs/research2/smoke/tools/` (`serve.sh` arm
  `D`); use them as a reference for the exact env.

**Every block starts on a fresh server:** stop the server, confirm the GPU
and port 8888 are free, start it again, and send the same discarded warmup
before the EvalPlus run. Do this between `xhigh` and `high` of one config
too: no server carries history from one block to the next.

Request fields, client and records are unchanged from round 1 (`EXTRA` with
the block's effort and `reasoning_budget_tokens` 8192, 16384 output cap,
`benchmarks/thinking-budget.py` for forced and empty counts). Add a
"Round 2" section to `results.md` and `state.md`; keep round 1 as it is.
Close as in round 1, then send one receipt table for the six blocks.

## Order

Engines carry over between blocks (one server per config, `xhigh` then
`high` on the same server):

- basalt-xhigh
- basalt-high
- ista-df2-xhigh
- ista-df2-high
- q4xl-mtp5-xhigh
- q4xl-mtp5-high
- llama-iq3s-xhigh
- llama-iq3s-high
- retry-sweep

When the last block closes, close the run.

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md), `CONVENTIONS.md`
and [Quality](../../../../site/method/quality.md) once. Work only in the
`run50` worktree: start every bash command with
`cd ~/.cache/choose-a-local-llm/worktrees/run50`, and verify
`git branch --show-current` prints `run50` before any commit. Never commit
in `~/code/choose-a-local-llm`. Stage only explicit paths, never
`git add -A`/`-u`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run50`.
One folder per block: `$RUN_DIR/output/<block>/`. Nothing under `/tmp`.
Follow [Evidence retention](../../../../docs/agents/evidence-retention.md).

At each block close:
- update `state.md` and `results.md` (one row per block)
- commit only `hardware/arrietty/benchmarks/bench50/` on `run50`
- push `run50` (that is not publishing)
- send the receipt

Never publish. Do not edit `data/` or `site/`; the coordinator records
results.

**Preflight on this Linux host:** no machine file, and `tools/preflight.sh`
has macOS-only checks; record those as not applicable and touch no
sysctls. Check Linux MemAvailable and swap, free VRAM, that the GPU and
port 8888 are free, and `tools/preflight.sh --disk-only` on the output
paths.

## Every server start

- **Engines:** use the installed engines and record each version. Install,
  upgrade, downgrade or build nothing. Keep both Strata trunks.
- **Listener:** loopback only, `--host 127.0.0.1 --port 8888`, no API key.
  EvalPlus runs on this host; nothing reaches the sandbox.
- **Guard v6** alive beside the server before the first request:
  `observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, from
  `~/.cache/choose-a-local-llm/runs/run43/tools/`.
- **Health:** health, the model id, and one discarded short warmup.
- **Limits:** at least 300 MiB free VRAM. Strata: zero expert file reads,
  `STRATA_ROUTE_TAIL_SKIP=0` verified in the engine child environment, and
  prefill chunks at 2048 (if 1536, the previous server left GPU memory:
  stop, wait for a clean GPU, restart).
- **One server at a time.** Keep the server up between the two efforts of
  one config. Stop it and confirm the GPU and port are free before the
  next config.
- **Host memory:** nothing else heavy runs on this host during a block.
  Memory backoff: name the competing processes, requeue, re-check every
  10 minutes.

## Configurations (fixed)

Serve exactly what Run 49 served for each config, minus the network
listener and API key. A mismatch is stop and ask, never a substitute.

- **`qwen4-basalt-nvfp4-df2-s6`:** the Basalt v0.7.2 serve script and flags
  of `~/.cache/choose-a-local-llm/runs/run49/output/basalt-xhigh-a2/`
  (`serve.sh`): `Qwen4-35B-A3B-NVFP4.basalt` at revision `4fb875b2…`,
  `--max-context 483328 --kv int8 --ple-io direct --expert-cache auto
  --drafter dflash2 --spec 6 --max-running 1`, alias
  `qwen4-35b-a3b-basalt-nvfp4-df2`.
- **`qwen4-ista-iq3xxs-strata-int8-df2-s4`:** the Strata profile and serve
  script of `run49/output/ista-df2-high-a2/` (`config.json`, `serve.sh`):
  ISTA trunk and pack, DFlash2 width 4, `--kv int8 --max-context 663552
  --expert-cache 2725 --prefill 2048`, `STRATA_ADAPT_FETCH=0`, alias
  `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`.
- **`qwen4-ud-q4xl-strata-int8-mtp5`:** the profile and serve script of
  `run49/output/q4xl-mtp5-high-a2/`: UD-Q4_K_XL trunk and pack, MTP K5,
  `--kv int8 --max-context 196608 --expert-cache 3391 --prefill 2048`,
  `--resident-experts`, alias `qwen4-35b-a3b-ud-q4xl-strata-mtp5`. It holds
  about 23 GB of host RAM: start it on a quiet host.
- **`qwen4-ud-iq3s-q8-moecache8g`:** the site row `command` (official
  llama-server, build recorded) plus `--reasoning-budget 8192` (fast mode,
  [Quality](../../../../site/method/quality.md)), alias
  `qwen4-35b-a3b-ud-iq3s-q8`. Check `llama-server --help` for the flag
  name of the installed build; if it has no reasoning-budget flag, stop and
  ask.

## Each EvalPlus block

The method tool is `benchmarks/run-humaneval.sh`, run from the worktree
root, as a detached unit, the same way Run 45 ran it
(`~/.cache/choose-a-local-llm/runs/run45/tools/chain-basalt-high.sh` is a
working example of the unit wiring; change only the run number, paths and
effort):

```bash
EXTRA='{"reasoning_effort":"<effort>","reasoning_budget_tokens":8192}'
RESULTS_BASE=<relative path to $RUN_DIR/output> \
EVALPLUS_BASE_URL=http://127.0.0.1:8888/v1 EVALPLUS_MAX_NEW_TOKENS=16384 \
EVALPLUS_EXTRA_BODY="$EXTRA" \
bash benchmarks/run-humaneval.sh <block> <alias> "$EXTRA"
```

- Fast mode: temperature 0 (greedy), 8192 reasoning budget, 16384 total
  output tokens. The effort is the block's.
- **On the first request, verify that the server applied the effort, the
  budget and the cap** (server log or response usage). If the effort is
  not applied, stop and ask.
- One scoped `benchmarks/run-watch.sh` on `codegen.log` beside it, and
  guard v6.
- After evaluation, run `benchmarks/thinking-budget.py` on the samples for
  the forced and empty counts (empty count from the samples file, never
  from a log line).
- Record: base and plus pass@1, forced and empty counts, active wall time,
  engine version, and any host incident.

**A recoverable failure is retried at once, inside its block** (server died,
guard stop caused by another process). Resume from the samples written so
far when the tool supports it; otherwise restart the block and say so.

## retry-sweep

Only items that needed the coordinator or the owner.

## Close

- Stop every Run 50 unit; release the GPU and port 8888.
- Disable the heartbeat and the wake webhook task; delete `wake-url`.
- Commit and push `run50`.

Then send one receipt with a table: one row per block with config id,
effort, base/plus, forced, empty, wall, engine version, host incidents and
evidence path.
