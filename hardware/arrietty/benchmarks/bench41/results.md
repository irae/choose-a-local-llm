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

## Pending

FP16 depth sweep at the selected cache; the two coding smokes; full EvalPlus;
and blind plus guided Mendel at `high`. Run the scored `xhigh` blocks first,
then EvalPlus and both Mendel modes; do not repeat the completed smokes.
