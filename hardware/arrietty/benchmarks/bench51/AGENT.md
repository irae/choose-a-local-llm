# Run 51: Swift Qwen4-35B-A3B `Q4_K_XL` on Strata, the new-model order

The owner approved Run 51 on 2026-12-13. It tests a new model, UkisAI's
Swift Qwen4-35B-A3B (a fine-tune of Qwen4-35B-A3B), in the `Q4_K_XL` GGUF,
on Strata with int8 KV. It follows
[the order of a new-model run](../../../../docs/agents/planning.md#the-order-of-a-new-model-run-owner-2026-12-13)
step by step, once each: the owner wants one reading of every step by the
book. Parity repeats come in later runs. Effort `xhigh` only (the model's
published default; the model card says it was trained and benchmarked at
`xhigh`).

## The GPU must never sit idle (owner, 2026-12-11; read first)

- **A heartbeat action is never "wait".** At every wakeup, check the
  block's own unit and its output. If the block ended, close it and start
  the next block in the same wakeup. If it runs, check real output growth.
  If it is stuck or dead, fix or retry it now.
- **You are allowed to decide.** Any operational choice that keeps the GPU
  working is yours: retry, restart a server, fix a run-local script. Write
  each decision in one line in `state.md`.
- **Wake the coordinator** only when you truly cannot continue (a fixed
  parameter is wrong, a tool cannot run, an owner-only action). Then start
  the next runnable block anyway.

From the first action, arm a 20-minute heartbeat bound to your own T3
thread (`schedule_task`, interval 1,200,000 ms, `bindToCurrentThread:
true`). **Also arm an event wake:** a T3 webhook scheduled task bound to
your own thread (`schedule: {type: "webhook"}`), prompt "Run 51 event
wake: a block ended or its server died. Act now." Save the URL in
`$RUN_DIR/wake-url` (mode 600), never in git, and test it once with a POST
of `{"test": true}`. Per long job, start a detached `run51-wake-<block>`
unit that loops `systemctl --user is-active -q` on the job unit and the
server unit (`sleep 15`) and POSTs one JSON line to the URL the moment one
leaves `active`. Launch every long job as a detached transient systemd
user unit and end the turn. Post one short status line per wakeup in your
own thread ([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed block receipts, gates and blocking
questions. Name each block by its mnemonic.

## Order

- swift-prep
- swift-scout-32k
- swift-placement
- swift-common-window
- swift-drafter-climb
- swift-ceiling
- swift-curve
- swift-evalplus-xhigh
- swift-toolcall-smoke
- swift-mendel-blind-xhigh
- swift-mendel-guided-xhigh
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md) and
[status lines](../../../../docs/agents/status-lines.md) once per session.
Each block names the other pages it needs. Read `CONVENTIONS.md` before
you write.

The coordinator created your worktree. Start every bash command with
`cd ~/.cache/choose-a-local-llm/worktrees/run51`, and verify
`git branch --show-current` prints `run51` before any commit. Never commit
in `~/code/choose-a-local-llm`. Stage only explicit paths, never
`git add -A`/`-u`. Read [state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run51`.
One folder per block: `$RUN_DIR/output/<block>/`, one subfolder per
server (`$CELL`). Nothing under `/tmp`. Run-local tools go in
`$RUN_DIR/tools/`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md).

At each block close:
- update `state.md` (medium status form) and `results.md` (one section per
  block, with the method tool and its version beside every number)
- write every value later blocks need as an assignment under "Derived
  values" in `state.md` (for example `PLACEMENT=3391`)
- commit only `hardware/arrietty/benchmarks/bench51/` on `run51`
- push `run51` (that is not publishing)
- send the receipt

Never publish. Never edit `data/`, `site/` or `~/.pi/agent`; the
coordinator records results.

**Preflight on this Linux host:** no machine file, and `tools/preflight.sh`
has macOS-only checks; record those as not applicable and touch no
sysctls. Check Linux MemAvailable and swap (judge swap by its growth),
free VRAM, that the GPU and port 8888 are free, and
`tools/preflight.sh --disk-only` on the real output paths. Record
`llama-benchy --version`, the Strata version, `pi --version` and
`git -C ~/code/mendel-benchmark rev-parse --short HEAD` in `state.md`.

## Fixed parameters (identity; a mismatch is stop and ask)

- **Model files:** `ukisai/Swift-Qwen4-35B-A3B-GGUF` at revision
  `660ec6cb76afef682697c24d03c331ee2d9c0d05`, folder `Q4_K_XL/`, already
  in the configured Hugging Face cache.
  `SNAP=/mnt/models/huggingface/hub/models--ukisai--Swift-Qwen4-35B-A3B-GGUF/snapshots/660ec6cb76afef682697c24d03c331ee2d9c0d05/Q4_K_XL`.

  | File | Bytes | SHA-256 |
  |---|---:|---|
  | `Swift-Qwen4-35B-A3B-Q4_K_XL-00001-of-00002.gguf` | 24,719,106,016 | `c0b1a1570b8bb9bc44d91f6b7782e509ca9dedd73da0858c1530a78b507df712` |
  | `Swift-Qwen4-35B-A3B-Q4_K_XL-00002-of-00002.gguf` | 11,520,258,240 | `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` |

  Shard 2 (the n-gram embedding table, the PLE) is a hardlink of the
  Unsloth Qwen4 blob with the same SHA-256. Download nothing.
- **Engine:** the installed Strata, Control and CUDA engine 0.1.77
  (`~/.local/share/strata/releases/0.1.77/`). Install, upgrade or
  downgrade nothing.
- **KV:** `--kv int8`. Reason (coordinator, 2026-12-13): Swift keeps the
  Qwen4 architecture, and int8 is the Qwen4 pick on Strata (Runs 42–46).
- **Effort:** `xhigh` on every request that carries an effort.
- **Quality-reducing settings off:** `STRATA_ROUTE_TAIL_SKIP=0`, verified
  in the engine child environment at every start
  ([common rules](../../../../docs/agents/common-rules.md), rule 5).
- **MTP drafter:** Swift ships the base model's Dec 7 (`1207`) MTP head
  (model card). The existing runtime
  `~/.local/share/strata/models/qwen4-35b-a3b/ud-q4-k-xl-dec7/mtp-rt` was
  built from the same Qwen Dec 7 BF16 MTP tensors (Run 39). Reuse it;
  check its files against `runtime.sha256` in its parent folder.
- **DFlash2 drafter:** `~/.local/share/strata/dflash2/qwen4-35b-a3b-dflash2.q4_0-selq4.pack`
  (SHA-256 `5998c272…f008b`), draft vocabulary
  `~/.local/share/strata/releases/0.1.77/control/data/draft_vocab.bin`.
  It was trained for base Qwen4; the climb measures what it gives Swift.
- **No determinism proof:** Strata's deterministic EvalPlus config is
  already proven (rule 14 applies to new engines, not new models).

## Derived parameters (the run measures them; newest wins)

Each block writes its values to `state.md`; later blocks read them there.

| Name | Set by | Planning-time value and source |
|---|---|---|
| `LARGEST` (drafter with least free VRAM) | swift-scout-32k | none |
| `PLACEMENT` (`--expert-cache`) | swift-placement | 3391 (Unsloth `UD-Q4_K_XL` on Strata, Runs 39, 44, 45) |
| `SLOPE` (MiB of VRAM per allocated token) | swift-common-window | none |
| `WINDOW` (common drafter window) | swift-common-window | none |
| `WINNER` (drafter family and width) | swift-drafter-climb | none; MTP K5 won for Unsloth `UD-Q4_K_XL` (Run 45) |
| `ALIAS` | swift-drafter-climb | `swift-qwen4-35b-a3b-q4xl-strata` plus `-mtp<K>`, `-df2-s<K>`, or nothing for no drafter |
| `LIMIT` (published allocation) | swift-ceiling | about 196,608 (Unsloth `UD-Q4_K_XL` MTP5, Run 45) |
| `PI_WINDOW` | swift-curve | `LIMIT - 4096`, capped by the 8 tok/s speed gate |

**Numbers the method leaves to the runbook** (coordinator, 2026-12-13):
- **Memory floor:** at least 300 MiB free VRAM at peak, sampled during
  each request (not only at load). The window math aims at 450 MiB (the
  floor plus half the floor as margin).
- **Back-off and rung step:** 8,192 tokens of allocation.
- **Noise margin:** 5% of decode tok/s.
- **Loses badly:** more than 10% slower than the fastest candidate at the
  deep depth.

## Every server start

- **One server at a time.** Stop the previous server and confirm the GPU
  and port 8888 are free before the next one starts.
- **Listener:** loopback, `--host 127.0.0.1 --port 8888`, no API key,
  except in the Mendel blocks (see there).
- **Guard v6 alive beside it** before the first request:
  `~/.cache/choose-a-local-llm/runs/run43/tools/observe-pressure-v6.py`,
  SHA-256 `e663927b…c19a`, started the way the Run 49 `serve.sh` starts it.
- **Health:** health, the model id, and one discarded short warmup
  ([common rules](../../../../docs/agents/common-rules.md), rule 2).
- **Strata checks:** `STRATA_ROUTE_TAIL_SKIP=0` in the child environment;
  zero expert file reads; prefill chunks at 2048. If Strata starts with
  1536-token chunks, the previous server left GPU memory: stop, wait for a
  clean GPU, start again. Record "MiB of VRAM free with everything loaded"
  and the expert slots from the engine log.
- **Host memory:** the Q4_K_XL config pins about 23 GB of experts in host
  RAM. Nothing else heavy runs on this host while a server is up. Memory
  backoff: name the competing processes, requeue, re-check every 10
  minutes (checklist, step 8).

### The Strata profile

Start from the Run 49 Q4_K_XL profile and serve script:
`~/.cache/choose-a-local-llm/runs/run49/output/q4xl-mtp5-high-a2/config.json`
and `serve.sh`. Copy them into the cell folder and change only these
fields:
- `model_name`: `ALIAS` (scout, placement and climb cells may use any
  `swift-qwen4-35b-a3b-q4xl-strata*` name; write it down).
- `tokenizer`, `cwd`, `--pack`: the Swift pack
  `~/.local/share/strata/packs/swift-qwen4-q4-k-xl`.
- `--native` and `--native-dense-gguf`: the Swift trunk
  `~/.local/share/strata/trunks/Swift-Qwen4-35B-A3B-Q4_K_XL-trunk40.gguf`.
- `--ple-gguf`: `$SNAP/Swift-Qwen4-35B-A3B-Q4_K_XL-00002-of-00002.gguf`.
- `--expert-profile`: `~/.local/share/strata/profiles/swift-qwen4-q4-k-xl-40x256.bin`.
- `--expert-cache`, `--max-context`: the block's values; `log`: the cell
  folder.
- **Drafter keys**, one of three:
  - **No drafter:** `"drafting": "off"`; remove `qwen4_mtp`,
    `qwen4_mtp_mode` and `qwen4_mtp_spec`; no `--draft*` arguments.
    `/metrics` must report `drafting: off` with zero proposals.
  - **MTP K:** `"drafting": "mtp"`, `qwen4_mtp` (the runtime above),
    `"qwen4_mtp_mode": "on"`, `"qwen4_mtp_spec": K`, and the
    `--spec-min-p 0.5 --mtp-max-t 0` arguments.
  - **DFlash2 K:** `"drafting": "manual"`; remove the `qwen4_mtp*` keys;
    add `--draft dflash2 --draft-model <DFlash2 pack> --draft-tap
    block-input --draft-fallback none --mtp-draft-vocab <draft vocab>
    --spec K --draft-cap K --draft-conf 0.35`.
- `serve.sh`: the Run 49 file with the cell path, `--host 127.0.0.1`, and
  no `STRATA_API_KEY` line.

Keep every other argument and environment value of the Run 49 profile
(`--kv int8 --prefill 2048 --resident-experts --prompt-cache 1
--conversation-cache-mib 0 --vram-reserve-mib 512 --ple-io direct
--no-prefill-borrow --suffix-draft 0 --lookup-max-t 0 --lookup-chain 0`,
`STRATA_NO_ARENA_THP=1 STRATA_RESIDENT_PIN=1 STRATA_RESIDENT_HEADROOM_GIB=2`).
For a drafter, check the effective width in the start log and real
proposals in `/metrics`. A clamped width is recorded at its effective
width (rule 12).

## The two measurement commands

**Speed: `llama-benchy`** ([common rules](../../../../docs/agents/common-rules.md),
rule 13). Serve the corpus once per session:
`python3 -m http.server 8089 --bind 127.0.0.1` from
`~/.cache/choose-a-local-llm/runs/run42/output/int8-depth-sweep-v1/`
(`corpus-ext-v1.txt`, SHA-256 `4a3c5da5…fe16`; check it once). One cell:

```bash
llama-benchy --base-url http://127.0.0.1:8888/v1 --model "$ALIAS" \
  --tokenizer /mnt/models/huggingface/hub/models--ukisai--Swift-Qwen4-35B-A3B/snapshots/b4be5d497ee6c2ac6312aa32f88fdfead364422e/tokenizer-compat \
  --book-url http://127.0.0.1:8089/corpus-ext-v1.txt \
  --pp 2048 --tg 128 --depth <D> --runs 1 --no-cache --exit-on-first-fail \
  --post-run-cmd "nvidia-smi --query-gpu=memory.free --format=csv,noheader >> $CELL/vram.log" \
  --format json --save-result "$CELL/benchy-<D>.json"
```

- Read decode and prefill tok/s from the result file.
- **llama-benchy has not run against Strata before** (rule 13,
  "Untested"). The first cell is that test: check that the engine log
  shows zero reused prompt tokens for the `--no-cache` request, and that
  the decode number agrees with the engine log. If the tool fails or
  misreads the stream, stop that cell, write the command, the version and
  the error in `state.md`, send it to the coordinator as a gate, and run
  `swift-evalplus-xhigh` meanwhile (see that block). Never build a
  substitute.

**Recall: the run-local exact-recall request.** llama-benchy has no
recall test, so recall is a separate request:
`$RUN_DIR/tools/recall.py` (SHA-256
`38ad177f57a17b06bc20e90d082ca662619474dc2775ce6d4454029a895b7545`; it
needs the Swift pack, so it runs after `swift-prep`), with the bundled
Strata Python (`STRATA_PY=~/.local/share/strata/releases/0.1.77/control/python/bin/python3`):

```bash
"$STRATA_PY" "$RUN_DIR/tools/recall.py" <alloc> "$CELL" --model "$ALIAS" [--target <tokens>] [--trials 3]
```

- One thinking-off, 64-token request with the needle at 50% and a fresh
  code. The default target is `alloc - 4096`. Strict verdict: the reply is
  the code alone. Exit 0 is a pass.
- Only after a failed request, run it once more with `--trials 3`; that
  passes on 2 of 3. The same rule holds in every block.
- Its timings never become a speed number.
- While it runs, sample `nvidia-smi` free memory every 2 s into the cell
  folder; the lowest sample decides the floor.

## swift-prep

Read [Run storage](../../../../docs/agents/standing-rules.md#run-storage)
first.

1. **Evict every Strata trunk and pack (owner, 2026-12-13).** Only the
   Swift trunk may exist during this run. Delete:
   - `~/.local/share/strata/trunks/qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`
   - `~/.local/share/strata/trunks/Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf`
   - `~/.local/share/strata/packs/qwen4-35b-a3b-gsq-rco-iq3xxs/`
   - `~/.local/share/strata/packs/qwen4-ud-q4-k-xl/`

   Keep the MTP runtimes under `~/.local/share/strata/models/`, the
   DFlash2 folder and the old profiles. List the folders before and after
   in `state.md`. Then run `tools/preflight.sh --disk-only` on
   `~/.local/share/strata` (the trunk needs about 25 GB).
2. **Check the source files** against the table above (`sha256sum` on the
   snapshot paths). A mismatch is stop and ask.
3. **Build the trunk, pack and profile** with the bundled Control tools,
   as one bounded detached job (`run51-prep`), logs in
   `$RUN_DIR/output/swift-prep/`:

   ```bash
   set -euo pipefail
   STRATA="$HOME/.local/share/strata"
   CONTROL="$STRATA/releases/0.1.77/control"
   PY="$CONTROL/python/bin/python3"
   TOOLS="$CONTROL/tools"
   BASE="$SNAP/Swift-Qwen4-35B-A3B-Q4_K_XL-00001-of-00002.gguf"
   TRUNK="$STRATA/trunks/Swift-Qwen4-35B-A3B-Q4_K_XL-trunk40.gguf"
   PACK="$STRATA/packs/swift-qwen4-q4-k-xl"
   PROFILE="$STRATA/profiles/swift-qwen4-q4-k-xl-40x256.bin"
   "$PY" "$TOOLS/qwen4_split_gguf.py" --gguf "$BASE" --out "$TRUNK"
   "$PY" "$TOOLS/iq_pack.py" --gguf "$TRUNK" --out "$PACK" --compat-bf16
   PYTHONPATH="$CONTROL" "$PY" -c 'import sys; from strata_control.qwen4_family import write_uniform_profile; write_uniform_profile(sys.argv[1])' "$PROFILE"
   touch "$RUN_DIR/output/swift-prep/preparation-complete"
   ```

   Run 39 lost a night to a stalled trunk conversion. At each wakeup check
   that the trunk file grows. If it stops growing for 20 minutes and the
   process is gone, delete the partial trunk and start the job again once;
   a second stall is a gate.
4. **Record** the SHA-256 of the trunk and the profile, the pack size, and
   the MTP runtime check against `runtime.sha256`.

Done when the completion marker, the hashes and the runtime check are in
`state.md`.

## swift-scout-32k

[Planning](../../../../docs/agents/planning.md), "Scout first" and step 1.
Read [Quality](../../../../site/method/quality.md) first.

Three candidates, each on its own server at `--max-context 32768` and
`--expert-cache 3391`:
- no drafter
- MTP K5 (the widest MTP that won on Qwen4 Q4_K_XL)
- DFlash2 K6 (the widest DFlash2 on the site)

For each: start, health, warmup, record free VRAM with everything loaded,
then the EvalPlus smoke in fast mode at `xhigh`:

```bash
SMOKE_BASE=http://127.0.0.1:8888 SMOKE_OUT="$CELL/smoke" \
  "$EVALPLUS_PY" benchmarks/evalplus-smoke.py swift-scout-<cand> "$ALIAS" \
  '{"reasoning_effort":"xhigh","reasoning_budget_tokens":8192}'
```

`$EVALPLUS_PY` is the EvalPlus venv's Python
(`head -1 "$(command -v evalplus.codegen)" | sed 's/^#!//; s/ -E$//'`).

- A candidate passes when it loads at 32,768 and the smoke prints a pass.
- A candidate that fails is recorded and stops; the others go on. If all
  three fail, the model is not adopted on any machine: record it, close
  the run and send the receipt.
- `LARGEST` = the passing drafter candidate with the least free VRAM.

## swift-placement

[Speed & Memory](../../../../site/method/speed-and-memory.md#tiered-placement-and-gpu-cache-sizing)
and planning step 2. This is the one pick a runner makes.

No drafter, `--max-context 32768`. One server per expert-cache value:
`2048`, `2725`, `3391`, `4096`. At each, record the expert slots and VRAM
from the start log and free VRAM with everything loaded, and run two
`llama-benchy` cells: `--depth 4096` and `--depth 24576`. A value that
leaves less than 300 MiB free or reads experts from file is recorded as
failed and gets no cells.

**Pick (`PLACEMENT`):** the rule of
[the placement study](../../../../site/studies/qwen4-experts-placement.md)
(Method, item 3), the prior art for this model family: the smallest
value whose 24K prefill and 24K decode are both at least 90% of the best
values measured, with at least 300 MiB free. Other prior art: 3391 for
Unsloth `UD-Q4_K_XL` (Runs 39, 44, 45), 2725 for ISTA `IQ3_XXS` (Run 46).
If the prior art makes you choose another value, choose it and write why.
Write `PLACEMENT=<n>` and the reason in `state.md`. The owner may change
this pick later.

## swift-common-window

Planning step 3. Use `LARGEST` at `PLACEMENT`.

1. **Math.** Start `LARGEST` at `--max-context 32768` and record free
   VRAM `F32`; stop it; start it at `--max-context 65536` and record
   `F64`. Load and warmup only.
   `SLOPE = (F32 - F64) / 32768` MiB per token.
   `WINDOW = 65536 + floor((F64 - 450) / SLOPE)`, rounded down to a
   multiple of 8,192.
2. **Check.** Start `LARGEST` at `--max-context $WINDOW` and send one
   recall request (default target `WINDOW - 4096`). The window holds when
   the server loads and answers, recall passes, free VRAM stays at least
   300 MiB during the request, experts come from no file, and swap does
   not grow. On OOM, a crash or a failed recall, lower `WINDOW` by 8,192
   and check again. After three back-offs, send a gate. No ladder, no
   speed cells.

This request is the configuration's workload-sized verification (rule 2).
Write `SLOPE`, `WINDOW` and the check result in `state.md`.

## swift-drafter-climb

Planning step 4. Every candidate serves `--max-context $WINDOW` and
`--expert-cache $PLACEMENT`.

**Depths:** `4096`, `32768`, and `DEEP` = the largest of 65,536, 98,304,
131,072, then 64K steps (196,608, 262,144, …) that is at most
`WINDOW - 4096`. One `llama-benchy` cell per depth, `--runs 1`.

**Reference:** one no-drafter server, three cells. Every width compares
with these cells (rule 12). Reuse no cell from another allocation.

**Climb each family**, MTP and DFlash2, on its own servers, one width per
server:
1. Start at K=1. If the engine refuses K=1 or clamps it, record the
   effective width and start from the lowest width it accepts.
2. Run the three cells. Compare with the previous width of the same
   family (the first width compares with the no-drafter reference).
3. **Faster at 2 of the 3 depths:** go to K+1.
4. **Slower by more than 5% at 2 of the 3 depths:** stop this family.
5. **Anything else** (mixed, or inside 5%): repeat that width's three
   cells once on the same server and use the mean of the two readings.
   Then apply 3 or 4; if it is still mixed, stop the family.
6. **Memory stop:** a width that fails to load at `WINDOW`, or leaves
   less than 300 MiB free during a cell, stops the family. Record it as a
   memory stop, not a slow step.
7. A width the engine clamps to a width already measured stops the family.

**Each family's best width** is the width that is fastest at 2 of the 3
depths among its measured widths; if none is, the one with the best mean
ratio to the no-drafter cells over the three depths.

**Winner (`WINNER`):** among no drafter and each family's best width:
1. Drop any candidate more than 10% slower than the fastest candidate at
   `DEEP`.
2. The winner is the candidate fastest at 2 of the 3 depths. If none is,
   the best mean ratio to the no-drafter cells over the three depths.
3. When the top two are within 5% of each other at 2 of the 3 depths,
   run each one's three cells once more and decide on the means. A tie
   then goes to the smaller drafter, or to no drafter.

Record per cell: the candidate, the width (asked and effective), depth,
decode and prefill tok/s, draft acceptance from `/metrics`, lowest free
VRAM, MemAvailable. Write `WINNER` and `ALIAS` in `state.md`.

## swift-ceiling

Planning step 5. The winner only, at `PLACEMENT`. Recall only; no speed
cells (speed comes from `swift-curve`).

1. **Prediction.** From the winner's free VRAM `FW` at `WINDOW`:
   `L0 = WINDOW + floor((FW - 450) / SLOPE)`, rounded down to a multiple
   of 8,192, never above 1,048,576 (the trained context).
2. **A rung** is one server start at `--max-context R` and one recall
   request (target `R - 4096`). It passes when the server loads and
   answers, recall passes, free VRAM stays at least 300 MiB during the
   request, experts come from no file, prefill chunks stay at 2048, and
   swap does not grow.
3. **Search:** start at `L0`. On a pass, go up by 8,192 until a rung
   fails. On a failure, go down by 8,192 until a rung passes.
4. `LIMIT` is the highest passing rung, bracketed within 8,192 by a
   failing rung (or 1,048,576).

Record each rung in `results.md` and the bracket in `state.md`.

## swift-curve

Planning step 6. The winner at `--max-context $LIMIT`, one server for the
whole curve (one configuration per curve).

- **Speed:** one `llama-benchy` cell per depth: 4,096, 24,576, 32,768,
  65,536, 98,304, 131,072, then every 65,536 (196,608, 262,144, …) up to
  `LIMIT - 4096`, plus a last point at `LIMIT - 4096` when the 64K steps
  do not land on it.
- **Recall once per depth:** at each curve depth, one recall request
  (`--target <depth>` with alloc `LIMIT`), except `LIMIT - 4096`, which
  passed recall in `swift-ceiling`.
- Record decode, prefill, acceptance, lowest free VRAM and MemAvailable
  per point.
- **`PI_WINDOW`** = `LIMIT - 4096`. If a curve point below that decodes
  under 8 tok/s, `PI_WINDOW` = the last clean depth at or above 8 tok/s
  ([Speed & Memory](../../../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)),
  rounded down to 4,096. If `PI_WINDOW` is under 46K (the Mendel task
  gate), skip the Mendel blocks and say so.

## swift-evalplus-xhigh

Planning step 7; [Quality](../../../../site/method/quality.md);
[common rules](../../../../docs/agents/common-rules.md), rule 14
(Strata's deterministic config is proven, so it runs once).

- **Server:** a fresh winner server at `LIMIT` and `PLACEMENT`, loopback,
  with `export STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0` in `serve.sh`.
  Verify both in the engine child environment. These two settings are for
  EvalPlus only; no other block uses them.
- **Command:** the method tool, from the worktree root, as a detached
  unit (Run 50's chain under `~/.cache/choose-a-local-llm/runs/run50/` is
  a working example of the unit wiring):

  ```bash
  EXTRA='{"reasoning_effort":"xhigh","reasoning_budget_tokens":8192}'
  RESULTS_BASE=<relative path to $RUN_DIR/output> \
  EVALPLUS_BASE_URL=http://127.0.0.1:8888/v1 EVALPLUS_MAX_NEW_TOKENS=16384 \
  EVALPLUS_EXTRA_BODY="$EXTRA" \
  bash benchmarks/run-humaneval.sh swift-evalplus-xhigh "$ALIAS" "$EXTRA"
  ```

- On the first request, verify that the server applied the effort, the
  budget and the cap. One scoped `benchmarks/run-watch.sh` beside it
  (checklist, step 6).
- After evaluation, `benchmarks/thinking-budget.py` on the samples for the
  forced and empty counts (empty from the samples file).
- Record base and plus pass@1, forced and empty counts, active wall time,
  engine version, and `deterministic: true`.
- **Gate:** the Mendel blocks run only if base is at least 0.800.
  Otherwise record it, skip them, and close the run.
- **If llama-benchy is gated** and no winner exists yet, run this block on
  the no-drafter config at `PLACEMENT` and `--max-context 65536` (at
  temperature 0 a drafter does not change the text; rule 11), and say so
  in the record.

## swift-toolcall-smoke

Planning step 8; [Agent Coding](../../../../site/method/agent-coding.md),
Stage 1. The winner's normal config (no deterministic settings) at
`LIMIT`, loopback, `model_name` = `ALIAS`.

```bash
SMOKE_MENDEL_SITE_ID=qwen4-35b-a3b-ud-q4xl-strata-mtp5 \
SMOKE_MENDEL_CONTEXT_WINDOW=$PI_WINDOW \
SMOKE_MENDEL_OUT="$RUN_DIR/output/swift-toolcall-smoke" \
bash benchmarks/mendel-smoke.sh "$ALIAS" xhigh
```

The site id only lends the Qwen4 Pi shape (thinking map); the config names
`ALIAS`. A fail is recorded and stops the Mendel blocks.

## swift-mendel-blind-xhigh

Planning step 9. Mendel blind v1.2, one attempt, in the standard sandbox.
Read the "Sandbox runs from a tarball" section of
`~/code/mendel-benchmark/benchmark/PLAN.md` and the header of its
`benchmark/run-worker.sh`.

- **Server:** the winner's normal config at `LIMIT`, listening on
  `--host 0.0.0.0 --port 8888` with `STRATA_API_KEY` from a fresh random
  key in `$RUN_DIR/output/swift-mendel-blind-xhigh/api-key` (mode 600),
  as the Run 49 `serve.sh` does. The key goes only into the run-local Pi
  config, never into git or a receipt. From the sandbox, `/v1/models`
  answers with the key and returns 401 without it.
- **Worker:** copy
  `~/.cache/choose-a-local-llm/runs/run49/output/q4xl-mtp5-high-a2/run-worker.sh`
  into the attempt folder and change only the branch suffix to `-run51-a1`
  (a deviation carried from Run 49: the kit's worker no longer injects
  the API key).
- **Pi config:** from the worktree root,
  `node tools/gen-pi-models.mjs --run-dir <attempt>/pi-fixed --id
  qwen4-35b-a3b-ud-q4xl-strata-mtp5 --as "$ALIAS" --window $PI_WINDOW`.
  **Always pass `--run-dir`:** without it the tool writes the owner's
  `~/.pi/agent`, even with `--help`. Check that the entry has
  `reasoning: true` and a thinking map, and point `MENDEL_FIXED_MODELS` at
  its `models.json`. No `maxTokens` or `reserveTokens`.
- **Worker variables:** `MENDEL_TARBALL=~/.local/share/choose-a-local-llm/mendel-tarballs/mendel-blind-v1.2-5bc3d921.tar.zst`
  (check its `.sha256` once), `MENDEL_SANDBOX=ssh://node@sheeta:2204`,
  `MENDEL_SANDBOX_MODEL_HOST=192.168.1.216`,
  `MENDEL_SITE_ID=qwen4-35b-a3b-ud-q4xl-strata-mtp5`,
  `MENDEL_CONTEXT_WINDOW=$PI_WINDOW`, `MENDEL_API_KEY_FILE=<key file>`,
  `MENDEL_FIXED_MODELS=<attempt>/pi-fixed/models.json`,
  `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` under the attempt folder,
  `CHOOSE_REPO` = this worktree.
- **Run:** `run-worker.sh "$ALIAS" pi blind xhigh` as a detached unit,
  300-minute wall, one scoped `run-watch.sh` and guard v6 beside the
  server, and the wake unit on the worker, watcher and server. A model
  timeout is a result; never retry a finished Pi session. A server that
  died or a worker that failed before Pi started is retried at once
  (`-try2`).
- **Sandbox reset:** the coordinator gives you the reset command in your
  launch message. Never write it anywhere. Do a clean-home check before
  the attempt, and reset only after the evidence is verified on the host.
  After each reset, refresh the host key
  (`docker exec mendel-sandbox ssh-keygen -y -f /var/lib/ssh-hostkeys/ssh_host_ed25519_key`
  on the authenticated host, into `~/.ssh/known_hosts` as `[sheeta]:2204`),
  then check strict SSH and a clean home.
- **When it ends:** verify the bundle, the imported branch, the session,
  events, runner log, `TASKS.md`, meta and worker record on the host;
  archive the allow-listed evidence; verify `peak_context` with
  `benchmark/count-tool-calls.mjs`; count tool calls (total and failed)
  and compactions; reset the sandbox.
- **Then stop the server** and release the GPU and port: the scorer's test
  suites run on this host, and one of them OOM-killed a live 23 GB Strata
  server in Run 49. Commit, push and send the receipt. The coordinator
  scores the attempt. The GPU waits for the score; this wait is part of
  the plan.

## swift-mendel-guided-xhigh

Agent coding, blind first (owner, 2026-12-13): this block runs **only if
the coordinator reports a blind score below 87**. Same as the blind
block, with the guided tarball
`~/.local/share/choose-a-local-llm/mendel-tarballs/mendel-guided-v3.1-470429fc.tar.zst`,
`run-worker.sh "$ALIAS" pi guided xhigh`, and its own attempt folder. If
the score is 87 or more, record "skipped: blind at least 87".

## retry-sweep

Only items that needed the coordinator or the owner.

## Close

- Stop every Run 51 unit; release the GPU and port 8888; stop the corpus
  server.
- Delete the key files. Leave the sandbox reset and clean.
- Keep the Swift trunk and pack (the coordinator decides on eviction).
- Disable the heartbeat and the wake webhook task; delete `wake-url`.
- Commit and push `run51`.

Then send one receipt: one row per block with the values it set, the
evidence path, and any host incident.
