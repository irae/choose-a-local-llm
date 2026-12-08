# Run 41 results

## Expert-cache curve — fixed allocation 262144 / target 260096

Strata v0.2.29 / engine 0.1.77; full pinned host arena, FP16 K/V,
`p2048`, direct PLE, no active drafts, `xhigh`, preserved thinking,
128 output tokens and zero prompt reuse. All eight tested cells passed the
prefill gate with positive effective `2048`; the parser found no startup or
later request-log downgrade. The common real-code corpus hash is
`3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`.
The target was 260096; the engine counted 260082 input tokens in every cell.

| Actual GPU cache | Requested / actual slots | Actual expert bytes | Prefill / decode tok/s | TTFT (s) | Min free VRAM (MiB) | Gate |
|---:|---:|---:|---:|---:|---:|---|
| 1.144 GiB | 909 / 1039 | 1,228,464,128 | 1672.9 / 74.9 | 155.52 | 5323 | matched p2048 |
| 2.287 GiB | 1817 / 2077 | 2,455,724,032 | 1739.3 / 83.7 | 149.62 | 4161 | matched p2048 |
| 3.430 GiB | 2725 / 3115 | 3,682,951,168 | 1809.2 / 91.5 | 143.88 | 2989 | matched p2048 |
| 4.572 GiB | 3632 / 4152 | 4,909,039,616 | 1841.1 / 91.3 | 141.38 | 1821 | matched p2048 |
| 5.716 GiB | 4541 / 5191 | 6,137,503,744 | 1902.3 / 93.4 | 136.83 | 649 | matched p2048 |
| 5.816 GiB | 4620 / 5281 | 6,244,671,488 | 1908.5 / 94.3 | 136.39 | 547 | matched p2048 |
| 5.913 GiB | 4698 / 5371 | 6,349,512,704 | 1911.6 / 94.8 | 136.17 | 447 | matched p2048 |
| 6.011 GiB | 4776 / 5460 | 6,454,722,560 | 1913.4 / 93.1 | 136.04 | 347 | matched p2048 |

The selected cache is **3.430 GiB actual** (3115 slots, 3,682,951,168
expert bytes): the smallest matched point above 90% of both safe peaks
(1913.4 prefill / 94.8 decode tok/s). The 90% floors are 1722.1 / 85.3
tok/s; the selected point reaches 1809.2 / 91.5 with 2989 MiB minimum free.
No p2048 speed cliff or downgrade was observed. The next ~100 MiB actual
step was projected below the 300 MiB headroom floor and was not launched.
No capacity-failure cell was attempted.

Host/scope memory, paging deltas, PSI, exact cache bytes, request timings and
prefill-gate receipts are in
`/home/irae/bench-evidence/run41/output/expert-cache-curve-v1/cache-curve.tsv`.
The full-range plot, upper-edge zoom and selection receipt are alongside it.
The first two Control profiles accidentally shared an engine log destination;
the original combined log and per-cell extraction provenance are retained in
their evidence directories. All remaining per-cell logs are isolated.

## FP16 depth sweep — selected cache, escalating allocation

Locked the selected 3.430 GiB actual cache (3115 slots / 3,682,951,168
expert bytes), full host arena, FP16 K/V, direct PLE and `p2048`. Only
`--max-context` changed across allocations. Speed probes used `xhigh`, 128
tokens and zero prompt reuse; each depth had a separate thinking-off,
64-token exact sentinel. The 260096 speed point reuses the matching cache
curve receipt at allocation 262144. All 16 sentinels returned
`DUNE-3145-EMBER`; every direct request passed the effective-p2048 gate,
reported zero cached prompt tokens and zero draft tokens, and kept the arena
VMA at 12,110,307,328 bytes.

| Allocation / target | Actual speed prompt | Prefill / decode tok/s | Sentinel prompt | Exact | Min free VRAM (MiB) |
|---:|---:|---:|---:|:---:|---:|
| 262144 / 4096 | 4082 | 1349.2 / 98.9 | 4086 | yes | 2989 |
| 262144 / 16384 | 16380 | 2098.8 / 104.4 | 16384 | yes | 2989 |
| 262144 / 32768 | 32751 | 2075.5 / 100.8 | 32754 | yes | 2989 |
| 262144 / 65536 | 65529 | 2034.7 / 99.5 | 65533 | yes | 2989 |
| 262144 / 98304 | 98287 | 1981.2 / 101.1 | 98290 | yes | 2989 |
| 262144 / 131072 | 131072 | 1942.6 / 97.8 | 131061 | yes | 2989 |
| 262144 / 163840 | 163840 | 1913.3 / 99.5 | 163827 | yes | 2989 |
| 262144 / 196608 | 196591 | 1873.0 / 97.9 | 196598 | yes | 2989 |
| 262144 / 229376 | 229375 | 1849.3 / 95.9 | 229361 | yes | 2989 |
| 262144 / 260096 | 260082 | 1809.2 / 91.5 | 260087 | yes | 2989 |
| 294912 / 292864 | 292847 | 1778.7 / 86.5 | 292850 | yes | 2299 |
| 327680 / 325632 | 325616 | 1748.4 / 86.7 | 325622 | yes | 1611 |
| 360448 / 358400 | 358396 | 1716.1 / 84.9 | 358388 | yes | 923 |
| 368640 / 366592 | 366591 | 1710.4 / 82.7 | 366572 | yes | 751 |
| 376832 / 374784 | 374778 | 1707.3 / 84.7 | 374782 | yes | 579 |
| 385024 / 382976 | 382965 | 1696.7 / 85.8 | 382959 | yes | 407 |

The final 8K refinement stopped at allocation 385024 / target 382976 with
407 MiB minimum free VRAM and 85.8 decode tok/s. The next allocation,
393216, was not started: the pinned FP16 KV slope projected only 269 MiB
free, below the 300 MiB floor. This is a safety stop, not a measured OOM,
recall failure, speed cliff, or model-window limit. The 1,048,576-token
advertised context limit was not reached.

Across the requests, minimum `MemAvailable` was 10134.789 MiB; maximum full
PSI avg10 was 4.58%. Scope swap and engine `VmSwap` remained zero, while
host paging deltas were nonzero (largest paired `pswpout`: 1402 pages).
Per-request host paging, PSI, RSS, PLE I/O, corpus hashes, actual cold input,
cache, arena, request, gate, and memory evidence is retained in
`/home/irae/bench-evidence/run41/output/fp16-depth-sweep-v1/depth-sweep.tsv`
and its per-cell directories. The offline verifier passed all 16 points:
`depth-sweep-validation.json`.

## Pending

The FP16 depth sweep is complete. Continue with the two coding smokes, then
full `xhigh` EvalPlus and blind/guided `xhigh` Mendel; after those blocks,
run `high` EvalPlus and both `high` Mendel rows. Follow the runbook gates,
do not repeat the completed smokes or depth sweep, and close with
`retry-sweep`.
