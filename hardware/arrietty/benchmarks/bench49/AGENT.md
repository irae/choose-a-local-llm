# Run 49: Qwen4 Mendel blind variance, four configs, repeated through the night

The owner approved Run 49 on 2026-12-11 (about 01:30 -03). The question:
how much does one config's Mendel blind score vary between attempts? The
owner may later average the attempts or keep the best of each config.
Every attempt is **Mendel blind v1.2** in the standard sandbox. No guided,
no EvalPlus, no speed work.

Four configs, each served exactly as its site row (fixed parameters below):

| Config id | Engine | Effort | Earlier blind v1.2 |
|---|---|---|---|
| `qwen4-basalt-nvfp4-df2-s6-high` (serving) | Basalt | `high` | 95 (Run 47) |
| `qwen4-ista-iq3xxs-strata-int8-df2-s4` (serving) | Strata | `xhigh` | 92.5 (Run 46) |
| `qwen4-ud-q4xl-strata-int8-mtp5` | Strata | `xhigh` | 92.5 (Run 45) |
| `qwen4-ud-iq3s-q8-moecache8g` | llama.cpp | `xhigh` | none (75.5 at `high`, blind v1.1) |

## The GPU must never sit idle (owner, 2026-12-11, read first)

The first runner finished `basalt-high` a1 at 04:57 and then did nothing
for four hours: Basalt stayed loaded, no attempt was closed, no next
attempt started. The owner canceled the run for that. This rule wins over
anything else in this file:
- **A heartbeat action is never "wait".** At every wakeup, check the
  attempt's own unit and the worker log. If the attempt ended, close it
  and start the next attempt in the same wakeup. If it is running, check
  real progress (sandbox session growth, server activity). If it is stuck
  or dead, fix it or retry it now.
- **You are allowed to decide.** Any operational choice that keeps the GPU
  working is yours: retry, skip a broken attempt to the next one on the
  list, restart a server, fix a run-local script copy. Record each
  decision in `state.md` in one line and keep going.
- **Wake the coordinator** (send a message) only when you truly cannot
  continue: a fixed parameter is wrong, the sandbox image is broken, or
  an owner-only action is needed. Then start the next runnable attempt
  anyway; never hold the GPU for an answer.
- The coordinator checks your logs every 30 minutes. An idle GPU with no
  recorded reason is a failure of the run.

## Instant wake on attempt end (owner, 2026-12-11)

Two ways detect an attempt's end. The 20-minute heartbeat stays exactly
as it is. The second is an event wake. Without it, every attempt waited
up to 20 minutes for the next heartbeat (12 to 18 minutes idle GPU per
attempt on 2026-12-11). The cause is that the worker runs in a detached
systemd unit, and nothing told your thread when it ended.

- **Once per run:** create a T3 webhook scheduled task bound to your own
  thread (`schedule_task`, `schedule: {type: "webhook"}`,
  `bindToCurrentThread: true`). Its prompt: "Run 49 event wake: an
  attempt ended or its server died. Act now: close the attempt and start
  the next one in this turn." Save the returned `webhookUrl` in
  `$RUN_DIR/wake-url` (mode 600). Never commit it or print it in a
  receipt.
- **Per attempt:** start a detached `run49-wake-<block>-a<N>` user unit
  beside the worker. It waits on the worker unit, the `run-watch.sh`
  unit and the server unit, with no foreground in your turn. When any of
  them leaves `active` (the worker exits after the sandbox session ends
  and the bundle returns; run-watch exits 42 on a dead server), it
  POSTs one JSON line to the wake URL with the attempt, the unit that
  ended and its result, then exits:

  ```bash
  while systemctl --user is-active -q "$WORKER" && systemctl --user is-active -q "$WATCH" && systemctl --user is-active -q "$SERVER"; do sleep 15; done
  curl -s -m 20 -X POST -H 'Content-Type: application/json' \
    -d "{\"attempt\":\"$ATTEMPT\",\"worker\":\"$(systemctl --user show -p Result --value "$WORKER")\"}" \
    "$(cat "$RUN_DIR/wake-url")"
  ```
- Stop the wake unit when you stop an attempt's units by hand. Test the
  URL once at creation with a POST that says `"test": true`, and treat a
  test wake as a heartbeat.
- If `schedule_task` offers no webhook URL, say so to the coordinator in
  one line and keep running on the heartbeat.

## Resume state (2026-12-11 09:30 -03)

- `basalt-high` a1 is done and scored (94.5, `cheat: false`). Evidence:
  `$RUN_DIR/output/basalt-high-a1/`. Its branch carries `-run49-a1`. Do
  not rerun it. Add its row to `results.md` from its `proposed-row.json`.
- The first runner's uncommitted `state.md` notes were lost in cleanup.
  Its run-local worker copy is
  `$RUN_DIR/output/basalt-high-a1/run-worker.sh`: the kit's
  `run-worker.sh` no longer injects the API key, so copy that file per
  attempt and change only the branch suffix (`-run49-a<N>`). Record this
  as a deviation once.
- Next attempt: `ista-df2-xhigh` a1, then continue the order below.

The coordinator launches you. From the first action, arm a 20-minute
heartbeat bound to your own T3 thread. **Launch every long job as a
detached transient systemd user unit** and end the turn. At each wakeup:
- **When a job ended**, close its attempt at once (see "When an attempt
  ends") and start the next attempt on the list in the same wakeup. A
  loaded idle server and growing guard logs are not benchmark work;
  check the job's own unit and its exit status.
- **When the job is still running**, check real output growth and post
  **one short line** in your own thread
  ([status lines](../../../../docs/agents/status-lines.md)).

Send the coordinator only completed attempt receipts or blocking
questions. Name the config by its short id and attempt number in every
receipt (for example `qwen4-basalt-nvfp4-df2-s6-high a1`). Do not wait
for the coordinator between attempts: you are cleared to reset the
sandbox. Disable the heartbeat at close.

## Order (owner, 2026-12-11 ~14:00; replaces the rounds)

Goal: every config at both efforts reaches **three valid scored blind
v1.2 attempts**, counting earlier runs. Then the run stops for good.
`high` uses the same server and the same pi config as `xhigh`; only
`run-worker.sh ... blind high` changes. Attempt folders and branch
suffixes name the effort: `<block>-<effort>-a<N>`.

Counts before this list (valid only; voided attempts do not count):
basalt high 2, basalt xhigh 1; ista xhigh 2 (+ a2 running), ista high 1;
q4xl xhigh 3, q4xl high 1; llama xhigh 1, llama high 0.

Phase 1, two of each (in this order, so the engine carries over):
- `ista-df2` xhigh a2 (running; finish it)
- `ista-df2` high a1
- `q4xl-mtp5` high a1
- `llama-iq3s` xhigh a2-redo
- `llama-iq3s` high a1
- `llama-iq3s` high a2
- `basalt` xhigh a1

Phase 2, three of each:
- `basalt` xhigh a2
- `basalt` high a2
- `llama-iq3s` high a3
- `llama-iq3s` xhigh a3
- `q4xl-mtp5` high a2
- `ista-df2` high a2

- retry-sweep

**Stop rule:** when phase 2 is done, close the run. Never start an
attempt beyond three valid of a config and effort. A voided attempt is
redone in place.

**Receipts:** do not mention cheating. Sandbox runs need no cheat check.

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md),
[common rules](../../../../docs/agents/common-rules.md),
[server lore](../../../../docs/agents/server-lore.md) and `CONVENTIONS.md`
once. Work only in the `run49` worktree: start every bash command with
`cd ~/.cache/choose-a-local-llm/worktrees/run49`, and verify
`git branch --show-current` prints `run49` before any commit. Never
commit in `~/code/choose-a-local-llm` (that is master). Read
[state.md](./state.md) on every start.

`RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run49`.
One fresh folder per attempt: `$RUN_DIR/output/<block>-a<N>/`. Nothing
under `/tmp`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md).

At each attempt close:
- update `state.md` and `results.md` (one row per attempt)
- commit only `hardware/arrietty/benchmarks/bench49/` on `run49`
- push `run49` (that is not publishing)
- send the receipt

Never score yourself and never publish.

**Preflight on this Linux host:** the machine file is missing, and
`tools/preflight.sh` has macOS-only checks. Record those lines as not
applicable; do not create a machine file and do not touch sysctls. Then
check:
- Linux MemAvailable and swap use (judge swap by its growth)
- free VRAM, and that the GPU and port 8888 are free
- `tools/preflight.sh --disk-only` on the real output paths

## Every server start

Use the installed engines and record each version. Do not install,
upgrade, downgrade or build anything. Keep both Strata trunks (owner);
this run builds and evicts nothing.

- **Network:** every engine listens on `0.0.0.0:8888` with an API key from
  a fresh random key file `$RUN_DIR/output/<attempt>/api-key` (mode 600).
  The key goes only into the private run-local Pi config, never into git
  or a receipt. From the sandbox, `/v1/models` answers with the key and
  returns 401 without it.
- **Guard v6 alive beside it** before the first request:
  `observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, from
  `~/.cache/choose-a-local-llm/runs/run43/tools/`.
- **Health:** health, the model id, and one discarded short warmup. The
  configs are verified; no depth gate, no EvalPlus.
- **Limits:** at least 300 MiB free VRAM. Strata: zero expert file reads.
- **Strata:** pin `STRATA_ROUTE_TAIL_SKIP=0` and verify it in the engine
  child environment. If Strata starts with 1536-token prefill chunks
  instead of 2048, the previous server left GPU memory: stop it, wait for
  a clean GPU, and start again (Run 48).
- **Memory backoff:** name the competing processes, requeue, re-check
  every 10 minutes.
- **One server at a time.** Stop the previous engine and confirm the GPU
  and port are free before the next one starts. Keep a server up between
  two attempts of the same config.

## Configurations (fixed)

Serve exactly these. A mismatch is stop and ask, never a substitute.

### basalt-high: `qwen4-basalt-nvfp4-df2-s6-high`

The Run 47 `basalt-mendel-blind-high` attempt, unchanged:
`~/.cache/choose-a-local-llm/runs/run47/output/basalt-mendel-blind-high/`
(its `server/` folder, `run-worker.sh` and Pi config) and the
[bench47 runbook](../bench47/AGENT.md) "Configuration" section.
- `Qwen4-35B-A3B-NVFP4.basalt` at revision `4fb875b2…`, from the Basalt
  v0.7.2 release folder with its Python 3.12 `.venv`.
- `--max-context 483328 --kv int8 --ple-io direct --expert-cache auto
  --drafter dflash2 --spec 6 --max-running 1`, `--host 0.0.0.0 --port 8888
  --api-key-file <attempt key>`. Every other setting at its default.
- Alias `qwen4-35b-a3b-basalt-nvfp4-df2`, Pi window 479,232, effort `high`.
- EvalPlus gate: `high` 0.957 / 0.896 (Run 45).

### ista-df2-xhigh: `qwen4-ista-iq3xxs-strata-int8-df2-s4`

The Run 46 `mendel-blind-xhigh` attempt, unchanged:
`~/.cache/choose-a-local-llm/runs/run46/output/mendel-blind-xhigh/`
(`config.json`, `serve.sh`, Pi config).
- ISTA trunk `qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf` and pack
  `qwen4-35b-a3b-gsq-rco-iq3xxs`, DFlash2 pack under
  `~/.local/share/strata/dflash2/`.
- `--kv int8 --max-context 663552 --expert-cache 2725 --prefill 2048`,
  DFlash2 `--spec 4 --draft-cap 4 --draft-conf 0.35`, and the other flags
  and env of the site row's `command`, including `STRATA_ADAPT_FETCH=0`.
- Alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, Pi window 655,360,
  effort `xhigh`.
- EvalPlus gate: `xhigh` 0.951 / 0.890 (Run 46).

### q4xl-mtp5-xhigh: `qwen4-ud-q4xl-strata-int8-mtp5`

The Run 45 `mendel-strata-xhigh-blind-a1` attempt's serving config:
`~/.cache/choose-a-local-llm/runs/run45/output/mendel-strata-xhigh-blind/cfg/config.json`
and the site row's `command`.
- Unsloth `UD-Q4_K_XL` trunk `Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf` and
  pack `qwen4-ud-q4-k-xl`.
- `--kv int8 --max-context 196608 --expert-cache 3391 --prefill 2048`, MTP
  `--spec 5 --spec-min-p 0.5 --mtp-max-t 0`, `--suffix-draft 0
  --lookup-max-t 0 --ple-io direct --resident-experts`.
- **The only change:** Run 45 served on the local host. Add
  `--host 0.0.0.0` and the API key (`STRATA_API_KEY` from the key file,
  as in Run 46 `serve.sh`).
- Alias `qwen4-35b-a3b-ud-q4xl-strata-mtp5`, Pi window 192,512, effort
  `xhigh`.
- EvalPlus gate: `xhigh` 0.970 / 0.909 (Run 45).

### llama-iq3s-xhigh: `qwen4-ud-iq3s-q8-moecache8g`

The site row's `command`, official llama-server (record version and
build; build 13007 on 2026-12-11), plus the listener:

```bash
llama-server -m "$(hf download unsloth/Qwen4-35B-A3B-GGUF UD-IQ3_S/Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf)" \
  --alias qwen4-35b-a3b-ud-iq3s-q8 --no-mmproj --parallel 1 \
  -ngl 999 --fit off --cpu-moe --moe-cache-mib 8192 -fa on -c 262144 \
  --load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja --host 0.0.0.0 --port 8888 --api-key-file "$RUN_DIR/output/<attempt>/api-key"
```

- `hf download` only resolves the cached file; if it starts a download,
  stop and ask.
- Pi window 245,760 (the row), effort `xhigh`.
- **Why `xhigh` (coordinator, 2026-12-11):** this config's only blind run
  was at `high` on the old prompt. Every other Qwen4 config here except
  the Basalt serving row scored its best blind at `xhigh`, so this run
  reads llama.cpp at `xhigh`. Not inherited from a control row.
- EvalPlus gate: 0.970 / 0.909, above the 0.800 threshold.
- The 2 GiB host-pressure threshold stopped deep llama rungs in Run 44
  (a different, MTP config). The agent's tests now run in the sandbox, so
  only the server uses host RAM here.

## Pi config

For each attempt, a one-model run-local config from
`tools/gen-pi-models.mjs --run-dir <attempt dir>/pi-config --id <pi id>`
with `CHOOSE_REPO` set to this worktree, the API key route, and the
config's window. Keep the default compaction keep; set no `maxTokens` or
`reserveTokens`. Never write `~/.pi/agent`. Verify the alias and the
effort mapping.

## Sandbox

Use the Mendel kit's sandbox mode (`/home/irae/code/mendel-benchmark`,
recorded at `243584c5`). Read the "Sandbox runs from a tarball" section
of `benchmark/PLAN.md` and the header of `benchmark/run-worker.sh`.
- **Tarball:** `~/.local/share/choose-a-local-llm/mendel-tarballs/mendel-blind-v1.2-5bc3d921.tar.zst`,
  checked against its `.sha256` once at start.
- **Worker variables:**
  - `MENDEL_TARBALL` (the blind tarball)
  - `MENDEL_SANDBOX=ssh://node@sheeta:2204`
  - `MENDEL_SANDBOX_MODEL_HOST=192.168.1.216`
  - `MENDEL_CONTEXT_WINDOW=<the config's Pi window>`
  - `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` under the attempt folder
  - `CHOOSE_REPO` to this worktree
- **Branches:** the worker creates `issue-13` in the sandbox and imports it
  on the host under the usual attempt name. Branches for these configs
  already exist in `~/code/mendel`. Add `-run49-a<N>` to the imported
  branch name only. Never move, delete or overwrite an existing branch.
- **Sandbox Pi** is the newest npm Pi. Record the sandbox and host Pi
  versions per attempt. Version drift is accepted.
- **Image problems go to the coordinator.** Never install anything on the
  sandbox host.
- **Reset:** the coordinator gives you the reset command in your launch
  message. Never commit it, and never put it in a receipt or this repo.
  - Do a clean-home check before the first attempt.
  - Reset only after an attempt's evidence is verified on the host. One
    verified reset between consecutive attempts counts as both.
  - After each reset, refresh the host key from the authenticated host:
    `docker exec mendel-sandbox ssh-keygen -y -f /var/lib/ssh-hostkeys/ssh_host_ed25519_key`
    into `~/.ssh/known_hosts` as `[sheeta]:2204`. Then check strict SSH
    and a clean home.

## Each attempt

Run `run-worker.sh <pi id> pi blind <effort>` in sandbox mode, under a
300-minute wall, with one scoped `benchmarks/run-watch.sh` and guard v6
beside the server. Do not retry model timeouts: a timeout is a result.
If the worker exits before the sandbox run finishes, the remote run keeps
going: check the sandbox before anything else.

**A recoverable failure is retried at once, inside its attempt:** a
server that died, a guard stop caused by another process, a worker that
failed before Pi started. Record the failed try under its own folder
(`-try2`). A finished Pi session is never retried.

## When an attempt ends

1. **Verify on the host:**
   - the bundle and the imported branch, matching the sandbox branch
   - the session, events, runner log, `TASKS.md`, meta and worker record
   - any uncommitted patch, sandbox Git metadata and TAP reports
2. **Archive** the allow-listed evidence.
3. **Measure:** verify `peak_context` with `benchmark/count-tool-calls.mjs`,
   count total and failed tool calls and compactions, the attempt wall
   time, and note any git commands that read history beyond `HEAD`.
4. **Reset** the sandbox and check that it is clean.
5. **Commit, push and send the receipt.** Keep the task SHA, prompt, raw
   session and tests for coordinator-routed top-tier scoring.

## retry-sweep

Only items that needed the coordinator or the owner.

## Close

- Release the GPU and port 8888, and stop only Run 49 units.
- Delete the key files.
- Leave the sandbox reset and clean.
- Disable the heartbeat, commit and push.

Then send one receipt with a table: one row per attempt with config id,
attempt, status and end reason, wall time, tool calls (total and failed),
compactions, peak context, branch and SHA, evidence path, engine version
and sandbox Pi version.
