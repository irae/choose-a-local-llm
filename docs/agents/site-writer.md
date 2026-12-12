# Site Writer Guide

Rules for writing and updating pages under `site/` and structured data under `data/`.

## 1. Source JSON First

Read the generated table beside your prose—or its source JSON (`data/setups/<hardware-slug>/models.json`, `data/binaries.json`, `site/.vitepress/data/site-stats.json`, `benchmarks/mendel/results*.json`)—before citing any score, speed, context ceiling, count, or wall time. Quote exact values from files, never from memory.

## 2. Single Home per Claim

Give every editorial claim one canonical page and link to it elsewhere instead of duplicating paragraphs:

- **Machine picks, local trade-offs, and serving presets:** `site/setups/<hardware-slug>/index.md` (retired/superseded builds go in `site/setups/<hardware-slug>/archive.md`).
- **Model behavior and quant/runtime comparison across machines:** `site/models/<slug>.md`.
- **Cross-cutting empirical laws and benchmark leaderboards:** `site/index.md` and `site/benchmarks/*.md`.
- **Hardware- and model-agnostic measurement protocol:** `site/method/*.md` (zero model names, vendor forks, or Hub repos).

## 3. Current Era First

Quote **fast-mode** EvalPlus (`think=8192`, `budget=16384`, `0 empty`), real-text `llama-benchy` decode speeds, and current-prompt Mendel runs as headline numbers. Cite pre-fast-mode, context-creep, or older-prompt figures only to contrast a method shift or when no newer run exists—always marked with `†` and its era.

## 4. Public Naming & Generated Surfaces

- **Hardware slugs in `site/`, hostnames in `hardware/`.** Use hardware display names (`M1 Max 32 GB`, `RTX 5060 Ti 16 GB`) or hardware slugs (`m1-max-32gb`, `rtx-5060ti-16gb`) throughout `site/`. `tools/check-hostnames.mjs` fails the check on any machine hostname leak.
- **Edit sources, regenerate outputs.** Update `data/` or `tools/gen-tables.mjs` and run `npm run docs:tables` to refresh `site/files/*`, `site/.vitepress/data/site-stats.json`, `site/.vitepress/data/decode-curves.json` (decode-speed charts), and every `<!-- gen:... -->` block. Leave generated blocks and `site/files/*` untouched by hand.

## 5. Style & Prose Word Caps

Write short, plain sentences in active voice (ASD-STE100), leading with conclusions. Keep chronological run diaries out of `site/`.

Word caps apply to prose outside generated blocks, tables, and fenced code:

| Path | Max prose words |
|---|--:|
| `site/index.md` | none: exempt, owner-approved length (owner, 2026-12-11) |
| `site/setups/<slug>/index.md` | 450 |
| `site/setups/<slug>/archive.md` | 600 |
| `site/models/index.md` | 120 |
| `site/models/<slug>.md` | 400 |
| `site/benchmarks/index.md` | 250 |
| `site/benchmarks/{decode-speed,evalplus,mendel}.md` | 350 each |
| `site/method/*.md` | 1,000 each |
| `data/setups/*/models.json` (`rows[].note`) | 30 per row |

## 6. Colours and Grouping

Do not put a hex value in a Vue file, a chart, or a page. Colours live only in `site/.vitepress/theme/custom.css`.

### Table grouping

The editor chooses the grouping of each page by similarity: put runs together when they share the variable that separates useful choices on that page. The grouping sets both the row collapse and the colour. `tools/gen-tables.mjs` applies it (`group` option, `MODEL_SCHEME`).

| Grouping | Group | Colour | Use on |
| --- | --- | --- | --- |
| `engine` | model, hardware, engine, uploader | engine hue, one shade per group | Qwen4 model page and Qwen4 file pages |
| `file` | model, model file | engine colour of the top file per engine, another colour for the rest | every other model page and its file pages |
| `uploader` | model, uploader | model hue, one shade per uploader | `/models/`, setup pages |
| `model` | model | model hue | decode-speed matrices, to match the machine charts |
| `flat` | none: every row stays visible | model hue | `/`, ranked leaderboards (`/benchmarks/evalplus`, `/benchmarks/mendel`) and the decode-speed summary |

A group never spans two machines, and a table group never mixes KV types: `f16` rows and `int8` rows of one model file form separate groups. On an `engine` page a table group also never mixes quants: one uploader's `UD-Q4_K_XL` and `UD-IQ3_S` on one engine are separate groups that share the engine colour. Charts keep one group per model file, so a chart line can stand for several table groups. Each machine keeps its own lead row. The lead row is the `serving` row, else the `best` row, else the topmost row. The other rows collapse under it.

An expanded group gets left and right borders in its group colour, the colour of its chevron, along the lead row and the revealed rows; no top or bottom border. A collapsed group has no border.

A table with no group of more than one row has no chevron column. In a table with groups, a single-row group keeps a placeholder chevron so the rows align. The placeholder uses one fixed low-contrast colour, never a group colour. The home page table has no grouping, no chevrons and no row shading.

### Serving and best

A row or decode curve in `data/setups/<slug>/models.json` can carry `serving` or `best`, never both. Each model file on a machine has at most one marked row.

- **`serving`:** a config I serve. Only the owner adds this mark. Every row of that config shows the `serving` pill, whatever its effort level: `high` and `xhigh` attempts and repeated attempts all match. Only the topmost row of each config in a table gets the shaded background, so an expanded group shows one shaded row.
- **`best`:** the best config of a model file on that machine. The row leads its group and shows a quiet `best` pill. In a table that also has a `serving` row, a `best` row renders as an ordinary row. Decode charts follow the same rule for their tags.

To change the grouping of a model page, edit `MODEL_SCHEME`.

### Palettes

Each model has a hue, `--dc-0` through `--dc-9`, in the order of the machine charts. The classes are `dc-m-<n>` for the hue and `dc-s-0` through `dc-s-4` for the shade. Files and uploaders take shades in this order: a file with a `serving` or `best` row first, then hardware display order, then uploader name.

Each engine has four shades of one hue. Take the engine id from `site/.vitepress/theme/engines.js`. The ids are `llama`, `llama-mac` (llama-server on the M1 Max), `strata`, `prism`, `mlx`, `omlx`, `lms`, and `basalt`.

| Engine | Hue family |
| --- | --- |
| `llama` | violet |
| `strata` | copper |
| `prism` | teal |
| `mlx` | magenta |
| `omlx` | olive |
| `lms` | blue |
| `basalt` | slate |
| `llama-mac` | mustard |

Name the shades `--e-<id>-0` through `--e-<id>-3`. `--e-<id>` is shade 0, the pill colour. Define all four shades for light mode and for dark mode. Keep each shade in that engine's hue family. The classes are `dc-e-<id>` and `dc-t-<shade>`.

A model chart (`DecodeChart model`) uses the groups and colours of its model page, so a chart line and the chevron of its table group share one colour. Lines of one colour differ by dash pattern and marker shape.

On an `engine` page each group takes a shade of its engine colour, the same colour as the engine pill. On a `file` page the groups, in `serving`/`best`, hardware, uploader order, take their engine colour while no group above them uses that engine. A later group on an engine already in use takes another hue: red first, then blue, orange, teal, pink, and gold, skipping any hue that an engine on the page already uses. The same file on two machines can have two colours, one per engine pill.

A machine chart gives each model its hue.

To add an engine, add its id in `engines.js`. Add `--e-<id>-0` through `--e-<id>-3`, `--e-<id>`, `.eng-<id>`, and `.dc-e-<id>` in `custom.css`. A new curve does not need a colour edit.

## 7. Owner Rules (set by the owner, 2026-12-11)

These rules come from the owner. They win over older guidance in this file.

- **Serving configs.** Four configs are `serving`: the two Qwen4 rows on Strata on the RTX 5060 Ti 16 GB (ISTA `IQ3_XXS-GSQ-RCO` with DFlash2 and Unsloth `UD-Q4_K_XL` with MTP), Inkling 2 Mini ISTA `IQ3_S-GSQ-RCO` with `q8_0` KV, and Qwen3.8 ISTA `IQ3_S-GSQ-RCO-mtp` with `xhigh` effort. Every other marked row is `best`. Do not add or move a `serving` mark without the owner.
- **Basalt.** Qwen4 `NVFP4` on Basalt is not `serving` (owner, 2026-12-12): it is faster but unstable across repeat runs. Do not call it a pick.
- **Findings, not verdict.** The first section of a model page is `## Findings`. Do not use the word "Verdict" in a heading or as a section name: it is too strong for this site.
- **ISTA quant names.** An ISTA-DASLab build shows its quant with the `-GSQ-RCO` suffix of its Hugging Face file, in `spec.quant` and in prose: `IQ3_XXS-GSQ-RCO`, `IQ3_S-GSQ-RCO`, `IQ3_S-GSQ-RCO-mtp`. Commands keep the real file names and `-hf` tags.
- **Always pick the best agent coding attempt.** Tables and prose quote the best agent coding attempt of each config. The generator derives it from the runs; do not hand-pick an older reading.
- **HumanEval+ shows the deterministic or the lowest reading** (owner, 2026-12-13; replaces the best HumanEval+ reading of 2026-12-12). A deterministic config shows its one reading (`"deterministic": true` on the run), and that reading replaces every earlier one: old readings stay in the run records only. An engine that cannot repeat (Basalt, for now) runs three times, and the site shows the lowest (lowest base, then plus). The generator derives the reading; do not hand-pick one. A new engine needs a deterministic config, proven on the smoke set, before adoption. Nobody waives that step ([common rules](./common-rules.md), rule 14; [quality method](../../site/method/quality.md#deterministic-runs)).
- **Owner-locked intro.** The two paragraphs under the H1 of `site/index.md` (also the first two paragraphs of `README.md`) are the owner's text. Do not edit them. Flag an inconsistency in them to the owner instead.
- **First person.** Editorial prose speaks as the owner: "I", "my". Do not write "we" or "our".
- **Naming.** Editorial prose says "agent coding" (score, task, challenge, run). "Mendel" is the internal name of the task, its runs and the runner and coordinator work. Use it sparingly in public prose. Call the codebase "an open source codebase of mine" and link it. The `/benchmarks/mendel` URL stays.
- **Percentages in prose.** Agent coding scores read `95%`. HumanEval+ reads as one percentage: the mean of base and plus pass@1, computed from the counts out of 164 (`(round(base × 164) + round(plus × 164)) / 328`), to one decimal. Generated tables keep `base/plus` and the raw score.
- **Timing.** When prose compares models, give the agent coding score, the HumanEval+ percentage and the combined test wall time. When prose compares code quality only, leave out the timing.
- **Prompt revisions.** Mark agent coding scores from the previous prompt revision (blind v1.1, guided v3.0) with `†`. Only the agent coding benchmark page (`site/benchmarks/mendel.md`) explains the revisions. Do not add comparability caveats on other pages.
- **Version drift.** The Pi version changes between runs. The owner accepts that drift. Do not cite Pi versions in prose.
- **Agent machine.** From now on, the coding agent and the task's tests run on a second machine. Do not present that as a defect of a model or engine.
- **Tool credit.** Where prose names the depth-sweep tool, name and link [llama-benchy](https://github.com/eugr/llama-benchy) by eugr. The Qwen4 curves drifted to hand-built probes; the owner will move them back to llama-benchy. Keep saying llama-benchy, and write "mostly" where a sentence would otherwise be imprecise.
- **Scoring model.** Do not name the model that scored an agent coding run. Say "the best model available at scoring time". Name frontier models only as cloud baselines under test.
- **Unslop.** Follow the unslop rules: sentence case headings, no dashes or arrows as punctuation in prose (write "178.0 tok/s shallow and 91.2 tok/s at `482k`"), one idea per sentence, active voice, plain words.

## Done Criteria

1. `npm run docs:tables` produces zero unexpected diff.
2. `npm run verify && npm run docs:check` exit `0`.
3. Hand the modified pages to a fresh review pass using [site-reviewer.md](./site-reviewer.md).
