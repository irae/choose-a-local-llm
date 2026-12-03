# Run 34 state

Planned 2026-12-02. No block has started. Plan approved by the owner
2026-12-03; started unattended overnight.

## Coordinator preparation

- All model files fetched and hashed during planning
  (`results/dry-run.md`, `results/sweeps/`).
- Pending rows and pi entries for `inkling-2-mini-ista-iq3s` and
  `inkling-2-mini-ud-q3kxl`: on `master` before the run starts.

## Start gate

The coordinator's sweep queues 2 and 3 hold the GPU until their systemd
units `inkling-sweeps2` and `inkling-sweeps3` are inactive and
`scratchpad/inkling2mini/dry/queue3.status` (main checkout) ends with
`queue exit`. Do `machine-setup` meanwhile; then end the turn and let
the wake paths return until the gate opens.

## ISTA KV pin (coordinator rule, 2026-12-03)

From queue 3's SMOKE lines in `queue3.status`
(`ista-q8-c131k-smoke`, `ista-f16-c98304`, `ista-f16-c65536`):

1. The f16 arm is `ista-f16-c98304` if it loaded with every speed cell,
   else `ista-f16-c65536`.
2. If the f16 arm passes more smoke problems than q8_0: `ista_kv = f16`,
   `ista_c` = that arm's `-c`, `ista_window` = its deepest clean cell
   rounded down to 4096.
3. If q8_0 passes more: keep the q8_0 values below.
4. On a tie: f16 (owner: f16 can hold quality q8_0 loses), as in 2.
5. If no f16 arm loaded: q8_0.

Record the pick with the SMOKE lines here, then start `ista-tool-smoke`.

## Derived values

Format `NAME = value (source)`. The coordinator fills the planning
values from `results/sweeps/README.md` before the run.

- `ista_kv = f16` (KV pin, queue 3, 2026-12-03: f16 and q8_0 tied at 4/4, f16 wins the tie); no `-ot`, default `-ub`
- `ista_spec = none` (sweeps: DSpark n2/n3 no gain at 4K-32K, slower at 64K, +1.4 GB VRAM; ngram-mod within 2% at 4K and 64K, its 32K cell is a corpus-repeat artifact)
- `ista_c = 98304` (KV pin: the f16 arm `ista-f16-c98304`, loaded with every speed cell; q8_0 value was 131072)
- `ista_window = 94208` (KV pin: f16 deepest clean cell 97280 at 44.41 tok/s, rounded down to 4096; the q8_0 value was 126976)
- `uq3_kv = q8_0`, no `-ot`, default `-ub` (sweeps `uq3-q8-c65536-b12909`; 96K OOM)
- `uq3_spec = none` (DSpark did not pay on ISTA)
- `uq3_c = 65536` (sweeps)
- `uq3_window = 61440` (clean 64512 at 47.4 tok/s)

## Run start (agent, 2026-12-03)

- Worktree: `/home/irae/code/choose-a-local-llm-run34`, branch `run34` at `9c7d3e46` (master).
- HOOK: none. The webhook task (`scheduled-task:2d44b19b-…`) was deleted on the coordinator's order (webhook URLs need T3 Connect). The 20-minute heartbeat is the only wake path.
- Heartbeat: `scheduled-task:7c394f9c-829c-49b5-9f43-39ec8005b884`, interval 1200000 ms, bound to this thread.
- Start gate: NOT met as written. Units `inkling-sweeps2` and `inkling-sweeps3` do not exist, and nothing is running. `scratchpad/inkling2mini/dry/queue3.status` does not exist. `queue2.status` ends with `queue exit` at 2026-12-03T01:35:12Z. `queue3.sh` (mtime 22:33 local) has no run record. The coordinator must say whether queue 3 was cancelled, never started, or is held elsewhere.
- Queue 3 never started (the sweep runner missed it). Coordinator launched it at 2026-12-03T01:37:25Z as unit `inkling-sweeps3` (`systemd-run --user --collect --same-dir scratchpad/inkling2mini/dry/queue3.sh`). Status: `scratchpad/inkling2mini/dry/queue3.status`. The router is inactive.
- ISTA KV pin, applied 2026-12-03 at `queue exit` (02:00:29Z), rule 2 and rule 4:
  - `ista-q8-c131k-smoke`: 4/4 passed, 6106 tokens, 116.3 s.
  - `ista-f16-c98304`: loaded, all speed cells (4096, 32768, 65536, 97280); 4/4 passed, 8273 tokens, 148.8 s.
  - `ista-f16-c65536`: 4/4 passed, 8273 tokens, 149.0 s.
  - f16 arm = `ista-f16-c98304` (rule 1). Tie 4/4 against q8_0, so f16 (rule 4).
  - Result: `ista_kv = f16`, `ista_c = 98304`, `ista_window = 94208`.
  - Files: `results/sweeps/` (queue 3 outputs and `queue3.status`).
- GPU at start: RTX 5060 Ti, 975 / 16311 MiB used (1Password GPU processes only).

## machine-setup (agent, 2026-12-03)

- `tools/preflight.sh` exit 1, saved in `results/machine-setup/preflight.txt`:
  - `ok`: gpu-free, little-snitch, reboot, gh-auth, pi-version (1.7.0).
  - `fix login-items`: a macOS check (`tools/mac-services.sh`). Not applicable on this Linux machine; not run.
  - `ask apps`, `ask wired-limit`, `ask memory`: no machine file at `~/.config/choose-a-local-llm/machine.md`, no `iogpu.wired_limit_mb` (macOS). Not applicable; not run.
  - `warn claude-auth`: the Claude login cannot be read. Reported to the coordinator; the run goes on.
- Binary: `~/.local/share/mise/installs/llama-cpp/12909/llama-server`, `version: 1.1.0-dev (build 12909, commit 04586184c)`.
- SHA-256 verified: ISTA `8a3515374c3cd9b65a1677b17e805bb1e32df8e98756e5f0d2fe1837d62aa4cb`, uq3 `e2d03e8c92ac21cff0e3309b95f40dfd27d1825184f0d2bc09db249797273639`. Both match the fixed identity.
- Versions: pi 1.7.0; llama-benchy 0.4.0. gh: logged in as `irae`.
- Memory: 25.4 GiB available of 31.1 GiB. Swap 25.6 of 31.2 GiB free.
- Disk: `/` 231G, 218G used, **12G available (95%)**. Owner decision needed before any model fetch or large cache write.
- Facts: `results/machine-setup/facts.txt`, `sha256.txt`.

## Block log

- `ista-tool-smoke`: PASS, 2026-12-03 02:10Z, commit `5d3b807d`. Window 94208, f16 -c 98304 served.
- `ista-guided`: complete, 2026-12-03 03:04Z, commit `17fb4246`. 209 tool calls, peak context 77307, 0 nudges, loop ok.
- `ista-blind`: complete, 2026-12-03 04:00Z, commit `adb87d6c`. 260 tool calls, peak context 79283, 0 nudges, loop ok.
- `uq3-quality-high` (EvalPlus fast mode, 164 of 164, q8_0 -c 65536, pi `inkling-2-mini-ud-q3kxl`), 2026-12-03 04:16Z to 05:57Z (1 h 46 min active):
  - humaneval base 0.963, humaneval+ 0.927.
  - Forced 12 (HumanEval 31, 32, 39, 47, 63, 76, 99, 116, 134, 137, 145, 160). Empty 4 (HumanEval 1, 77, 132, 154).
  - The four empty samples each ended at the 16384 output cap (`finish_reason: length`), with the task ids above. Recorded as the run's output-limit cases, not rescued.
  - Files moved from the nested path into `results/uq3-quality-high/`.
  - Daily driver reference (results.md): base/plus 0.976/0.933 at 8192 budget.

## Block log (continued)

- `ista-quality-high` (EvalPlus fast mode, 164 of 164, pi `inkling-2-mini-ista-iq3s`, f16 KV). Context: problems 0 to 90 at `-c 98304`, the rest at `-c 32768` (see the context change below). Active 2026-12-03 10:56Z to 12:33Z (1 h 37 min, one stop and restart). `rc=0`.
  - humaneval base 0.970, humaneval+ 0.933.
  - Forced 18. Empty 1 (HumanEval/40, `finish_reason: length` at 16384, the output cap).
  - Files: `results/ista-quality-high/`, logs `ista-quality-high.log` and `ista-quality-high-2.log`.
  - Daily driver reference (results.md): base/plus 0.976/0.933 at 8192 budget, q8_0 -c 65536.

- `ista-quality-high-otherkv` (spare block a; EvalPlus fast mode, 164 of 164, ISTA IQ3_S with q8_0 KV at `-c 32768`, served by alias `inkling-2-mini-ista-iq3s-q8-32k`). Active 2026-12-03 12:37Z to 14:06Z (1 h 29 min). `rc=0`.
  - humaneval base 0.982, humaneval+ 0.945.
  - Forced 14. Empty 1 (HumanEval/91, `finish_reason: length` at 16384, the output cap).
  - Files: `results/ista-quality-high-otherkv/`, log `ista-quality-high-otherkv.log`, serve `logs/serve-otherkv.log`.
  - Compare: the f16 KV row (`ista-quality-high`) scored base 0.970 and plus 0.933 with the context split; this row is q8_0 at 32K throughout. Different KV type and context, so the difference is not a KV-type result by itself.

- `uq3-f16-smoke` (spare block b): BLOCKED, does not fit. uq3 with f16 KV loads only at `-c 24576` on this card, and then uses 15815 MiB (about 0.5 GB free). The fit rule needs 1024 MiB free at peak. Steps: `-c 49152` OOM (1536 MiB alloc), `-c 40960` OOM (240 MiB), `-c 32768` OOM (252 MiB compute buffer), `-c 24576` loads but fails the free-VRAM rule. Speed reads and the EvalPlus smoke are skipped. Logs: `logs/serve-uq3f16*.log`. Preset section `[inkling-2-mini-ud-q3kxl-f16-48k]` (its name is kept from the first try; its ctx is 24576 at the last attempt).

- `ista-f16-dspark3` (spare block c): BLOCKED, does not load at the pinned context. ISTA f16 at `-c 98304` with the dspark drafter (`dspark-Inkling-2-Mini-Q8_0.gguf`, `-ngld 99`, `draft-dspark`, `--spec-draft-n-max 3`) fails with cudaMalloc out of memory (374 MiB buffer). The order gives no step-down for this block, so none was tried. Reads 4096, 32768 and 64512 need the pinned context. Log: `logs/serve-dspark3.log`. Preset section `[inkling-2-mini-ista-iq3s-dspark3]`. Needs a decision from the coordinator.
- All run34 serve units are stopped. The GPU shows 1608 MiB used (desktop only).
- `ista-f16-dspark3` at `-c 65536` (coordinator order): also OOM, 787.86 MiB allocation (log `logs/serve-dspark3-64k.log`). Per the coordinator's rule: recorded, skipped. No speed reads.

## Context change for EvalPlus (coordinator order, owner desktop VRAM, 2026-12-03)

- `ista-quality-high` ran its first problems at `-c 98304` (f16 KV, the pin). 91 samples were on disk at the stop (HumanEval/0 to /90, no duplicates). Stopped at about 2026-12-03 12:00Z.
- The rest runs at `-c 32768`, same f16 KV, same preset except `ctx-size`. Reason: owner needs desktop VRAM. EvalPlus needs under 17K context (prompt plus the 16384 output cap).
- The coordinator states that greedy output does not depend on `-c` at these lengths. I have not verified that.
- Restarted serve: `n_ctx_slot = 32768`, f16/f16 KV, flash-attn on. VRAM after warm-up: 12606 MiB used on the card (98K load was 14870 MiB).
- EvalPlus resumed from the samples file (run-humaneval.sh, relative RESULTS_BASE). Its log is `ista-quality-high-2.log`.
- Use `-c 32768` for every later EvalPlus or smoke block. Agent rows keep their pinned context.
- Logging mistake: the restart wrote to `results/logs/serve.log` with `>`, and that overwrote the first serve log. That log held the resolved arguments of the 98K server. The 98K arguments were checked in the first serve (f16, flash-attn on, fit off, ngl 999), but that log is gone. Later serves write to a separate log per start.

## Handover (close, 2026-12-03)

Closed by the coordinator's order. Heartbeat disabled (`scheduled-task:7c394f9c-…`). All `run34-*` units stopped. Official router restored (`tools/llama-router.sh start`, preset `7f1b1fda762fca7a`, nothing loaded). Evidence archived with `tools/archive-evidence.sh results run34` to `~/.local/share/choose-a-local-llm/evidence/run34/` (14 files).

### Rows (all unscored, the scoring agent does that)

| block | result | commit |
|---|---|---|
| `ista-tool-smoke` | PASS, window 94208, f16 c98304 | 5d3b807d |
| `ista-guided` | complete, 209 calls, peak 77307 | 17fb4246 |
| `ista-blind` | complete, 260 calls, peak 79283 | adb87d6c |
| `uq3-quality-high` | base 0.963, plus 0.927, forced 12, empty 4 (output cap), q8_0 c65536 | 967c475b |
| `uq3-tool-smoke` | PASS, window 61440 | 3bb88904, c1d679c2 |
| `uq3-guided` | complete, 639 calls, peak 57953 | f954b38b |
| `uq3-blind` | complete, 260 calls, peak 45708 | cac251c1 |
| `ista-quality-high` | base 0.970, plus 0.933, forced 18, empty 1 (output cap); context 98K for problems 0 to 90, 32K for the rest | 124613ae |
| `ista-quality-high-otherkv` (spare a) | base 0.982, plus 0.945, forced 14, empty 1; q8_0 at 32K | 78f55927 |
| `uq3-f16-smoke` (spare b) | BLOCKED: no f16 context fits with 1024 MiB free (24576 loads, 15.8 GB used) | 8508cd7f |
| `ista-f16-dspark3` (spare c) | SKIPPED: OOM at 98304 and at 65536 with the drafter | 8508cd7f |
| `retry-sweep` | nothing to retry; neither blocked block waited on a human | — |

Daily driver reference (results.md): base/plus 0.976/0.933, guided 85, blind 91.

### Deviations and mistakes, for the coordinator

- `uq3-quality-high` wrote to a nested path because I passed an absolute `RESULTS_BASE`. Moved. Later runs used a relative one.
- `serve.log` was overwritten at the 32K restart of the ISTA server. Its 98K resolved arguments were checked at the time, not kept.
- The ISTA EvalPlus row mixes 98K and 32K (owner VRAM order).
- The ISTA dspark run and the uq3 f16 run were blocked by VRAM, not by a model fault.
- `uq3-guided` events log (84.6 MB) is off the index. Pushed history still has it.
- The smoke fixtures under `*-tool-smoke/fixture/` contain git repos. The `ista` one was in history as a gitlink and is removed in `45ab0215`. The `uq3` one was removed in `c1d679c2`. Its `fixture/` directory is still untracked on disk.
- `benchmarks/run-watch-mem.log` is a stray file in the worktree from the run watcher (relative `mem_log`). Not committed.
- The `uq3-quality-high` watcher reported silence on the empty file at its nested path. Noise.
- The ISTA dspark run needed the pinned context at 98304 and then 65536. Neither fit with the drafter. That is a real result, not a fault.
- Stop-and-sync (owner decisions): the run branch `run34` has not merged to `master`, and the events file is not removed from history. Both are for the coordinator at merge.

## Reopened: ISTA q8_0 blocks (coordinator order, 2026-12-03)

Reason: ISTA q8_0 KV scored higher on EvalPlus (base 0.982, plus 0.945, `ista-quality-high-otherkv`). Its agent rows run too. The GPU must not idle.

- Heartbeat re-enabled (`scheduled-task:7c394f9c-…`). Official router stopped (`tools/llama-router.sh stop`). Restore at the next close.
- Serve: preset section `[inkling-2-mini-ista-iq3s]` changed to `cache-type-k/v = q8_0`, `ctx-size = 131072`. The name stays the pi id, so the Mendel rows match. Unit `run34-serve-q8`, log `logs/serve-ista-q8-c131k.log`. Loads at `n_ctx_slot = 131072`. VRAM 15246 MiB used on the card (1065 MiB free, passes the 1024 MiB rule).
- Sweeps reference for this context: `ista-iq3s-q8-c131k`, clean 130048 at 44.95 tok/s. Window 126976.
- New blocks, in order: `ista-q8-tool-smoke` (SMOKE_MENDEL_CONTEXT_WINDOW=126976, same site id), `ista-q8-guided` and `ista-q8-blind` (window 126976).
- Events logs over 50 MB stay out of the index from the start.

## Handover, second close (2026-12-03)

Reopened by the coordinator's order for the ISTA q8 blocks. Closed again the same way: heartbeat disabled (`scheduled-task:7c394f9c-…`), `run34-*` units stopped, official router restored (`tools/llama-router.sh start`, preset `7f1b1fda762fca7a`, nothing loaded), evidence archived with `tools/archive-evidence.sh results run34` (17 files). GPU shows 873 MiB used (desktop only).

| block | result | commit |
|---|---|---|
| `ista-q8-tool-smoke` | PASS, window 126976, q8_0 c131072 | 2a5f33cc |
| `ista-q8-guided` | complete, 214 calls, peak 110829, 2 compactions, loop ok (worst 0.50) | e800fc97 |
| `ista-q8-blind` | complete, 238 calls, peak 110519, 1 compaction, loop ok (worst 0.45) | 5bd81399 |

Run id: `inkling-2-mini-ista-iq3s-q8` (pi id of the q8 alias). Site id: `inkling-2-mini-ista-iq3s`, so the row is the f16 site row. Window 126976.

## GPU processes outside the run (ISTA q8 rows, 2026-12-03)

- `ista-q8-guided`: at the check during the row, a non-run process was on the GPU: Brave, 574 MiB. About 1035 MiB free.
- `ista-q8-blind`: the GPU processes at its start are in `results/ista-q8-blind-gpu-start.txt`.

## Evidence note (coordinator, 2026-12-03)

- Any `*-events.jsonl` over 50 MB is not committed. It stays on disk, and it is removed from the index with `git rm --cached`. It is copied with `tools/archive-evidence.sh` at close.
- Pushed history is not rewritten. The coordinator handles that at merge.
- Removed from the index so far: `uq3-guided/inkling-2-mini-ud-q3kxl-high-guided-events.jsonl` (84.6 MB). Its session log (`session.jsonl`) remains committed.
- Rule applies to `uq3-blind` at its close.

## Spare blocks (owner order, 2026-12-03)

Taken only when the Order list is done or blocked, one at a time, each as a systemd unit. The GPU never idles. Never stop a running agent row for them.

- `ista-quality-high-otherkv`: full EvalPlus on the ISTA KV type the pin did NOT pick, which is `q8_0`, at its queue 3 context `-c 131072`, `ista_window` not applicable, same fast-mode settings as `ista-quality-high`.
- `uq3-f16-smoke`: serve uq3 with f16 KV at `-c 49152` (step down by 8192 on OOM), read depths 4096 and 32768, run the EvalPlus smoke.
- `ista-f16-dspark3`: ISTA f16 at `ista_c` (98304), `-md <ISTA dspark-Inkling-2-Mini-Q8_0.gguf in the HF cache> -ngld 99 --spec-type draft-dspark --spec-draft-n-max 3`, read depths 4096, 32768 and 64512.
- `retry-sweep`: after the spare blocks.

## Deviations

- 2026-12-03, `uq3-quality-high`: I passed an absolute `RESULTS_BASE`. `run-humaneval.sh` prepends the repo root, so the raw outputs and `finish.jsonl` went to `./home/irae/code/choose-a-local-llm-run34/hardware/arrietty/benchmarks/bench34/results/uq3-quality-high/`. The run continues (no change to the row). After it ends, the files are moved into `results/uq3-quality-high/` and the nested `home/` directory is removed. Next EvalPlus runs use a relative `RESULTS_BASE`. The watcher `run34-watch-uq3q` watches the empty file in the right place, so its silence alarm is noise.
