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
