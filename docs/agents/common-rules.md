# Common rules — every measurement, every script

These rules bind every test on every page. Test-specific steps live in
the public method pages (`site/method/*.md`); the run loop lives in
[the checklist](./checklist.md). The speed test's own rules (prompts,
timings, prompt-cache reuse, the KV type decision) live in
[Speed & Memory](../../site/method/speed-and-memory.md). Which tool
measures each metric is rule 13.

1. **One model on the GPU at a time.** Fresh server start per
   configuration. Long runs go in background tasks.
2. **Warmup per start; workload-sized verification at most once per
   configuration** (owner rule, 2026-12-06). On every server start,
   confirm health and send one discarded short warmup request before
   measuring. Run the workload-sized verification
   ([checklist](./checklist.md), step 5) at most once per configuration;
   do not elect to run it more than once per configuration. A depth
   sweep of that configuration already satisfies it, and an engine
   switch alone never triggers a repeat or a 4K gate.
3. **Read the server's own numbers, not wall clocks**, where the server
   has them. Each test page says which field to read on which backend.
4. **KV cache type is a per-model decision, never a default.** f16 and
   q8_0 are the candidates. q4_0 is banned for quality, with one
   exception: a vendor ships a per-model calibration for it (a KV bias
   file), and such a config must pass the [EvalPlus gate](../../site/method/quality.md)
   before serving. The decision is its own test,
   [KV cache selection](../../site/method/speed-and-memory.md#kv-cache-selection-policy), and it runs before any other
   measurement of the model. Rows measured at the other type before a
   pick existed are hidden until re-measured.
5. **API-or-nothing.** A config qualifies only if it serves an HTTP API
   a harness can use. CLI-only inference paths are disqualified.
   **Disable speed settings that can lower model quality on every backend.**
   On Strata, pin `STRATA_ROUTE_TAIL_SKIP=0` in the run config. This is
   **Skip rarely used parts of the model** in the app. Verify the child's
   effective environment before scoring; a missing config key does not
   prove the option is off on older builds. For other backend switches,
   check the installed build's effective flags, environment and defaults.
   If a quality-reducing setting cannot be disabled or its state cannot be
   verified, report the blocker before scoring. This rule does not replace
   the separate weight and KV qualification gates.
6. **Keep thinking-on AND thinking-off data, both labeled — never
   replace one with the other.** The target setup is mixed: main agent
   thinks, sub-agents run thinking-off. Report tables show thinking-on;
   thinking-off goes in note text.
7. **Record each result on every surface in the same pass** — a result
   is not recorded until all agree: the structured dataset
   (`data/setups/<hardware-slug>/models.json` and `data/binaries.json`),
   the generated tables and file pages (`npm run docs:tables`), the
   affected prose on `site/models/<slug>.md` and
   `site/setups/<hardware-slug>/index.md` ([site-writer.md](./site-writer.md)),
   and the row's `pi` block. The owner's `~/.pi/agent` holds no local
   models and is not a surface to sync (owner, 2026-12-11): run
   `npm run pi:models` in user mode only when the owner asks in words
   (it writes the pi entries from the same `models.json`; `--dry-run` and `--check` show the drift
   first, and it never touches a field it does not own; it writes only
   the rows of the machine it runs on, points the `llama` provider at
   the router service on port 8888, whichever build is up, and writes
   each row's `keepRecentTokens` override into `settings.json` by the
   window curve of [Agent Coding](../../site/method/agent-coding.md#harness-window-compaction-loop-detection)).
   **No pi config sets `maxTokens` or `reserveTokens`; pi's defaults
   are the values, always** (owner, 2026-09-25). Daily coding needs
   long single outputs, such as a whole single-file HTML page or a
   long report, and a benchmark row now has the server's thinking
   budget instead of an output cap. A row's `pi` block may still carry
   an old `maxTokens`; the generator drops it. Every server
   config gets a copy-paste command block in its report whose alias
   equals the harness model id, and one section of the machine's preset
   file (`hardware/<id>/models.ini`) under the same id.
   **The pi id is unambiguous and has no default** (owner, 2026-09-22):
   `<model>-<quant>`, then `-<kv>` when the same file is served with
   more than one KV type on any machine (`q8`, `f16`, `q4bias`; every
   such row carries it, none is the default), then `-mtp<n>` on a row
   with a drafter, then a variant word (`-2slot`, `-orca`). The same
   file with the same KV and drafter has the same id on both machines;
   a machine suffix (`-arrietty`, `-kamaji`) comes only when one pi
   file serves both machines, which none does today. Current pages under
   `site/` show only numbers measured under the current wired limit and
   method era; retired or superseded entries move to
   `site/setups/<hardware-slug>/archive.md` (raw run artifacts stay
   under `hardware/<hardware-id>/`).
8. **Run the exact files the runbook names**, at its revision and quant.
   If a file is missing, read [Run storage](./standing-rules.md#run-storage)
   and pass disk preflight. On the Mac, check that the runbook records owner
   approval before each download except a drafter (owner rule, 2026-09-08).
   Fetch with `hf download <repo> <file> --revision <rev>`
   or `llama-server -hf` and the client's configured defaults. Verify
   the file as [Hardware Setup](../repo/hardware-setup.md#runtime-and-model-files)
   directs. Report the file and revision. If only a substitute is available,
   stop and ask. Exactness covers the files, backend, thinking level, prompt
   version, and selected KV type. For measured values, see rule 10.
10. **Measured parameters come from the newest measurement, never from
   a planning snapshot.** The serving `-c`, the harness window, the
   output budget, the drafter depth and every gate input are
   measurements. A runbook gives the value known when it was written,
   with its date and source. A newer measurement under the same
   identity, made in the same run or committed since, replaces it,
   and the config note names the value and its source. A value frozen
   on purpose is a dated owner decision with its reason, written as
   such. Run 11 measured an 82K clean depth in its first block and
   ran its Mendel rows on a 49152 window because the runbook froze
   the window; this rule exists so that does not repeat.
9. **After tests, clean up scratch and archive the audit files.** Follow
   the [checklist](./checklist.md#after-the-run) and
   [Evidence retention](./evidence-retention.md).
11. **The drafter is a speed and memory decision, never a quality one,
   and it is per build.** A speculative decoder accepts a draft token
   only when it matches the token the target model would have picked,
   so it preserves the model's output distribution. **At temperature 0
   that means identical text**, which is why a drafter setting never
   earns its own [EvalPlus](../../site/method/quality.md) arm: that test runs at
   temperature 0. **Above temperature 0 it means the same distribution,
   not the same run.** Two agent runs that differ only in drafter
   setting are two samples, so neither confirms nor refutes a quality
   difference, and neither is worth spending an agent run on.
   What the setting does change is decode speed, memory, and therefore
   the depth the model reaches. **Dropping the drafter frees memory
   that becomes KV cache**, measured at about 2 GB on one dense 27B
   model, which at f16 is roughly 32K more tokens of window. That is
   the trade to price: shallow speed against depth.
   Decide it with the drafter climb, per build
   ([planning](./planning.md), "The order of a new-model run", step 4).
   The head ships inside the build, so its acceptance rate belongs to
   that build and never carries over from another build of the same
   model. **The climb includes no drafter and every width from 1
   upward, at one common window sized for the largest drafter, with one
   no-drafter reference per engine, configuration and depth** (rule
   12). A larger width can only buy speed. A smaller one, and dropping
   the drafter, frees memory, and the ceiling climb on the winner turns
   that memory into window. A tie goes to the smaller drafter, or to
   no drafter.
   **A creep's window is only valid for the drafter setting it ran
   with.** Record that setting beside the depth, and serve the same
   setting in every block that uses the window.
12. **Never measure the same cell twice** (owner rule, 2026-12-09).
   Before you run a cell, look for a matching result: the same model
   files, engine, configuration, depth, probe and method tool
   (rule 13). Look in this run's `state.md` and `results.md`, then in
   the committed results under
   `hardware/<hardware-id>/`. When a match exists, reuse it, write its
   source in `state.md`, and go to the next cell. A new engine version
   is new work, unless the runbook notes that the version change does
   not affect the measurement. A drafter sweep has one no-drafter cell
   per engine, configuration and depth; every width and every repeat
   compares with that cell. When the start log shows that the engine
   clamped a width, record the effective width; the clamped width
   repeats a lower one, so do not run it or a wider one. An
   exact-recall request that passed at a depth in the ceiling climb is
   not sent again in the curve. Never change the configuration partway
   through a curve
   ([Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)).
13. **Each metric has one method tool. Scope never changes the tool.**
   Owner rule, 2026-12-10, verbatim: "When maintainer (me) says to
   test more or less, it does not exempt the right tool to do so."
   A scope word ("quick", "one probe", "one speed probe per rung",
   "fewer depths", "test more", "test less", "only the best config")
   changes the method tool's parameters: runs, depths, rungs, configs.
   It never changes which tool measures.

   The guidance below applies that rule. It is not an owner rule until
   the owner confirms it (written 2026-12-11).

   | Metric | Method tool | Method page |
   | --- | --- | --- |
   | Speed at depth: curves, rungs, fill points, drafter cells | `llama-benchy` (eugr) | [Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text) |
   | Coding quality | EvalPlus through `benchmarks/run-humaneval.sh`; the smoke is `benchmarks/evalplus-smoke.py` | [Quality](../../site/method/quality.md) |
   | simulator(mendel) | the Mendel kit's `run-worker.sh`; the smoke is `benchmarks/mendel-smoke.sh` | [Agent Coding](../../site/method/agent-coding.md) |

   The older context-creep tool is a named tool, not a substitute. It
   runs only when a block names it, and its curves carry `†`.

   - **Scope lives in the flags.** One `llama-benchy` cell per rung is
     `--runs 1` with one `--depth`. Fewer depths is a shorter depth
     list. `--no-warmup` and `--skip-coherence` are scope flags of the
     same tool. A depth cell that must be cold adds `--no-cache`.
   - **Guards run beside the tool.** The block's memory guard (Linux
     guard v6 in the Qwen4 runs) watches the server, not a request.
     `--post-run-cmd` appends one memory sample after each run. One
     `--depth` per call keeps a guard stop to one cell
     ([server lore](./server-lore.md)). Add `--exit-on-first-fail`.
   - **The recall check is a separate request.** llama-benchy has no
     exact-recall test, so a depth block sends its thinking-off
     sentinel request by hand. That request gives pass or fail. Its
     timings never become a speed number.
   - **A substitute is any other path to a number**: a hand-built
     request (`request.json`), a run-local script (`rung_probe.py`,
     `go-quick-*.sh`), a copy of an earlier run's probe, or a patched
     copy of the tool. A substitute measures only after the owner
     approves it in words. The coordinator writes that approval into
     the runbook as a dated deviation. Each number it makes carries
     the substitute's name, never `llama-benchy`. A substitute's
     result never matches a method-tool cell under rule 12.
   - **When the tool cannot run, stop the cell.** An error, a stream
     the tool misreads, or a missing API field stops that cell. First
     try the routes inside the tool: flags, a local `--tokenizer`, the
     `--book-url` corpus server, `--extra-body`. Then record the exact
     command, the tool version and the error in `state.md`, and send
     it to the coordinator as a gate. Run the next block that does not
     depend on it ([checklist](./checklist.md), Rule 1). Never build a
     substitute to keep the block moving.
   - **Untested (2026-12-11):** `llama-benchy` against Strata and
     Basalt: their stream usage fields, the MTP and DFlash chunk
     counts, and whether `--no-cache` reaches the engine (its log must
     show zero reused prompt tokens). The first cell on each engine is
     that test. A failure is the stop above.

   Why: Run 37 named "`llama-benchy` or the existing context-creep
   tool where supported". After a swap stop at 32K, its recovery sent
   one hand-built cold request per depth. Run 38 said "use the Run 37
   corpus/probe schema". Runs 39 to 46 copied earlier runs' probes and
   scripts and never named the tool again. Owner
   requests for quick depth checks were likely read as a tool change. Ten
   Qwen4 curves in the dataset carry `method: probe`.

14. **EvalPlus runs must repeat** (owner rules, 2026-12-13). Owner,
   verbatim: "For a new engine to be adopted, we need to find a
   deterministic way to run evalplus. Bassalt was exempt, but for
   exempt engines by default we run it 3 times and keep the LOWER
   score. This is to get to the worst scenario. If an engine beats
   other agents on the lowest score it means it can do real work. Not
   even the maintainer/user should override the step to find a
   deterministic way and prove with the smoke." And: "For all
   deterministic engines, we run 50 with them again. It replaces all
   scores for EvalPlus for those engines."

   - **Adoption gate.** A new engine is not adopted until it has a
     deterministic EvalPlus config, proven on the smoke set
     (`benchmarks/evalplus-smoke.py`, four problems). The proof is two
     smoke runs, each on a fresh server with the same warmup, one
     request at a time, the same effort and the `8192` budget. The raw
     responses (content, reasoning and completion token count) must
     match byte for byte on every problem. Pass/fail is not enough:
     every scored config passes the four smoke problems. The repo tool
     saves only the sanitized solutions; the 2026-12-13 proof used a
     run-local copy that also saved the raw responses
     (`evalplus-smoke-raw.py`, see the research record below). Until
     the repo tool saves raw responses, a runbook names that copy as a
     dated deviation (rule 13). Nobody waives
     this step: not a runner, not a coordinator, not the owner. Rule 13
     and the "coding smokes are for untested models" rule in
     [planning](./planning.md) do not waive it either.
   - **Deterministic config: one full run.** One 164-problem run in
     the deterministic config is the reading. Its `evalplusRuns` entry
     carries `"deterministic": true` (and `"identicalRuns": N` when N
     full runs matched byte for byte). It replaces every earlier
     EvalPlus reading of that row: delete the older entries from
     `models.json`; they stay in the run records under `hardware/`.
     The generator fails when a row has a deterministic run and any
     other fast-mode run.
   - **Exempt engine: three full runs, keep the lowest.** An engine with
     no deterministic config (Basalt, for now) runs EvalPlus three times
     per config and effort, each on a fresh server. All three go into
     `evalplusRuns` without `deterministic`; the site shows the lowest
     (lowest base, then lowest plus).
   - **Known configs.**
     - Strata: `STRATA_DETERMINISTIC=1` plus `STRATA_ADAPT_FETCH=0`,
       with a fresh server per run. Costs about 15% of decode speed on
       the RTX 5060 Ti, so it is an EvalPlus setting; speed cells use
       the row's normal command. Full-suite proof: ISTA
       `IQ3_XXS-GSQ-RCO` DFlash2 `xhigh` repeated byte for byte on all
       164 problems
       (`hardware/arrietty/benchmarks/bench50/results.md`, round 2).
     - llama.cpp: one slot (`--parallel 1`), no drafter. It repeats as
       is. Do not add `--no-cache-prompt`: it changes the text and is
       not needed.
     - Basalt v0.7.2: no setting repeats. The closest,
       `--reproducible --expert-cache <pinned> --diag-tier-frozen
       --prompt-cache 0 --spec 0`, repeated 3 of 4 smoke problems at
       about 56% speed loss. Smoke evidence: branch `research2`,
       `hardware/arrietty/research/run2/results.md`.
