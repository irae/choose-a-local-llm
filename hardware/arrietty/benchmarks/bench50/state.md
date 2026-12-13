# Run 50 state

## Coordinator notes (2026-12-12)

- **Approval:** the owner approved this run on 2026-12-11: after Run 49
  reached three agent coding attempts per config and effort, retry
  EvalPlus once at `high` and once at `xhigh` on the same four configs, as
  a new run with a new runner.
- **Run 49 closed** at 02:40 -03 on 2026-12-12; GPU and port 8888 free,
  sandbox reset (not used by this run).
- **Lesson carried over:** a test suite or a second heavy process on this
  host can make systemd-oomd kill a Strata server holding ~23 GB.

## Runner record

## Runner record (runner started 2026-12-12, about 03:00 -03)

- **Start.** Read AGENT.md, checklist, status lines, common rules, server lore, evidence retention, Quality. Branch `run50` verified. Heartbeat armed (20 min, bound to this thread). Event webhook armed (bound to this thread). Its URL is in `$RUN_DIR/wake-url` (mode 600), never in git.
- **Preflight (Linux, no machine file).** macOS checks: not applicable, no sysctl touched. MemAvailable 23097 MiB, swap 3755 of 8191 MiB used, GPU 2 of 16311 MiB, port 8888 free. `tools/preflight.sh --disk-only` on the run50 path: all `ok`.
- **Versions.** Basalt 0.7.2 (`bin/basalt`). Strata 0.1.77 (engine and control). llama-server build 13007, commit 8f50b1db9. EvalPlus from `~/.local/bin`. Guard v6 SHA-256 matches `e663927b…c19a`.
- **Decision 1: serving.** Each config serves the Run 49 files and flags, with `--host 127.0.0.1 --port 8888` and no API key. Run 49 bound `0.0.0.0` with a key file; that is removed. Only one flag is added: `--reasoning-budget 8192` on llama-server, as the runbook says.
- **Decision 2: Basalt alias.** Run 49 Basalt answered as `Qwen4-35B-A3B`. Run 50 passes `--alias qwen4-35b-a3b-basalt-nvfp4-df2`, the runbook alias (Run 45 used the same flag).
- **Decision 3: Strata effort.** `config.json` of Run 49 carries `"effort": "xhigh"`. Its engine log says a request effort sets the level. The chain checks the `thinking level:` line of each new request against the block effort. A mismatch stops that block.
- **Decision 4: chain.** `run50-master` runs the eight blocks in the runbook order, one server at a time. Each block has its own units: `run50-guard-<block>`, `run50-watch-<block>`, `run50-evalplus-<block>`, `run50-wake-<block>`. The server is `run50-srv-<config>`.
- **Host incident 1 (basalt-xhigh start).** Swap rose from 3755 to 4622 MiB (+867 MiB) while the Basalt server loaded. MemAvailable fell from 23 GB to about 4.2 GB and then stayed flat for two minutes. Speed numbers are not measured in this run. The score is judged on whether the swap grows during the block.
- **Open check (basalt).** Basalt writes no `effort` line to its server log. The effort evidence is the warmup usage in `warmup-result.json` only. Check at close.

### basalt-xhigh — running

`qwen4-35b-a3b-basalt-nvfp4-df2`, Basalt 0.7.2, `Qwen4-35B-A3B-NVFP4.basalt` at revision `4fb875b2`, `--max-context 483328 --kv int8 --ple-io direct --expert-cache auto --drafter dflash2 --spec 6 --max-running 1`. Fast mode: temperature 0, budget 8192, cap 16384, effort `xhigh`. Started 03:01 -03.

Warmup: `finish stop`, prompt 26 tokens, completion 35 tokens, reasoning 32 tokens (discarded). Codegen at 32/164 at 03:05.
Files: `output/basalt-xhigh/codegen.log`, `output/basalt-xhigh/server.log`, `output/basalt-xhigh/guard/`.
Deviation: none yet.

### basalt-xhigh — closed 03:14 -03

`qwen4-35b-a3b-basalt-nvfp4-df2`, Basalt 0.7.2, same server as basalt-high. Effort `xhigh`, fast mode.

| metric | value |
|---|--:|
| HumanEval base | 0.939 |
| HumanEval plus | 0.878 |
| empty | 0/164 |
| forced | 3/164 (HumanEval/116, /145, /163; budget message `I have thought about this long enough; time to give my answer.`) |
| earlier xhigh | 0.957/0.890 |

Files: `output/basalt-xhigh/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `server.log`, `guard/`, `run-mem.log`, `watch.log`).
Deviation: none. Host: swap grew 3755 to 4622 MiB during server load, then stayed at 4386 to 4389 MiB through the block. MemAvailable fell to about 2.2 GB at one sample (guard stop is 2048 MiB) and recovered to about 4.1 GB. The guard did not stop.

### basalt-high — closed 03:25 -03

Same server as basalt-xhigh (not restarted). Effort `high`, fast mode.

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.890 |
| empty | 0/164 |
| forced | 1/164 (HumanEval/145, budget message as above) |
| earlier high | 0.957/0.896 |
| active wall | 10.3 min |

Files: `output/basalt-high/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `unit.log`, `guard/`, `run-mem.log`, `watch.log`). The server log is `output/basalt-xhigh/server.log`, shared by both efforts.
Deviation: none. Swap stayed flat at 4351 to 4389 MiB. MemAvailable stayed between about 1.4 and 4.1 GB; the guard did not stop.
Basalt has no effort line in its log. Effort evidence is the warmup usage only. Open for the coordinator to read.

### ista-df2-xhigh — closed 03:46 -03

`qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, Strata 0.1.77, ISTA trunk and pack, DFlash2 width 4, `--kv int8 --max-context 663552 --expert-cache 2725 --prefill 2048`, `STRATA_ROUTE_TAIL_SKIP=0` and `STRATA_ADAPT_FETCH=0`. Fast mode, effort `xhigh`. Server started 03:24:51, ready 03:25:11.

| metric | value |
|---|--:|
| HumanEval base | 0.963 |
| HumanEval plus | 0.896 |
| empty | 0/164 |
| forced | 3/164 (HumanEval/92, /116, /145) |
| earlier xhigh | 0.951/0.890 |
| codegen wall | 19.9 min |

Files: `output/ista-df2-xhigh/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `engine.log`, `server.log`, `env-check.txt`, `guard/`, `run-mem.log`, `watch.log`).
Env: both engine child processes show `STRATA_ROUTE_TAIL_SKIP=0` (`env-check.txt`).
Effort: the Strata log shows the budget (`budget 8192 (max 16384)`) but no `thinking level` line. Run 49 ISTA logs have none either. Open for the coordinator.
Expert reads: the engine log says `expert arena read through the file cache` at generate start. Run 49 ISTA logs carry the same line. No counter for expert file reads was found in the log. Open for the coordinator.
Swap flat at 4074 to 4117 MiB. Guard did not stop.
Deviation: none in the run.

### ista-df2-high — closed 04:03 -03

Same server as ista-df2-xhigh (not restarted). Effort `high`, fast mode. Engine log is in `output/ista-df2-xhigh/engine.log`.

| metric | value |
|---|--:|
| HumanEval base | 0.957 |
| HumanEval plus | 0.915 |
| empty | 0/164 |
| forced | 2/164 (HumanEval/36, /116) |
| earlier high | 0.963/0.902 |
| codegen wall | 16.4 min |

Files: `output/ista-df2-high/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `unit.log`, `guard/`, `run-mem.log`, `watch.log`).
Env: `env-check.txt` from the warmup shows `STRATA_ROUTE_TAIL_SKIP=0` in both engine children.
Open, as xhigh: no `thinking level` line in the Strata log.
Deviation: none. Swap 3838 to 4353 MiB, flat. The guard did not stop.
Server stop at 04:02:57: GPU and port 8888 free.

### q4xl-mtp5-xhigh — closed 04:29 -03

`qwen4-35b-a3b-ud-q4xl-strata-mtp5`, Strata 0.1.77, UD-Q4_K_XL trunk and pack, MTP K5, `--kv int8 --max-context 196608 --expert-cache 3391 --prefill 2048 --resident-experts`, `STRATA_ROUTE_TAIL_SKIP=0`. Server ready 04:03:32, after an expert load of about one to two minutes. Fast mode, effort `xhigh`.

| metric | value |
|---|--:|
| HumanEval base | 0.982 |
| HumanEval plus | 0.921 |
| empty | 0/164 |
| forced | 1/164 (HumanEval/145) |
| earlier xhigh | 0.970/0.909 |
| codegen wall | 24.9 min |

Files: `output/q4xl-mtp5-xhigh/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `engine.log`, `server.log`, `env-check.txt`, `guard/`, `run-mem.log`, `watch.log`).
Env: the engine process carries `STRATA_ROUTE_TAIL_SKIP=0`. The control process does too. A third line in the env check was a short-lived `pgrep` child, not an engine.
Effort: no `thinking level` line after the warmup. Open, as the other Strata blocks.
Host: the server holds about 23 GB of host RAM. Swap flat at 3823 to 3979 MiB. MemFree fell to about 0.4 GB at one sample (the guard stops on MemAvailable below 2 GB, not MemFree). MemAvailable stayed at about 5.7 GB or more. The guard did not stop. Recorded as a note, not an incident.
Deviation: none in the run.

### q4xl-mtp5-high — closed 04:55 -03

Same server as q4xl-mtp5-xhigh (not restarted). Effort `high`, fast mode. Engine log is in `output/q4xl-mtp5-xhigh/engine.log`.

| metric | value |
|---|--:|
| HumanEval base | 0.963 |
| HumanEval plus | 0.902 |
| empty | 0/164 |
| forced | 3/164 (HumanEval/36, /39, /127) |
| earlier high | 0.982/0.921 |
| codegen wall | 26.2 min |

Files: `output/q4xl-mtp5-high/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `unit.log`, `guard/`, `run-mem.log`, `watch.log`).
Open, as xhigh: no `thinking level` line in the Strata log.
Deviation: none. Swap flat at 3819 to 3965 MiB. Server stop at 04:55:37: GPU and port 8888 free.

### llama-iq3s-xhigh — closed 05:36 -03

`qwen4-35b-a3b-ud-iq3s-q8`, llama-server build 13007 (`system_fingerprint b13007-8f50b1db9`), UD-IQ3_S, `-c 262144`, `--cpu-moe --moe-cache-mib 8192`, q8_0 KV, `--reasoning-budget 8192` (in the loaded args). Fast mode, effort `xhigh`. Server ready 04:55:52.

| metric | value |
|---|--:|
| HumanEval base | 0.957 |
| HumanEval plus | 0.896 |
| empty | 0/164 |
| forced | 0/164 |
| earlier xhigh | none (site row has no xhigh score) |
| codegen wall | 39.2 min |

Files: `output/llama-iq3s-xhigh/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `unit.log`, `server.log`, `warmup-result.json`, `guard/`, `run-mem.log`, `watch.log`).
Effort: the warmup response carries `reasoning_content`, so thinking is on. No effort line in the llama log. Open, as the other engines.
Forced 0: no answer reached the budget message. Watch the high block too.
**Deviation (swap):** system swap was 3820 MiB at the start and 3921 MiB at 60 min into the block (guard sample). It rose to 4953 MiB in the last ten minutes (`pswpout` +0.9 GB). MemAvailable stayed at 16 to 22 GB. The guard did not stop. Speed numbers are not taken from this block. The EvalPlus score is kept, with this deviation recorded.

### llama-iq3s-high — closed 06:14 -03

Same server as llama-iq3s-xhigh (not restarted). Effort `high`, fast mode.

| metric | value |
|---|--:|
| HumanEval base | 0.970 |
| HumanEval plus | 0.909 |
| empty | 0/164 |
| forced | 0/164 |
| output cap | 1 completion at 16384 tokens (HumanEval/123), full code in content, not forced, not empty |
| earlier high | 0.970/0.909 (same) |
| codegen wall | 37.4 min |

Files: `output/llama-iq3s-high/` (`codegen.log`, `evaluate.log`, `finish.jsonl`, `unit.log`, `guard/`, `run-mem.log`, `watch.log`). Server log is in `output/llama-iq3s-xhigh/server.log`.
Swap: 4821 MiB at 05:37, 5165 MiB at 05:57, 4995 MiB at close. Flat, with a slow rise. Not a judged deviation on this block beyond the note in the xhigh entry. MemAvailable stayed at about 16 GB. The guard did not stop.
Server stop at 06:13:57: GPU 2 MiB, port 8888 free.

## Run close (06:14 -03)

- **Blocks:** all eight closed in the runbook order. Each has a row in `results.md` and a close entry above.
- **retry-sweep:** no items needed the coordinator or the owner. No block was retried. No retry-sweep run.
- **Units:** every `run50-*` unit is inactive. Nothing left running. GPU and port 8888 free.
- **Open items for the coordinator:** (1) no `thinking level` / `effort` line appears in any Basalt, Strata or llama server log, so effort is confirmed only from the request and the warmup usage. (2) Strata logs `expert arena read through the file cache` at generate start, as Run 49 did; no expert-read counter was found. (3) Swap deviation on llama-iq3s-xhigh, about 1 GB in its last ten minutes.
- **Evidence:** `$RUN_DIR/output/<block>/`; `results.md` holds the table.

## Round 2: deterministic configs

- **Start (2026-12-12, about 15:40 -03).** Round 1 stays as written above. Round 2 reads the runbook section "Round 2: deterministic configs". Heartbeat armed (20 min, bound to this thread). Event webhook armed (bound to this thread). Its URL is in `$RUN_DIR/wake-url` (mode 600), never in git.
- **Preflight.** GPU 2 MiB of 16311 MiB, port 8888 free, MemAvailable about 24 GB, no `run50-*` unit active. Guard v6 SHA-256 matches `e663927b…c19a`.
- **Decision 1: deterministic switches.** Research proof: `hardware/arrietty/research/run2/results.md` on branch `research2`. ISTA and q4xl repeat with `STRATA_DETERMINISTIC=1`. Basalt is out of this round. llama.cpp repeats without any new flag, so arm D (`--no-cache-prompt`) is not used.
- **Decision 2: profile log path.** The round 1 Strata profiles point their `log` at round 1 folders. The round 2 serve script rewrites the path to each block folder, so round 1 engine logs are not touched. Profile content otherwise unchanged (same as the research profiles).
- **Decision 3: fresh server per block.** Each block stops the server, confirms the GPU and port 8888 are free, starts it, and sends the same warmup (`Say OK.`, effort of the block).
- **Decision 4: guard before the first request.** Round 2 starts guard v6 before the warmup. Round 1 started it after the warmup.
- **Decision 5: env check.** For ISTA and q4xl, every Strata process with the switches must show `STRATA_DETERMINISTIC=1`, `STRATA_ADAPT_FETCH=0` and `STRATA_ROUTE_TAIL_SKIP=0`, and the engine log must say `deterministic mode ON`. A failed check stops that block and asks the coordinator.
- **Open from round 1, carried:** Strata logs no `thinking level` line, so the effort of each Strata block is evidenced by the request field and the budget line (`budget 8192 (max 16384)`) only. Basalt is not in this round.
- **Chain.** `run50-r2-master` (unit) runs the six blocks in the runbook order. Scratch in `$RUN_DIR/tools/` (`r2-master.sh`, `serve-r2.sh`). Log: `$RUN_DIR/r2-master.log`.
- **Owner change (2026-12-12 15:45 -03, runbook `e17ca8c4`).** llama is out of round 2. Each Strata config and effort runs twice: the `-b` block is the second run on a fresh server with the same settings. Pairs: ista xhigh, ista high, q4xl xhigh, q4xl high. In each pair, the raw samples file is compared byte for byte, then base/plus, then forced and empty.
- **Decision 6: chain change.** The running block `r2-ista-df2-xhigh` is not restarted. Its EvalPlus unit runs on. The old chain `run50-r2-master` is stopped, and `run50-r2-master2` adopts that block, then runs the new list. Old script kept as `tools/r2-master.sh`.
- **Owner change (2026-12-12 15:50 -03).** Round 2 shortened to five blocks: only the ISTA xhigh pair repeats (`r2-ista-df2-xhigh` and `-b`); `r2-ista-df2-high`, `r2-q4xl-mtp5-xhigh` and `r2-q4xl-mtp5-high` run once; the other `-b` blocks are dropped. Chain is `run50-r2-master3`, which adopts the running block without stopping it.
- **Owner rules for the rest of round 2 (2026-12-12 16:00 -03).** No block receipts and no per-step messages to the coordinator; heartbeat, status lines and records only. The coordinator is messaged only on a determinism failure (ISTA xhigh pair differs in raw samples, base/plus, or forced/empty counts) or when all five blocks are done. On a determinism failure the run stops at once: no further block, every Run 50 unit stopped, GPU freed, heartbeat and webhook disabled, `run50` committed and pushed, then one message.
- **Decision 7: chain is `run50-r2-master4` (16:00 -03).** It replaces `run50-r2-master3` with the same list and adds the determinism stop. `tools/pair-compare.sh` writes a `VERDICT` line (identical, DIVERGE or INCOMPLETE); DIVERGE exits 5, and the chain then stops all Run 50 units, frees the GPU and posts one event to the wake URL. The heartbeat and webhook are then disabled by hand.

### r2-ista-df2-xhigh — closed 16:05 -03

`qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, Strata 0.1.77, `STRATA_DETERMINISTIC=1`, `STRATA_ADAPT_FETCH=0`, `STRATA_ROUTE_TAIL_SKIP=0`. Fast mode, effort `xhigh`. Adopted block: the server was started at 15:41 by `r2-master.sh`, not restarted.

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.890 |
| empty | 0/164 |
| forced | 4/164 (HumanEval/32, /76, /103, /145) |
| earlier xhigh | 0.951/0.890 |
| codegen wall | 23.7 min (sum of wall_s) |

Files: `output/r2-ista-df2-xhigh/`. Env check: both engine processes carry the three switches, and the engine log says `deterministic mode ON`. The first request shows `budget 8192 (max 16384)`. Guard v6 did not stop. The warmup reasoning count is 49 tokens (same as the next block's warmup). Effort: no `thinking level` line in the Strata log (open, as round 1). The `ready.json` file is not in the block folder (readiness was checked through `/v1/models`).
Deviation: none. Next: `r2-ista-df2-xhigh-b` (started 16:06), then the pair check.

### r2-ista-df2-xhigh-b — closed 16:30 -03 (pair check: identical)

Same config and settings as `r2-ista-df2-xhigh`, on a fresh server (started 16:05:44 to 16:05:59). Effort `xhigh`, fast mode.

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.890 |
| empty | 0/164 |
| forced | 4/164 (HumanEval/32, /76, /103, /145) |
| codegen wall | 23.7 min (sum of wall_s) |

**Pair check (`r2-ista-df2-xhigh` against `-b`): identical.** Raw samples byte for byte (164 lines, 385712 bytes). Base/plus 0.951/0.890 in both. Forced and empty counts identical (4 and 0, same ids). Evidence: `output/r2-ista-df2-xhigh-b/pair-compare.txt`. The guard did not stop. No determinism failure, so the run continues.
Next: `r2-ista-df2-high` (started 16:30:22).

### r2-ista-df2-high — closed 16:52 -03

`qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, Strata 0.1.77, deterministic switches on. Fast mode, effort `high`, fresh server (started 16:30:22). Run once, as the owner's list.

| metric | value |
|---|--:|
| HumanEval base | 0.945 |
| HumanEval plus | 0.884 |
| empty | 0/164 |
| forced | 2/164 (HumanEval/36, /81) |
| earlier high | 0.963/0.902 |
| codegen wall | 20.9 min (sum of wall_s) |

Env check ok (both engine processes, `deterministic mode ON`). Guard v6 did not stop. Effort: no `thinking level` line in the Strata log (open, as before). Deviation: none.
Next: `r2-q4xl-mtp5-xhigh` (started 16:52:20, env check ok at 16:52:52).

### r2-q4xl-mtp5-xhigh — incident 17:24, requeued

- **What happened.** At 17:23:57 three other-project processes started on this host (`Mendel Daemon`, `Mendel transforms Helper`, `Mendel deps Helper`, about 4 GB RSS, 40 to 55% CPU each). Host MemAvailable fell to 631 MiB at 17:24:34. Guard v6 stopped the q4xl server by SIGTERM (drain, exit 0, `reason: sigterm`). The guard threshold is MemAvailable below 2048 MiB for 10 seconds. No OOM kill; systemd-oomd logged nothing.
- **Samples kept.** The block had 160 of 164 samples (HumanEval/0 to /159), all `finish_reason: stop`, no empty solutions, no error lines. Nothing was written after the stop.
- **Action.** The dead EvalPlus attempt is stopped. The chain `run50-r2-master5` is requeued: it waits until MemAvailable is at least 23552 MiB (the q4xl server needs about 23 GB), re-checks every 10 minutes, then resumes `r2-q4xl-mtp5-xhigh` in the same folder on a fresh server, and then runs `r2-q4xl-mtp5-high`.
- **Owner.** The user killed the competing processes at about 17:27. The block is not restarted from scratch. Its first 160 samples come from the first server and the last 4 from the resumed server, so the block is a resumed block, not a clean fresh-server block. Compare it with that in mind.
- **Log note.** The first line of `r2-master.log` for master5 says "adopts r2-ista-df2-xhigh". That is a leftover label from the script copy. Nothing is adopted.

### r2-q4xl-mtp5-xhigh — closed 17:29 -03 (resumed; single reading)

- **Crash, corrected.** The first server did not crash. At 17:23:57 three other-project processes (`Mendel Daemon`, `Mendel transforms Helper`, `Mendel deps Helper`) started on the host. Host MemAvailable fell to 631 MiB at 17:24:34. Guard v6 stopped the server with SIGTERM (drain, exit 0, `reason: sigterm`). The guard threshold is MemAvailable below 2048 MiB for 10 seconds. Strata printed "stopped unexpectedly" as a result. The watch wrote `SERVER DEAD: strata holds 0 MiB of VRAM` and exited (exit 42). No OOM kill. The user killed the competing processes.
- **Samples before the stop.** HumanEval/0 to /159 (160 samples), all `stop`, no empty solutions, no error lines. Nothing was written after the stop.
- **Resume.** The requeued chain `run50-r2-master5` waited for host memory. The gate was first 23552 MiB and was lowered to 22528 MiB (22 GiB) at 17:27. The first q4xl server peaked at about 20.7 GB (systemd cgroup peak), so 22 GiB leaves room. Then the chain started a fresh server (ready 17:27:37), ran the warmup, passed the env check, and ran EvalPlus in the same folder. EvalPlus resumed from the samples file.
- **Which problems ran on the restarted server.** HumanEval/160, /161, /162, /163 (finish log 17:28 -03). The other 160 came from the first server.
- **History difference.** The restarted server had only the warmup in its history. In a full run, each problem follows all earlier problems on the same server. So the last four answers do not carry the same history as a full run.
- **Status.** This is a single resumed reading. It is not part of the repeat proof. It is not compared with any other block.
- **Result.** Base 0.945, plus 0.896, forced 1 (HumanEval/145), empty 0. Codegen wall 31.4 min (sum of wall_s, both server runs).
- **Next.** `r2-q4xl-mtp5-high` started 17:29:20 on a fresh server. This is the last block.

### r2-q4xl-mtp5-high — closed 19:38 -03 (resumed; single reading)

- **First run.** The block started 17:29:52 on a fresh server. HumanEval/0 to /17 were saved (18 answers). HumanEval/18 was in flight when the block was stopped by the owner's order at about 17:33. No answer was saved for it.
- **Resume.** The owner said go at 19:07. The chain `run50-r2-master7` started a fresh server (ready 19:08:08), passed the warmup and the env check, and ran EvalPlus in the same folder. EvalPlus resumed at HumanEval/18.
- **Which problems ran on which server.** HumanEval/0 to /17 on the first server. HumanEval/18 to /163 on the server started 19:08. Nothing was answered twice (164 unique IDs, no duplicates).
- **Result.** Base 0.957, plus 0.902, forced 2 (HumanEval/84, /127), empty 0. Codegen wall 31.1 min (sum of wall_s, both server runs).
- **Status.** Single resumed reading, not part of the repeat proof.

## Round 2 close (19:38 -03)

- **Blocks.** All five blocks closed: `r2-ista-df2-xhigh`, `r2-ista-df2-xhigh-b`, `r2-ista-df2-high`, `r2-q4xl-mtp5-xhigh`, `r2-q4xl-mtp5-high`. Two of them (block 4 and block 5) were resumed after a stop. Both are recorded above.
- **Repeat proof.** The ISTA xhigh pair (`r2-ista-df2-xhigh` and `-b`) is identical: raw samples byte for byte, base/plus, forced and empty counts.
- **Partial folders.** `output/r2-q4xl-mtp5-xhigh-clean` holds 4 answers from a clean rerun that I started and stopped on your order. It is not a block. Keep it as evidence or delete it at the coordinator's discretion.
- **Units.** No run50 units are active. The GPU is at 2 MiB, and port 8888 is free.
- **Retry sweep.** None needed.

## Round 3: Basalt third EvalPlus run

- **Start (2026-12-12, 19:53 -03).** Owner: "If GPU is idle, run it. Re-use run50." The GPU was idle (2 MiB), port 8888 free, no run50 units. Heartbeat re-enabled (`f3599817`). Webhook enabled (`2df030f1`). The wake URL file is restored (mode 600, not in git).
- **Settings.** Round 1 Basalt serve script (`tools/serve-basalt.sh`, Basalt 0.7.2, `--expert-cache auto`, `--drafter dflash2 --spec 6`, loopback, no key). Request fields with the block's effort and `reasoning_budget_tokens` 8192, cap 16384. Each block on a fresh server with the same warmup.
- **Chain.** `run50-r3-master` runs `r3-basalt-xhigh`, then `r3-basalt-high`. Scratch in `tools/r3-master.sh`. Log: `r3-master.log`. The host memory gate is 22 GiB available before each server start.
- **Effort evidence.** Basalt writes no effort line. The effort evidence is the warmup usage (round 1 shows the same 35 completion tokens).
- **Block 1 started 19:53:36** (`r3-basalt-xhigh`, fresh server ready 19:53:12). Warmup: `finish stop`, prompt 26, completion 35.

### r3-basalt-xhigh — closed 20:06 -03

`qwen4-35b-a3b-basalt-nvfp4-df2`, Basalt 0.7.2, round 1 serve script, fresh server (ready 19:53:12). Fast mode, effort `xhigh`, budget 8192, cap 16384.

| metric | value |
|---|--:|
| HumanEval base | 0.963 |
| HumanEval plus | 0.902 |
| empty | 0/164 |
| forced | 2/164 (HumanEval/32, /118) |
| earlier xhigh | 0.957/0.890 |
| codegen wall | 12.3 min (sum of wall_s) |

Warmup: `finish stop`, prompt 26, completion 35. Guard v6 did not stop. Deviation: none.
Next: `r3-basalt-high`, fresh server ready 20:06:43, warmup `finish stop` (prompt 25, completion 19, which differs from xhigh's 35), EvalPlus running from 20:07:07.

### r3-basalt-high — closed 20:18 -03

`qwen4-35b-a3b-basalt-nvfp4-df2`, Basalt 0.7.2, round 1 serve script, fresh server (ready 20:06:43). Fast mode, effort `high`, budget 8192, cap 16384.

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.890 |
| empty | 0/164 |
| forced | 2/164 (HumanEval/145, /163) |
| earlier high | 0.957/0.896 |
| codegen wall | 10.9 min (sum of wall_s) |

Warmup: `finish stop`, prompt 25, completion 19. Guard v6 did not stop. Deviation: none.

## Round 3 close (20:19 -03)

- **Blocks.** Both closed: `r3-basalt-xhigh` (0.963/0.902) and `r3-basalt-high` (0.951/0.890). No block could not run.
- **Retry sweep.** None needed.
- **Units.** No run50 units are active. The GPU is free and port 8888 is closed.
- **Automation.** Heartbeat and webhook are disabled, and the wake URL file is removed at close.
