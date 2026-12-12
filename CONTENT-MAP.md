# Content map

This map shows which sources feed the generated pages. Read it before you
add a model, a file, a configuration, a score, or a decode curve.
`tools/gen-tables.mjs` is the authority. Run `node tools/check-content-map.mjs`
to compare this map with the generator and the pages. `npm run docs:check`
also runs that check.

See `docs/agents/site-writer.md` for editorial rules. This map describes
how the data reaches the site, not what the prose should say.

## Sources of truth

| Source | What it holds | Read by |
| --- | --- | --- |
| `data/setups/<hardware-slug>/models.json`, top level | `hardwareId`, `hardwareSlug`, `hardwareName`, `order`, machine facts, and `benchRuns` | setup order, machine labels and links, the public `hardware` attribute, and site statistics |
| `data/setups/<hardware-slug>/models.json`, `rows[]` | served configurations: `id`, `config`, `spec`, `command`, `maxCtx`, `gatedBy`, `tokShallow`, `tokDeep`, `memory`, `evalplus`, `evalplusWall`, `simulatorWall`, `mendel` (a state word only), `mendelDrafter`, `stale`, `added`, `hidden`, `abandoned`, `retired`, `pi`, `serving`, `best` | configuration tables, serve presets, decode summary, and run-to-row matches for EvalPlus and Mendel; also `tools/gen-pi-models.mjs` |
| `data/setups/<hardware-slug>/models.json`, `models.<slug>` | `rowMatch`, optional `extraRows`, `compareWith` and `repeats` (row ids), `archived`, `wave`, `lastTested` | model pages, active and archived tables, repeat-run tables, decode summary, and model ordering |
| `data/setups/<hardware-slug>/models.json`, `evalplusRuns[]` | `slug`, `model`, `row` or `spec`, `mode`, `think`, `budget`, `base`, `plus`, `empty`, `emptyCause`, `forced`, `wall`, optional `ownWall`, `retry` (marks a retry reading), `deterministic` (a run of a proven deterministic config; it must be its row's only fast-mode run) and `identicalRuns` (how many full runs of it matched byte for byte) | EvalPlus tables and compute ledger |
| `data/setups/<hardware-slug>/models.json`, `curves[]` | `model`, `arm`, `server`, `publisher`, `method`, `points`, `served`, `c`, `wired`, `serving`, `best` | model and machine curve tables and charts |
| `data/setups/<hardware-slug>/models.json`, `mendelWalls` | active minutes by run branch | Mendel Wall cells, derived row wall time, and compute ledger |
| `data/binaries.json` | `id`, `model`, `title`, `spec`, `repo`, `file`, `revision`, `setups`, optional `quantAliases` and `statusNote` | file links in configuration cells, Model files lists, generated file pages, and the file count |
| `benchmarks/mendel/results.csv`, `benchmarks/mendel/results-guided.csv` | one line per blind or guided run, local or cloud | configuration Coding cells (`deriveMendel`), file page agent tables, and cloud tables |
| `benchmarks/mendel/results.json`, `benchmarks/mendel/results-guided.json` | runs with defects and telemetry | local Mendel tables, file-page window lookup, and compute ledger |
| `benchmarks/mendel/report.html`, `benchmarks/mendel/report-guided.html` | static reports | `tools/sync-static.mjs` serves them at `/mendel/`; `checkMendelImport` checks that each report shows the last JSON run's model |
| `tools/gen-tables.mjs`, `MENDEL_SLUGS`, `MENDEL_SPECS`, `MENDEL_SERVER` | maps from the run's `model` to its page slug and config spec, and from `serving` to its server if the spec does not supply one | Mendel routing, config cells, and run-to-row and run-to-file matches |
| `site/.vitepress/config.mjs` | navigation and sidebar rules | VitePress; discovers setups and models from the setup data |

Prose outside generated blocks stays with its page. Use the setup index
for machine picks and the setup archive for retired or superseded builds.
Use the model page for the findings across machines. Keep raw logs under
`hardware/`. Nothing in `site/files/` is hand-written.

## Generated blocks

One row per `writeBlock` or `writeOptionalBlock` call. The "Generator call"
column names the first identifier of the block argument. The checker
compares it with the source. A complete row has no pending speed cells,
a parsed EvalPlus score, and a parsed Mendel result. `failed-smoke` and
`model-failed` count as zero for completeness. Fast mode means `think`
is 8192 or `mode` is `thinking off`.

| Marker | Page | Generator call | Reads |
| --- | --- | --- | --- |
| `gen:setup-complete` | `site/setups/<hardware-slug>/index.md` | `completeTable` (from `renderTable`) | that setup's complete rows, excluding hidden, retired, abandoned, and archived-model rows; all eligible rows when fewer than two are complete |
| `gen:setup-partial` | `site/setups/<hardware-slug>/index.md` | `partialTable` (from `renderTable`) | eligible rows left out of the complete block, at least 40% complete or added less than 48 hours before the head commit; all remaining rows when fewer than two pass this filter |
| `gen:setup-evalplus` | `site/setups/<hardware-slug>/index.md` | `renderEvalplusTable` | that setup's fast-mode runs, excluding archived models |
| `gen:setup-presets` | `site/setups/<hardware-slug>/index.md` | `renderSetupPresets` | the same eligible rows as the configuration tables, before the completeness split; one INI section per `pi.id` within each of `llama-server` and `prism-llama` |
| `gen:home-best-per-model` | `site/index.md` | `renderTable` | best complete row of each active model across setups, or its best incomplete row if none is complete; uses the model configuration pool |
| `gen:models-complete` | `site/models/index.md` | `renderTable` | complete rows in the active model configuration pool |
| `gen:models-incomplete` | `site/models/index.md` | `renderTable` | incomplete rows in the active model configuration pool |
| `gen:models-archived` | `site/models/index.md` | `renderTable` | all rows in the configuration pool for models marked archived, regardless of completeness |
| `gen:model-configs` | `site/models/<slug>.md` | `configsBlock` (from `renderTable`) | the model configuration pool for that slug, plus one archive link per retired row whose `config` matches `rowMatch` |
| `gen:model-evalplus` | `site/models/<slug>.md` | `renderEvalplusTable` | all EvalPlus runs for that slug across setups |
| `gen:model-mendel` | `site/models/<slug>.md` | `renderModelAgent` | the local JSON run pool, selected by prompt version and filtered to that `MENDEL_SLUGS` slug; blind and guided stay separate |
| `gen:model-curves` | `site/models/<slug>.md` | `renderModelCurve` | arms with `model === slug` across setups; shows machine labels, a model chart, and a bucketed depth table |
| `gen:model-repeats` | `site/models/<slug>.md` | `repeats` (from `renderModelRepeats`) | the rows named in `models.<slug>.repeats`; every current-prompt blind run of each config (any effort, cheat runs excluded) with the mean per effort, rows sorted by their better mean; then each effort's fast-mode EvalPlus runs: the run count, every reading, the shown reading (`shownEvalplusRun`) and the spread in problems, configs sorted by their shown reading (base, then plus); the best value of each row is marked `top`; writes only if the page carries the marker pair |
| `gen:model-compare` | `site/models/<slug>.md` | `compare` (from `renderModelCompare`) | both models' configuration pools; writes only if a setup names a `compareWith` sibling with rows and the page carries the marker pair |
| `gen:model-files` | `site/models/<slug>.md` | `fileLines` | file entries whose `model` is that slug; `setups` gives the display names, sorted by hardware order |
| `gen:compute-ledger` | `site/benchmarks/index.md` | `renderComputeLedger` | `buildSiteStats`: net EvalPlus time (`ownWall` or `wall`), gross EvalPlus time (`wall`), local Mendel time and telemetry, and cloud Mendel wall time from both JSONs; includes catalog counts |
| `gen:decode-summary` | `site/benchmarks/decode-speed.md` | `renderDecodeSummary` | active models' configuration pool per setup and backend, from the second part of `config`; best complete row, or best row if none is complete |
| `gen:decode-curves` | `site/benchmarks/decode-speed.md` | `renderDecodeCurves` | every setup's `curves`; a machine chart and bucketed depth table grouped by model, with no active-model filter |
| `gen:evalplus-fast` | `site/benchmarks/evalplus.md` | `renderEvalplusTable` | fast-mode EvalPlus runs across all setups |
| `gen:mendel-local` | `site/benchmarks/mendel.md` | `mendelTable` | blind local JSON run pool, selected by `currentPromptVersion` |
| `gen:mendel-guided` | `site/benchmarks/mendel.md` | `mendelTable` | guided local JSON run pool, selected by `currentPromptVersion` |
| `gen:mendel-cloud` | `site/benchmarks/mendel.md` | `renderMendelCloud` | non-local blind CSV runs from the prompt selection for the last setup in hardware order |
| `gen:mendel-guided-cloud` | `site/benchmarks/mendel.md` | `renderMendelCloud` | non-local guided CSV runs, selected the same way |
| `gen:mendel-stale` | `site/benchmarks/mendel.md` | `renderMendelStale` | both local JSON run pools; includes runs whose machine and branch are absent from their test's current selection |

The model configuration pool combines visible, non-retired matching rows
and `extraRows` across setups, excluding abandoned rows. `rowMatch` matches
the start of `config`. The pool is split by whether any setup marks the
model `archived`. A model page can still show its archived model's rows.

The local JSON run pool excludes invalid runs and runs matching an
abandoned or retired build on that machine. `currentPromptVersion`
selects the newest eligible version per machine, model, and thinking
level. It can retain earlier revisions of the active prompt families
(`v1.1` or later when the newest version is `v1.x`, and `v3.0` or later
when it is `v3.x`). It tags selections older than the newest version.

The two wrappers, `writeBlock` and `writeOptionalBlock`, both call
`applyBlock(original, start, end, block, target)`. The checker cannot
resolve the marker at those internal calls because the wrappers build it
at runtime.

## Other generated outputs

These outputs use whole files, not `gen:` markers.

| Output | Generator | Reads |
| --- | --- | --- |
| `site/files/index.md` | `generateFilePages` | `data/binaries.json` grouped by model and ordered by last test; `setups` supplies machine links |
| `site/files/<id>.md` | `generateFilePages` | file metadata and `statusNote`; rows matching the four spec fields or a quant alias, with retired rows listed separately; presets and distinct serve commands from non-retired rows; all matching EvalPlus runs; matching valid local Mendel CSV runs across prompt versions, including retired builds |
| `site/.vitepress/data/site-stats.json` | `buildSiteStats` | setup and file counts, active configurations, curves and bench runs, EvalPlus times, and Mendel timing and telemetry from both JSONs |
| `site/.vitepress/data/decode-curves.json` | `syncFile` | bucketed curve points and chart groups from the setup data; preserves the `served`, `serving`, and `best` flags |
| `hardware/<hardware-id>/models.ini`, `hardware/<hardware-id>/models-prism-llama.ini` | `writePresetFile` (`--write-presets` only) | non-hidden, non-retired rows for the two router servers, one preset per `pi.id` per server; `presetOf` parses `command`, drops model, alias, port and host, and appends the fast-mode thinking budget |

## Identity fields and failure modes

| Key | Join and failure mode |
| --- | --- |
| `spec.base`, `spec.quant`, `spec.publisher`, `spec.server` | `binaryPageOf` sets the `/files/<id>` link; `binaryMatch` uses the same key and quant aliases for the file page's configurations and runs. The generator rejects a non-retired row with a spec that matches no file entry. |
| `data/binaries.json` `id` and `setups[]` | `id` names the generated file page. `setups` uses hardware IDs for machine labels and links, not the public slugs. Generation creates missing file pages and reports orphan pages. |
| row `config` prefix and `models.<slug>.rowMatch` | `modelRows` joins a row to a model. If no prefix matches, the checker rejects non-retired rows with a spec; the model configuration pool misses the row. |
| `evalplusRuns[].slug` and `curves[].model` | join to `models.<slug>` in the same setup. The generator rejects unknown slugs. EvalPlus can link to the canonical model page. |
| `evalplusRuns[].row` or `spec` | `row` names the row `id` for the speed cell; without it, `renderEvalplusTable` looks up the four spec fields and compatible KV type. The generator rejects a dangling `row`; a spec with no speed match shows `—`. An explicit `spec` takes priority for the file match and config label. |
| Mendel run `model` | `MENDEL_SLUGS` links to the model page and `MENDEL_SPECS` describes the served config. Their keys must agree and cover every local CSV run. |
| Mendel run `hardware`, or `, <hardware-id>)` in `model` | `hardwareOf` prefers an explicit hardware ID, then checks the model name. Without either, it defaults to the Mac if present, else the first setup. |
| Mendel spec and slots | `mendelKey` uses the four file fields plus `drafter`, `kv`, `effort`, `adapter`, and slot count. `mendelDrafter` can override the row's drafter. `deriveMendel` and `siteRowFor` use this key. A mismatch leaves the Coding cell unchanged and loses row-derived window and speed in the run table. |
| Mendel machine and `branch` | select `mendelWalls` or fall back to `wall_clock_min`. The branch also supplies thinking effort; the model ID and branch supply slot count. |
| Generated marker pairs | missing or malformed required pairs fail generation. The optional compare block may have neither marker. A start marker with an unknown name fails generation and the content-map check. |

`deriveEvalplus` replaces a row's `evalplus` and `evalplusWall` with the
shown fast-mode `evalplusRuns` entry whose `row` names it
(`shownEvalplusRun`): the run marked `deterministic`, else the lowest
run (lowest base, then plus), before any table, sort or file page reads
the row. It fails when a row has a deterministic run and any other
fast-mode run (owner, 2026-12-13; `docs/agents/common-rules.md`,
rule 14).

`deriveMendel` fills configuration Coding cells from valid local CSV
runs on non-retired, non-abandoned builds after prompt selection. It
prefers non-cheating runs, then more completed libraries, then higher
weighted scores. Guided scores get a 0.9 weight. A row with no match
keeps its state word. Before generation, `checkMendelImport` checks CSV
and JSON run counts and the latest model label in each HTML report.

`markOf` reads `serving` or `best`; `markRun` gives a run the mark of its
matching row. Marked rows lead their groups, and curve marks feed tables
and `DecodeChart`. The generator rejects both flags on one row or arm,
marked hidden, retired, or abandoned rows, and multiple marked rows per
file on one machine. A marked curve must also be served, be the only
marked curve in its model/server/publisher group on that setup, and have
an equally marked row for the same model, server, and publisher.

## Re-index the tree

1. Run `node tools/check-content-map.mjs`. Exit 1 lists mismatches.
   Warnings do not fail the check. Report them instead of ignoring them.
2. Compare the "Generated blocks" table with
   `rg -n '\b(writeBlock|writeOptionalBlock|applyBlock)\(' tools/gen-tables.mjs`.
   Ignore the three function definitions. The two internal `applyBlock`
   calls count in the checker's total but have no table rows.
3. Check the page column with
   `rg -n '<!-- gen:[^ ]+:start -->' site -g '*.md'`.
   Compare the filters with the renderer. The checker matches marker
   names and call identifiers, not the page column or filter prose.
4. Regenerate with `npm run docs:tables`. Review the diff, then run
   `npm run docs:check` and `npm run verify` before committing.

## Update a model without missing a page

Run `npm run docs:tables`, `npm run docs:check`, and `npm run verify`
after changing sources. Never hand-edit a generated block or file page.

- **New model:** Add `models.<slug>` and matching `rows[]` to the setup
  data. Create `site/models/<slug>.md` with the `model-configs`,
  `model-curves`, `model-evalplus`, `model-mendel`, and `model-files`
  marker pairs. Add `model-compare` only for a configured comparison.
  Check the model page, model index, setup index, and home table.
- **New model file:** Add a `data/binaries.json` entry with matching spec
  fields, `model` slug, and hardware IDs in `setups`. Use `quantAliases`
  for alternate spellings. Check the generated file page and file index,
  plus the model page's file list and the row's file link.
- **New configuration:** Add a stable `id`, matching `config` prefix and
  file spec, serving command, `added`, and measured cells to `rows[]`.
  Use a state word for `mendel`. Check the model, file, and setup pages,
  and the decode summary if the row is selected. If the row needs a
  harness entry, use `npm run pi:models -- --run-dir <dir> --id <pi id>`.
  The row's `spec.base` selects the shape in `data/pi-model-shapes.json`.
  Run user mode only when the owner asks.
- **New EvalPlus score:** Add the run to `evalplusRuns[]` with `slug`,
  `row` or `spec`, mode, budget, scores, empties, and time. Mark a run
  of a deterministic config `"deterministic": true` and delete the
  row's older entries. A row with fast-mode runs that name it shows the
  deterministic run, else the lowest (`deriveEvalplus`, with its
  completion and `wall`), whatever its
  `evalplus` field says. For a row without such a run, update `evalplus`,
  `evalplusWall`, and `stale` on applicable rows. Check the setup and global fast-mode tables and the model and
  file run tables. Non-fast-mode runs still count in the compute ledger.
- **New simulator(mendel) run:** Mirror the CSV, JSON, and HTML exports
  as described in `docs/repo/running-benchmarks.md`. Add both Mendel map
  entries for a new local run name and record active time in `mendelWalls`
  where available. Check the benchmark, model, and file tables and any
  matching configuration's Coding cell.
- **New decode curve:** Add a `curves[]` arm with a known `model`, `server`,
  and `publisher`, plus `points` and their measurement method. Update the
  matching row's speed and cap cells and clear their stale flags if the
  arm replaces its measurement. Check the model and machine charts and
  depth tables, plus the summary if the row is selected.
