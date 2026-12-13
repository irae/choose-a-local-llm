# Run 52 state

## Coordinator notes (2026-12-13)

- **Approval:** owner, 2026-12-13: redo every non-deterministic Qwen4
  EvalPlus that server settings can fix; only Basalt keeps several
  readings. Six Strata rows; one trunk at a time; Strata stays in its
  default folder for this run.
- **Host at planning:** Run 51 closed and published; GPU and port 8888
  free; no Strata trunk or pack on the host; root disk 78 GB free.
- **Deviation planned:** `qwen4-ud-iq3s-strata-int8` was measured on
  v0.2.28 with flags v0.2.29 no longer has; see `iq3s-prep`.

## Runner record

## Runner preflight (arrietty, 2026-12-13 04:23 -03)

No machine file, so `tools/preflight.sh` sysctl and macOS service
checks are **not applicable**; no sysctl was touched. Recorded from the
machine:

| check | value |
|---|---|
| GPU | RTX 5060 Ti 16311 MiB, 2 MiB used, 0% util, no compute process |
| port 8888 | free |
| MemAvailable | 23 GiB, 7 GiB used, 19 GiB free |
| swap | zram 7.8 GiB device, 5482 MiB used at start (judged by growth) |
| `preflight.sh --disk-only` | ok on run scratch and `~/.local/share/strata`; root 78 GB free (67%) |
| Strata trunks / packs | both empty (Run 51 left none) |
| engine | 0.1.77, control + engine present, Python 3.12.15 |
| source shards | blob names read from the HF cache snapshots: `e726deb2…7d76`, `63ad2e3c…1f74`, `419b9385…c4b4`, `6c9edd5e…b033`; each is checked with `sha256sum` in its prep job |

Heartbeat armed (20 min, own thread). Event wake webhook armed, URL in
`$RUN_DIR/wake-url` (mode 600, not in git), one test POST accepted.

**Runner kit.** `$RUN_DIR/tools/` holds `prep.sh`, `serve-r52.sh`
(guard v6 first, then control `serve` on 127.0.0.1:8888, no API key,
deterministic env exported), `block.sh` (one EvalPlus block chain) and
`wake.sh`. Per-block configs sit in `$RUN_DIR/tools/cfg/<cfg>/config.json`.

| cfg | model_name (alias) | KV | max-context | expert-cache |
|---|---|---|--:|--:|
| q4km-f16 | qwen4-35b-a3b-ud-q4km-fp16 | fp16 | 147456 | 3200 |
| iq3s-int8 | qwen4-35b-a3b-ud-iq3s-strata-int8 | int8 | 262144 | 3072 |
| ista-f16 | qwen4-35b-a3b-gsq-iq3xxs-strata-f16 | fp16 | 385024 | 2725 |
| ista-int8 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8 | int8 | 704512 | 2725 |

Every config's `env` carries `STRATA_DETERMINISTIC=1`,
`STRATA_ADAPT_FETCH=0`, `STRATA_ROUTE_TAIL_SKIP=0`; `serve-r52.sh`
exports the same three, and `block.sh` checks them in
`/proc/<pid>/environ` of every engine process (`child-env.txt`), plus
the engine's `deterministic mode ON` line. No drafter anywhere:
`"drafting": "off"`, no `qwen4_mtp*` key, `--spec 2 --suffix-draft 0
--lookup-max-t 0`.

### q4km-prep

UD-Q4_K_M shard 1, blob `e726deb2…7d76`, 23664328800 bytes, `sha256sum` matched
in 16 s. Trunks and packs were empty before the build. Unit
`run52-prep-q4km` ran 04:27:23 → 04:31:13 (3 min 50 s), no stall, no
retry.

| artifact | value |
|---|---|
| trunk | `Qwen4-35B-A3B-UD-Q4_K_M-trunk40.gguf`, 23070448768 bytes, sha256 `5b554d635155df5b9af66edd557017b68d413b4b0ec003e0459b83d6e01eb9b4` |
| pack | `qwen4-ud-q4-k-m`, 819749349 bytes in 10 files (dense.bin 809652736) |
| profile | `qwen4-ud-q4-k-m-40x256.bin`, 81944 bytes, sha256 `2d2b771dcf90d3a9d56b0ebb4180717eade94adbf4392308dfe90782040a292c` |
| PLE | Unsloth shard 2 `419b9385…c4b4`, unchanged, read in place |

Files: `output/q4km-prep/` (`prep.log`, `unit.log`, `sha256-source.txt`,
`shared-sha256.txt`, `prep-summary.txt`).
Deviation: none.

### q4km-f16-high

`unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M` rev `85a5118`, trunk40 + pack
`qwen4-ud-q4-k-m`, one slot, fp16 KV, ctx 147456, expert-cache 3200,
`--resident-experts`, `--spec 2`, no drafter. Deterministic:
`STRATA_DETERMINISTIC=1`, `STRATA_ADAPT_FETCH=0`,
`STRATA_ROUTE_TAIL_SKIP=0`. Fast mode, effort `high`, thinking budget
8192, cap 16384. Strata 0.1.77. Server ready 04:33:53, first request
04:34:20, closed 05:12:01.

| metric | value |
|---|--:|
| HumanEval base | 0.970 |
| HumanEval plus | 0.915 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 1/164 |
| active wall | 2257.8 s (37 min 38 s) |

**forced:** `HumanEval/32`, 8209 reasoning tokens, finish `stop`
(the budget message fired, the answer still came). Baseline was
0.945/0.896 on the old non-deterministic reading.

**Checks.** `thinking level: high` and `thinking: 29 of budget 8192
(max 16384)` on the first EvalPlus request; 2 engine processes with
`STRATA_ADAPT_FETCH=0 STRATA_DETERMINISTIC=1 STRATA_ROUTE_TAIL_SKIP=0`
in `child-env.txt`; engine log `deterministic mode ON`; VRAM free
1517 MiB after the warmup; no `prompt buffers need` fallback line, so
prefill chunks stayed at 2048. Expert reads: 7366.8 MB on the discarded
warmup request (host RAM population), **0.0 MB on all 166 later
requests** (`file tier I/O this request`), so zero expert file reads
after the warmup.

**Operational note (chain fix, no measurement change).** The first
attempt (04:31:37 → 04:33, server stopped, no EvalPlus request, no
samples written) failed on my own chain, not on the server: the
`thinking: N of budget 8192 (max 16384)` line belongs to the first
EvalPlus request, while a 64-token warmup logs `budget 32 (max 64)`.
`block.sh` now checks the warmup for the `thinking level: <effort>` line
and the first EvalPlus request for the 8192/16384 line. Block restarted
from the start on a fresh server.

**Incident: 11 idle minutes at close.** `q4km-f16-high` closed 05:12:01
with rc 0 and the server stayed loaded until 05:24. The event wake did
not fire: `wake.sh` read `systemctl --user show -p LoadState` while its
unit had no bus environment, so every check failed and was read as "unit
not created yet". Fixed in the same turn: `wake.sh` now uses
`is-active -q` and treats exit 4 (no such unit) as "not created yet",
and `launch.sh` passes `XDG_RUNTIME_DIR` and
`DBUS_SESSION_BUS_ADDRESS` to the wake unit.

Files: `output/q4km-f16-high/` (`codegen.log`, `evaluate.log`,
`finish.jsonl`, `humaneval/`, `unit.log`, `server.log`, `engine.log`,
`warmup-result.json`, `child-env.txt`, `forced-empty.txt`,
`run-mem.log`, `watch.log`, `block.log`, `close.txt`).
Deviation: none in the measurement.

### q4km-evict

Server stopped at 05:24 (GPU 2 MiB, port 8888 free). Deleted
`trunks/Qwen4-35B-A3B-UD-Q4_K_M-trunk40.gguf` and
`packs/qwen4-ud-q4-k-m/`; profile kept. After eviction
`~/.local/share/strata/trunks/` and `packs/` held no entries; root disk
78 GB free. Nothing under `/mnt/models` was touched.

### iq3s-prep

UD-IQ3_S shard 1, blob `63ad2e3c…1f74`, 18288935008 bytes, `sha256sum`
matched in 12 s. Trunks and packs were empty (q4km-evict had just run).
Unit `run52-prep-iq3s` 05:24:13 → 05:26:59 (2 min 46 s), no stall.

| artifact | value |
|---|---|
| trunk | `Qwen4-35B-A3B-UD-IQ3_S-trunk40.gguf`, 17802148992 bytes, sha256 `f476f19190db648d0a7544e0071b049c9467e766b2f4ba5f5a7b460f53166e35` |
| pack | `qwen4-ud-iq3-s`, 819748376 bytes in 10 files |
| profile | `qwen4-ud-iq3-s-40x256.bin`, 81944 bytes, sha256 `2d2b771dcf90d3a9d56b0ebb4180717eade94adbf4392308dfe90782040a292c` |

Files: `output/iq3s-prep/`.
Deviation: the dated coordinator deviation in the runbook applies to
the measurement block, not to this build.

**Wake fix, second form.** The wake still did not fire for
`iq3s-prep`: `systemd-run --collect` removes a transient unit when it
exits, so `is-active` answered 4 ("no such unit"), which the first fix
read as "not created yet". `wake.sh` now remembers every unit it has
seen active and treats a later non-active answer as ended, and it also
fires on `close.txt` / `block-failed` in the block directory.

### iq3s-int8-high

`unsloth/Qwen4-35B-A3B-GGUF:UD-IQ3_S` rev `85a5118`, trunk40 + pack
`qwen4-ud-iq3-s`, one slot, int8 KV, ctx 262144, expert-cache 3072,
`--resident-experts`, `--spec 2`, no drafter. Deterministic env as
above; fast mode, effort `high`, budget 8192, cap 16384. Strata 0.1.77.
Server ready 05:27:58, first request 05:28:04, closed 06:02:28.

| metric | value |
|---|--:|
| HumanEval base | 0.957 |
| HumanEval plus | 0.909 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 0/164 |
| active wall | 2041.7 s (34 min 2 s) |

Baseline was 0.976/0.927 on the old non-deterministic reading. No
forced answer (max reasoning 8044 tokens, under the 8192 budget).

**Checks.** `thinking level: high`, `thinking: 25 of budget 8192 (max
16384)` on the first EvalPlus request, child env ok on 2 engine
processes, engine log `deterministic mode ON`, VRAM free 4537 MiB after
the warmup, no `prompt buffers need` fallback line. Expert reads:
5234.9 MB on the discarded warmup (host RAM population), 0.0 MB on the
164 later requests.

**Deviation (dated coordinator note in the runbook).** This row was
measured on Strata v0.2.28 with `--mmap-experts --resident-budget-gib
6`. The installed v0.2.29 has neither flag, so this block serves
`--resident-experts` (all experts pinned in host RAM), as every
v0.2.29 Unsloth config does. A drafter-free temperature-0 run depends
on the weights and settings, not on where the experts sit.

Files: `output/iq3s-int8-high/`.
Deviation: the flags above.

### iq3s-evict

Server stop first returned while the unit was still running (the
transient unit's stop timeout is 2 s); a second stop at 06:03:56 ended
it, GPU 2 MiB, port 8888 free. `block.sh` now SIGKILLs a server unit
that is still active 30 s after the stop. Deleted
`trunks/Qwen4-35B-A3B-UD-IQ3_S-trunk40.gguf` and `packs/qwen4-ud-iq3-s/`;
both folders empty afterwards, profiles untouched.

### ista-prep

ISTA shard 1, blob `6c9edd5e…b033`, 15537914144 bytes, `sha256sum`
matched. No profile step: `expert-profile-40x256.bin` reused, sha256
`2d2b771dcf90d3a9d56b0ebb4180717eade94adbf4392308dfe90782040a292c`.
Unit `run52-prep-ista` 06:04:19 → 06:06:58 (2 min 39 s), no stall.

| artifact | value |
|---|---|
| trunk | `qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`, 15051128128 bytes, sha256 `9d64929a3823271cf857eeae5e2e237c706dbbdb3fa5d976af8540be27d0a23b` |
| pack | `qwen4-35b-a3b-gsq-rco-iq3xxs`, 1878785988 bytes in 10 files |
| profile | `expert-profile-40x256.bin`, 81944 bytes (reused), sha256 `2d2b771d…30c` |

Files: `output/ista-prep/`.

### ista-f16-xhigh — running

ISTA IQ3_XXS GSQ-RCO trunk + pack, one slot, fp16 KV, ctx 385024,
expert-cache 2725, `--spec 2`, no drafter. Deterministic env as above;
fast mode, effort `xhigh`, budget 8192, cap 16384. Strata 0.1.77. Server
ready 06:09:05, first request 06:09:11.

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.884 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 4/164 |
| active wall | 2178.0 s (36 min 18 s) |

**forced:** `HumanEval/32`, `36`, `116`, `145`, each 8209 reasoning
tokens, finish `stop`. Baseline was 0.976/0.915 on the old
non-deterministic reading. Expert reads: warmup population only; no
`file tier I/O` line after it recorded a non-zero expert read.

**Observation: prefill chunks 512, not 2048.** Both starts reported
`a 2048-token chunk's prompt buffers need 1295 MiB on CUDA0, 1404 MiB
free: 512-token chunks` (start 1) and `…, 1444 MiB free: 512-token
chunks` (start 2), each with a clean GPU (2 MiB used, port free). The
runbook's 1536 trigger names a GPU that the previous server left dirty;
this is not that: the fp16 KV at ctx 385024 plus determinism leaves
about 1.4 GiB free at the chunk decision, and the engine keeps ~350 MiB
of headroom. One restart was made to test it; the fallback repeated, so
the block continued on 512-token chunks. Prefill batching changes prefill
speed, not the decode path; the reading stays one deterministic run of
this config, and the coordinator is told because the old reading was
measured with 2048-token chunks.

**Superseded attempt.** `output/ista-f16-xhigh-attempt1/` (10 problems,
9 finish lines, 412 KB) had the same 512-chunk fallback and was stopped
for the restart. Its samples are discarded; a deterministic block never
resumes from partial samples.

### ista-f16-high

Same config as `ista-f16-xhigh` on a fresh server (stopped, GPU and port
confirmed free), effort `high`. Server ready 06:46:35, first request
06:46:41, closed 07:21:56. Same 512-token prefill fallback (1404 MiB
free at the chunk decision).

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.896 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 6/164 |
| active wall | 2090.5 s (34 min 50 s) |

**forced:** `HumanEval/39`, `81`, `116`, `132`, `145`, `163`, each 8209
reasoning tokens, finish `stop`. The new reading equals the old
non-deterministic one, 0.951/0.896.

Files: `output/ista-f16-high/`.
Deviation: none.

### ista-int8-xhigh — running

ISTA IQ3_XXS GSQ-RCO trunk + pack, one slot, int8 KV, ctx 704512,
expert-cache 2725, `--spec 2`, no drafter. Deterministic env as above;
fast mode, effort `xhigh`, budget 8192, cap 16384. Server ready
07:22:30, first request 07:22:36. Prefill chunks 512 again (1312 MiB
free at the decision, 1129 MiB free after the warmup); the old reading
of this row was measured on the same kind of start (Run 50 also fell
back on this config), so this is not a difference against it.

| metric | value |
|---|--:|
| HumanEval base | 0.970 |
| HumanEval plus | 0.915 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 1/164 |
| active wall | 2141.9 s (35 min 42 s) |

**forced:** `HumanEval/116`, 8209 reasoning tokens, finish `stop`.
Baseline was 0.963/0.902 on the old non-deterministic reading. The
engine log has no non-zero line for expert reads.

Files: `output/ista-int8-xhigh/`.
Deviation: none.

### ista-int8-high — running

Same config as `ista-int8-xhigh` on a fresh server, effort `high`.
Server ready 07:59:10, first request 07:59:26, `thinking: 52 of budget
8192 (max 16384)`, child env ok, VRAM free 1129 MiB, prefill chunks 512
(1288 MiB free at the decision).

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.884 |
| completion rate | 164/164 = 100% |
| empty | 0/164 |
| forced | 4/164 |
| active wall | 2102.2 s (35 min 2 s) |

**forced:** `HumanEval/32`, `36`, `116`, `132`, each 8209 reasoning
tokens, finish `stop`. Baseline was 0.957/0.909 on the old
non-deterministic reading.

Files: `output/ista-int8-high/`.
Deviation: none.

### ista-evict

Server stop again returned while the unit was still running, so it was
stopped a second time at 08:36:27 (GPU 2 MiB, port 8888 free;
`block.sh` carries the 30 s SIGKILL fallback). Deleted
`trunks/qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf` and
`packs/qwen4-35b-a3b-gsq-rco-iq3xxs/`. No trunk and no pack is left on
the host; the five profiles stay. Root disk 62 GB free.

### retry-sweep

Nothing to retry. No block was skipped, no measurement came back
incomplete, and no item needed the coordinator or the owner. The two
non-measurement restarts (the `q4km-f16-high` chain fix and the
`ista-f16-xhigh` chunk test) were closed inside their own blocks.

## Close

- All Run 52 units stopped; GPU 2 MiB used, port 8888 free; no Strata
  engine process runs.
- Heartbeat and event-wake scheduled tasks disabled; `$RUN_DIR/wake-url`
  deleted.
- Evidence: `$RUN_DIR/output/` 12 MB after dropping the raw
  `pressure.jsonl` and `pss-detail.jsonl` guard streams
  ([Evidence retention](../../../../docs/agents/evidence-retention.md)).
- Not published. `data/`, `site/`, `~/.pi/agent` untouched; no
  `tools/gen-pi-models.mjs` run; nothing scored by the runner.

### Run 52, six rows, one reading each

| block | row | effort | base/plus | old reading | forced | empty | wall |
|---|---|---|---|--:|---|--:|--:|--:|
| q4km-f16-high | `qwen4-ud-q4km-strata-f16` | high | 0.970/0.915 | 0.945/0.896 | 1 | 0 | 2258 s |
| iq3s-int8-high | `qwen4-ud-iq3s-strata-int8` | high | 0.957/0.909 | 0.976/0.927 | 0 | 0 | 2042 s |
| ista-f16-xhigh | `qwen4-ista-iq3xxs-strata-f16` | xhigh | 0.951/0.884 | 0.976/0.915 | 4 | 0 | 2178 s |
| ista-f16-high | `qwen4-ista-iq3xxs-strata-f16-high` | high | 0.951/0.896 | 0.951/0.896 | 6 | 0 | 2090 s |
| ista-int8-xhigh | `qwen4-ista-iq3xxs-strata-int8-xhigh` | xhigh | 0.970/0.915 | 0.963/0.902 | 1 | 0 | 2142 s |
| ista-int8-high | `qwen4-ista-iq3xxs-strata-int8-high` | high | 0.951/0.884 | 0.957/0.909 | 4 | 0 | 2102 s |

Every row: Strata 0.1.77, `STRATA_DETERMINISTIC=1`,
`STRATA_ADAPT_FETCH=0`, `STRATA_ROUTE_TAIL_SKIP=0`, no drafter, one
full suite per row on a fresh server, `deterministic: true`.
