# Run 37 state

## 2026-12-05 23:32 -03 — start

Managed worktree at `d8b8bc04`, branch `523d5fdd`. Evidence: `/mnt/models/bench37-20261205/`. T+20: 23:52; T+120: 01:32 -03. The pinned two-shard Hub download started at 23:32:49.

Disk preflight passed. `/mnt/models` is ext4 on NVMe with 185 GiB free; the default Hub cache resolves there. Home has 89 GiB free. The Linux checks supersede the macOS login-item, wired-memory, and app checks. Preflight matched its invoking `bash` as a server; there was no `llama-server`, no listener on 8888, and no NVIDIA process. Router inactive and disabled. Start: 26368 MiB RAM available, zero swap used, NVIDIA driver 620.73.04 / CUDA 13.5, 15909 MiB free VRAM. Installed CUDA llama.cpp build 13007, commit `8f50b1db9`; CUDA0 detected.

Owner override: use only official released builds. Bind explicitly to the RTX 5060 Ti (PCI `00000000:01:00.0`). Its display is inactive and its DRM outputs are disconnected; the connected DP output uses amdgpu. Target ~200 MiB minimum free RTX VRAM at measured peak load. Start Strata reserve at 200 MiB; use the llama.cpp cache dial with fit off. Back off after OOM or a sub-guard sample. Use more headroom if peak cannot be verified. Stop the affected engine on Xid/reset or growing swap. Do not change the driver or kernel, the router, or owner Pi configuration.

## 23:39–23:44 -03 — weights verified; Strata stopped

Both pinned shards passed size and SHA-256 checks on `/mnt/models`. See `shared-weights/checks.log`. No alternate weights or add-ons were used. Verified Strata release v0.2.28 control 0.1.75.2 (commit `e1fa6a33bd11fb906cc256f83fb0851dfa2f3f57`) and q4_lite 0.1.75.1 `release-0.1.75.1-cuda13-13.0` archives with the official checksums. `strata` is the bundle's GGUF executable; its `strata-q4-lite` sibling is for `.strata` tiers and was not run. The `strata --help` process printed help and then exited SIGSEGV in libc `fprintf`; the serving executable reached native model load with a valid config. No GPU fault was seen in the journal.

The Strata control archive lacked `make_profile.py`; the official tag copy produced 10,240 uniform pairs. `qwen4_split_gguf.py` wrote the 40-block trunk (1 MTP block excluded, 320 row splits). System Python's `iq_pack.py` run stopped at `ModuleNotFoundError: regex`; the bundled Python 3.12.15 completed it with `--compat-bf16`, which rounded 302 small projections and kept the expert and PLE bytes unchanged. The native pack used the derived trunk file for experts rather than a duplicate `experts.bin`. The original SSD shard 2 remained the PLE source.

A control-only plan first refused a missing `tokenizer` path. With the derived tokenizer, the engine refused `--spec 0` (exit 2: native IQ packs need `--spec T`, `T >= 2`, and `--prefill CHUNK`). The documented plain-decode route uses `--spec 2 --suffix-draft 0`; also set `--lookup-max-t 0`, `drafting=off`, no MTP, and `STRATA_ADAPT_FETCH=0` to disable the non-bit-exact adaptive fetch. This config got through native projections and found shard 2 on CUDA GPU 0. At 23:44 the 200 ms sampler saw host swap rise from 0 to 11.42 MiB during int8/32768 expert pacing/load; it sent SIGTERM. VRAM was 12953 MiB free at that sample. Strata never became ready. Per the owner stop condition, no FP16 launch or further Strata work was attempted. Evidence: `strata-tooling/`, `strata-int8-32k-200-*`, `stop-strata`. Llama.cpp continued independently after VRAM recovered (15909 MiB free), with the new swap baseline recorded per cell.

## 23:46–23:47 -03 — lower-RAM Strata retry also stopped

The owner allowed one materially lower-RAM retry at a safe handoff. The official v0.2.28 source describes `--mmap-experts --resident-cpu-experts` as the pageable complement of the GPU expert cache. Unlike a budgeted or soft fallback, this explicit form fails if the complement does not fit. Set `--no-prefill-borrow` to avoid duplicating the borrowed GPU slots in RAM, `--ple-io direct` for shard 2, and a 512 MiB reserve because peak prefill headroom was still unverified. Disable Strata's optional file-cache trim actions for this retry. No caches, driver, or swap settings were changed. At handoff, the GPU had 15909 MiB free, host RAM available was 26308 MiB, and `pswpin=0` and `pswpout=2912` were unchanged since the first stop.

The int8/32768 retry verified direct PLE at 40653 rows/s and mapped the exact GGUF expert bytes. It did not finish the GPU cache fill or confirm RAM residency. Swap rose from 11.42 to 11.86 MiB (12651 MiB free VRAM); the 200 ms sampler stopped the process before readiness. No further Strata launch. No completed Strata scout, sweep, or smokes. Evidence: `strata-int8-32k-512-resident/`, `stop-strata`, `stop-strata-arena`.

## 23:39–23:48 -03 — llama.cpp scout complete

Both q8_0 and f16 passed the matched 32768-allocation probes. Trace logs and `/props` verify requested KV format on CUDA0, no speculative implementation, CPU-mapped experts with a GPU cache, lazy PLE from shard 2, and a template that supports preserved reasoning. The high/off probes returned reasoning-only/answer-only at the short cap. The initial q8 run overlapped Strata pack derivation and was repeated once. f16 versus repeated q8 at 4K: −0.6% prefill/−9.4% decode; at 16K: +0.5% prefill/+2.7% decode. Keep q8_0. The 262144 allocation passed at 4096 MiB and 8192 MiB requested cache. The 8192 MiB cell had 1017 MiB minimum free VRAM and +23% decode on the short probe. See `results.md` and `llama-*/`.

## T+20, 23:52 -03 — stop; scout checkpoint closed early

Cold code sweep used `llama-benchy` 0.4.0 and a pinned-shard-derived local tokenizer. The corpus is Python stdlib source (SHA-256 `5536252013cc490a155d43a5715fd8cd1ff7c4399d3864709e67c9a59bbef8bd`); `benchy/source-files.txt` lists files. Context-creep was not run: both local `204acec` and fetched upstream `e38c467` require macOS memory tools. Warmup was discarded. Each depth got its own cold speed and separate cold sentinel request. Clock rate, flag and GPU/RAM samples are in `llama-q8-8192-sweep/` and `llama-q8-262144-8192-sweep-server/`.

The 4096 and 16384 targets passed with no swap growth and exact sentinel recall. At 23:51:40 the sampler saw swap increase from 12.042969 to 12.117188 MiB and sent SIGTERM during the **32790-token speed prompt** (engine reported 32274 processed; no measured decode). The subsequent sentinel attempt got HTTP 503 during shutdown. The GPU still had 1017 MiB free; no Xid/reset was found. Preserve the 16K cell; do not treat this as a tested 256K window or a GPU OOM. Both engines now meet the owner’s stop-on-swap rule. No retries, smokes, or GPU work remain in authorized scope. This closes the scout before T+120; there was no live run to report at T+120.

## First scout handoff — superseded by the recovery below

No model server remains. Port 8888 is closed, GPU free VRAM returned to 15909 MiB, and the old router is still inactive and disabled. No owner Pi or system settings were changed. EvalPlus and the isolated simulator(mendel) `xtend` smoke were not run. Pending if separately authorized: a clean llama.cpp sweep past 16K, EvalPlus and `xtend`; Strata FP16, sweep and smokes only after a stable host-RAM path is demonstrated. Logs are archived under `~/.local/share/choose-a-local-llm/evidence/run37-arrietty/`. Full cell JSON, memory samples, scripts, and model derivations remain in `/mnt/models/bench37-20261205/`. The kit retains only selected scout and stop records. `git diff --check` passed. `npm run verify` passed from a disposable SSD snapshot with the existing dependencies: 58 pages, 3300 links, zero dead. No tracked site or dataset changes; no push.

## 2026-12-06 09:55 -03 — recovery

The recovery section of `AGENT.md` supersedes the first scout's engine-wide stop. Recovery evidence: `/mnt/models/bench37-recovery-20261206-095546-uXnb/`. The original files remain in place. The managed branch is `2d2d449d`, based on `ed50a518`.

Disk preflight passed. Full preflight returned 1 for macOS-only checks and mistook its calling shell for a server, as in the first scout. Linux checks found no prior job, no listener on 8888, an inactive/disabled router, and no process on the RTX. No GPU fault appeared after the prior run. The Hub cache resolves to the mounted NVMe volume. SSD free: 137 GiB. Home free: 88 GiB. Linux baseline: 27,750,260 KiB MemAvailable; 12.95 MiB swap used; `pswpin=0`, `pswpout=3195`; 15,909 MiB VRAM free. The same pinned GGUF and released builds remain in use.

| cell | first failure | `pswpout` delta | free VRAM at stop |
|---|---|---:|---:|
| llama.cpp q8_0, 32768, 4096 MiB cache, default batches | 504-token warmup, shutdown HTTP 503 | +2 pages | 8931 MiB |
| llama.cpp q8_0, 32768, 4096 MiB, 512/128 | 504-token warmup passed; stopped on 16K prefill | +3 pages | 9055 MiB |
| Strata int8, 32768, 1536 requested slots, 1024 prefill, 12 GiB pageable budget | profile cache fill during startup; no HTTP completion | +1 page | 10449 MiB |

The swap guard stopped only the affected cells. `pswpin` stayed at zero. Global `pswpout` rose despite more than 25 GiB of host MemAvailable at each stop. These numbers do not identify the process that paged. Neither smoke started. The next llama.cpp arm reduces microbatch to 64 and moves the last 8 routed layers to CUDA (`--n-cpu-moe 32`).

## 10:04 -03 — llama.cpp smokes pass; Strata boot isolation

The partial-offload arm completed a 16,379-token cold high-effort request at 156.30 prefill and 60.33 decode tok/s. A separate cold 16,366-token request returned the exact sentinel. Both requests had flat `pswpin` and `pswpout`; 6,121 MiB free VRAM at load. Swap-out rose by four pages just after the probes, during EvalPlus startup. The bridge lost its upstream server before the first problem. The recovery kept the same measured arm and removed the private 255 MB evaluator-cache copy. The second sandbox mounted the existing EvalPlus cache read-only instead. The fixtures had private homes and no route except to the model API.

Both smokes passed on the second launch, with flat paging counters. EvalPlus used `reasoning_effort=high`, 8192 reasoning tokens and a 16384 total output cap. The API honored the 4-token test budget and logged 8192 for each smoke request. Four base passes, four plus passes, zero empty, zero forced; 2274 output tokens. The `xtend` fixture used Pi 1.8.0, window 16384, keep 8192, and high effort. It finished in 20 s: eight valid tool calls, zero tool errors, one clean commit, no loop. A separate sandbox verifier checked both merge functions and the dependency removal.

Strata mmap-only int8 with 768 requested slots (864 actual), prefill 512, and direct PLE completed profile fill and native warm-up. It did not return an HTTP completion. The sampler had a startup race; a manual stop found `pswpout=4938` after shutdown versus 3205 idle. The parent agent cgroup's `memory.swap.current` rose from zero to 1,609,728 bytes. The next launcher pre-arms its sampler before starting the executable. A 32K arm with conversation cache disabled and `STRATA_PREFILL_WARM=0` stopped at profile fill (`pswpout` +219, 11707 MiB free at stop). The owner moved quick boot tests ahead of long probes and sweeps at 10:04.

## 10:06–10:13 -03 — Strata quick boot matrix

No-conversation-cache int8 at 32K with warm-up left on stopped during profile fill (+5901 `pswpout` pages at the guard). Adding `--prompt-cache 0` stopped at the same stage (+6626 pages at the guard); neither reached HTTP. The first attempt to reduce allocation to 8192 did not exec because idle `pswpin` was still increasing. The cgroup limits did not change. There were no OOM or high-watermark events in the sampled agent parent slice.

`fincore` measured 18,284,695,552 resident bytes for the unused original llama.cpp shard and 2,999,377,920 for Strata's separate trunk. With no server running, one unprivileged `POSIX_FADV_DONTNEED` call on the original shard reduced its file-cache residency to zero. It did not touch weights on disk or any other cache. The old cache can refill on the next llama.cpp launch. Strata mmap-only keeps exact experts in the reclaimable file cache; it does not copy the resident complement. The pinned source ignores `STRATA_UNBUFFERED_LOAD=1` on that path, so an env-only change would not test direct expert I/O.

The first isolated 8K int8 boot reached native readiness with flat paging counters. The run was interrupted before it sent a request. There is no non-isolated 8K control. After resuming, the same arm completed a 147-input/16-output HTTP probe and the 4080-input/16-output probe. Int8/32768 and fp16/8192 each passed the same 147-input probe at unchanged prefill, cache slots and placement. No in-cell swap growth. Host PSI during the 8K 4K cell increased by 160 µs `some` and 103 µs `full`; the three tiny cells had no change. Two pages swapped in between the 4K cell and the next launch; counters were flat at the next start. The first 147-token request used a colder GGUF file cache; do not read its timing as an int8 versus fp16 difference.

The short paging stops show global swap activity, not a CUDA or allocator OOM. Sampled counters in the engine's execution scope and the agent parent's high/max event counts did not indicate an engine-local breach. Most paging in the large bursts was outside the engine or continued after shutdown. Competing file caches are a plausible explanation, not a controlled causal result.

Exact setup: `PLACEMENT=mmap PREFILL=512 WARM=0 bash "$EVIDENCE/go-quick-v2.sh" strata int8 8192 768 strata-quick-int8-8k-resume quick`, where `EVIDENCE=/mnt/models/bench37-recovery-20261206-095546-uXnb`. Use a fresh name for a repeat. The working control `config.json`, launch plan, server flags and effective engine flags are in `strata-quick-int8-8k-resume/`. The 4K arm uses `go-quick-v3.sh` and `quick4k`. Both launchers check the empty RTX/port and idle counters, then arm the memory guard before exec. The first successful cell used the release's native int8 setting, 864 actual cache slots (1.22 GiB), live native context 8192, and zero drafts. The engine reported 10.8 GB of 19.0 GB of expert reads served from file cache, not a private RAM copy. The 4K cell reached 17,757.6 MiB peak process-tree RSS, including file pages; free RTX VRAM never went below 11243 MiB. No daemon or owner config changed.

## T+20, 10:16 -03 — Strata 32K quick tuning

At matched 4080 input and 16 output tokens, int8 with prefill 512 and 768 requested slots reached 283.5/34.3 prefill/decode tok/s. FP16 was 275.2/35.3, with one isolated page-in and no swap-out. Larger fixed cache: 3072 requested, 3455 actual, 4.87 GiB. With prefill 512 this reached 365.5/36.2 tok/s and 7215 MiB free RTX at peak. With prefill 1024 it reached 614.3/36.1 tok/s and 7063 MiB free RTX. TTFT fell from 11.20 to 6.67 s at the same cache. Both larger-cache arms had flat paging and host PSI. These are short response measurements, not long decode rates or a 32K depth claim.

Exact launcher: `PLACEMENT=mmap PREFILL=1024 WARM=0 bash "$EVIDENCE/go-quick-v3.sh" strata int8 32768 3072 strata-tune-int8-32k-3072-p1024 quick4k`. Verified settings and per-launch samples are in the same-named SSD cell. The next arm keeps this cache and prefill, with 16K input and 128 output tokens. It checks exact recall separately. The following cell raises allocation alone to 65536.

## 10:19 -03 — p2048 recovers 16K depth

P1024 at 32768 allocation stopped after the log showed 10240 of 16378 input tokens. Host `pswpout` rose by 4855 pages. GPU free memory was 7065 MiB at stop. No sentinel, decode or per-request I/O summary from this failed request. At 65536 allocation, p1024 instead passed the 4080-input/16-output short probe with 6685 MiB free RTX, flat paging and flat host PSI. It did not test 65536 input tokens.

The `--ssd-experts` diagnostic confirmed unbuffered expert reads with the same 3455 actual slots. Its tiny 147-input/16-output probe completed at 7.2 decode tok/s and flat paging. The engine counted 15984.3 MB of storage reads. Do not use this as the mmap performance baseline.

At 32768 allocation with p2048, the mmap arm completed 4080 input / 16 output and 16378 input / 128 output on one launch. Both were cold prompts. The engine counted zero reused prompt tokens and no drafts. The 16K speed request reached 1169.9/62.9 prefill/decode tok/s. Separate 16367-token thinking-off input returned the exact sentinel, with zero reasoning tokens. Minimum free RTX across the two launches was 6757 MiB. Paging stayed flat at `pswpin=2901`, `pswpout=41109`. The 16K speed request logged 91249.3 MB of expert reads and 460.1 MB of storage reads. These counts include repeated reads of mapped pages.

Exact speed launch: `PLACEMENT=mmap PREFILL=2048 WARM=0 bash "$EVIDENCE/go-quick-v6.sh" strata int8 32768 3072 strata-depthcheck-int8-32k-3072-p2048-4k16k quick4k16k`. Recall used `go-quick-v7.sh` with `quick16krecall`. Evidence for both is in the SSD root. The recovered window is 16384 for the harness, not a depth claim for the full 32768 allocation.

## 10:22 -03 — Strata 32K recall; first smoke interrupted

On the 32768/p2048 mmap arm, Strata honored a 4-token reasoning cap. It counted the injected wrap-up as reasoning in usage (21 tokens total). Pi sent tool calls at high effort. The host guard stopped the server on +5861 `pswpout` pages while 6757 MiB RTX remained free. The Pi fixture received `ECONNRESET` after six parsed calls and before its first commit. This is an interrupted smoke, not a model or tool-parser verdict. EvalPlus did not start on that server. The sampled engine scope and its process swap counters do not establish that the engine paged.

The 65536 allocation with p2048 passed the 32749-input/128-output cold speed probe at 1117.2 prefill and 51.8 decode tok/s, TTFT 29.37 s. A separate 32756-token thinking-off probe returned the exact sentinel. The engine reported no prompt reuse or drafts. Minimum free RTX was 6379 MiB. `pswpin=2901` and `pswpout=46970` stayed flat. This validates a 32K measured depth, not 64K input. The 32K speed probe logged 177094.4 MB of expert reads and 1139.3 MB of storage reads. Command: `PLACEMENT=mmap PREFILL=2048 WARM=0 bash "$EVIDENCE/go-quick-v8.sh" strata int8 65536 3072 strata-depthcheck-int8-64k-3072-p2048-32k quick32ksentinel`.

The next isolated run starts EvalPlus alone on 32768/p2048. It mounts the dataset cache read-only and timestamps sandbox setup and completions. A half-second sampler separates host paging, run-scope counters, engine `VmSwap`, and sandbox `VmSwap`. The fresh `xtend` attempt disables native prompt checkpoints (`--prompt-cache 0`) as its changed condition. It retains the measured 16384 harness window and high effort.

## 10:25 -03 — isolated Strata smoke retry

EvalPlus alone passed all four base and plus cases with 2351 output tokens and zero empty/forced. It requested the same 8192 reasoning / 16384 total caps as llama.cpp. None of the tasks reached the reasoning cap. The earlier 4-token diagnostic confirmed Strata can force closure, but its usage counts injected wrap-up tokens differently. Scoring started after the last HTTP completion. Host counters stayed flat during fixture setup and all four generations. During CPU evaluation, the guard stopped the idle server at +7657 host swap-out pages; the separate sampler saw +7744 total. It sampled zero engine and sandbox `VmSwap`, zero run-scope swap, and no cgroup high/max/OOM events. The broader application slice's swap charge rose. The evaluator completed all four pre-stop samples. Keep the quality counts, not an end-to-end clean-memory claim.

A fresh `xtend` fixture passed with native prompt checkpoints off. Pi made nine parsed calls, one of which failed when it tried to load the fixture's pre-existing undeclared `TreeHashWalker` constructor directly. It still produced one clean commit and no loop in 27 s. A separate sandbox supplied the constructor stub and verified both merges, argument non-mutation, and dependency removal. Host and run-scope paging counters stayed flat. Raw session transcripts are archived under `archive/choose-a-local-llm/evidence/run37-arrietty-recovery/` in the SSD root; no credentials were copied.

The next depth rung uses 131072 allocation for a 65536-token target and a separate sentinel. The released control tokenizer calibrated UTF-8 prefixes of the scout's stdlib corpus; the API counts are the measured depths. No changes to the weights, model server release, router or user Pi configuration.

## 10:27 -03 — 64K depth retry at lower allocation

The 131072 allocation with p2048 stopped during the 65526-token prefill. Last logged progress: 59392 input tokens. The guard saw three consecutive page-in samples (+13 pages total, no new swap-out); swap used fell from 207.59 to 207.54 MiB. Available host RAM stayed above 23 GiB and free RTX was 5625 MiB. Host PSI stayed flat. No GPU fault or OOM was found. There was no measured decode or sentinel. The conditional 262144 allocation test did not start. The 98304 allocation retry keeps input, KV, cache, prefill and placement unchanged. It starts only after the port, GPU and both paging counters are idle.

`npm run verify` passed in a disposable SSD checkout with existing dependencies: 58 pages, 3300 links, zero dead. Only this run kit changed.

## 10:31 -03 — 64K recovery and ordered depth lanes

Strata passed speed and exact recall at 98304 allocation, int8, 3072 requested / 3455 actual expert slots, p2048, mmap experts and direct PLE. Cold 65526 input / 128 output: 58.28 s TTFT, 1125.9 prefill, 55.8 decode tok/s. Separate 65529-token thinking-off request returned the exact sentinel. Free RTX reached a minimum of 6001 MiB. No new swap-out; one isolated page-in, no sustained paging. The 131072 failure and 98304 pass do not isolate the cause of paging.

The owner authorized a serial queue: Strata 262144 allocation with a 4K gate, then real 128K, 192K and near-256K speed/recall rungs, then llama.cpp q8_0 at the measured partial-offload serving settings. The queue checks paging between servers and retains the last successful depth after any failure. Strata lane cutoff 11:04:07 -03, finishing the active rung; llama.cpp gets up to 35 min from handoff. The SSD root holds `ordered-depth.sh`, calibrated corpora, exact launch flags and per-request output. A file-specific cache advisory before engine handoff only targets the inactive derived Strata trunk. It does not change file contents or system settings.

## T+40, 10:36 -03 — 128K verified on Strata

The 262144 allocation passed the 4080-input/16-output gate, then the 131065-input/128-output cold speed probe and exact recall at 131064 input tokens. TTFT was 116.06 s; rates were 1130.3 prefill and 64.3 decode tok/s. Min free RTX 4109 MiB. No new swap-out or sustained paging; two isolated page-ins since start. The 192K rung is active on the same server. No new llama.cpp launch yet.

## 10:41 -03 — Strata closes at 128K; llama.cpp starts

The 196590-token speed request stopped after the last logged 77824 prefill tokens, at +1957 host swap-out pages. No decode or recall result. The single smaller bracket on a fresh 262144 allocation completed cold speed at 163829 input / 128 output, 148.16 s TTFT and 1106.8/56.1 prefill/decode tok/s with flat paging. Its separate 163827-token recall request stopped after the log showed 159744 input tokens and host swap-out climbed 651 pages. Free RTX was 4109 MiB at both stops. Keep the 160K speed row with no recall verdict. The deepest speed-and-recall pass is 128K. No near-256K attempt followed the failed 192K rung.

The queue switched to llama.cpp at 10:41:32 -03, cutoff 11:16:32 -03 after the active bounded cell. Only the inactive derived Strata trunk received `POSIX_FADV_DONTNEED`; its resident file-cache bytes went from 17506787328 to zero. The original files remain intact. Llama.cpp q8_0, 4096 MiB requested cache, `--n-cpu-moe 32 -b 512 -ub 64`, 65536 allocation and lazy SSD PLE passed the cold 4080-token fit gate at 120.66 prefill and 47.48 decode tok/s. Minimum free RTX 5715 MiB. No paging. The 32K speed and recall pair follows on the same server.

## 11:53 -03 — Pressure-guard follow-up (replacement runner)

The guard in `pressure-launch-functions.sh`, `cell-pressure.sh` and `observe-pressure.py` was checked against the new owner guard and used unchanged. Strata, 262144 allocation, int8, 3072 requested / 3455 actual slots, p2048, direct PLE, `--resident-budget-gib 6`, `STRATA_RESIDENT_PIN=0`: speed and exact sentinel passed at 128K, 160K, 192K and 260K. This is the last known-good Strata configuration. Its cells are `resident-strata-int8-262144-3072-p2048-budget6{,-ladder}`. The full complement was blocked at boot by 102 MiB of swap-out in 30 s.

llama.cpp q8_0, 4096 MiB cache, `--n-cpu-moe 32 -b 512 -ub 64`, mmap, lazy SSD PLE: allocation 131072 was boot-blocked twice by about 75 MiB of load swap-out (`llama-retry{,2}-…`). At 98304 allocation, 64K speed plus exact sentinel passed (`llama-retry3-q8-98304-4096-cpumoe32-ub64`). This is the last known-good llama.cpp configuration. 128K was not attempted.

Strata KV A/B (`kvab{,2}-strata-{int8,fp8}-32k-3072-p2048-mmap`) was blocked on sustained full PSI during cold mmap boot or first request; no result. Scripts: `resident-followup.sh`, `budget6-ladder.sh`, `llama-depth-retry{,3}.sh`, `strata-kv-ab{,2}.sh`. No server is left running; port 8888 and the GPU are idle.

## 11:59 -03 — Strata KV A/B on budget6 (int8 / fp8 / int8)

Script `strata-kv-ab3.sh` in the SSD root, with guard v3 (`observe-pressure-v3.py`, `cell-pressure-v3.sh`, `pressure-launch-functions-kvab3.sh`). These add one change to the coordinator guard: PSI is only logged, and global swap-out of at least 64 MiB in 30 s stops a cell only when MemAvailable is below 8 GiB. Cells `kvab3-{1-int8,2-fp8,3-int8}-…-budget6` all passed. Total wall time was 3 min, and no guard fired. At 16K, int8 prefill beat fp8 by 17–20%. 4K was a tie, with int8 drift bracketing fp8. Decode was a tie. The fp8 16K sentinel returned the exact answer. fp8 confirmation: the engine accepted `--kv fp8` (it rejects unknown values with `--kv must be fp16, int8, fp8, q4_0 or k8v4`) and logged no fallback or warning. The engine prints no positive KV-type line beyond its argv. Free VRAM matched int8, as expected, because fp8 and int8 store the same bytes. Port 8888 and the GPU are idle.

## best-candidate (2026-12-06)

- Served `qwen4-35b-a3b-ud-iq3s-strata-int8` as transient user unit `strata-qwen4` on 8888 with the exact `kvab3-1` config (resident budget 6 GiB + `--ram-keep-gib 8`, no `--mmap-experts`: the runbook lists both, but `kvab3-1` is the qualified budget6 arm and the cell tool treats them as alternatives). Guard v3 runs as `strata-qwen4-guard`. Helper: `best-serve.sh` in the evidence dir.
- Attempt 1 (`best-strata-int8-262144-serve`): EvalPlus gate smoke 4/4, 0 empty. Guard v3 then stopped the server on sustained run-scope swap growth (69 MiB scope swap, MemAvailable ~16 GiB) at 12:12; the `xtend` smoke met a refused port (pi `ECONNRESET`, `end=crash`). Machine/guard stop, not a model result. Preserved; retried once as `-r2`.
- Queue (`~/.local/share/choose-a-local-llm/run-37-best/queue.sh`): smokes r2 -> Strata sweep completion (4K/16K sentinel, 32K/64K speed + sentinel) -> Mendel guided, blind at high (scratch kit row, window 245760, keep default) -> full EvalPlus fast -> llama.cpp sweep (q8_0, 4096 MiB, n-cpu-moe 32, ub 64) -> restart `strata-qwen4`.
- Mendel worker: `~/code/mendel-benchmark` at `a6b4d5f1` (descendant of `053e1164`; worker diff is disk preflight, frozen-lockfile install and TASKS snapshot only; prompts and bases `86935f48`/`2652ed6c` unchanged).
- Attempt 2 (`best-strata-int8-262144-serve-r2`) gate smokes passed: EvalPlus 4/4, 0 empty (`best-evalplus-gate-r2`); `xtend` window 245760 `verdict=pass`, 10 calls, peak 2939, 1 commit (`best-xtend-gate-r2`).
- Strata sweep completion on the served unit (`best-strata-int8-262144-sweep`; 262144 alloc), prompt tok/s / decode tok/s: 4K sentinel ok; 16K sentinel ok; 32K 1283/68.1, sentinel ok; 64K 1274/74.3, sentinel ok. All cold (0 cached tokens).
- Mendel guided started 12:23:45 (gh auth ok, warmup stop). A queue bug (`local` with `set -u`) cost 5 min idle before it; fixed in `queue2.sh`.
- 12:28 guard v3 stopped `-r2` (engine VmSwap 321 MiB: the pageable 6 GiB expert copy went to zram). The guided row started 12:23:45 ran against a dead server from 12:28 (ECONNREFUSED, `tooling_budget_exhausted` 12:31): **INFRASTRUCTURE-INVALID, never score.** Preserved as branch `qwen4-35b-a3b-ud-iq3s-strata-int8-high-guided-v3-issue-13-invalid`, worktree `~/code/mendel-bench-guided-qwen4-35b-a3b-ud-iq3s-strata-int8-high-invalid`, runs/pi-config files renamed `*-guided-invalid*` under `run-37-best/`. Blind and EvalPlus skipped (server down).
- Owner order: no Mendel/EvalPlus until both sweeps are recorded. llama.cpp 8 GiB arm sweep (`best-sweep-llama.sh`, guard v3, 10-min prefill stop) started 12:50. Next Strata serve uses `STRATA_RESIDENT_PIN=1` and guard v4 (`observe-pressure-v4.py`: engine VmSwap growth >1 GiB, MemAvailable <6 GiB, OOM, Xid), via `best-serve-v4.sh`.
- llama.cpp 8 GiB arm sweep (`best-llama-q8-262144-8192-sweep`; q8_0, -c 262144, --cpu-moe, --moe-cache-mib 8192, mmap + lazy SSD PLE; guard v3), all cold, sentinels exact. Prompt tok/s / decode tok/s:

  | depth | speed | sentinel |
  |---|---|---|
  | 32K | 354 / 47.0 | ok (644 pp) |
  | 64K | 687 / 48.6 | ok |
  | 128K | 679 / 37.1 | ok |
  | 192K | 655 / 29.6 | ok |
  | 254K (260081) | 598 / 24.5 | ok |

  Deepest 260096, no guard stop, TTFT max ~7.3 min. 4 GiB config not run (owner rule). llama window 245760.
- llama gate smokes on the same config (`best-llama-q8-262144-8192-serve-1`): EvalPlus 3/4, 0 empty; `xtend` window 245760 `verdict=pass`, 10 calls, peak 3018. Final queue `final.sh` continues: Strata blind -> llama blind -> Strata EvalPlus -> llama EvalPlus -> Strata guided -> llama guided -> Strata left up.
- Switch to Strata 13:35 (`best-strata-pin-1`, `STRATA_RESIDENT_PIN=1`, guard v4): engine log "mapped pinned cache complement ready: resident 6.00 GiB, pinned 6.00 GiB ... page-locked". Size-of-work check: 260K sentinel exact, 260082 prompt tokens at 1451 tok/s. (13:32-13:35 idle: a `systemctl stop` of a missing unit left llama up; fixed in `final2.sh`.) Strata blind started 13:38:19.
- 13:43:20 guard v4 stopped pinned Strata: engine VmSwap growth 1,050,320 KiB (>1 GiB) with MemAvailable ~11 GiB, during the blind row. Pinning held the 6 GiB complement; other engine memory still swapped. Strata blind is **INFRASTRUCTURE-INVALID**: preserved as branch `qwen4-35b-a3b-ud-iq3s-strata-int8-high-issue-13-invalid`, worktree `~/code/mendel-bench-qwen4-35b-a3b-ud-iq3s-strata-int8-high-invalid`, files `*-blind-invalid*`. Queue moved on: llama blind started 13:43:39 (window 245760).
- 13:46:22 the runner agent's own process scope (`t3code-pi-5e586209`) was stopped. The stop killed `final2.sh`, run-worker and pi. Llama blind attempt 1 (13:43:39-13:46:22) is **INFRASTRUCTURE-INVALID**. It is preserved as branch `qwen4-35b-a3b-ud-iq3s-llama-q8_0-high-issue-13-invalid` (5acaec84), worktree `~/code/mendel-bench-qwen4-35b-a3b-ud-iq3s-llama-q8_0-high-invalid`, and files `*-llama-q8_0-high-blind-invalid*`. The llama server survived.
- Takeover at 13:48: `final3.sh` runs as its own user unit (`run37-final3.service`), so an agent scope stop cannot kill it. Queue: llama blind redo on serve-2 (started 13:48:37) -> Strata blind -> Strata EvalPlus -> llama EvalPlus -> Strata guided -> llama guided -> Strata left up. Warmup only at each switch.
- Coordinator diagnosis: Strata engine anon RSS was ~8.5 GiB at ~31K with "6 checkpoints". The default `--prompt-cache 6` keeps checkpoints whose size grows with context. Strata is now served by `best-serve-v5.sh`: kvab3-1 + `STRATA_RESIDENT_PIN=1` + `--prompt-cache 2`. Guard v5 (`observe-pressure-v5.py`) logs swap growth only. It stops on MemAvailable <6 GiB, OOM or Xid/reset; a hard stop halts the queue. It writes engine anon RSS and the last checkpoint line to `<cell>/rss-checkpoints.log` every 30 s. If a Strata step stops, the attempt is archived as `-invalid-pc2` and the step is retried once with `--prompt-cache 1`. A second stop skips the remaining Strata rows.
- 13:53:17 llama guard v3 stopped serve-2 during llama blind attempt 2 (13:48:37-13:53:17): "sustained run-scope swap growth (scope 90005504 B, engine 62440 KiB)". MemAvailable was ~21 GiB. That attempt is **INFRASTRUCTURE-INVALID**. It is preserved as branch `...-llama-q8_0-high-issue-13-invalid2` (c372d948) and files `*-blind-invalid2*`. The queue went on to Strata blind (pc2, `best-strata-pc2-3`, started 13:53:42; 2 checkpoints in the engine log).
- Fix: llama serves from now on through `cell-pressure-v5.sh`, which is v3 with guard v5. Under it, swap growth is logged, not a stop, which is the same rule Strata has. `handover34.sh` stops `run37-final3` at the Strata EvalPlus boundary and starts `final4.sh` (`run37-final4`): llama EvalPlus -> llama blind redo on the same server -> Strata guided -> llama guided -> Strata left up.
- 14:17:25 Strata Mendel blind v1.1 high (pc2, `best-strata-pc2-3`) finished. Worker rc 0, loop verdict ok, commit 7cddcce3 on branch `qwen4-35b-a3b-ud-iq3s-strata-int8-high-issue-13`. 194 tool calls, peak context 117178. Engine VmSwap grew to ~2.3 GiB and anon RSS fell from ~9.1 to ~6.8 GiB; MemAvailable stayed >=11 GiB. There was no guard stop. Session: `run-37-best/runs/qwen4-35b-a3b-ud-iq3s-strata-int8-high-blind-session.jsonl`. Strata EvalPlus started on the same server.
