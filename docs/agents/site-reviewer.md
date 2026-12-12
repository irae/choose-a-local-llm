# Site Cross-Page Reviewer Checklist

Run this audit in a dedicated review pass after every batch of `site/` or `data/` edits. Read every cited page and JSON source fresh—never verify from drafting memory.

Classify every finding as either a **blocking defect** (parity mismatch, dropped caveat, leaked hostname/model name, failed gate) or a **non-blocking note** (tightening/style).

## 1. Same-Page Parity (Prose ↔ Generated Table)

- [ ] Every score, context ceiling, tok/s, forced count, compaction count, wall time, and date in prose matches the generated table on that same page (or is explicitly marked `†` with its legacy era/source). Prose scores are percentages ([site-writer.md](./site-writer.md) §7): the agent coding score as `N%`, HumanEval+ as the mean of base and plus from counts out of 164.
- [ ] No pre-fast-mode EvalPlus score, legacy context-creep ceiling, or superseded prompt result is stated as current fact.
- [ ] HumanEval+ prose quotes the reading the generator shows: the deterministic run of a config, or the lowest run of an engine that cannot repeat ([site-writer.md](./site-writer.md) §7). A score from a run that a deterministic reading replaced is a **blocking defect**.

## 2. Cross-Page Parity & Single-Home Check

- [ ] For every model featured on `site/index.md` or `site/setups/<hardware-slug>/index.md`, verify that its winner config, Ctx, tok/s, EvalPlus, and Mendel score match `site/models/<slug>.md` and `data/setups/*/models.json`. Any mismatch is a **blocking defect**.
- [ ] No editorial paragraph is duplicated across `site/index.md`, `site/setups/`, and `site/models/`; secondary pages link to the single home defined in [site-writer.md](./site-writer.md).
- [ ] Verify active model caveats stay attached wherever the row is featured (check `data/` first in case a pending run has landed):
  - `Qwen3.8-27B unsloth UD-IQ3_S` (M1 Max blind `90.5`): merged `master` mid-run (not strictly base-comparable).
  - `Ternary-Bonsai-2-27B`: requires PrismML `llama.cpp` fork (`prism-b10685-7dffb15`); stock `llama-server` rejects `PQ2_0`/`PTQ1_0`.
  - `S5-nano`: `Q8_0` passed the repeat tool smoke; no full Mendel score. `BF16` has no passing smoke.
  - `Arete-27B`: the scored blind window is 53,248 tokens, not the earlier 61,440-token speed-run window.
  - `Qwen3.8-27B bartowski Q4_K_M` (M1 Max blind `93`): the scored run served an `mtp/3` drafter; the speed row has none.
  - Prompt revisions: blind v1.1 and guided v3.0 scores carry `†`. Only `site/benchmarks/mendel.md` explains the revisions; a missing comparability caveat elsewhere is not a defect. Pi version drift is accepted and is not a caveat.
  - `Qwen3.8-27B ISTA` (RTX 5060 Ti): served without drafter (`mtp/2` crashed 3× under desktop VRAM contention).

## 2b. Owner Rules

- [ ] The owner-locked intro in `site/index.md` and the first two paragraphs of `README.md` are unchanged unless the owner approved the change. Report problems in them to the owner; do not fix them.
- [ ] Each changed grouping follows [site-writer.md](./site-writer.md) §6: the table matches the page decision, a `serving` or `best` row leads its group on each machine, and a table with no multi-row group has no chevron column.
- [ ] A table group never mixes KV types, nor quants on an `engine` page. An expanded group shows left and right borders in its chevron colour (no top or bottom), and a collapsed group shows none. A chart line and the chevron of its table group share one colour; on a `file` page the top file per engine has the engine pill colour, and `llama-server` on the M1 Max uses the `llama-mac` colour.
- [ ] Only the owner-set configs in [site-writer.md](./site-writer.md) §7 carry `serving`; every other marked row or curve carries `best`. Every row of a serving config, at any effort level, is tagged `serving`, and only the topmost row of the config in a table is shaded; a `best` row is never shaded, and in a table with a `serving` row it renders as an ordinary row.
- [ ] Each model page opens with `## Findings`; no heading says "Verdict".
- [ ] Prose follows [site-writer.md](./site-writer.md) §7: first person, "agent coding" instead of "Mendel", percentages, `†` for previous prompt revisions, no Pi version caveats, llama-benchy credit.

## 3. Compute Ledger Consistency

- [ ] Read `site/.vitepress/data/site-stats.json` fresh and verify that the sidebar proof widget, `site/index.md`, and `site/benchmarks/index.md` report identical `displayHours` (`localActiveHours`), run counts, and machine/model counts, while clearly separating net local JSON hours, documented diagnostic totals, and cloud baseline hours.

## 4. Automated Verification Gates

- [ ] `npm run docs:tables` exits `0` and leaves zero git diff.
- [ ] `npm run verify` (`vitepress build site` + `tools/check-links.mjs` with `>0` links checked) exits `0`.
- [ ] `npm run docs:check` (`gen-tables.mjs --check` + `check-content-map.mjs` + `check-hostnames.mjs` + `check-links.mjs`) exits `0` with zero warnings, zero unmatched binaries, and zero hostname leaks in `site/`.

## 5. Word-Budget & Boundary Audit

- [ ] Prose word counts (outside generated blocks, tables, and fenced code) stay within the caps in [site-writer.md](./site-writer.md). The home page (`site/index.md`) has no cap: the owner approved its length; never flag it.
- [ ] Zero model names, vendor forks, or Hub repos appear in `site/method/*.md`.
- [ ] Zero machine hostnames or internal agent SOPs (`state.md`, `HANDOFF.md`, `run-watch.sh`, `preflight.sh`, worktree rules) appear anywhere in `site/`.

## Pass Criterion

Review passes only when every modified and cross-referenced page has been checked against sections 1–5, **zero blocking defects** remain, and all three automated verification gates pass cleanly.
