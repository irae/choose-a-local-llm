# Run 52 results

Deterministic fast-mode EvalPlus (`STRATA_DETERMINISTIC=1`,
`STRATA_ADAPT_FETCH=0`) for six Qwen4 Strata rows, Strata 0.1.77. One row
per block.

| Block | Row | Effort | Base/plus | Forced | Empty | Wall | Evidence |
|---|---|---|---|--:|--:|--:|---|
| q4km-f16-high | `qwen4-ud-q4km-strata-f16` | high | 0.970/0.915 | 1 | 0 | 2258 s | `output/q4km-f16-high/` |
| iq3s-int8-high | `qwen4-ud-iq3s-strata-int8` | high | 0.957/0.909 | 0 | 0 | 2042 s | `output/iq3s-int8-high/` |
| ista-f16-xhigh | `qwen4-ista-iq3xxs-strata-f16` | xhigh | 0.951/0.884 | 4 | 0 | 2178 s | `output/ista-f16-xhigh/` |
| ista-f16-high | `qwen4-ista-iq3xxs-strata-f16-high` | high | 0.951/0.896 | 6 | 0 | 2090 s | `output/ista-f16-high/` |
| ista-int8-xhigh | `qwen4-ista-iq3xxs-strata-int8-xhigh` | xhigh | 0.970/0.915 | 1 | 0 | 2142 s | `output/ista-int8-xhigh/` |
| ista-int8-high | `qwen4-ista-iq3xxs-strata-int8-high` | high | 0.951/0.884 | 4 | 0 | 2102 s | `output/ista-int8-high/` |

## Quality, old against new

Strata 0.1.77, `STRATA_DETERMINISTIC=1`, `STRATA_ADAPT_FETCH=0`,
`STRATA_ROUTE_TAIL_SKIP=0`, no drafter, fast mode (8192 / 16384), one
full suite per row on a fresh server. New readings carry
`deterministic: true`.

| old/new | row | effort | KV | ctx | EvalPlus base/plus | forced | empty | wall |
|---|---|---|---|--:|---|--:|--:|--:|
| old | `qwen4-ud-q4km-strata-f16` | high | fp16 | 147456 | 0.945/0.896 | - | - | - |
| new | `qwen4-ud-q4km-strata-f16` | high | fp16 | 147456 | **0.970/0.915** | 1 | 0 | 2258 s |
| old | `qwen4-ud-iq3s-strata-int8` | high | int8 | 262144 | 0.976/0.927 | - | - | - |
| new | `qwen4-ud-iq3s-strata-int8` | high | int8 | 262144 | **0.957/0.909** | 0 | 0 | 2042 s |
| old | `qwen4-ista-iq3xxs-strata-f16` | xhigh | fp16 | 385024 | 0.976/0.915 | - | - | - |
| new | `qwen4-ista-iq3xxs-strata-f16` | xhigh | fp16 | 385024 | **0.951/0.884** | 4 | 0 | 2178 s |
| old | `qwen4-ista-iq3xxs-strata-f16-high` | high | fp16 | 385024 | 0.951/0.896 | - | - | - |
| new | `qwen4-ista-iq3xxs-strata-f16-high` | high | fp16 | 385024 | 0.951/0.896 | 6 | 0 | 2090 s |
| old | `qwen4-ista-iq3xxs-strata-int8-xhigh` | xhigh | int8 | 704512 | 0.963/0.902 | - | - | - |
| new | `qwen4-ista-iq3xxs-strata-int8-xhigh` | xhigh | int8 | 704512 | **0.970/0.915** | 1 | 0 | 2142 s |
| old | `qwen4-ista-iq3xxs-strata-int8-high` | high | int8 | 704512 | 0.957/0.909 | - | - | - |
| new | `qwen4-ista-iq3xxs-strata-int8-high` | high | int8 | 704512 | **0.951/0.884** | 4 | 0 | 2102 s |

Three rows moved up (`q4km-f16-high`, `ista-int8-xhigh`) or sideways
(`ista-f16-high` unchanged); three moved down (`iq3s-int8-high`,
`ista-f16-xhigh`, `ista-int8-high`). The ISTA fp16 pair is the one that
also changed prefill chunking: it ran on 512-token chunks because the
card had 1.4 GiB free at the chunk decision, while the old fp16 reading
ran on 2048-token chunks. The int8 rows fell back to 512-token chunks in
the old run too (Run 50), so only the fp16 pair differs there.
