# Run 37: Qwen4-35B-A3B UD-IQ3_S on 16 GiB

From startup, log a short status at each 20-minute boundary. Use bounded
jobs and checkpoints for the heartbeat, not the obsolete ScheduleWakeup
tool. At T+120 min report both engines' scout rows or exact blockers.
Do not spend the first two hours on one engine. Use `state.md` to resume.

- shared-weights
- dual-engine-scout
- llama-sweep-smokes
- strata-sweep-smokes
- optional-follow-up
- retry-sweep

Read [the checklist](../../../../docs/agents/checklist.md),
[status lines](../../../../docs/agents/status-lines.md), and `CONVENTIONS.md`.
Use only the coordinator-assigned run worktree. Keep one server at a time
on loopback port 8888; the owner disabled the router and asks for custom
servers. Do not restart or enable the router. Use a scoped memory watcher
for each smoke and the depth tool's memory samples for sweeps. Do not touch
shared scripts, site, data, owner Pi config or existing Mendel checkouts.
Commit in this kit only; keep commits local. Do not push or publish.
Use a fresh external evidence directory per cell and archive sessions with
`tools/archive-evidence.sh`. Commit concise logs/tables, not secrets or bulky
artifacts. No `/tmp` for run files. Stop on ENOSPC, OOM, or device faults.
Use the cell's documented swap gate for scouts and sweeps, and the Linux
serving watchdog below for the remaining full rows and final service. On
recoverable failure, retry at most once in the cell with logs.

## Recovery after a swap stop

Owner update after the first scout: stop and save the affected cell, not
 the whole engine, on new swap activity. Continue with changed settings or
 an already clean smaller configuration. Do not change swap, kernel or
 drivers. Treat GPU faults or reset as a hard stop. Preserve the original
 evidence. Reuse the verified weights and official binaries; no additional
 weights or runtimes. Aim for 200 MiB free RTX VRAM under peak load, not
 at idle; the Radeon drives the desktop.

Start the known clean llama.cpp `q8_0` 32K allocation and 4096 MiB
expert-cache arm now and run both smokes at a window justified by a clean
16K probe. A depth failure must not block these small tests. For depth,
try the planned 4096 MiB fallback at 262144 with a fresh 32K probe, then
lower batch/microbatch (`-b 512 -ub 128`, then `-ub 64` if needed), or
lower allocation to 131072 and 65536. Change one knob at a time where
practical. If host pressure persists with plenty of free VRAM, test a
small measured subset of routed layers on GPU, with most experts still
in RAM. Keep mmap, lazy SSD engram and the expert cache. Advance from the
last clean rung; run remaining depth cells toward 256K.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

For Strata, start with a smaller fixed expert-cache slot count instead
of `auto`, 32K allocation, 1024 prefill then 512 if necessary, and SSD
direct PLE. Compare arena versus pageable resident complement only with
changed memory settings; inspect native placement and avoid redundant
copies if the official release supports it. Try FP16 on a small viable
configuration if int8 still fails. Keep original GGUF expert precision
and most experts in RAM. Prioritize first HTTP completion, then run the
matched matrix, sweep and both smokes if viable. Alternate at safe cell
boundaries; never run two servers on the GPU.

Record idle and per-cell `pswpin`/`pswpout`, `MemAvailable`, swap used,
process RSS/PSS when available, and free VRAM. Existing swap usage is
not new swapping. A cell with new swap-out or sustained paging cannot
claim a clean result. Stop the affected cell, let the machine recover,
then try a different footprint. No repeat of an unchanged failing cell.
Cap a recovery arm at 20 minutes without new usable evidence and switch
to eligible work. Keep shallow smokes and subsequent tests moving if an
engine remains blocked. Do not change the owner Pi config or daemon.

## best-candidate

Owner decision: run the full agent and quality rows on the best Strata
configuration only. Do not run full rows on llama.cpp or `fp8`.

Serve from the official Strata v0.2.28 build as a transient user unit, outside
the agent's cgroup, so it stays up after the runner exits:
`systemd-run --user --unit=strata-qwen4 --collect <strata control serve ...>`.
Use the same config file shape as the `kvab3-1` cell, alias
`qwen4-35b-a3b-ud-iq3s-strata-int8`, port 8888, one slot. Fixed: `--kv int8
--max-context 262144 --expert-cache 3072 --prefill 2048 --mmap-experts
--resident-budget-gib 6 --ple-io direct --no-prefill-borrow
--conversation-cache-mib 0`, `STRATA_RESIDENT_PIN=0`, effort high. Keep the
default prompt cache (daily-driver setting). Do not enable the old router.
The owner's Pi entry `strata/qwen4-35b-a3b-ud-iq3s-strata-int8` uses window
245760; the harness keep budget is the default 20000.

**Linux serving watchdog (owner update, 2026-12-06).** Applies to Linux
Run 37 serving only (remaining full rows and final service); this does not
change earlier sweep gates or the separate macOS memory rules. At the next
normal server transition, replace the earlier single-sample `MemAvailable`
(v3 4 GiB / v5 6 GiB) and swap-growth serving stops with a sustained low-RAM
stop. Sample Linux `/proc/meminfo` `MemAvailable` about every 200 ms. Stop
the server if `MemAvailable` stays **below 2 GiB (2048 MiB) for 10 continuous
seconds**. Measure elapsed time with a monotonic clock, not a tick count. Any
sample at or above 2048 MiB resets the timer. Log swap and memory PSI;
neither alone triggers this watchdog. OOM and GPU/device faults remain
independent hard stops without waiting for the 10-second timer. Record the
watchdog version with each row. Do not interrupt or repeat a row to apply
this change.

Order, no waiting between blocks:

1. Gate smokes on the served config: `evalplus-smoke.py` (8192 reasoning,
   16384 total) and the `xtend` smoke with window 245760. A fail that the
   model causes ends the full rows; record it and report.
2. Mendel guided v3.0, then blind v1.1, at effort high, following the
   run-36 worker procedure (`hardware/arrietty/benchmarks/bench36/AGENT.md`,
   "Guided repeat and full rows"). `MENDEL_CONTEXT_WINDOW=245760`. The model
   has no site row: use a scratch kit copy with a local row, as the smokes
   did; never edit the tracked dataset. Run the watcher. Preserve the task
   commit, session, events and peak context. The coordinator scores.
3. Full EvalPlus with `benchmarks/run-humaneval.sh` in fast mode against the
   served alias, with `benchmarks/run-watch.sh`.

Report each block in one or two lines. Leave the served unit running at the
end.

## shared-weights

Run `tools/preflight.sh` and `tools/preflight.sh --disk-only "$PWD" /mnt/models ~/.cache/huggingface/hub ~/.local/share/choose-a-local-llm`
first. Verify `/mnt/models` is mounted and the cache resolves there. Allow
30 GB for weights, up to 30 GB of additional Strata derivations on that
SSD, run outputs and a 10 GiB home reserve. No installs that need sudo or
new language runtimes. Record versions/devices and the desktop baseline.

Fixed: `unsloth/Qwen4-35B-A3B-GGUF`, revision
`85a51187d937d87d799be9a10fa30732ee31432c`, and exactly these two paths:

| path under `UD-IQ3_S/` | bytes | SHA-256 |
|---|---:|---|
| `Qwen4-35B-A3B-UD-IQ3_S-00001-of-00002.gguf` | 18288935008 | `63ad2e3c3a7c34cc35d68f94e57a9de3b809831f869510fc2a31663874f21f74` |
| `Qwen4-35B-A3B-UD-IQ3_S-00002-of-00002.gguf` | 11520258240 | `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` |

Use `hf download <repo> <both exact paths> --revision <revision>` to the
shared default Hub cache so both engines use the same files. Check bytes,
SHA-256 and mount before loading. The second shard is the IQ4_NL n-gram
embedding table (engram/PLE), not KV or a drafter. No other weights,
quantizations, vision files, external drafters or `.strata` tiers. Stage
Strata tooling during the download if useful; do not run two GPU jobs.

## dual-engine-scout

Read [common rules](../../../../docs/agents/common-rules.md) and
[server lore](../../../../docs/agents/server-lore.md). Fixed: one slot,
text only, no speculation (including lookup), routed experts in host RAM,
engram SSD-backed, GPU expert cache on. Compare KV types in each engine
before any full sweep. Qwen4's default thinking effort is `high`, with
preserved thinking. Use it for smokes. Speed probes use the same sampling,
corpus, output cap, and thinking setting on both engines; add a labelled
thinking-off probe. Validate the response shape and effective settings.

- llama.cpp: try the installed CUDA build 13007 first; record its commit
  and `--list-devices`. Start `llama-server -m "$SHARD1" --host 127.0.0.1
  --port 8888 --alias "$ID" -np 1 -c "$CTX" -ngl 999 --fit off -fa on
  --no-mmproj --offline --jinja --load-mode mmap --lazy-mode on
  -ot per_layer_token_embd=CPU --cpu-moe --moe-cache-mib "$CACHE_MIB"
  -ctk "$KV" -ctv "$KV" --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0`.
  Start at 4096 MiB expert cache, with the same cache size across the KV
  pair. If a cell OOMs, retry once at 2048 MiB and label it a different
  configuration. Verify SSD backing/lazy PLE, CPU MoE and actual KV/K/V
  backends in logs. Do not silently accept a KV fallback.
- Strata: use official Linux x86_64 CUDA 13 q4-lite engine from
  [`v0.2.28`](https://github.com/Niko1221/Strata/releases/tag/v0.2.28),
  with its matching control distribution (record exact builds). Put
  derived files on the SSD. **UD-IQ3_S is not in this release's managed
  quant registry.** Use a manual config with the existing GGUF pair. See
  [upstream manual recipe](https://github.com/Niko1221/Strata/blob/v0.2.28/docs/QWEN4_35B.md):
  split a trunk view from shard 1, pack it with `iq_pack.py --compat-bf16`,
  and use a uniform `make_profile.py --no-base --n-layer 40 --n-expert 256`
  profile. Prefer the documented byte-exact in-place path if the pinned
  release supports it. Inspect the pack tools for IQ3_S before spending
  time on conversion; never re-quantize or pretend another quant is ours.
  Use `--native` and `--native-dense-gguf` with the trunk, `--ple-gguf`
  with shard 2, `--ple-io mmap` (or verified SSD `direct`),
  `--expert-cache auto --vram-reserve-mib 1152 --prefill 4096`,
  `--max-context "$CTX" --kv "$KV"`, no external add-ons. Verify the
  flag names and actual cache/prefill in stderr. If auto sets different
  cache sizes for the two KV types, record them and repeat with the same
  slot count if practical. Strata `int8` KV is its own 8-bit format,
  not GGML `q8_0`. Compare `int8` against `fp16` (llama.cpp `q8_0`
  against `f16`). Do not run Strata's managed downloader for this quant.
  Cap compatibility work at 30 min after the GGUF is available; record
  exact failures and carry on with llama.cpp if blocked.

Start both engines' 8-bit probes before tuning either engine. For each
viable engine test both KV types at a common 32K allocated window
(planning value); use warmed matched cold-prompt 4K and 16K cells, 128
output tokens, and a short EvalPlus smoke if time. Capture TTFT, engine
prefill and decode rates, token counts, free VRAM, resident RAM and swap
delta, plus flags and startup logs. Repeat a noisy cell once. Then try
8-bit at 262144 allocated context with the same short cell, or step down
through 131072 and 65536 if it fails. Allocation is not measured depth.
If time remains before T+120 min, probe one distinct cache-size option
or use the built-in MTP depth 2 if supported from the same shard. Do not
let an optional cell delay the first matrix.

Keep one candidate per viable engine. Prefer the verified 8-bit arm
unless it fails or f16 is at least 20% faster on the common cells at
representative prompt/decode mix **and** meets the same depth target.
Record the provisional candidate, matched delta, and evidence at two
hours. If a full sweep exposes a failure, retest the next surviving arm
and say why. Do not confuse a degraded 8-bit backend path with a model
quality difference.

## llama-sweep-smokes

## strata-sweep-smokes

Repeat the following for each surviving candidate. Read the
[speed method](../../../../site/method/speed-and-memory.md) and
[quality method](../../../../site/method/quality.md). Start at the
largest verified allocation from the scout. Sweep real code at 4K, 16K,
32K, 64K, 128K, 192K, and near 256K (leave output/template headroom).
Use `llama-benchy` or the existing context-creep tool where supported;
record tool revision/options, separate cold from warm reuse, verify actual
token counts and sentinel retrieval at depth, and preserve completed cells.
If a backend cannot expose comparable server timing, label wall/TTFT
separately. An OOM, swap growth, wrong sentinel or runtime failure is not
a clean ceiling; refine the bracket without skipping the other engine.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

Run `benchmarks/evalplus-smoke.py "$ID" "$ID" '{"reasoning_effort":"high"}'`
with the existing EvalPlus Python and `SMOKE_BASE=http://127.0.0.1:8888`,
`SMOKE_MAX_TOKENS=16384`, and a named `SMOKE_OUT`. Use 8192 reasoning
budget if parity is supported, otherwise run both arms without it. Check
what the API actually honors. Report counts, not pass@1.

Run the `xtend` task in `benchmarks/mendel-smoke.sh "$ID" high` with a
fresh `SMOKE_MENDEL_OUT`, the measured window from the
[harness curve](../../../../site/method/agent-coding.md), and a 25 min
cap. The fixture must be isolated; do not use the real Mendel checkout.
The helper requires a site row and copies owner auth into its private
Pi dir. For this unpublished model, use a scratch-only kit copy with a
local test row in that copy's dataset, or manually run the same fixture
and verdict path with a private minimal Pi config. Do not change the
tracked dataset or archive copied credentials. Point at the loopback
server with a dummy key, map Pi high to Qwen4 high and set no token cap
in Pi. Record tool-call success, fixture verifier result and failures.
Both selected engines get their sweep and both smokes before extras.

## optional-follow-up

If both viable arms are done (or explicitly blocked) and time remains,
repeat the discriminating depth cell or run the existing full EvalPlus
only on the arm with clean smokes and the best measured usable depth and
speed. No full Mendel run tonight. Record a provisional recommendation,
not a default service change. Do not add a model to owner Pi or restore
the daemon; the coordinator owns the final serving decision.

## retry-sweep

Record exact blockers and pending cells. Archive evidence and commit
`state.md`, `results.md` and selected raw records locally. Leave only a
verified custom candidate serving if safe and clearly documented; do not
leave two servers or a failed process up.
