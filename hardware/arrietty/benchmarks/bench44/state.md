# Run 44 state

## Coordinator notes (2026-12-10)

- Owner approved Run 44 on 2026-12-10, after Run 39 and Run 43 closed.
- Amended 2026-12-10 (owner): goal is every data point of one curve per
  engine on its best config. Order: strata-dflash2-wide, basalt-gaps,
  llama-gaps, strata-gaps, ista-int8-gaps. `--fit-max-tokens` dropped (did not
  avoid the 400s at 483,328/491,520; not part of the curve config).
- Strata limit accepted at 196,608 (owner, 2026-12-10); no Strata depth
  search in this run. Fill points were added in the later amendment.
- Deferred to HANDOFF, not in this run: Strata 0.2.28 regression test,
  newer llama.cpp, EvalPlus and Mendel.

## Runner record

### Run identity and amendment

Run 44 ran on `run44` in the assigned worktree. Owner amendment `b5246c06` changed the goal to complete curves. Owner addition `83c73e43` (cherry-picked as `a247ca76`) added `ista-int8-gaps`; the conflicting bench45 changes were excluded. The reopened basalt search used heartbeat `scheduled-task:a320438e-abf1-4be7-baea-b399369e5ec9`, disabled at final close.

Scratch: `$HOME/.cache/choose-a-local-llm/runs/run44/`. Guard v6 copy SHA-256 verified as `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`.

### basalt-gaps — complete

Basalt 0.7.2, Qwen4-35B-A3B NVFP4 pack rev `4fb875b2`, DFlash2 width 6, int8 KV, expert cache auto, direct PLE. No `--fit-max-tokens` for the curve. Run 43's pack SHA was verified. Run 43 data supplies 4K/32K/64K/128K and the previous limit bracket: 475,136 allocation clean; 524,288 allocation recall failed. The amended Run 44 limit is recorded below. Run 44 measured only the listed fill points and 64K comparison prompt. Every Run 44 row had cached tokens 0, tier-3 count 0, and at least 787 MiB free VRAM.

| point | allocation | actual input | prefill tok/s | decode tok/s | min free VRAM MiB | min MemAvailable MiB | PSI some avg10 max | tier 3 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 24K | 131,072 | 23,478 | 8,797.9 | 193.5 | 813 | 4,770 | 4.54 | 0 |
| 64K comparison | 131,072 | 64,483 | 9,850.9 | 158.8 | 813 | 3,625 | 0.01 | 0 |
| 96K | 131,072 | 97,118 | 9,129.3 | 176.7 | 813 | 3,063 | 1.52 | 0 |
| 192K | 196,608 | 191,034 | 8,040.0 | 91.7 | 787 | 2,799 | 0.00 | 0 |
| 320K | 327,680 | 322,780 | 6,802.0 | 107.9 | 787 | 2,609 | 0.00 | 0 |

The limit remains 475,136, bounded by the known 524,288 recall failure. The initial amended-run attempts at 491,520 and 483,328 used `--fit-max-tokens` and were admission refusals; they are recorded in scratch only, not curve cells. Scratch result: `basalt-gaps/points.jsonl`.

### strata-dflash2-wide — complete; strata_config = MTP K5

Strata control/engine 0.1.77 (Strata 0.2.29), Q4_K_XL, int8 KV, 3,391 expert cache. DFlash2 K6: 129,085 input, 2,272.8 prefill, 81.8 decode tok/s, 318/530 proposals accepted, effective width 6, 0 cached tokens, 0 expert-file blobs, 2,034 MiB free VRAM. K8: 129,085 input, 2,275.7 prefill, 90.2 decode tok/s, 354/572 proposals accepted, effective width 8, 0 cached tokens, 0 expert-file blobs, 2,026 MiB free VRAM. Both were below the 112.7 tok/s selection threshold (107.3 × 1.05), so `strata_config` remains MTP K5. Scratch results: `strata-dflash2/df-k6-128k/summary.json` and `df-k8-128k/summary.json`.

### strata-gaps — complete

Strata 0.1.77 MTP K5, int8 KV, expert cache 3,391, allocation 131,072. Existing Run 39 cells (do not repeat): 4K, 32K, 64K, 128K; verified limit 196,608, with 262,144 not starting. Run 44 fill points: 24K actual input 22,283 (target 23,552), prefill 2,270.6 and decode 92.7 tok/s; 96K actual input 95,740 (target 97,280), prefill 2,315.3 and decode 85.1 tok/s. Both used 512 output tokens, 0 reused tokens, 0 expert-file blobs, at least 1,231 MiB free VRAM; minimum MemAvailable was 8,203 and 8,223 MiB respectively. The 24K prompt was short of target by 1,269 tokens; it is retained as measured and was not repeated. Scratch: `strata-mtp/mtp-k5-fill-{24k,96k}/summary.json`.

### llama-gaps — complete

Official llama-server 1.1.1-dev (build 13007, commit `8f50b1db9`), Run 39 config unchanged: Qwen4-35B-A3B GGUF UD-Q4_K_XL, embedded MTP K2, context 262,144, q8_0 KV, `-np 1`, `-ncmoe 40`. Prediction fell back to 98,304 because the available-RAM slope was unusable: 32K scout minima were 2,660–2,884 MiB; the 127,132-input speed cell minimum was 2,978 MiB.

| point | actual input | prefill tok/s | decode tok/s | output | min free VRAM MiB | min MemAvailable MiB | read bytes delta MiB | swap-in delta |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 24K | 22,033 | 511.4 | 40.83 | 512 | 6,765 | 2,868 | 765 | 971 |
| 64K | 64,558 | 515.5 | 37.60 | 512 | 6,765 | 2,771 | 1,806 | 4,448 |
| 81,920 limit | 79,915 | 517.5 | 35.80 | 512 | 6,765 | 2,966 | 2,018 | 18,418 |

At 81,920 allocation, 50% recall was strict pass (1/1; contained the code). The next rung, 90,112, failed on two guard stops (minimum MemAvailable 1,386 and 1,443 MiB). The 98,304 rung also failed on two guard stops (1,878 and 1,260 MiB). Thus the verified limit is 81,920. The guard-stop attempts at 90,112 and 98,304 are not rerun. The measured file-read deltas are recorded; expert-file attribution was not available in llama metrics. Scratch: `llama-gaps/points.jsonl`, `rungs.jsonl`, `summary.json`.

### ista-int8-gaps — complete

ISTA-DASLab Qwen4-35B-A3B-GSQ-RCO-GGUF, IQ3_XXS shard 1, BF16 n-gram PLE, Strata control/engine 0.1.77, int8 KV, no drafter, 3,115 expert slots / 3,512 MiB cache, `--max-context 262144`, `--prefill 2048`, no-prefill-borrow, prompt cache on, conversation cache 0, all arena settings 0. Run 42 corpus checksum verified. The seven cold xhigh speed probes all used 128 output tokens, 0 cached tokens, 0 draft tokens, 0 file-tier expert blobs, and at least 5,469 MiB free VRAM.

| point | target | actual input | prefill tok/s | decode tok/s | min free VRAM MiB | min MemAvailable MiB | swap used delta KiB | PSI some avg10 max |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 4K | 2,048 | 1,992 | 1,345.9 | 84.8 | 5,469 | 9,703 | -8 | 0.92 |
| 24K | 22,528 | 22,493 | 2,893.8 | 99.6 | 5,469 | 9,631 | -36 | 0.62 |
| 32K | 30,720 | 30,672 | 2,875.4 | 93.3 | 5,469 | 9,625 | -176 | 0.27 |
| 64K | 63,488 | 63,448 | 2,785.4 | 96.2 | 5,469 | 8,729 | -2,268 | 0.08 |
| 96K | 96,256 | 96,220 | 2,736.7 | 99.5 | 5,469 | 9,335 | -128 | 0.00 |
| 128K | 129,024 | 128,972 | 2,689.2 | 94.7 | 5,469 | 9,297 | -32 | 0.00 |
| 192K | 194,560 | 194,534 | 2,555.5 | 95.5 | 5,469 | 8,782 | -10,700 | 0.00 |

All seven points are clean. The server and v6 guard were stopped after the last point; RTX and port 8888 are released. Engine version matches Run 42. Scratch: `ista-int8/points.jsonl`, per-point `cells/<depth>k/complete.json`, `server.log`, `memory.csv`, and `pressure.jsonl`.

### retry-sweep — complete

No unresolved owner-dependent rows remained. All recoverable llama guard stops were retried within the block; retries and final pressure failures are recorded above. No cell with a result was repeated.

### Reopened basalt limit search — complete

Coordinator curve check reopened `basalt-gaps` because earlier 491,520/483,328 attempts used `--fit-max-tokens`. The valid search used the exact Run 43 config without the flag, allocation as rung, and prompt target allocation minus 4,096. At 491,520, speed measured 6,612.0/92.7 tok/s and recall was strict 1/1, but SwapFree fell 168,388 KiB; checklist rule 7 invalidates speed/ceiling numbers with swap growth, so the rung fails. At 499,712 speed was 6,675.4/99.5 tok/s but recall was strict 1/3; it fails. Neither rung was rerun.

At 483,328, speed measured 6,517.2/91.2 tok/s on 481,814 input; recall was strict 2/3. Free VRAM minimum was 785 MiB, MemAvailable minimum 2,546 MiB, swap-used delta -2,772 KiB, PSI some avg10 max 0.36, tier-3 count 0, cached input 0. This rung passes. The bracket is 483,328 pass / 491,520 invalid-fail, exactly 8,192 tokens apart. Final `basalt_limit` is allocation 483,328. Scratch: `$RUN_DIR/basalt-limit/rungs.jsonl`, `summary.json`, and per-rung logs.

No retry-sweep item remained. RTX and port 8888 are released. The reopened heartbeat was disabled at close. No push or publication.
