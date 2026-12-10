# Run 46 state

## Coordinator notes (2026-12-10)

- **Approval:** the owner approved this run on 2026-12-10. The owner's
  Dec 10 condition was that ISTA beat every Qwen4 row on quality alone.
  Basalt at `high` (95.35) and ISTA int8 at `xhigh` (95.15) are within
  noise, and the owner ruled it a tie. ISTA gets the speed work for its
  depth, its lower power use, and the host RAM it leaves free for coding
  agents on the same machine.
- **Sandbox:** Mendel runs in the standard sandbox. The sandbox was reset
  and checked clean at the close of the
  `qwen4-basalt-nvfp4-df2-s6` Mendel run (Run 47). The coordinator sends
  the private reset command before the first Mendel block.
- **Engines:** Strata as installed (control 0.2.29, engine 0.1.77 on
  2026-12-10). Host Pi 1.8.0; sandbox Pi is the newest from npm.

## Runner record

### Start (2026-12-10, runner)

- Branch `run46`, worktree `run46-5193921ab64426b6`. Heartbeat: 20 min, bound to this thread (scheduled task `f8a3a6b7`).
- Host: Linux, RTX 5060 Ti 16 GB (15909 MiB free, 0% util, no GPU process, port 8888 free).
- Starting numbers (`free -m`): MemAvailable 24120 MiB, swap used 3158 of 8191 MiB (zram). Judge swap by its growth.
- `tools/preflight.sh` macOS checks (login items, wired limit, Little Snitch, LM Studio, Docker, reboot): not applicable on this host. No machine file created, no sysctl touched. `--disk-only` on the run paths: all ok.
- Engines: Strata control 0.1.77 (install path `releases/0.1.77`), engine `0.1.77/engine/strata` (Strata 0.2.29). Host Pi 1.8.0. Not installed, upgraded or built.
- Guard v6: `observe-pressure-v6.py`, SHA-256 `e663927b…c19a` verified, copy at `runs/run46/tools/`.
- Scratch: `$HOME/.cache/choose-a-local-llm/runs/run46/` (driver `tools/driver.py`, output under `output/drafter-scout/`, TSV `results/drafter-scout.tsv`).
- Base config: `runs/run44/tools/ista/config.json` (Run 44 `ista-int8` gaps config): ISTA trunk `qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`, pack `qwen4-35b-a3b-gsq-rco-iq3xxs`, `--expert-cache 2725`, `--kv int8`, allocation 262144, `STRATA_ROUTE_TAIL_SKIP=0` set in the config env and checked in each engine child.
- Prompts: the Run 44 ISTA gap cells `ista-int8/cells/32k/request.json` (30,672 tokens) and `cells/128k/request.json` (128,972 tokens). These use the ISTA model id. The `requests/` files carry the UD model id, so they are not the ones Run 44 measured with.
- No-drafter baseline (Run 44, not re-run): 32K 93.3, 128K 94.7 tok/s.

### Finding: the ISTA GGUF carries the MTP layer

- Shard 1 of `GSQ-RCO-IQ3_XXS` has `qwen4exp.nextn_predict_layers 1` and `blk.40.nextn.*` (eh_proj, enorm, hnorm, hc_head_*), with block 40 holding Q4_K experts (`ffn_*_exps`, type 12).
- The Strata tool text (`gsq_mtp_patch.py`, `mtp_fetch.py`) says that GSQ-RCO ships no MTP head. That text predates the 2026-12-07 `blk.40` replacement. It does not match this file.
- `docs/QWEN4_35B.md` is not on this host, so the MTP prep follows `tools/qwen4_mtp_rt.py` (`--gguf` shard 1, `--experts native`). The UD runtime used Q8_0 experts. The ISTA source is Q4_K, so `native` keeps the source bytes. Fallback if the engine rejects it: `--experts q8_0`. Both choices are recorded in the config note.
- MTP prep waits until the DFlash2 sweep ends. It reads `/mnt/models`, and the model volume stays clear during measurements.

### drafter-scout: closed, winner DFlash2 width 4

Full table and numbers: `results.md`. Raw TSV: `$RUN_DIR/results/drafter-scout.tsv`.

- DFlash2 sweep: width 4 (128K 152.0 run 1), width 5 (128K 151.1 run 1), width 5 not faster, stop.
- Top two within 3%: repeats (128K only, `POINTS=128k`). Width 4 run 2 115.8, width 5 run 2 110.5. Means: width 4 133.9, width 5 130.8. Decided on the mean: **width 4**.
- MTP sweep (ISTA MTP runtime from `blk.40.nextn.*`): width 3 128K 114.2, width 4 120.2, width 5 117.1 (stop). Not in the top two, so no repeats.
- Chosen config (fixed for the run): `qwen4-ista-iq3xxs-strata-int8` + DFlash2 width 4: `--draft dflash2 --draft-model ~/.local/share/strata/dflash2/qwen4-35b-a3b-dflash2.q4_0-selq4.pack --draft-tap block-input --draft-fallback none --mtp-draft-vocab draft_vocab.bin --spec 4 --draft-cap 4 --draft-conf 0.35`, `drafting: manual`, `--suffix-draft 0 --lookup-max-t 0`, `STRATA_ROUTE_TAIL_SKIP=0` checked in the engine child.
- Variance flag: width 4 128K 152.0 and 115.8. Expert-cache hit 0.91 and 0.85, PCIe share 0.059 and 0.112. Swap growth 0 in all probes. Cause not found.

### Deviations and incidents (block 1)

1. **Collision, my error.** I launched two repeat drivers in one command. The K=5 repeat started a second server while the K=4 repeat was starting. Both stopped within about 1 minute. Their partial folders (`df-k4-r2`, `df-k5-r2`) were removed. No rows from the collision are in the TSV. Both repeats were then rerun serially.
2. **Gate pause shortened.** After the collision, the memory gate waited on full PSI 9.7 (teardown spike). PSI fell to 0. I restarted the repeat chain early, before the 10-minute backoff, with no GPU work pending.
3. **MTP did not load from profile keys alone.** Keys `drafting`, `qwen4_mtp`, `qwen4_mtp_mode`, `qwen4_mtp_spec` were ignored for this build (metrics `drafting: off`). Two failed attempts (no rows). Fix: explicit `--spec K --mtp <runtime dir>` in the arm args, plus the profile keys. Gate `mtp_max == 0` as in Run 39.
4. **Native IQ pack needs `--spec T`, T >= 2.** The first MTP attempt without it refused to start.
5. **Driver plan check.** The MTP `--plan` output does not show the `--mtp` argument, so the plan check uses the plan notes and the runtime metrics.
6. **Strata note conflict.** `gsq_mtp_patch.py` and `mtp_fetch.py` say GSQ-RCO ships no MTP head. This file has `blk.40.nextn.*` (`nextn_predict_layers 1`). Recorded here; the file was used as is.
7. **MTP runtime expert format.** `--experts native` keeps the source Q4_K blocks. The UD runtime used Q8_0. Not compared; the MTP sweep is the only use.
8. **Engine note.** The engine prints "DFlash2 is for Qwen3.8-Flash-Next only" on MTP start. DFlash2 ran on Qwen4 with `engine.drafting` active; the note is not treated as a fault.
9. **Repeat scope.** Extra probes were 128K only (`POINTS=128k`), so no 32K cell was measured twice.
10. **Push.** The runbook says never push. Block 1 commit is on local branch `run46` only. Not pushed.

`start-spec-lines.txt` and `child-env.txt` are in each arm folder under `output/drafter-scout/`.

### Block 2: ceiling, closed

Limit **663,552 allocated** (input 659,396 at the limit; decode 104.8 tok/s; free VRAM 315 MiB; swap growth 0). Bracket: **671,744 fails** on free VRAM (219 MiB under the 300 MiB floor), with recall 1/3 and clean speed. Rows: `results/ceiling.tsv`. Log: `logs/ceiling.unit.log`. Full table: `results.md`.

Deviation: none. Ceiling probes used the runbook's allocation minus 4,096 prompt. Recall used one trial per rung, and two more only on failure (not needed on either rung).

### Block 3: curve, closed

14 depths clean, from 4K to 640K, plus the limit point 663,552 (the ceiling probe, not re-measured). Table in `results.md`. Rows: `results/curve.tsv`. Per-probe JSON: `output/curve/a663552/`.

Deviation: none. Decode spread across the curve (104.8 to 153.5 tok/s) is the same spread as the width-4 repeats; cause open.

### Block 4: evalplus-xhigh, closed

base 0.951, plus 0.890, 164/164, 0 empty, 0 forced (budget rule). Gate passed (base above 0.800). Table in `results.md`.

Deviations:
1. `run-watch.sh` was started on a doubled path (`output/<block>/<block>/codegen.log`), so its silence probe checked a missing file. It answered its probe and the run was not affected. Fixed for later blocks (`RUNWATCH_OUTPUT` now points at the real `codegen.log`).
2. `thinking-budget.py count` reported 69 forced because the placeholder message matched. Not used; forced counts come from reasoning tokens.
3. HumanEval/83 ended on the length cap with 1,475 completion tokens and 426 reasoning tokens. Logged, not forced.
4. Coordinator note (FYI): the site row for this config now has Pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, contextWindow 655,360. The Mendel blocks use that id. The contextWindow equals floor(659,396 / 4,096) x 4,096.

### Block 5: evalplus-high, closed

base 0.963, plus 0.902, 164/164, 0 empty, 4 forced (reasoning at or over the 8,192 budget; max 8,209). Gate passed. Table in `results.md`.

Deviation: the high chain's watcher used the same doubled-path fix as xhigh (`RUNWATCH_OUTPUT` at the real `codegen.log`).

### Block 6: mendel-blind-xhigh, closed

Attempt complete (end reason `complete`), 39 min, 255 tool calls (10 failed), peak context 219,055, one model nudge, loop verdict ok (worst 0.35). Branch `…-xhigh-blind-v1.2-issue-13` at `ac1ee50f`. Table and evidence in `results.md`.

Close steps, in order: host verification (meta, worker, bundle, branch, session line count and checksum), archive (`archive-evidence.sh`, 9 files, 284 KB, plus the bundle), reset (coordinator command), host key refresh, strict SSH and clean home. Not scored here.

Deviations:
1. The worker removed the sandbox work directory after collection. No separate sandbox Git metadata or TAP reports were left. The bundle is the Git record.
2. Raw events (132,636 lines) were not archived (the allow-list drops them). They stay on the host.
3. The first attempt failed at health (`/health` and `/metrics` need the key). Fixed, relaunched; GPU idle about 4 minutes.
4. Worker meta: contextWindow 655,360 unverified by the server.

### Block 7: mendel-blind-high, running

Chain `tools/mendel_chain.py … high`, same setup as xhigh, own key file in `output/mendel-blind-high/`. Started 17:03. Key checks passed (401 without the key, 200 with, 401 on LAN without), warmup done, worker started.

### Block 7: mendel-blind-high, closed

Attempt complete (end reason `complete`), 26 min, 207 tool calls (6 failed), peak context 104,829, 0 nudges, loop verdict ok (worst 0.47). Branch `…-high-blind-v1.2-issue-13` at `114516e7`. Archived (10 files, 168 KB), sandbox reset and clean. Not scored here.

### Run 46 close

- Units: no Run 46 unit active. GPU 2 MiB used, port 8888 free.
- API key files deleted (`output/mendel-blind-xhigh/api-key`, `output/mendel-blind-high/api-key`).
- Sandbox: reset, host key refreshed, strict SSH passes, home holds only dotfiles.
- Heartbeat: disabled at close (below).
- Open note: decode spread (cache-hit and PCIe share) between repeats and across the curve, cause not found.
- Coordinator note recorded: Pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, contextWindow 655,360, used for both Mendel blocks.
