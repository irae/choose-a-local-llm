# Common rules — every measurement, every script

These rules bind every test on every page. Test-specific steps live in
the public method pages (`site/method/*.md`); the run loop lives in
[the checklist](./checklist.md). The speed test's own rules (prompts,
timings, prompt-cache reuse, the KV type decision) live in
[Speed & Memory](../../site/method/speed-and-memory.md).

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
   and the harness config (`npm run pi:models` writes the pi entries from
   the same `models.json`; `--dry-run` and `--check` show the drift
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
   Decide it from a [depth sweep](../../site/method/speed-and-memory.md) and a sweep, per build.
   The head ships inside the build, so its acceptance rate belongs to
   that build and never carries over from another build of the same
   model. **The sweep runs in both directions and includes one
   no-drafter reference per engine, configuration and depth** (rule
   12). A larger `n-max` can only buy speed; a smaller one, and
   dropping the drafter, buys memory and therefore window. Sweeping
   upward alone answers half the question, which this project did once
   and had to redo.
   **A creep's window is only valid for the drafter setting it ran
   with.** Record that setting beside the depth, and serve the same
   setting in every block that uses the window.
12. **Never measure the same cell twice** (owner rule, 2026-12-09).
   Before you run a cell, look for a matching result: the same model
   files, engine, configuration, depth and probe. Look in this run's
   `state.md` and `results.md`, then in the committed results under
   `hardware/<hardware-id>/`. When a match exists, reuse it, write its
   source in `state.md`, and go to the next cell. A new engine version
   is new work, unless the runbook notes that the version change does
   not affect the measurement. A drafter sweep has one no-drafter cell
   per engine, configuration and depth; every width and every repeat
   compares with that cell. When the start log shows that the engine
   capped a width, record the cap and do not run that width or a wider
   one. Never change the configuration partway through a curve
   ([Speed & Memory](../../site/method/speed-and-memory.md#depth-sweeps-on-real-text)).
