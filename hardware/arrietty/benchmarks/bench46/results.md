# Run 46 results: qwen4-ista-iq3xxs-strata-int8

Allocation 262,144 for every scout cell. Strata 0.2.29 (control 0.1.77, engine 0.1.77). Host Pi 1.8.0.
Speed probes: cold, 128 output tokens, zero prefix reuse, the Run 44 ISTA prompt files (32K = 30,672 input tokens; 128K = 128,972 input tokens). Every cell below has reused 0, expert file reads 0.

## Block 1: drafter-scout (closed in part, see state.md)

| drafter | width | probe | prefill tok/s | decode tok/s | drafts offered / accepted | min free VRAM MiB | status |
|---|--:|---|--:|--:|--:|--:|---|
| none (Run 44, not re-run) | - | 32K | - | 93.3 | - | 5469 | baseline |
| none (Run 44, not re-run) | - | 128K | - | 94.7 | - | 5469 | baseline |
| DFlash2 | 4 | 32K | 2588.8 | 120.7 | 111 / 79 | 4951 | clean |
| DFlash2 | 4 | 128K, run 1 | 2678.0 | 152.0 | 105 / 80 | 4951 | clean |
| DFlash2 | 4 | 128K, run 2 | 2547.6 | 115.8 | 115 / 78 | 4951 | clean |
| DFlash2 | 5 | 32K | 2547.4 | 116.6 | 117 / 81 | 4939 | clean |
| DFlash2 | 5 | 128K, run 1 | 2679.3 | 151.1 | 109 / 82 | 4939 | clean |
| DFlash2 | 5 | 128K, run 2 | 2519.5 | 110.5 | 127 / 76 | 4939 | clean |
| MTP | 3 | 32K | 2570.8 | 121.7 | 100 / 77 | 4473 | clean |
| MTP | 3 | 128K | 2671.1 | 114.2 | 130 / 62 | 4473 | clean |
| MTP | 4 | 32K | 2555.2 | 108.2 | 150 / 77 | 4459 | clean |
| MTP | 4 | 128K | 2667.9 | 120.2 | 153 / 76 | 4459 | clean |
| MTP | 5 | 32K | 2566.6 | 107.8 | 176 / 83 | 4447 | clean |
| MTP | 5 | 128K | 2664.9 | 117.1 | 184 / 81 | 4447 | clean |

DFlash2 width 6 and 7 were not run: width 5 was not faster than width 4 at 128K (sweep rule). MTP width 2 was not run: width 3 was above the no-drafter 128K baseline. MTP width 6 and up were not run: width 5 was not faster than width 4.

**Repeats (DFlash2, top two within 3%).** Width 4 and width 5 differ by 0.6% on the first 128K run and by 4.7% on the second. Means at 128K: width 4 = 133.9 tok/s, width 5 = 130.8 tok/s (2.3% apart). The runbook decides on the mean, so **DFlash2 width 4** is the chosen drafter config.

**Winner rule.** 128K mean 133.9 tok/s is above 99.5 (94.7 × 1.05). 32K 120.7 tok/s is above 88.6 (93.3 × 0.95). Both pass.

**Variance flag.** The two runs of one width differ by about 35%: width 4 152.0 and 115.8; width 5 151.1 and 110.5. The second pair ran after a server collision (see state.md). Expert-cache hit rate was 0.91 in the first run and 0.85 in the second, and PCIe share was 0.059 and 0.112. Swap growth was 0 in every probe. Cause not found.

## Block 2: ceiling

Config: DFlash2 width 4 on the ISTA int8 base. Predicted start 663,552 allocated, from the min free VRAM at 262,144 (4951 MiB) and the Run 44 slope (about 0.0116 MiB per token).

| allocation | phase | input | prefill tok/s | decode tok/s | recall | min free VRAM MiB | swap growth KiB | verdict |
|--:|---|--:|--:|--:|---|--:|--:|---|
| 663,552 | speed | 659,396 | 1873.6 | 104.8 | - | 315 | 0 | - |
| 663,552 | recall | 659,394 | - | - | 1/3 (trial 1) | - | - | - |
| 663,552 | rung | - | - | - | 1/3 | 315 | 0 | **pass** |
| 671,744 | speed | 667,573 | 1870.4 | 93.2 | - | 219 | 0 | - |
| 671,744 | recall | 667,576 | - | - | 1/3 (trial 1) | - | - | - |
| 671,744 | rung | - | - | - | 1/3 | 219 | 0 | fail: free VRAM 219 MiB under 300 |

**Limit: 663,552 allocated. Bracket: 671,744 fails (free VRAM floor, 8,192 above the limit).** Input at the limit: 659,396 (allocation minus 4,096). Prefill at the limit about 1870 tok/s. Decode at the limit 104.8 tok/s.

Ceiling search: started 663,552 (predicted). It passed on the first rung, so the search went up in 8,192 steps. One failing rung ends it. No step-down was needed. Swap growth 0 on both rungs.

The limit rung's free VRAM was 315 MiB, close to the 300 MiB floor. Its recall was 1 of 3 (trial 1 passed, so no further trials were needed).

## Block 3: curve (DFlash2 width 4, allocation 663,552)

Speed probes: cold, 128 output tokens, zero reuse, zero expert file reads, min free VRAM 315 MiB on every point, swap growth 0 on every point. Limit point (663,552, input 659,396) is the ceiling speed probe, not measured again.

| depth | input | prefill tok/s | decode tok/s | drafts offered / accepted | status |
|--:|--:|--:|--:|--:|---|
| 4K | 1,992 | 1341.1 | 123.9 | 108 / 78 | clean |
| 24K | 22,493 | 2899.4 | 153.5 | 105 / 80 | clean |
| 32K | 30,672 | 2822.3 | 130.3 | 115 / 71 | clean |
| 64K | 63,448 | 2810.0 | 144.3 | 105 / 72 | clean |
| 96K | 96,220 | 2739.3 | 133.3 | 124 / 73 | clean |
| 128K | 128,972 | 2670.0 | 152.6 | 106 / 81 | clean |
| 192K | 194,534 | 2568.7 | 142.6 | 109 / 75 | clean |
| 256K | 260,082 | 2453.7 | 121.2 | 124 / 72 | clean |
| 320K | 325,593 | 2342.4 | 151.2 | 102 / 84 | clean |
| 384K | 391,121 | 2246.5 | 139.2 | 107 / 80 | clean |
| 448K | 456,656 | 2152.8 | 106.8 | 115 / 71 | clean |
| 512K | 522,174 | 2072.0 | 111.5 | 103 / 73 | clean |
| 576K | 587,753 | 1997.3 | 106.8 | 122 / 69 | clean |
| 640K | 653,247 | 1931.8 | 106.2 | 119 / 76 | clean |
| 663,552 (limit) | 659,396 | 1873.6 | 104.8 | 103 / 75 | clean |

Decode runs 104.8 to 153.5 tok/s across the curve. The decode spread is large at every depth, and the two DFlash2 width 4 repeats at 128K (152.0 and 115.8) showed the same spread earlier. Cause not found; the cache-hit spread is an open note.

Raw: `results/curve.tsv`. Per-probe JSON: `output/curve/a663552/probe-*.json`.

## Block 4: evalplus-xhigh (DFlash2 width 4, allocation 663,552)

Request: temperature 0, `reasoning_effort` xhigh, `reasoning_budget_tokens` 8192, `EVALPLUS_MAX_NEW_TOKENS` 16384. Verified on the warmup request: reasoning and total tokens returned, the effort applied, the cap applied (engine cap and budget in the request).

| metric | value |
|---|--:|
| HumanEval base | 0.951 |
| HumanEval plus | 0.890 |
| problems | 164 of 164 |
| empty | 0 of 164 |
| forced (reasoning at the 8,192 budget) | 0 of 164 (max reasoning 5,594 tokens) |
| length cap | 1 (HumanEval/83: 1,475 completion tokens, 426 reasoning) |
| active wall time | 1,134 s (18.9 min) codegen, plus evaluate |

Gate for the Mendel block: base 0.951 is above 0.800. Pass.

`thinking-budget.py count` reported 69 forced: it matched a placeholder message, so that count is not used. Forced counts above come from reasoning tokens at the budget ceiling, as Run 45 did.

Raw: `output/evalplus-xhigh/finish.jsonl`, `output/evalplus-xhigh/evaluate.log`.

## Block 5: evalplus-high (DFlash2 width 4, allocation 663,552)

Request: temperature 0, `reasoning_effort` high, `reasoning_budget_tokens` 8192, `EVALPLUS_MAX_NEW_TOKENS` 16384.

| metric | value |
|---|--:|
| HumanEval base | 0.963 |
| HumanEval plus | 0.902 |
| problems | 164 of 164 |
| empty | 0 of 164 |
| forced (reasoning at or over the 8,192 budget) | 4 of 164 (max reasoning 8,209) |
| finish reasons | stop 164 |
| active wall time | 1,136 s (18.9 min) codegen |

Gate for Mendel high: base 0.963 is above 0.800. Pass.

Deviation: 4 answers used 8,192 or more reasoning tokens. One reached 8,209, slightly over the budget; the count is by reasoning tokens in the finish log.

Raw: `output/evalplus-high/finish.jsonl`, `output/evalplus-high/evaluate.log`.

## Block 6: mendel-blind-xhigh (DFlash2 width 4, allocation 663,552)

Sandbox attempt, `simulator(mendel)` blind v1.2 at base `5bc3d921`, pi 1.9.0 in the sandbox. Served alias = pi id `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2`, contextWindow 655,360.

| field | value |
|---|---|
| status | complete (end reason `complete`), not scored here |
| wall | 39 min (19:17 to 19:56 UTC) |
| tool calls | 255 total, 10 failed (`isError`) |
| peak context | 219,055 (`count-tool-calls.mjs`) |
| nudges | 1 model nudge (TASKS.md unchecked at 19:46), 0 tooling |
| compactions | 0 |
| loop verdict | ok, worst ratio 0.35 (thinking) |
| branch | `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-xhigh-blind-v1.2-issue-13` at `ac1ee50f`, bundle verified (sha1) |
| tarball | `mendel-blind-v1.2-5bc3d921.tar.zst`, SHA-256 `261fa279…` matched |

Evidence archive: `~/.local/share/choose-a-local-llm/evidence/run46/mendel-blind-xhigh-attempt1/` (9 allow-listed files, 284 KB, session gzip verified against the original line for line, and the git bundle). Raw events (132,636 lines) stay on the host only. No uncommitted patch. The sandbox work directory was removed by the worker after collection, so no separate sandbox Git metadata or TAP reports were left to archive.

Warning from the worker meta: the server context was unknown, so contextWindow 655,360 is unverified by the server.

Sandbox reset: run after the evidence check and the archive. Host key refreshed. Strict SSH passes, and the home holds only dotfiles.

## Block 7: mendel-blind-high (DFlash2 width 4, allocation 663,552)

Sandbox attempt, `simulator(mendel)` blind v1.2 at base `5bc3d921`, same served alias and Pi window as xhigh.

| field | value |
|---|---|
| status | complete (end reason `complete`), not scored here |
| wall | 26 min (20:04 to 20:29 UTC) |
| tool calls | 207 total, 6 failed (`isError`) |
| peak context | 104,829 (`count-tool-calls.mjs`) |
| nudges | 0 model, 0 tooling |
| compactions | 0 |
| loop verdict | ok, worst ratio 0.47 (tool call) |
| branch | `qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-high-blind-v1.2-issue-13` at `114516e7`, bundle verified |
| uncommitted patch | 1 file (TASKS.md), archived |

Evidence archive: `~/.local/share/choose-a-local-llm/evidence/run46/mendel-blind-high-attempt1/` (10 files, 168 KB, session gzip verified line for line, bundle and uncommitted patch). Raw events (51,441 lines) stay on the host only.

Sandbox reset after the archive, host key refreshed, strict SSH passes, home holds only dotfiles.

## Run 46 close

| item | result |
|---|---|
| chosen config | `qwen4-ista-iq3xxs-strata-int8` + DFlash2 width 4 |
| limit | 663,552 allocated, bracketed by 671,744 (fails on free VRAM 219 MiB) |
| curve | 14 depths clean, 4K to 640K, plus the limit point |
| EvalPlus xhigh | base 0.951, plus 0.890, 164/164, 0 empty, 0 forced, codegen 1,134 s |
| EvalPlus high | base 0.963, plus 0.902, 164/164, 0 empty, 4 forced, codegen 1,136 s |
| Mendel blind xhigh | complete, 255 calls (10 failed), peak 219,055 |
| Mendel blind high | complete, 207 calls (6 failed), peak 104,829 |
| Strata | control 0.1.77, engine 0.1.77 (Strata 0.2.29) |
| Pi | host 1.8.0; sandbox 1.9.0 |

Run 46 release: no Run 46 units active, GPU and port 8888 free, API key files deleted, sandbox reset and clean.
