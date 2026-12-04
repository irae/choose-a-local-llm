# Run 36: Inkling guided repeat, Arete and S5-nano agent gaps

## Wakeup

Start a 20-minute T3 heartbeat on the runner thread before GPU work. Use a run watcher for each block and an event-driven completion notice if available. Report in the [short status format](../../../../docs/agents/status-lines.md). Disable the heartbeat after cleanup.

## Order

- `machine-setup`
- `inkling-q8-guided-repeat`
- `arete-blind`, `arete-guided`
- `s5-q8-tool-smoke`, `s5-q8-blind`, `s5-q8-guided`
- `s5-bf16-tool-smoke`, `s5-bf16-blind`, `s5-bf16-guided`
- `retry-sweep`

Run 31 and Mac run 32 are last, if time allows. They are outside this run; the coordinator must check their older runbooks before launching them. S5 MTP evidence on `t3/s5-mtp-performance` is separate. Leave it intact for the coordinator; do not repeat its speed cells or use a drafter in these agent rows.

## `machine-setup`

Use the delegated checkout. Read the [checklist](../../../../docs/agents/checklist.md), [status lines](../../../../docs/agents/status-lines.md) and [Mendel method](../../../../site/method/agent-coding.md). Run the Linux preflight and record Pi version, CUDA build, free VRAM, free disk and `gh auth status`. Use the installed official `llama-server` b12909. Verify cached files against the revisions below; no install, sudo, disk cleanup, downloads, or binary changes without coordinator approval. Confirm no unrelated inference is active. The idle router may have a sleeping child; do not interrupt an active user request. Use port 8888, one model/slot, Jinja, flash attention, full GPU offload, fit off, no projector, no drafter and the original 8192-token reasoning budget and message. Use current router aliases for the first three configurations. Restore the original service after any run-owned router or standalone server.

| Alias | Model file and pinned revision | KV, Pi level | Context / Pi window and source |
| --- | --- | --- | --- |
| `inkling-2-mini-ista-iq3s-q8` | `ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF`, `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf`, `f0da1097633dd7c2f5733e4077cff861be122245` | q8_0, high; three fixed passes | 131072 / 126976, [run 34](../bench34/state.md), frozen for this like-for-like repeat at owner's request |
| `arete-27b-q3km` | `bartowski/NousResearch_Arete-27B-GGUF`, `NousResearch_Arete-27B-Q3_K_M.gguf`, `9762c8502a79bd2b8634735d75f426b9febe092c` | q8_0, xhigh | 65536 / 61440, [run 33](../bench33/state.md) |
| `s5-nano-q8` | `maritaca-ai/S5-nano-GGUF`, `S5-nano-Q8_0.gguf`, `5fd041274829d60aeeba1e2edc4aabb621a432e4` | q8_0, high Think | 262144 / 258048, [run 33](../bench33/state.md) |
| `s5-nano-bf16-f16` | same S5 repo/revision, `S5-nano-BF16.gguf` | f16, high Think | 204800 / 200704, [run 33 depth](../bench33/results.md#s5-nano-bf16-weights-with-f16-kv); the later 65536 EvalPlus allocation was not a ceiling |

Take newer measured values for the same configuration, except the frozen Inkling repeat. For BF16 use the exact cached file with `llama-server -m <file> --alias s5-nano-bf16-f16 --host 127.0.0.1 --port 8888 -c 204800 -ngl 999 --fit off --parallel 1 --flash-attn on --no-mmproj --jinja --cache-type-k f16 --cache-type-v f16 --reasoning-budget 8192 --reasoning-budget-message 'Thinking budget reached. Give the final answer now.'` after stopping the idle router. If it fails to fit, record the failure and use the already tested 65536 allocation with a 61440 window. If that fails, skip BF16. Use the existing S5 Q8_0 *harness map* as `MENDEL_SITE_ID` / `SMOKE_MENDEL_SITE_ID` for BF16, but pass the BF16 alias as the model and pin its BF16 window.

## Guided repeat and full rows

Use the worker in `~/code/mendel-benchmark/benchmark/run-worker.sh` at `053e1164`; read its [PLAN](https://github.com/irae/mendel/blob/053e116458ad8c231a61f87834f4c0a12fad0833/benchmark/PLAN.md) locally. Guided v3.0 base `86935f48`; blind v1.1 base `2652ed6c`. Use `CHOOSE_REPO=/home/irae/code/choose-a-local-llm`, `MENDEL_RUNS_DIR` and `MENDEL_PI_CONFIG_DIR` under a new run-36 evidence directory in `~/.local/share/choose-a-local-llm/`, and `MENDEL_CONTEXT_WINDOW` from the table. Run `bash ~/code/mendel-benchmark/benchmark/run-worker.sh <alias> pi <guided|blind> <level>`. Use the generated keep budget for the window. No prompt, sampling, rubric, effort, or model changes. Verify warmup, resolved args, and `gh auth status` before each full row. Use `benchmarks/run-watch.sh` with the server log and that row's growing events JSONL. Run in the background; make the completion restart the queue without waiting for scoring.

- **Inkling:** Prior tool smoke passed. Original guided row is 79.5 with all 8 libraries removed; the async-glob rubric deduction was not an incomplete-run penalty. Run exactly one new valid attempt. Keep both commits, worktrees, and outputs. Before using the stock worker, preserve the old clean guided worktree and branch by moving the worktree and renaming its branch with `-run34` appended. Record the original commit and new location. Do not delete or overwrite old evidence. If the worktree is dirty or the move is blocked, stop that block and report; proceed to Arete. The coordinator will score both under the unchanged rubric and retain the higher row with both scores disclosed.
- **Arete:** Run 33 passed the tool smoke and full EvalPlus. No scored row exists. Run blind and guided on the same identity; do not repeat EvalPlus.
- **S5-nano:** Full EvalPlus already passed for both variants. Their previous smoke failures were fixture Git/clean-tree failures, not full agent results. Run one fresh `xtend` smoke per variant with the current harness: `SMOKE_MENDEL_OUT=<new results dir> SMOKE_MENDEL_SITE_ID=s5-nano-q8 SMOKE_MENDEL_CONTEXT_WINDOW=<window> bash benchmarks/mendel-smoke.sh <alias> high`. Use the watcher. Only an explicit `verdict=pass` permits that variant's full blind and guided rows. An actual model-caused failure is a result. Keep its trace, skip full rows, and move on. Preserve the original failure evidence.

## Evidence and close

After each block, record the result or exact blocker in `state.md` and `results.md`. Preserve the warmup, benchmark config without credentials, server logs, task commit, session, and events; verify peak context with `benchmark/count-tool-calls.mjs`. Keep oversized transcripts and private machine details outside Git, and keep provenance paths in `state.md`. Commit only this run's documentation and shareable evidence. The coordinator scores without delaying the queue. No site changes, review-branch changes, or push from this checkout.

Retry a recoverable machine failure once with the same identity after preserving the failed attempt. At `retry-sweep`, revisit only cleared external blockers. Stop run-owned units, restore the official router, archive the evidence, disable the heartbeat, and hand back the commits and result paths. Leave the Mac paused.
