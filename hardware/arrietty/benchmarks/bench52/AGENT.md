# Run 52: deterministic EvalPlus for the six Qwen4 Strata rows

The owner approved Run 52 on 2026-12-13. Six Qwen4 Strata rows have an
EvalPlus reading that is not deterministic. This run gives each row one
deterministic reading with `STRATA_DETERMINISTIC=1` and
`STRATA_ADAPT_FETCH=0`
([common rules](../../../../docs/agents/common-rules.md), rule 14). The new
reading replaces the old one; the coordinator records it. No speed work, no
agent coding, no determinism proof (Strata's config is already proven).

| Block | Row | Trunk | Effort | Old reading |
|---|---|---|---|---|
| q4km-f16-high | `qwen4-ud-q4km-strata-f16` | Unsloth UD-Q4_K_M | high | 0.945/0.896 |
| iq3s-int8-high | `qwen4-ud-iq3s-strata-int8` | Unsloth UD-IQ3_S | high | 0.976/0.927 |
| ista-f16-xhigh | `qwen4-ista-iq3xxs-strata-f16` | ISTA IQ3_XXS | xhigh | 0.976/0.915 |
| ista-f16-high | `qwen4-ista-iq3xxs-strata-f16-high` | ISTA IQ3_XXS | high | 0.951/0.896 |
| ista-int8-xhigh | `qwen4-ista-iq3xxs-strata-int8-xhigh` | ISTA IQ3_XXS | xhigh | 0.963/0.902 |
| ista-int8-high | `qwen4-ista-iq3xxs-strata-int8-high` | ISTA IQ3_XXS | high | 0.957/0.909 |

## The GPU must never sit idle (read first)

- **A heartbeat action is never "wait".** At every wakeup, check the
  block's own unit and its output. If the block ended, close it and start
  the next block in the same wakeup. If it runs, check real output growth
  (`codegen.log`, the samples file). If it is stuck or dead, fix or retry
  it now.
- **You may decide operational things** that keep the GPU working: retry,
  restart a server, fix a run-local script. Write each decision in one line
  in `state.md`.
- **Wake the coordinator** only when you truly cannot continue. Then start
  the next runnable block anyway.

From the first action, arm a 20-minute heartbeat bound to your own T3
thread (`schedule_task`, interval 1,200,000 ms, `bindToCurrentThread:
true`). Also arm an event wake: a T3 webhook scheduled task bound to your
own thread, prompt "Run 52 event wake: a block ended or its server died.
Act now." Save its URL in `$RUN_DIR/wake-url` (mode 600), never in git, and
test it once with a POST of `{"test": true}`. Per long job, start a
detached `run52-wake-<block>` unit that loops `systemctl --user is-active
-q` on the job unit and the server unit (`sleep 15`) and POSTs one JSON line
to the URL when one leaves `active`. Launch every long job as a detached
transient systemd user unit and end the turn. Post one short status line
per wakeup in your own thread
([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed block receipts, gates and blocking
questions. Name each block by its mnemonic.

## Order

- q4km-prep
- q4km-f16-high
- q4km-evict
- iq3s-prep
- iq3s-int8-high
- iq3s-evict
- ista-prep
- ista-f16-xhigh
- ista-f16-high
- ista-int8-xhigh
- ista-int8-high
- ista-evict
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[server lore](../../../../docs/agents/server-lore.md), `CONVENTIONS.md` and
[Quality](../../../../site/method/quality.md) once.

The coordinator created your worktree. Start every bash command with
`cd ~/.cache/choose-a-local-llm/worktrees/run52`, and verify
`git branch --show-current` prints `run52` before any commit. Never commit
in `~/code/choose-a-local-llm`. Stage only explicit paths, never
`git add -A`/`-u`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run52`.
One folder per block: `$RUN_DIR/output/<block>/`. Nothing under `/tmp`.
Follow [Evidence retention](../../../../docs/agents/evidence-retention.md).

At each block close: update `state.md` and `results.md` (one row per
block), commit only `hardware/arrietty/benchmarks/bench52/` on `run52`,
push `run52` (that is not publishing), and send the receipt.

Never publish. Never edit `data/`, `site/` or `~/.pi/agent`. Never run
`tools/gen-pi-models.mjs` (this run needs no Pi config). Never score.

**Preflight on this Linux host:** no machine file; `tools/preflight.sh`
has macOS-only checks, so record them as not applicable and touch no
sysctls. Check Linux MemAvailable and swap (judge swap by growth), free
VRAM, that the GPU and port 8888 are free, and `tools/preflight.sh
--disk-only` on the output paths and `~/.local/share/strata`.

## Fixed parameters (a mismatch is stop and ask)

- **Engine:** the installed Strata, Control and CUDA engine 0.1.77
  (`~/.local/share/strata/releases/0.1.77/`, release v0.2.29). Install,
  upgrade or build no engine.
- **Trunk location:** Strata's default `~/.local/share/strata/` (owner
  decision for this run). One trunk at a time: each `*-evict` block deletes
  the trunk and pack before the next `*-prep`.
- **Source files** (in the Hugging Face cache; download nothing):
  - `UNS=/mnt/models/huggingface/hub/models--unsloth--Qwen4-35B-A3B-GGUF/snapshots/85a51187d937d87d799be9a10fa30732ee31432c`
  - UD-Q4_K_M shard 1: `$UNS/UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf`, blob `e726deb2…7d76`.
  - UD-IQ3_S shard 1: `$UNS/UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf`, blob `63ad2e3c…1f74`.
  - Unsloth PLE (shard 2, shared by both): `$UNS/UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00002-of-00002.gguf`, blob `419b9385…c4b4`.
  - ISTA shard 1: `/mnt/models/huggingface/hub/models--ISTA-DASLab--Qwen4-35B-A3B-GSQ-RCO-GGUF/snapshots/57c1c9fe6aeb68330d48cbe970f17e514896ba88/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf`, blob `6c9edd5e…b033`.
  - ISTA PLE: `/mnt/models/huggingface/hub/models--ISTA-DASLab--Qwen4-35B-A3B-GSQ-RCO-GGUF/blobs/7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49` (the BF16 n-gram table).

  Check each shard 1 with `sha256sum` against its blob name before its
  build. A mismatch is stop and ask.
- **Deterministic settings** in every `serve.sh`: `export
  STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0 STRATA_ROUTE_TAIL_SKIP=0`.
  Verify all three in the engine child environment (`/proc/<pid>/environ`
  of the engine) and save it as `child-env.txt`. A profile `env` that sets
  `STRATA_ADAPT_FETCH` to another value must be changed to `0`.
- **No drafter** in any block: `"drafting": "off"`, no `qwen4_mtp*` keys,
  no `--draft*` arguments, `--spec 2 --suffix-draft 0 --lookup-max-t 0`
  (the native pack needs `--spec 2`). `/metrics` must show zero proposals.
- **Listener:** loopback, `--host 127.0.0.1 --port 8888`, no API key.

## Every server start

- **One server at a time.** Every block starts on a fresh server: stop the
  previous one and confirm the GPU and port 8888 are free first, also
  between two efforts of one config.
- **Guard v6 alive beside it** before the first request:
  `~/.cache/choose-a-local-llm/runs/run43/tools/observe-pressure-v6.py`,
  SHA-256 `e663927b…c19a`, started the way
  `~/.cache/choose-a-local-llm/runs/run49/output/q4xl-mtp5-high-a2/serve.sh`
  starts it.
- **Health:** health, the model id, and one discarded short warmup.
- **Strata checks:** zero expert file reads after the warmup; prefill
  chunks at 2048 (if 1536, the previous server left GPU memory: stop, wait
  for a clean GPU, start again); at least 300 MiB free VRAM.
- **Host memory:** nothing else heavy runs on this host during a block.
  Memory backoff: name the competing processes, requeue, re-check every 10
  minutes (checklist, step 8).

### The Strata profile and serve script

Each config writes a `config.json` profile and a `serve.sh` in the block
folder, in the same shape as
`~/.cache/choose-a-local-llm/runs/run42/config/ctx704512/config.json` (a
Control profile with `exe`, `model_name`, `tokenizer`, `cwd`, `drafting`,
`env`, `log` and `args`) and the Run 49 `serve.sh` (guard first, then
`strata serve --profile "$CELL/config.json" --host 127.0.0.1 --port 8888
--parallel 1 --ready-file "$CELL/ready.json" --output jsonl`, without the
API key line). The `args` of each config are in its prep block.

## Each EvalPlus block

The method tool is `benchmarks/run-humaneval.sh`, run from the worktree
root as a detached unit. Run 50's chain under
`~/.cache/choose-a-local-llm/runs/run50/tools/` (`r2-master.sh`) is a
working example of the unit wiring; change only the run number, paths,
config and effort.

```bash
EXTRA='{"reasoning_effort":"<effort>","reasoning_budget_tokens":8192}'
RESULTS_BASE=<relative path to $RUN_DIR/output> \
EVALPLUS_BASE_URL=http://127.0.0.1:8888/v1 EVALPLUS_MAX_NEW_TOKENS=16384 \
EVALPLUS_EXTRA_BODY="$EXTRA" \
bash benchmarks/run-humaneval.sh <block> <alias> "$EXTRA"
```

- Fast mode: temperature 0, 8,192 reasoning budget, 16,384 total output
  tokens, the block's effort.
- On the first request, verify on the server log that the effort, the
  budget and the cap were applied (`thinking: N of budget 8192 (max
  16384)` lines). If the effort is not applied, stop and ask.
- One scoped `benchmarks/run-watch.sh` beside it (checklist, step 6), and
  guard v6.
- After evaluation, run `benchmarks/thinking-budget.py` on the samples.
  Count empty answers from the samples file. Count forced answers from
  `finish.jsonl` (reasoning tokens at or past 8,192), as Run 51 did.
- Record base and plus pass@1, forced and empty counts, active wall time,
  the engine version, `child-env.txt`, and `deterministic: true`.
- **A recoverable failure is retried at once, inside its block** (server
  died, guard stop caused by another process): restart the block from the
  start on a fresh server, and say so. Never resume a deterministic block
  from partial samples.

## q4km-prep

1. Check that `~/.local/share/strata/trunks/` and `packs/` are empty
   (Run 51 left none). If anything is there, stop and ask.
2. Check the UD-Q4_K_M shard 1 hash. Run `tools/preflight.sh --disk-only
   ~/.local/share/strata` (needs about 25 GB).
3. Build as one bounded detached job (`run52-prep-q4km`), logs in the
   block folder:

   ```bash
   set -euo pipefail
   STRATA="$HOME/.local/share/strata"
   CONTROL="$STRATA/releases/0.1.77/control"
   PY="$CONTROL/python/bin/python3"
   TOOLS="$CONTROL/tools"
   BASE="$UNS/UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf"
   TRUNK="$STRATA/trunks/Qwen4-35B-A3B-UD-Q4_K_M-trunk40.gguf"
   PACK="$STRATA/packs/qwen4-ud-q4-k-m"
   PROFILE="$STRATA/profiles/qwen4-ud-q4-k-m-40x256.bin"
   "$PY" "$TOOLS/qwen4_split_gguf.py" --gguf "$BASE" --out "$TRUNK"
   "$PY" "$TOOLS/iq_pack.py" --gguf "$TRUNK" --out "$PACK" --compat-bf16
   PYTHONPATH="$CONTROL" "$PY" -c 'import sys; from strata_control.qwen4_family import write_uniform_profile; write_uniform_profile(sys.argv[1])' "$PROFILE"
   ```

   At each wakeup check that the trunk grows. If it stops for 20 minutes
   with no process, delete the partial trunk and start once more; a second
   stall is a gate.
4. Record the trunk and profile SHA-256 and the pack size.

**Config `qwen4-ud-q4km-strata-f16`**, alias `qwen4-35b-a3b-ud-q4km-fp16`:
`--serve --pack $PACK --native $TRUNK --native-dense-gguf $TRUNK
--ple-gguf <Unsloth PLE> --ple-io direct --expert-profile $PROFILE
--expert-cache 3200 --kv fp16 --max-context 147456 --prefill 2048
--resident-experts --no-prefill-borrow --prompt-cache 1
--conversation-cache-mib 0 --spec 2 --suffix-draft 0 --lookup-max-t 0`.
`tokenizer` and `cwd` from the pack; env `CUDA_DEVICE_ORDER=PCI_BUS_ID
STRATA_NO_ARENA_THP=1 STRATA_RESIDENT_PIN=1 STRATA_RESIDENT_HEADROOM_GIB=2`
plus the deterministic settings.

## q4km-f16-high

Each EvalPlus block, effort `high`, config `qwen4-ud-q4km-strata-f16`.

## q4km-evict

Stop the server. Delete the UD-Q4_K_M trunk and pack (keep the profile).
List the two folders in `state.md`. Do not touch any file under
`/mnt/models`.

## iq3s-prep

As `q4km-prep`, with `BASE=$UNS/UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf`,
`TRUNK=$STRATA/trunks/Qwen4-35B-A3B-UD-IQ3_S-trunk40.gguf`,
`PACK=$STRATA/packs/qwen4-ud-iq3-s`,
`PROFILE=$STRATA/profiles/qwen4-ud-iq3-s-40x256.bin`, job `run52-prep-iq3s`.

**Config `qwen4-ud-iq3s-strata-int8`**, alias
`qwen4-35b-a3b-ud-iq3s-strata-int8`: as the UD-Q4_K_M config with this
pack, trunk and profile, and `--expert-cache 3072 --kv int8 --max-context
262144`.

**Dated deviation (coordinator, 2026-12-13):** this row was measured on
Strata v0.2.28 with `--mmap-experts --resident-budget-gib 6`. The installed
v0.2.29 has neither flag; this block uses `--resident-experts` (all experts
pinned in host RAM), as every v0.2.29 Unsloth config does. A drafter-free
temperature-0 run depends on the weights and settings, not on where the
experts sit; write the deviation in the record.

## iq3s-int8-high

Each EvalPlus block, effort `high`, config `qwen4-ud-iq3s-strata-int8`.

## iq3s-evict

As `q4km-evict`, for the UD-IQ3_S trunk and pack.

## ista-prep

As `q4km-prep`, with the ISTA shard 1 as `BASE`,
`TRUNK=$STRATA/trunks/qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`,
`PACK=$STRATA/packs/qwen4-35b-a3b-gsq-rco-iq3xxs`, job `run52-prep-ista`,
and **no profile step**: reuse the existing
`$STRATA/profiles/expert-profile-40x256.bin` (record its SHA-256).

**Config `qwen4-ista-iq3xxs-strata-f16`**, alias
`qwen4-35b-a3b-gsq-iq3xxs-strata-f16`: the args of
`~/.cache/choose-a-local-llm/runs/run48/output/mendel-blind-high/config.json`
(`--kv fp16 --max-context 385024 --expert-cache 2725`, the ISTA pack,
trunk, PLE and profile), with its `env` and the deterministic settings
(`STRATA_ADAPT_FETCH` becomes `0`; that profile had `2`).

**Config `qwen4-ista-iq3xxs-strata-int8`**, alias
`qwen4-35b-a3b-gsq-iq3xxs-strata-int8`: the args and env of
`~/.cache/choose-a-local-llm/runs/run42/config/ctx704512/config.json`
(`--kv int8 --max-context 704512 --expert-cache 2725`), plus
`STRATA_DETERMINISTIC=1` and `STRATA_ROUTE_TAIL_SKIP=0`.

Copy those profiles into the block folder and change only `log`, the
deterministic env and `model_name` if it differs from the alias.

## ista-f16-xhigh, ista-f16-high

Each EvalPlus block, effort `xhigh` then `high`, config
`qwen4-ista-iq3xxs-strata-f16`, a fresh server for each.

## ista-int8-xhigh, ista-int8-high

Each EvalPlus block, effort `xhigh` then `high`, config
`qwen4-ista-iq3xxs-strata-int8`, a fresh server for each.

## ista-evict

As `q4km-evict`, for the ISTA trunk and pack. Afterwards no trunk or pack
is left on the host.

## retry-sweep

Only items that needed the coordinator or the owner.

## Close

- Stop every Run 52 unit; release the GPU and port 8888.
- Disable the heartbeat and the wake webhook task; delete `wake-url`.
- Commit and push `run52`.

Then send one receipt with a table: one row per block with the row id,
effort, base/plus, forced, empty, wall, engine version, `deterministic:
true`, and any host incident.
