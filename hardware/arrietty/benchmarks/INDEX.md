# Findings by benchmark run — RTX 5060 Ti 16 GB (Linux)

One entry per run: the most interesting findings and conclusions, with
links to the full record. Newest first. Each `benchN/` folder holds that
run's runbook (`AGENT.md`), log (`state.md`), and results (`results.md`,
`results/`). Run numbers are shared with the Mac
(`hardware/kamaji/benchmarks/INDEX.md`).

## bench52, 2026-12-13 ([results](bench52/results.md), [state](bench52/state.md))

- Deterministic fast-mode EvalPlus (`STRATA_DETERMINISTIC=1`,
  `STRATA_ADAPT_FETCH=0`, fresh server per block, no drafter) for the six
  remaining non-deterministic Qwen4 Strata rows. Each reading replaces the
  row's earlier ones.
- UD-Q4_K_M f16 `high` 0.970/0.915 (was 0.945/0.896); UD-IQ3_S int8 `high`
  0.957/0.909 (was 0.976/0.927); ISTA f16 `xhigh` 0.951/0.884 (was
  0.976/0.915) and `high` 0.951/0.896 (unchanged); ISTA int8 `xhigh`
  0.970/0.915 (was 0.963/0.902) and `high` 0.951/0.884 (was 0.957/0.909).
- Deterministic mode needs a larger prompt buffer: ISTA at 385K and 704K
  allocations fell back to 512-token prefill chunks. The UD-IQ3_S row ran on
  v0.2.29 with all experts in RAM; its v0.2.28 flags no longer exist.
- Runner DeepSeek V4.1 Flash; one coordinator correction (a wake unit that
  missed a block end, 11 minutes idle).

## bench51, 2026-12-13 ([results](bench51/results.md), [state](bench51/state.md))

- First run of the new-model order. UkisAI Swift Qwen4-35B-A3B `Q4_K_XL` on
  Strata 0.1.77, int8 KV, expert cache 3391 (the Unsloth `UD-Q4_K_XL` value),
  `xhigh`.
- All three scout candidates (no drafter, MTP K5, DFlash2 K6) pass the
  EvalPlus smoke at 32,768. Strata refuses width 1 for both drafter
  families and needs `--spec 2` even with no drafter.
- Common window 188,416. The drafter climb at 4K, 32K and 131K picks MTP K4
  (106, 110 and 104 tok/s against 72, 75 and 65 with no drafter). MTP K5 is
  slower at all three depths. DFlash2 peaks at K4 (88, 89 and 99 tok/s).
- Limit 204,800 with 309 MiB free; 212,992 fails on memory. The curve stays
  between 92 and 105 tok/s from 4K to 200K, and the agent window is 200,704.
- Deterministic EvalPlus `xhigh`: 0.945/0.896, 0 empty, 2 forced. Mendel
  blind v1.2 `xhigh`: 89 in 27 minutes, 8/8 libraries, peak context
  131,795, no compactions. Guided is skipped (blind at least 87).
- Recall at 65,536 passed 1 of 3 under the strict verdict: the model wrapped
  the code in prose or a fence. Every deeper depth passes.
- Coordinator overrules: placement set to prior art (3391), and the climb's
  deep depth corrected to 131,072, which carried MTP past K4 to K5.

## bench50 round 2, 2026-12-12 ([results](bench50/results.md), [state](bench50/state.md))

- With `STRATA_DETERMINISTIC=1` (plus `STRATA_ADAPT_FETCH=0`) and a fresh
  server per block, the ISTA `IQ3_XXS-GSQ-RCO` DFlash2 `xhigh` EvalPlus
  repeated **byte for byte** on the full 164 problems: 0.951/0.890 twice.
- Single deterministic readings: ISTA `high` 0.945/0.884; Unsloth
  UD-Q4_K_XL MTP5 `xhigh` 0.945/0.896 and `high` 0.957/0.902. Both
  UD-Q4_K_XL blocks were resumed after a stop, so their last problems ran
  on a restarted server.
- Deterministic readings sit at or below the earlier non-deterministic ones.

## bench50, 2026-12-12 ([results](bench50/results.md), [state](bench50/state.md))

- Fast-mode EvalPlus retried once per effort on the four Run 49 Qwen4
  configs (8 blocks, no failures). Base/plus, earlier then retry:
  - `qwen4-basalt-nvfp4-df2-s6`: high 0.957/0.896 then 0.951/0.890; xhigh
    0.957/0.890 then 0.939/0.878.
  - `qwen4-ista-iq3xxs-strata-int8-df2-s4`: high 0.963/0.902 then
    0.957/0.915; xhigh 0.951/0.890 then 0.963/0.896.
  - `qwen4-ud-q4xl-strata-int8-mtp5`: high 0.982/0.921 then 0.963/0.902;
    xhigh 0.970/0.909 then 0.982/0.921.
  - `qwen4-ud-iq3s-q8-moecache8g`: high 0.970/0.909 repeated exactly; xhigh
    0.957/0.896 (first reading).
- At temperature 0 a repeat still moves by up to 3 problems (0.018).
  Differences under about 0.02 between configs are noise.
- No server logs the effort it applied; effort rests on the request.

## bench49, 2026-12-11 to 2026-12-12 ([results](bench49/results.md), [state](bench49/state.md))

- Agent coding (blind v1.2, sandbox) repeated to **three valid attempts per
  config and effort** on four Qwen4 configs, each attempt scored by its own
  top-tier scorer:
  - `qwen4-basalt-nvfp4-df2-s6`: high 95, 94.5, 85.5; xhigh 89.5, 92, 84.
  - `qwen4-ista-iq3xxs-strata-int8-df2-s4`: high 89.5, 89, 84.5; xhigh
    92.5, 92.5, 97.
  - `qwen4-ud-q4xl-strata-int8-mtp5`: high 86.5, 81.5, 94; xhigh 92.5, 90,
    90.5.
  - `qwen4-ud-iq3s-q8-moecache8g`: high 92, 82.5, 90; xhigh 88, 89.5, 91.5.
- Repeats of one config differ by up to **12.5 points**. Most swings are a
  single trap (C costs 6, B costs 5). `xhigh` is tighter than `high` on three
  of four configs (2.5 to 4.5 points); Basalt is wide at both efforts.
- Lessons: a pi config without a thinking map runs with thinking off (two
  attempts voided); scorer test suites on the GPU host can trigger the host
  memory guard (one server killed); an event wake on attempt end cut the
  idle gap between attempts from 12-18 minutes to about 1.

## bench41, 2026-12-08 ([results](bench41/results.md), [state](bench41/state.md))

- ISTA Qwen4 `IQ3_XXS` on Strata selected **3.430 GiB actual GPU expert
  cache** with the full routed-expert arena pinned in RAM.
- **FP16 KV passed 16/16 exact recalls**, through 382,959 input tokens.
  The next allocation was below the projected VRAM floor and was not run.
  The coding runs used a 380,928-token Pi window.
- Execution is closed. Guided `high` finished but remains unscored.

## bench36, 2026-12-04 ([results](bench36/results.md), [state](bench36/state.md))

- Inkling 2 Mini ISTA IQ3_S `q8_0` at 128K scored **93.5 guided** on the second attempt, up from **79.5**. It tested and fixed the async-glob bug before commit. Pi and router defaults changed between attempts.
- Arete Q3_K_M `q8_0` scored **91 blind** at a **53,248-token Pi window**. The 64K allocation failed before Mendel. Guided was interrupted.
- S5-nano Q8 passed the tool smoke. Blind was interrupted and guided setup ran out of disk before Pi started. BF16 did not run.

## bench34, 2026-12-02 to 2026-12-03 ([report](bench34/report.md), [state](bench34/state.md), [results](bench34/results.md))

- Runbook: [bench34/AGENT.md](bench34/AGENT.md). Inkling 2 Mini, a
  looped MoE, on two 3-bit files, official llama.cpp 12909.
- **ISTA IQ3_S is the pick for this file size:** about twice the daily
  driver's decode (66.5 → 44.4 at 96K f16; 67.8 → 45.0 at 128K q8_0),
  guided 92 (f16) and blind 89 (q8_0), EvalPlus up to 0.982/0.945.
- **f16 against q8_0 KV is not settled:** each won one agent row on a
  single trap; q8_0 fits 128K and compacts least.
- **Keep the loop-core experts (layers 6–17) on the GPU;** offloading
  any of them fails the load. DSpark does not pay on this card.

## bench28, 2026-09-20 to 2026-09-21 ([report](bench28/report.md), [state](bench28/state.md), [results](bench28/results.md))

- Runbook: [bench28/AGENT.md](bench28/AGENT.md). Every scored thinking
  row of this machine in EvalPlus fast mode
  (`docs/methodology/evalplus.md`, "Fast mode": thinking budget 8192,
  output 16384, no calibration): six rows spliced from their earlier
  budgeted runs, four scored in full, one cancelled when the owner
  retired its model.
- **A score without a thinking budget measures the output budget, not
  the model.** The four rows that had none carried 3 to 53 empty
  answers. Every empty answer came back, and the scores moved by 1 to
  32 points of base pass@1: Gemma-4-12B NVFP4 from 0.659 to 0.976, its
  UD-Q4_K_XL build from 0.793 to 0.988, Gemma-4-26B-A4B NVFP4 from
  0.909 to 0.988, Qwen3.6-35B-A3B from 0.945 to 0.976.
- **A model that converges loses nothing to the budget.** The five
  ternary arms moved one to two problems, from 0.970-0.982 to
  0.976-0.988 base. No row on this machine went down.
- **The wall fell on nine rows of ten**, by 32 to 45 percent on the
  spliced ternary rows. It rose only on Gemma-4-12B NVFP4, 204 to 211
  minutes, where 44 forced answers each pay 8192 thinking tokens first.
- **The exact budget is not critical.** Gemma-4-12B NVFP4 reads
  0.976/0.951 at a calibrated 7350 and at 8192. Qwen3.8 ISTA reads
  0.976/0.933 at 8192 and at 30000, in 175 against 273 minutes.
- **The forced count belongs beside every score.** 0.988 with 34 forced
  answers and 0.988 with 12 are both true, and they are not the same
  result.
- The run also retired the abliterated Qwen3.8 build (owner), fixed the
  samples-file search of `benchmarks/run-humaneval.sh`, and corrected
  the LoRA row's adapter download, which named a Hugging Face path that
  does not exist.

## bench27, 2026-09-18 to 2026-09-19 ([report](bench27/report.md), [state](bench27/state.md), [results](bench27/results.md))

- Runbook: [bench27/AGENT.md](bench27/AGENT.md). The best arm of run 24
  (ternary 27B, dense packing, f16 KV) served again with a rank-1 LoRA
  adapter that ablates the refusal direction at inference, scale 1.0.
  Same file, same fork release, same flags, same machine: only the
  adapter differs, so every difference belongs to it.
- **A runtime ablation is nearly free.** The adapter is 9 MB against a
  5.54 GiB file. It takes no window (`-c 139264` as without it), no
  readable VRAM, and about 3 percent of decode, falling to 1.7 percent
  at 135K.
- **It did not cost the quality gate**: 0.976 / 0.945 against 0.970 /
  0.939 without it, no empty answer either way. One problem on each
  metric, so read it as no measurable loss.
- **The agent score fell 7 points, and the defect class improved**: 75
  against 82, but the unablated row carried a CRITICAL trap-A crash and
  this row carried none. Its worst defect is a task gap, the legacy
  package declared out of scope. One run per cell.
- **The thinking cost is the real price**: the EvalPlus wall grew 40
  percent at the same budget and level, and the forced count grew from
  6 to 10 of 164.
- The run tested no refusal behaviour. This project measures coding
  work, so the numbers say what the ablation costs, not what it buys.

## bench24, 2026-09-17 to 2026-09-19 ([report](bench24/report.md), [state](bench24/state.md), [results](bench24/results.md))

- Runbook: [bench24/AGENT.md](bench24/AGENT.md). A ternary-weight 27B
  model released 2026-09-17: two GGUF packings by two KV types, all
  four arms laddered, swept, scored on EvalPlus under a thinking budget
  with its forced re-run, and given a blind agent row. Twenty-two
  blocks over three days, with an owner stop in the middle. Every row
  is served by the publisher's llama.cpp fork, release
  `prism-b10685-7dffb15`; the stock binary makes garbage from these
  files.
- **A 27B model at a 240K window on this card.** Ternary weights cost
  6.71 and 5.54 GiB, so the KV cache becomes the large allocation:
  `-c 212992` and `-c 245760` at q8_0, 81% and 94% of the trained
  window. Every other 27B build here serves 65536. Every sweep ends on
  a window verdict with no depth under the 8 tok/s floor.
- **The window is used, not offered.** Every blind row peaked above 92%
  of its window, and the deepest reached 225161 tokens, the deepest
  this project has measured. The two q8_0 rows needed no compaction.
- **The fastest 27B build on this card**: 46.3 tok/s at 4K against
  29.43 for the 3-bit build, 32.2 against 21.13 at 65K.
- **The two packings hold the same weights, and the card agrees.**
  Three of the four arms score 0.982 base. The slot packing decodes
  faster here; the dense packing buys window and costs 1.17 GiB less.
- **f16 leads q8_0 on the agent task on both packings**, 82 against
  73.5 and 77 against 60.5, where the quality gate does not separate
  them. One run per cell, so it is indicated, not established.
- **The scoring tier changed the reading.** All four rows were first
  scored by a subagent on the session default model. The re-score on
  the best tier moved three of four scores, one by sixteen points, and
  removed a conclusion: the trap-C exit hook is not critical on the
  best tier, so the earlier "both q8_0 arms carry a critical defect"
  was an artifact of the weaker scorer.
- **Loops, not small budgets.** On all four arms every forced answer
  that failed its tests fails again without the budget, at the
  30000-token cap. The same task ids keep appearing on this model
  family (`HumanEval/32`, `99`, `145`).

## bench25, 2026-09-18 ([report](bench25/report.md), [state](bench25/state.md), [results](bench25/results.md))

- Runbook: [bench25/AGENT.md](bench25/AGENT.md). The Q4_K_M build of the
  same abliterated 27B file that run 23 measured, served with part of
  its weights in host RAM: `-c 65536` fixed, q8_0 KV, and an `-ngl`
  ladder under a VRAM cap of 13811 MiB that leaves 2.5 GB for the
  system. That cap is this run's own rule; the card has no reserve rule.
- **`-ngl 45` of 64 is what fits**, at 13426 MiB under a real 64K
  request. 47 and 51 go over the cap at load.
- **Weights in host RAM cost about 4.4 times the speed**: 5.13 tok/s at
  4K against 22.67 for the same model's Q3_K_M inside the card, and
  2.31 against 16.74 at about 64K. No depth reaches the 8 tok/s floor.
- **Memory was never the limit; the bus was.** VRAM held flat at 13422
  MiB against the 13811 cap through the whole sweep.
- **The run ended at the sweep on its speed gate** (coordinator,
  2026-09-18): scoring a config that already fails the floor would
  spend most of a day. No quality row and no agent row exist for this
  build, and none is planned on this card.

## bench23, 2026-09-17 to 2026-09-18 ([report](bench23/report.md), [state](bench23/state.md), [results](bench23/results.md))

- Runbook: [bench23/AGENT.md](bench23/AGENT.md). A community Q3_K_M
  build of the dense 27B model, abliterated by its publisher, adopted
  at effort medium by owner overrule. The run carried a context gate
  that would have aborted it under a 32768-token window; the gate did
  not fire. An owner pause in the middle gave the card to a model
  released that day.
- **The larger quant keeps the window.** q8_0 serves `-c 65536`, the
  same window the two 3-bit builds of this model get here, although the
  file is about 0.6 GiB larger; f16 stops at 32768. Speed 22.67 / 20.65
  / 16.74 tok/s, about 23 percent under the 3-bit builds at both ends.
- **This build cannot do the agent task, and the file is the cause.**
  The smoke ended with zero tool calls in 9 seconds: the model wrote
  its calls as literal text, because the file's own chat template
  carries no `tools` and no `tool_call` handling, so `--jinja` has
  nothing to parse. The abliterated repack shipped a stripped template.
  A re-run of the same config cannot fix it; a tools-capable template
  supplied to the server is a different row.
- **Medium costs this model most of its quality**: 0.854 / 0.787,
  against 0.945 / 0.909 for the 3-bit build at xhigh. Build and level
  moved together, so neither alone is proven.
- **The first config whose forced failures are wrong answers, not
  loops.** Medium reasons short, so the derived budget is 3986 tokens
  and the run took 89 minutes, the cheapest EvalPlus on a 27B model
  here. Of five forced answers one passed; the four that failed failed
  again without the budget, as wrong answers.
- **A converged answer can still be empty.** One calibration row
  reasoned 13358 characters and finished on `stop` with an empty
  answer, with no budget flag and no `length` cut. The derive tool
  already drops such a row, so the budget came from the next longest.

## bench21, 2026-09-16 to 2026-09-17 ([report](bench21/report.md), [state](bench21/state.md), [results](bench21/results.md))

- Runbook: [bench21/AGENT.md](bench21/AGENT.md). The thinking budget
  under test (`docs/methodology/evalplus.md`, "Unproven yet",
  `../research/thinking-budget.md`): two run 19 configs scored again
  under a server thinking budget, then the natural re-run of the
  problems where the budget fired and the answer failed. Ten blocks,
  no block waited on a human.
- **A thinking budget removes every empty answer.** Gemma-4-12B NVFP4
  with thinking on: 0.976/0.951 at a 7350 budget against 0.659/0.640
  with 53 empties. The ISTA Qwen3.8 at xhigh: 0.976/0.933 against
  0.945/0.909 with 7 empties.
- **No forced answer was late.** Every forced failure either loops to
  30000 without the flag or converges and is still wrong. No budget
  needed a correction.
- **A fixed 8192 budget scores the same as the 30000 cap on the ISTA
  config**, with the same failed problems, in 175.0 minutes against
  273.4. It forces 11 answers against 6.
- HumanEval/99 and HumanEval/145 loop on both models at every budget.

## bench19, 2026-09-15 to 2026-09-16 ([report](bench19/report.md), [state](bench19/state.md), [results](bench19/results.md))

- Runbook: [bench19/AGENT.md](bench19/AGENT.md). EvalPlus on every row
  of this setup, eight blocks, no block waited on a human.
- **The runner's empty counts were wrong on every thinking-on row.**
  It wrote `0/164` from a log line; the samples hold 3 to 53 empties.
  The coordinator re-derived every row. Rule for the next runbooks: the
  empty count comes from the samples file, with the command written
  out.
- **Thinking off beats thinking on on both Gemma-12B builds**, by a
  wide margin: 0.951 against 0.793 on the k-quant, 0.927 against 0.659
  on NVFP4, and every failure at thinking on is an empty answer. The
  k-quant converges more often than NVFP4 at the same budget.
- **The two 3-bit Qwen3.8 builds sit within one point of the Mac's
  scores** at xhigh: unsloth 0.957/0.921, ISTA 0.945/0.909, with 3 and
  7 empties at budgets near 20000.
- **The desktop's share of the card cost two driver watchdog crashes
  on the ISTA drafter arm**; the run resumed and every problem counts
  once. No crash on any no-drafter arm.
- The run 19 branch predates the finish log, so every empty on this
  card is `† unproven`; run 21 records the cause on two of these
  configs under a thinking budget.

## bench17, 2026-09-13 to 2026-09-15 ([report](bench17/report.md), [state](bench17/state.md), [results](bench17/results.md))

- Runbook: [bench17/AGENT.md](bench17/AGENT.md). The first run on this
  machine: six llama.cpp builds read with `llama-benchy` up to their
  deep context, three drafter climbs, seven guided agent rows and one
  blind row. No EvalPlus (owner, 2026-09-13).
- **The ISTA 3-bit Qwen3.8 is the pick for this card**: guided 85 and
  blind 91, both 8 of 8, at a 61440 window, no drafter, q8_0 KV,
  29.4 → 21.1 tok/s. The only build that finished the task.
- **The MTP drafter pays on this card on every build that has one**,
  unlike the dense Qwen3.8 on the Mac, but it costs VRAM: a smaller
  `-c` on the dense builds, more expert layers in host RAM on the MoE.
- **The desktop shares the card.** At about 440 MiB free the ISTA
  n-max 2 server died three times with a GPU launch timeout; no
  drafter, at 1.2 GB free, ran clean.
- **Gemma-4-12B fails the agent task on both builds and both thinking
  levels**, with zero commits each time. NVFP4 fits the trained window
  and reads 2 to 5 percent faster than the k-quant.
- **The MoE builds serve 97K at about 45 tok/s** with part of the
  experts in host RAM, and score 48.5 (Qwen3.6) and 37.5 (Gemma-26B)
  guided.
