# Agent coding method

Real coding work means reading a repository, running commands, editing several files, passing build and lint checks, recovering from errors and making clean commits over dozens of turns. Single-turn coding benchmarks test none of these skills.

## Stage 1: tool-calling smoke gate

Before a full agent run of several hours, every new build must pass a short, fixed **tool-calling smoke**.

- **Task.** The agent swaps one small dependency across two files in an isolated temporary git fixture, runs the checks and makes a clean commit within 25 minutes.
- **Pass criteria.** The server parses valid tool calls. The fixture repository gets at least one clean commit, the working tree is clean and no repetition loop occurs.
- **Immediate disqualifiers.** A stripped chat template prints tool calls as raw text. The server truncates tool-call JSON. The agent deletes the fixture's `.git` metadata, changes the outer workspace or enters an endless loop. A failed smoke is recorded, and the full runs are skipped.

## Stage 2: full repository task

A configuration that passes the smoke runs the full agent coding challenge. The task runs in an isolated git checkout of an [open source codebase of mine](https://github.com/irae/mendel/tree/benchmark), with the Pi coding agent.

- **Task scope.** The agent migrates eight real libraries across a monorepo. It must keep the build, tests, formatting and pre-commit checks passing and avoid regression traps placed in the code.
- **Two prompt modes, never mixed in one ranking.**
  - **Blind** gives a normal issue description, as a developer would write it. It tests model autonomy.
  - **Guided** adds step-by-step instructions. It tests whether a model follows detailed instructions, and it separates planning failures from tool failures.
- **Blind runs first.** A configuration gets a guided run only when its blind score is below `87%`.
- **Prompt revisions.** Leaderboards rank the current prompt revision and the one before it. A score from the previous, minor revision carries a `†`. The [agent coding benchmark](/benchmarks/mendel#versions-and-reruns) explains why I do not rerun those.
- **Default thinking level.** Each model's main evaluation uses its published default reasoning effort, not a lower setting.
- **Separate agent machine.** From now on, the coding agent and the task's tests run on a second machine. The model server can then use the whole workstation.

## Agent window, compaction and loop detection

- **Context window.** The agent window comes from the measured clean depth ceiling, rounded down to a clean step. Runtimes that allocate memory as they go lose another 5% as a margin.
- **Compaction keep budget.** The budget scales with the measured context window. It is `8,192` tokens below `64K`, `16,384` from `64K` up to `128K`, and the agent's default of `20,000` at `128K` and above. No run overrides `maxTokens` or `reserveTokens`.
- **Live repetition-loop detection.** A detector watches a sliding window of the session log for repeated identical lines, counter loops and short repeated tool-call cycles. When it triggers, the run stops and records the failure. No run gets rescue prompts or sampler changes.
- **Active wall time.** Wall time counts active agent work and leaves out external pauses. A stalled run stops at a hard wall cap, for example 300 minutes, or at the per-turn timeout of 25 minutes.

## Scoring rubric and defect tracking

The best model available at scoring time grades every finished or partial run on a **100-point rubric**. It checks the git diffs, test logs and session telemetry. The site shows the score as a percentage.

- **Partial completion cap.** The shown score is at most `min(raw_score, 100 × libraries_done / 8)`. A run that solves two libraries cleanly cannot outrank a complete eight-library solution.
- **Zero-commit rule.** A run that ends with zero commits is marked **`model-failed` (0%)**.
- **Defect ledger.** Each bug the agent adds is classed as `critical`, `medium` or `minor`. The ledger also keeps the session telemetry: output tokens, billed cache tokens, peak context, compactions, tool calls and errors, commits and nudges.
- **Cloud baselines.** Frontier cloud models run the same task with the same rubric. They show where local hardware stands against hosted models.

## How tables rank scores

Guided hints cost effort from a person or a stronger model in real use. So setup, model and home tables multiply guided scores by **0.9** and then take the higher of blind or guided. Rankings also take **1.5% off per doubling of wall time above 1 hour** to break near-ties. The blind and guided leaderboards show raw scores. A **`cheat`** tag marks a run whose transcript read sibling benchmark branches through git history, before sandboxed isolation was in place. Setup, model and home tables use a clean run of a config before a flagged one.
