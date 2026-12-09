# Run 39 results

The queue and qualification gates are in [AGENT.md](./AGENT.md); launch,
evidence paths, and the pause handoff are in [state.md](./state.md).

## q4xl-strata: XL/int8 ladder checkpoint

Qwen4-35B-A3B UD-Q4_K_XL, pinned revision
`85a51187d937d87d799be9a10fa30732ee31432c`, Strata control 0.2.28 / CUDA
engine 0.1.75.1; one slot, int8 KV, p2048, 262144 allocation, direct SSD
PLE, adaptive VRAM cache and pinned resident-RAM complement. Largest exact
recall point: 196,592 tokens. At 260,080 tokens, the sentinel included extra
prose and failed exact match. Speed sweep was retained, but host page-outs
increased during the ladder, so treat speed figures as non-clean pending
coordinator review. No EvalPlus smoke or score has run. Owner-directed pause
was taken at this completed-block checkpoint; exact next action and restore
command are in `state.md`.

## q4xl-strata: explicit-cache MTP width scout at 131072

Qwen4-35B-A3B UD-Q4_K_XL, Strata Control 0.2.29 / CUDA engine 0.1.77,
int8 KV, p2048, one slot, xhigh, fixed 512-token speed probes, zero prefix
reuse. The 262144 auto-cache fit is invalid: it left expert file-tier reads.
The matched 131072 allocation uses explicit `--expert-cache 3391`, estimated
from 7,443 MiB divided by the pack's 2,301,952-byte maximum blob stride. It
actually resolves to 3,738 slots / 7,443 MiB, distinct from the 3,739-slot
auto-fit result. Both MTP and control arms pin 12.65 GiB of expert RAM; all
probes had 0 expert-file blobs and 0 reused prompt tokens. Minimum sampled
free VRAM was 1,185 MiB (MTP K8); the 300 MiB gate passed throughout. No
higher context depth is qualified by this scout.

Decode tok/s, MTP / drafting-off control, by prompt (actual inputs 4,081,
4,112, 32,750 and 32,788 tokens):

| K | samples per arm | 4K real code | 4K edit | 32K real code | 32K edit | geometric-mean speedup |
|--:|--:|--:|--:|--:|--:|--:|
| 2 | 1 | 85.0 / 68.8 | 101.4 / 64.8 | 94.9 / 73.1 | 90.4 / 69.8 | 1.343x |
| 3 | 1 | 90.0 / 66.9 | 109.8 / 75.7 | 99.9 / 75.2 | 87.7 / 74.4 | 1.322x |
| 4 | 1 | 93.7 / 68.9 | 100.1 / 77.5 | 112.4 / 74.1 | 90.6 / 69.1 | 1.367x |
| 5 | 3 | 88.1 / 67.5 | 107.6 / 77.7 | 114.5 / 74.6 | 90.9 / 69.9 | 1.378x |
| 6 | 3 | 84.8 / 67.2 | 104.8 / 76.8 | 121.8 / 73.1 | 99.1 / 69.3 | 1.422x |
| 7 | 1 | 79.0 / 67.1 | 103.1 / 77.6 | 100.3 / 74.0 | 84.9 / 70.3 | 1.265x |
| 8 | 1 | 76.4 / 67.4 | 95.0 / 78.3 | 111.3 / 74.3 | 83.7 / 66.9 | 1.267x |

The geometric mean uses each prompt's MTP/control ratio. K5 and K6 values are
means of three independently booted matched samples per arm; single-sample
widths are scout-only. K6 leads overall, with 1.422x geometric-mean speedup
and positive gains on all four prompts. K5 is the runner-up at 1.378x. Full
prefill, TTFT, wall-time, proposal/acceptance, residency, VRAM and guard data
remain in the Run39 scratch JSON/logs; MTP K2–7 cells are
`~/.cache/choose-a-local-llm/runs/run39/q4xl-mtp-k<K>-ctx131072-n3391/`,
controls use the matching `q4xl-control-k<K>-ctx131072-n3391/` cells, and
K5/K6 repeats are in the corresponding `*-repeat2-*` and `*-repeat3-*`
cells. K8's first matched pair is in `q4xl-mtp-k8-ctx131072-n3391/` and
`q4xl-control-ctx131072-n3391/`. The sweep logs are
`~/.cache/choose-a-local-llm/runs/run39/sweep-k2-k7.log` and
`sweep-repeat-k5-k6.log`.

Verdict: resident explicit-cache fit and 4K/32K MTP width scout passed the
safety and placement gates. This is preliminary speed evidence: host-wide
`pswpout` rose by 23,624 pages (~92 MiB) across the recorded cells, while
per-process `VmSwap` and the Run39 cgroup `memory.swap.current` remained 0.
Host used-swap readings ranged about 3.0–5.1 GiB during the interval, then
returned to about 3.0 GiB used at close. Mark rates pending the coordinator's
speed-validity review. No greedy parity, exact-recall ladder, quality or
coding smoke was run. Coordinator review/choice is required before any
64K/128K depth work; 192K and near-260K remain unqualified. No site or
published data changed.

## q4xl-strata: K2–5 matched repeat scout (scout 2, 131072)

Same Strata Control 0.2.29 / CUDA engine 0.1.77 and explicit `--expert-cache 3391` (3,738 slots / 7,443 MiB), int8 KV, p2048,
one slot, xhigh, fixed 512-token probes, zero prefix reuse. Three alternating repeats per arm, 24 cells in all. Every probe had
0 file blobs and 0 reused tokens. MTP probes accepted drafts; control probes offered none. Min sampled VRAM was 1,231 MiB.
Mean decode tok/s, MTP / drafting-off control:

| K | 4K real code | 4K edit | 32K real code | 32K edit | geometric mean |
|--:|--:|--:|--:|--:|--:|
| 2 | 81.5 / 67.5 | 94.6 / 75.3 | 100.5 / 74.6 | 86.1 / 68.8 | 1.265x |
| 3 | 88.2 / 67.2 | 103.7 / 76.6 | 105.9 / 74.6 | 90.0 / 69.8 | 1.343x |
| 4 | 92.2 / 67.7 | 102.3 / 76.2 | 104.4 / 74.4 | 96.9 / 70.2 | 1.372x |
| 5 | 93.8 / 66.6 | 104.6 / 72.0 | 114.8 / 73.2 | 91.0 / 72.7 | 1.415x |

Verdict: speed scout only. K5 and K4 lead, with K5 ahead by about the repeat spread (~0.1x). K6 is not in this matrix.
Scout 1 had K6 at 1.422x, so the top width is not settled. No greedy parity, exact recall, quality or depth above 131072 has run.
Coordinator selection is required. Evidence: `~/.cache/choose-a-local-llm/runs/run39/scout2-*`, `sweep-scout2-k2-5.log`.
Engine-logged defaults (prefill CPU share, adaptive expert-cache defaults) are flagged for coordinator speed-validity review.

## q4xl-llama: scout(llama-mtp-k1-5), partial and provisional

Official llama-server b13007 (`8f50b1db9`), snapshot `252c8a4e…` (shard 1 `df7f699d…`,
shard 2 `419b9385…`), `-c 262144 -np 1 -ncmoe 40 -ngl 99 -fa on -ctk q8_0 -ctv q8_0
--load-mode none --reasoning-effort xhigh`, embedded `draft-mtp --spec-draft-n-max K`
against `--spec-type none`. Same four probes as Strata (4K/32K, real code and edit,
512 output, zero reuse). Decode tok/s is the engine's `predicted_per_second`.
Geomean speedup is over the four probes, MTP mean over reps against off mean.

| K | n MTP / n off | MTP tok/s (4K RC, 4K ed, 32K RC, 32K ed) | off tok/s (same order) | geomean speedup | draft acceptance | max read_bytes Δ per probe | max pswpin Δ per probe |
|--:|--:|---|---|--:|--:|--:|--:|
| 1 | 1 / 1 | 36.6 34.6 34.2 30.2 | 31.4 31.4 27.3 28.4 | 1.14x | 0.81 | 1225 MiB | 3813 |
| 2 | 3 / 3 | 39.4 35.8 39.7 33.8 | 31.0 30.6 28.6 28.6 | 1.25x | 0.71 | 1176 MiB | 2858 |
| 3 | 3 / 3 | 35.0 31.9 40.1 32.3 | 31.3 31.5 28.8 29.0 | 1.15x | 0.59 | 1337 MiB | 68192 |
| 4 | 2 / 2 | 29.6 29.3 45.6 31.2 | 31.9 31.4 28.9 25.9 | 1.13x | 0.53 | 831 MiB | 12072 |
| 5 | 1 / 1 | 28.9 25.2 41.0 31.1 | 31.7 30.6 27.4 27.8 | 1.06x | 0.47 | 1064 MiB | 19964 |

Status: **partial, provisional**. 20 of 22 planned arm cells completed. Missing: MTP K=4 rep 3 and
its off control (two host-memory stops). K=4 has n=2; K=1 and K=5 have n=1. Per-probe numbers
are in `llama-k1-5-table.txt` under the run scratch.

Residency caveat (not met reliably): llama-server held about 21 GB of expert and dense weights
as shared memory (load-mode none), with the PLE shard mapped. Every probe shows file reads
(`read_bytes` delta up to about 1.4 GB at 32K) and swap-ins (`pswpin` delta up to 68k pages). On
the K=4 rep 3 retry, MemAvailable fell to 0 at 32K and systemd-oomd killed the unit (33.4 GB of
33.4 GB, swap over 90%). The llama.cpp residency gate is therefore not met. The 6.7 GB of VRAM
sat unused, which points to too many CPU-resident expert layers.

Strata results for the same run are in the sections above, measured on `669b6a05…` with
`STRATA_ROUTE_TAIL_SKIP=0` verified in the child env.

## q4xl-strata: width matrix, depth and summary

Matched cache 3391 (3,738 slots / 7,443 MiB), 131072, int8 KV, p2048, one slot, xhigh.
Geomean speedup over the matched off control.

| config | 4K RC | 4K ed | 32K RC | 32K ed | speedup (gm) | reps |
|---|--:|--:|--:|--:|--:|--:|
| off | 67.3 | 75.0 | 74.2 | 70.4 | 1.00 | 12 |
| MTP K=2 | 81.5 | 94.6 | 100.5 | 86.1 | 1.26 | 3 |
| MTP K=3 | 88.2 | 103.7 | 105.9 | 90.0 | 1.35 | 3 |
| MTP K=4 | 92.2 | 102.3 | 104.4 | 96.9 | 1.38 | 3 |
| MTP K=5 | 93.8 | 104.6 | 114.8 | 91.0 | 1.40 | 3 |
| DFlash2 K=2 | 79.0 | 93.4 | 88.1 | 81.8 | 1.18 | 1 |
| DFlash2 K=3 | 82.5 | 104.3 | 98.4 | 96.1 | 1.31 | 1 |
| DFlash2 K=4 | 85.8 | 98.3 | 108.0 | 92.9 | 1.33 | 3 |
| DFlash2 K=5 | 84.9 | 106.6 | 102.9 | 90.2 | 1.35 | 3 |
| lookup cap 3 | 68.4 | 75.7 | 75.6 | 70.8 | 1.00 | 1 |
| lookup cap 4 | 67.4 | 70.6 | 71.4 | 73.5 | 0.99 | 1 |
| lookup cap 5 | 69.2 | 75.9 | 72.7 | 72.3 | 1.01 | 1 |

Depth (n=1, matched off each), 65,527 and 129,085 tokens, 512 output:

| arm | 64K tok/s (speedup) | 128K tok/s (speedup) |
|---|--:|--:|
| MTP K=5 | 79.9 (1.16x) | 107.3 (1.43x) |
| MTP K=4 | 81.4 (1.24x) | 102.1 (1.36x) |
| MTP K=3 | 93.6 (1.36x) | 88.4 (1.17x) |
| DFlash2 K=5 | 93.6 (1.39x) | 99.5 (1.36x) |
| DFlash2 K=4 | 90.0 (1.36x) | 104.8 (1.45x) |

Best single-probe decode seen on the matched 131072 cache: 114.8 tok/s (MTP K=5, 32K real code).
Rates above are provisional: host paging was observed during the Strata matrix.
