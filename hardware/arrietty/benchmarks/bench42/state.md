# Run 42 state

Owner planned Run 42 on 2026-12-08 as the `int8` KV version of ISTA
`IQ3_XXS` using Run 41's selected 3.430 GiB actual GPU expert cache
(`--expert-cache 2725`, 3,115 slots). Run `high` first, then `xhigh`
(owner may drop `xhigh` based on timing and Run 41 results). Queued
behind Run 41.

## Coordinator handoff — 2026-12-08

Run 41 closed at `c7ba7a63`. The RTX was idle (0%, 15,909 MiB free),
and port 8888 was closed. The coordinator verified the Run 41 archive,
removed the legacy trunks and scratch, and kept the pinned GGUFs in the
configured Hugging Face cache. Run 39 stays paused at `ac4a77a4`.

`$RUN_DIR/tools/` contains the verified v6 guard and Run 41 corpus
builder. `$RUN_DIR/output/int8-depth-sweep-v1/` contains the 260096-token
target speed corpus and checksum. Disk preflight passed after cleanup:
83 GiB free on home and 60 GiB on `/mnt/models`. No Run 42 jobs have
started. Stage the pinned Strata release through its own defaults on
start; do not recreate the legacy runtime layout.

## Runner record — 2026-12-09 (int8-depth-sweep, stopped by host-pressure guard)

Medium form. Evidence: `$RUN_DIR/output/int8-depth-sweep-v1/` (`ctx262144`, `ctx327680`, `ctx393216`, `driver.log`, `ladder.jsonl`), logs in `$RUN_DIR/logs/`.

**Inputs verified (live, from the handoff inputs):**

- Strata v0.2.29 Control 0.1.77 Linux x86-64: archive SHA-256 `211d41214fe31399e2e84acf320ce56c974bf5eb5c000853a5e55165f6c9bc82` (release digest match). Control commit `c6957016d3345de2c4e1c8121cbf5f11dc6e0250`. Installed under `~/.local/share/strata/releases/0.1.77/control`.
- Engine 0.1.77 CUDA 13: archive `d158125045a892f4e403f633b00c272c32ff5de99dbc5c36f4581b9a098c7c41` (release digest match). All 10 files match `engine-component.json`. Entry `strata` SHA-256 `3add5eaa…ade0`. Installed under `~/.local/share/strata/releases/0.1.77/engine`. `strata doctor` reports terminal CLI and monitor ok.
- Weights (HF cache, revision `57c1c9fe…ba88`): shard 1 15,537,914,144 bytes, `6c9edd5e…b033`; PLE 40,960,917,696 bytes, `7acac59c…ad49`. Both match.
- Trunk `~/.local/share/strata/trunks/qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`: 15,051,128,128 bytes, 1,021 tensors, 40 layers, 320 splits. Exactly one trunk.
- Pack `~/.local/share/strata/packs/qwen4-35b-a3b-gsq-rco-iq3xxs`: `dense.bin` 1,868,714,496 bytes; 241 tensors `--compat-bf16` (0.63 GiB, max error 0.0156); 1.74 GiB arena.
- Profile `~/.local/share/strata/profiles/expert-profile-40x256.bin`: 81,944 bytes, `STRP` v1, SHA-256 `2d2b771d…a292c`. Written with `write_uniform_profile`, because Control 0.1.77 has no `make_profile.py`. Run 41 used the same route.
- Speed corpus `corpus-260096-speed.txt`: `sha256 -c` OK. Extended corpus `corpus-ext-v1.txt` (pinned prefix first, 663 stdlib files, 11,859,463 bytes, SHA-256 `4a3c5da5…ca91fe16`) built for targets above 260,096.
- v6 guard SHA-256 `e663927b…c19a` matches the runbook.

**Serving config (run config `$RUN_DIR/config/ctx<alloc>/config.json`):** `--pack/--native/--native-dense-gguf` as above, `--ple-io direct`, `--expert-profile`, `--expert-cache 2725`, `--kv int8`, `--prefill 2048`, `--no-prefill-borrow`, `--prompt-cache 1`, `--conversation-cache-mib 0`, `--suffix-draft 0`, `--lookup-max-t 0`, `drafting: off`, `STRATA_ARENA_*=0` and `STRATA_ARENA_PIN_GIB=0`. Port 8888, loopback. Model alias `qwen4-35b-a3b-gsq-iq3xxs-strata-int8`.

**Deviations (recorded as they happened):**

1. The runbook's serve line has no `--spec`. Run 37 showed that native IQ packs refuse `--spec 0` and need `--spec T`, `T >= 2`. I added `--spec 2` with `--suffix-draft 0 --lookup-max-t 0` and `drafting: off`, which is the documented plain-decode route. `draft_n` is 0 on every request.
2. I added `STRATA_ADAPT_FETCH=0`. Run 37 used it to disable non-bit-exact adaptive fetch.
3. Arena registration, live resident bytes, actual K/V type, and effective cache bytes are not exposed by Control status or the server API. The `--kv int8`, `--expert-cache 2725` and `--ple-io direct` values are confirmed in the engine argv record (`~/.local/state/strata/procs/`). `strata status --url http://127.0.0.1:8888` gives VRAM, RAM, and `draft_n`. The arena-level checks are unverified on this host.
4. Prelim: the first 256K probe used the pinned 260,096 corpus and an older needle builder. Its files are kept in `ctx262144/prelim-v0-pinned-speed-corpus/`. The ladder reran 256K on `corpus-ext-v1`. The reran result is the record.
5. Recall trial 1 at 256K returned the code inside a longer sentence. The verdict is `pass` (substring). The runbook says "exact-sentinel", so the verdict rule needs the owner's wording. Trials 2 and 3 returned the code alone.

**Sweep table (`int8`, `--expert-cache 2725`, `p2048`, cold, zero cached tokens, zero drafts):**

| alloc | prompt target | cold input | prefill tok/s | decode tok/s | min free VRAM | recall | MemAvailable min | verdict |
|--:|--:|--:|--:|--:|--:|--:|--:|--|
| 262144 | 260096 | 260082 | 2347.8 | 80.0 | 5469 MiB | 3/3 | 3406 MiB | clean |
| 327680 | 325632 | 325593 | 2115.7 | 76.1 | 4711 MiB | 3/3 | 3316 MiB | clean |
| 393216 | 391168 | 391122 | 2115.3 | 62.1 | 3955 MiB | not completed | 644 MiB | stopped by host guard |

**Stop (blocker, not a context limit):** Guard v6 stopped the server at 00:34:50 local: `MemAvailable 1279.3 MiB strictly below 2048 MiB for 10.04 s`. The recall phase of the 393216 rung was running. The engine's anon RSS stayed flat at about 14.2 GB across the rung. MemAvailable fell from about 9.7 GB at 00:33:42 to 0.6 GB at 00:34:45, while the swap counters rose. The other resident processes on the host are not Run 42: Mendel helpers and daemon, and a 2.2 GB rethinkdb. My recall calibration was measured separately: 246 MiB peak, 0.2 s for 391K tokens, so the harness is not the consumer. The 503 on the recall request is the server stopped by the guard.

**Status:**

- Binary search between last clean (327680) and first unfinished (393216) is pending. Nothing is selected yet.
- Provisional only, not selected: lo = 327680, which gives Pi `contextWindow = 323584`. Not written to any config.
- No EvalPlus or simulator(mendel) work has started. No Run 42 work is eligible until the host has memory headroom and the owner or coordinator clears the stop.
- RTX released at close: 2 MiB used, 15909 MiB free, no compute processes. Port 8888 closed. Run 42 units stopped.

## Runner record — 2026-12-09 (int8-depth-sweep resumed; ceiling selected)

Scratch evidence: `$RUN_DIR/output/int8-depth-sweep-v1/` (`resume-attempts/`, `direct-attempts/attempt-01-ctx704512/`, `resume.log`).

**Rungs under the approved config, strict code-only recall (reply equals code):**

| alloc | prompt target | cold input | prefill tok/s | decode tok/s | min free VRAM | recall | verdict |
|--:|--:|--:|--:|--:|--:|--:|--|
| 262144 | 260096 | 260082 | 2347.8 | 80.0 | 5469 MiB | 3/3 (prelim substring; run-2 strict) | clean |
| 327680 | 325632 | 325593 | 2115.7 | 76.1 | 4711 MiB | 3/3 | clean |
| 393216 | 391168 | 391122 | 2162.0 | 77.4 | 3955 MiB | 3/3 | clean |
| 458752 | 456704 | 456657 | 2083.0 | 72.8 | 3197 MiB | 3/3 | clean |
| 524288 | 522240 | 522174 | 2007.9 | 72.0 | 2441 MiB | 3/3 | clean |
| 589824 | 587776 | 587753 | 1933.9 | 71.8 | 1681 MiB | 3/3 | clean |
| 655360 | 653312 | 653249 | 1871.2 | 74.1 | 925 MiB | 3/3 | clean |
| 704512 | 702464 | 702418 | 1824.1 | 60.8 | 357 MiB | 3/3 | clean |

**Ceiling:** 704512 (prompt target 702464). Measured min free VRAM 357 MiB, which clears the 300 MiB floor. The 712704 step projects to about 261 MiB free, so it was not loaded. Bracket closed.

**Pi contextWindow:** 704512, per the owner's dated override (2026-12-09). The runbook formula would give 700416. The 300 MiB floor is the margin for this configuration with the display disconnected. The earlier 2 GiB margin applied when the display was attached.

**Engine evidence:** no model-file mappings in `/proc/<pid>/maps`. VmSwap was 0 kB at ready on the later attempts. Attempt-01 reported RssAnon of 17.6 MB at ready, which conflicts with the ~14 GB anonymous footprint in the earlier run. Unreconciled. Arena registration and expert-cache slot and byte counts are still not confirmed from engine-side counters. `strata status` gives VRAM, RAM and `draft_n` only.

**Host-RAM competition:** the guard stop on 393216 (2026-12-09 00:34) was competing host RAM from the owner's Mendel helpers, Mendel Daemon and rethinkdb, not a context limit. The resumed attempts ran with MemAvailable between 10.1 and 10.4 GB, SwapFree around 5.3 GB, PSI 0.00. An earlier 2026-12-09 interruption at 688128 was stopped by the operator; that attempt directory is kept and is not a measured failure.

**Queue after the sweep:** profile selection at 704512. Then evalplus-high, mendel-blind-high, mendel-guided-high, evalplus-xhigh, mendel-blind-xhigh, mendel-guided-xhigh, retry-sweep. Coding smokes skipped.

## evalplus-high — 2026-12-09 (704512, `high`, 16384 output cap, temp 0)

Config: the approved `ctx704512` run config, `reasoning_effort` high, `reasoning_budget_tokens` 8192, temperature 0, `EVALPLUS_MAX_NEW_TOKENS=16384`. Server `run42-server-evalplus-high`, v6 guard attached, one scoped `run-watch.sh`. Results: `$RUN_DIR/output/evalplus-high/`.

| metric | value |
|---|--:|
| HumanEval base | 0.957 |
| HumanEval plus | 0.909 |
| problems | 164/164 |
| empty completions | 0/164 |
| hit the 16384 output cap | 1/164 (HumanEval/141, `length`) |
| gate (base ≥ 0.800) | pass; the `high` Mendel rows are eligible |

Wall clock was about 29 min 27 s. The thinking-budget tool needs a different layout, so forced-answer counts are not yet taken from it. The finish log is the source of the 1 cap hit.
Deviation: none.
