# The bench run checklist

Follow this loop for EVERY benchmark, sweep, or scoring run. Agents skip
steps when the procedure is prose; this page is the checklist. The "why"
lives in [common rules](./common-rules.md) and
[server lore](./server-lore.md) — do not re-derive it here. **The goal
of this whole loop is a GPU that never sits idle while there is
runnable work queued** — every step below exists to get back to that
state safely and quickly, not to slow it down.

**Rule 1, above every numbered step below: the GPU does not sit idle.**
Finish one block, start the next in the same wakeup — do not stop and
ask the owner whether to proceed. Ask only when the block's own text
carries an explicit stop-and-ask condition, or the owner has directly
asked to pause, wait, or hold. **The only idle scenario is one the
owner asked for.** A blocked block gets skipped, with the reason
written to `state.md`, and the next one starts — never leave the GPU
idle with runnable queued work because one item is stuck or ambiguous.
Never call `AskUserQuestion` during a run. A multiple-choice question
stops the GPU until the owner answers, and every case it would ask
about is already covered: a blocked step is skipped and logged, a
denied command is logged and the block continues, a stop-and-ask line
in the runbook is a plain message to the coordinator session, not a
question tool. The coordinator answers gates; the owner gets only
what needs the owner ([standing-rules.md](./standing-rules.md)). While the answer
is pending, the next block that does not depend on it runs.

## Before the run

**The fixed reading, once per session, before step 1:** this page and
[status lines](./status-lines.md). Those two are the same two files
for every run, so a runbook never repeats them and a runner never has
to go looking for them. Everything else a run reads, the runbook or
the block names at the point it is needed.

1. **Leave the main worktree before any run action.** Resolve the
   [worktree roots](./standing-rules.md#worktree-roots) for this repo and
   for Mendel if the run uses it. Use the assigned checkout under that
   root or create one there with the runbook's command. Then `cd` into it.
   Check the branch and path with `git worktree list` and `pwd`.
   Push the run branch after every block commit. Report the block to the
   coordinator, who merges it. Never merge `master` yourself. Never run a bare
   `git stash`. The reasons and the stop-and-sync steps are in
   [standing-rules.md](./standing-rules.md).
2. **Run `tools/preflight.sh` first.** It reads the machine and prints
   one line per check: `ok`, `warn`, `fix`, or `ask`. It changes nothing, it
   needs no sudo, and it takes its values from the machine file,
   `~/.config/choose-a-local-llm/machine.md`
   (`tools/README-mac-services.md` says how to write one). `--help`
   lists the checks. Exit 0 means every line
   is `ok` or `warn`; a `warn` line is reported, never acted on.
   **All `ok` starts the run at once**: no app to quit, no
   `mac-services.sh turn-off`, no reboot, and no question to the
   owner. A ready machine is a silent machine.
3. **Act only on the lines that say `fix` or `ask`**, in the order
   below. A `warn` line is never acted on: it goes to `state.md` and
   to the coordinator, and the run goes on. Every "why" is in
   [Speed & Memory](../../site/method/speed-and-memory.md#memory-ceilings-unified-memory-and-discrete-vram)
   and [Hardware Setup](../repo/hardware-setup.md). A
   step whose line already said `ok` is done; do not repeat it.
   **Before creating output directories or downloading, read
   [Run storage](./standing-rules.md#run-storage).** Use the run scratch
   directory for all live output and check that it resolves off the model
   volume. Run `tools/preflight.sh --disk-only <paths>` with the actual
   cache, dependency-store, worktree, and output destinations.
   **`fix disk-space` blocks the queue.** Report it and keep client defaults.
   Before any Strata build or model/quant switch, complete the runbook's
   trunk eviction check.

   1. `fix gpu-free`: quit what the line names. `lms unload` is not
      enough for LM Studio; quit the app
      (`osascript -e 'quit app "LM Studio"'`) and confirm with
      `pgrep -fl "LM Studio"`. The app keeps its MLX runtime host
      alive, so a leftover app puts an MLX process on the GPU during a
      run you believe is pure llama.cpp.
   2. `ask little-snitch`: the probe could not reach the run port from
      a fresh binary path. Set the firewall the way the machine file
      says, then run preflight again.
   3. `fix login-items`: `tools/mac-services.sh turn-off`. Never run it
      when the line says `ok`; the items are off already.
   4. `fix reboot`: reboot, then run preflight again. The line says
      which condition holds (a disabled item still running, wired above
      the recorded start value, a panic or a lockup since the last
      start). Swap in use at the start is not a condition: swap is
      judged by its growth during the run, never by its level.
      preflight never reboots.
   5. `fix wired-limit`: the line carries the exact
      `sudo sysctl iogpu.wired_limit_mb=<value>` command. The value
      resets to 0 on every reboot, and 0 means the system default.
      preflight never runs sudo.
   6. `ask gh-auth`: the GitHub token is dead. Only the owner can log
      in. Every block that does not need `gh` still runs; no Mendel
      block starts until `gh auth status` passes, and the runner
      checks it again right before every Mendel run, blind or guided.
      A model that meets a dead token reads the issue by other means
      or loops on the forbidden login until its budget ends; the loop
      is a harness fault and a wasted night.
   7. `warn claude-auth`: the Claude login has under 48 hours left,
      or the check could not read it. **It blocks nothing and it asks
      nothing.** Write the line to `state.md` and put it in the next
      block message to the coordinator, who tells the owner. The owner
      logs in inside those 48 hours. Never stop a
      block, never wait, never ask. The line reads the refresh token,
      the credential that carries the login for weeks, not the access
      token the harness refreshes by itself.
   8. `fix pi-version`: the installed pi is older than the newest
      release (owner, 2026-09-25: every run uses the newest pi). The
      line names both versions and the upgrade command of this
      machine's install. Run it, then preflight again. On the Mac the
      upgrade is a download, so it goes to the owner. The worker and
      the smoke record `pi --version` with every run.
   6. Read the balloon verdict on the `memory` line. "No balloon"
      needs no action. "Balloon needed" means: load the model under
      test and drive its context up SLOWLY towards the configured
      maximum. Never a synthetic balloon.
   7. Record the starting numbers the `memory` line printed (wired,
      free, swap used) in `state.md`. Swap is judged by the delta,
      never by the level: watch for an INCREASE during the run. Growth
      invalidates a speed or ceiling number and is a recorded
      deviation on a judged score.
   8. Only now start the real benchmark.
4. Serve the exact files the runbook names. Follow [common rules](./common-rules.md),
   rule 8, for missing files. The parameters beside the files (`-c`, the harness window, the output
   budget, the drafter depth) come from the newest measurement, not
   from the runbook's number: this run's earlier blocks first, then
   the newest committed result for the same files, backend and KV
   type ([common rules](./common-rules.md), rule 10). Write the value
   you serve and where it came from in `state.md` before the server
   starts, and in the row's config note.
   Before each cell, look for a matching result and reuse it
   ([common rules](./common-rules.md), rule 12). Never run a cell that
   already has a result.
5. Serve ONE config. On a machine with a router service
   (`tools/llama-router.sh`; Linux today), the server is already up:
   `tools/llama-router.sh start` starts it when it is down, reuses it
   when the preset file is unchanged, and restarts it when the file
   changed. Then name the row's pi id in the request's `model` field
   and the router loads that preset alone (`--models-max 1`); the run
   starts no server of its own, and the port is 8888. After the idle
   window the router puts the model in the `sleeping` state and gives
   the GPU memory back; the next request wakes it. A sleeping model
   holds nothing, so read `sleeping` as free and only `loaded` as
   busy ([server lore](./server-lore.md)). The PrismML build
   (`tools/llama-router.sh start prism`, the Bonsai rows) runs on the
   same port and never beside the official one: stop one, start the
   other. A row whose flags are not in
   `hardware/<id>/models.ini` is a new row, not a reason to start a
   server by hand: add it to `data/setups/<hardware-slug>/models.json` and run
   `npm run docs:tables`. The id must match a section exactly: the
   router also lists every cached file with default flags, and a wrong
   id loads one of those in silence. Without a router service, start
   the server for ONE config. Either way, on every server start confirm
   health and send one discarded short warmup request
   ([common rules](./common-rules.md), rule 2). Run **workload-sized
   verification** (a request the size of the work this block will send,
   not a tiny probe) **at most once per configuration** (owner rule,
   2026-12-06): an unproven config can pass a small probe and OOM on the
   first real request
   ([Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)).
   A depth sweep of the same configuration already satisfies this check.
   Do not elect to run it more than once per configuration; when a run
   switches engines back to an already-verified configuration, run
   health and the one discarded short warmup only, with no repeated 4K
   gate.
   LM Studio: load explicitly with `lms load`, verify with `lms ps`,
   then check the SERVER is up with `lms server status` and start it
   with `lms server start` if it is not. `lms load` does not start it
   and `lms ps` does not reveal it. Never trust JIT
   ([server lore](./server-lore.md)).
5b. **Every number comes from the method tool its block names**
   ([common rules](./common-rules.md), rule 13). Speed at depth is
   `llama-benchy`; EvalPlus and simulator(mendel) have their own.
   An owner request to test more or less changes the tool's flags
   (`--runs 1`, fewer depths), never the tool (owner rule,
   2026-12-10). Guidance from rule 13 (2026-12-11): record
   `llama-benchy --version` (preflight prints it) in `state.md` and in
   the identity line of every speed result. When a block gives no tool
   command, or the tool fails against the engine, stop that cell, send
   the command and error to the coordinator as a gate, and run the next
   independent block. A substitute probe needs the owner's approval,
   written in the runbook as a dated deviation.
   **When a block names the creep, pull the creep tool and record its
   hash** ([Running Benchmarks](../repo/running-benchmarks.md#benchmark-tools)). This belongs to
   the creep, not to the runbook: **a runbook never carries a
   `tool-check` block.** Pull once before the session's first creep,
   record `git -C ~/code/local-llm-eval-tools rev-parse --short HEAD`
   in `state.md`, and write that hash beside every sweep result of the
   session. Set `STEP_PAUSE_S` by the pause rule
   ([Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)):
   the OS default, halved on macOS after a quiet
   creep. Write the value beside the result. Do not pull again between creeps of one session; a tool
   that changes mid-session makes its own rows non-comparable.
6. **Start the run watcher before the block, read exit 42, stop it
   after.** A sweep watches itself; a scoring run has exactly one
   watcher. For every scoring run (EvalPlus, Mendel) start
   `benchmarks/run-watch.sh` as a background task (`run_in_background`,
   or under `Monitor`) right after the warmup request:
   `RUNWATCH_SERVER_LOG=<server log> RUNWATCH_OUTPUT=<growing output file>
   RUNWATCH_BASE_URL=<base url> RUNWATCH_MODEL=<model id>
   RUNWATCH_MEM_LOG="$RUN_DIR/<run>-mem.log" bash benchmarks/run-watch.sh`,
   with `RUN_DIR` set to the run's scratch directory.
   It writes the run's only memory record (one line per
   `RUNWATCH_MEM_INTERVAL` seconds, default 20), tails the server log
   for the death signatures, and after `RUNWATCH_SILENCE` seconds
   (default 600) without output growth probes one real completion,
   never `/health`. One failed probe is a suspicion, because a probe
   queued behind a long turn on a one-slot server fails the same way.
   It exits 42 on a death signature, when the server process leaves
   the NVIDIA GPU (`RUNWATCH_GPU_PROCESS`), or when two probes fail, each
   after a full silence window with no growth; its last stdout line
   says why, and the background-task notification carries that line.
   Read exit 42 as: kill the server, restart it, resume the block,
   start a new watcher. Any other exit is not a verdict. It restarts
   nothing. A scoring run without it is invalid. Stop it when the
   block ends; never leave it running.
   **Depth sweeps start no watcher.** The runner samples memory into
   every step row, greps the server log for the death signature,
   probes a real completion when a step goes silent, and exits 42 on
   a dead server ([Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)). Send the
   sweep's output to a file; that file is the whole record.

## During the run

7. **Always run benchmark jobs in the background, and schedule a wakeup
   every 20 minutes** (owner rules, 2026-09-15 and 2026-12-08). Launch
   every long-running benchmark job (sweep, EvalPlus, `simulator(mendel)`)
   in the background (transient systemd user unit or background task) and
   end the turn immediately after arming the wakeup. Never block the
   runner turn on a foreground benchmark command; a foreground wait blocks
   both the 20-minute heartbeat and incoming owner or coordinator
   messages. Use `ScheduleWakeup` with 1200 seconds from the first
   action of the run to its last, and schedule the next one at every
   wakeup. **This holds while a background task, a `Monitor` or
   `run-watch.sh` runs.** Say it plainly: the majority of agents that
   thought a background task was enough were wrong, and their runs
   stalled until a person came back. The wakeup is also for human
   inspection, not only a guard against stalls: at every wakeup the
   owner gets the short status line and can see the run. A wakeup
   with nothing new still sends its line. Every runner step update in
   chat stays a single-line status (owner rule, 2026-12-08). Never less
   than 20 minutes, and never shortened to watch a step land
   ([status lines](./status-lines.md), "Context budget", rule 1).
   The 10-minute RAM recovery check below is separate.
   At every wakeup verify REAL output growth
   (result-file line count, not process liveness), because a server
   can die or hang while the process lives and `/health` returns 200.
   If output stopped: read the server log for the death signatures
   before blaming the model, restart, resume. Every wakeup ends with a
   new wakeup or with the shutdown steps below. The GPU never sits
   idle between blocks. A background monitor reports on an event, never
   on a timer ([status lines](./status-lines.md), "Context budget").
8. **Reinforcing rule 1: this covers QUEUED blocks, not only mid-block.**
   When one block finishes, start the next queued block in the same
   wakeup. A block simply being scored, long, or run at night is not a
   stop-and-ask condition on its own — only the block's own text saying
   so, or the owner asking to pause, is.
   **Host RAM contention is a queue pause, not a run close** (owner,
   2026-12-09). Keep the memory guard active. On a RAM-pressure stop,
   preserve completed cells and the interrupted attempt. Capture the
   largest competing processes near the stop (name, PID, resident memory
   and workload when known), plus available RAM, swap deltas and PSI.
   Compare with earlier samples before attributing a sudden increase.
   Requeue the interrupted task; run only approved work that fits the
   remaining RAM. Schedule a detached wakeup every 10 minutes while a
   task waits for RAM. At each wakeup check available RAM, swap and PSI.
   When headroom is stable and the GPU is free, resume the first unfinished
   memory-heavy task under its original gates and stop the 10-minute checks.
   Do not stop unrelated workloads or relax the guard.
9. Report in the three sizes of [status lines](./status-lines.md),
   which you read once per session with this page. No template is
   repeated here: that page owns them, and a second copy goes stale.
   The short form goes to chat at every wakeup, the medium form into
   `state.md` at block close, the large form into `results.md`.
10. Note deviations in the run's `state.md` AS THEY HAPPEN, not at the
   end. Smallest fix, fairness first, suspect the harness before the
   model. Every finding, bug and idea of the run goes there too, never
   into `backlog/`: the backlog is the owner's queue and needs their
   explicit request ([standing-rules.md](./standing-rules.md)). Tell the owner in one line that the
   note is in `state.md` and let them decide; the question never stops
   the run.

## After the run

11. Record the result on EVERY surface in the same pass
    ([common rules](./common-rules.md), the record-everywhere rule):
    `data/setups/<hardware-slug>/models.json` + `npm run docs:tables`,
    the affected pages under `site/models/` and
    `site/setups/<hardware-slug>/` ([site-writer.md](./site-writer.md)),
    and the row's `pi` block (never `~/.pi/agent`; owner, 2026-12-11). Update
    `hardware/<hardware-id>/benchmarks/bench<N>/results.md` and
    `state.md`.
12. Commit before moving to the next block.
13. After stopping any large server (the machine file names the
    size), wait for memory to
    RECOVER before loading the next model or starting a sweep: poll
    `Pages wired down` in `vm_stat` (or the run watcher's memory log, or a sweep's
    `wired_mb` column) until wired
    memory returns to the start value you recorded from preflight. Do NOT wait
    for free memory. The first load of a model keeps its weights in
    the page cache, so free memory stays lower by about the model's
    size for the rest of the session and never returns to the start
    value. Wired is the counter that answers "has the GPU let go"; it
    returned to baseline within five seconds of a kill when measured
    (research run 1). Process death is
    not memory recovery — a sweep started ~3 min after killing a 23 GB
    server ran the whole window with 60-220 MB free and continuous
    swap-ins, and OOMed ([server lore](./server-lore.md)).
14. Stop only the run's processes. Follow [Evidence retention](./evidence-retention.md)
    to archive each closed, scored attempt and to clean up invalid or
    superseded attempts immediately. Verify each archive before removing
    its scratch. For Mendel, record the task branch and final SHA. Keep
    that branch and remove its disposable checkout as the Mendel plan
    directs. Keep an interrupted checkout only if the coordinator
    confirms that it may be needed to resume.
15. A failure the runner can repeat with no human action (a dead
    benchy cell, a server that died under a request, a row the
    machine killed) is retried at once, inside its block, before the
    next block starts (owner rule, 2026-09-13). Before the session
    ends with the GPU idle: when no queued block remains and the
    owner is away, retry the rows that waited on a human, oldest
    first, in fresh worktrees, under the Mendel retry rule; then end
    the session with the machine idle.

## One more time: the GPU does not sit idle

Rule 1 again, because it is the rule agents drift from most: while
this checklist runs, the GPU does not sit idle with runnable work
still queued. Finishing a block is not a stopping point — starting the
next one is part of finishing it. The only idle scenario is one the
owner asked for: a direct request to pause, wait, or hold. "This is a
scoring run," "this is a long block," and "this runs at night" are not
that request.
