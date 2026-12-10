# Run 42 results

Partial, in progress. Only the `int8-depth-sweep` block has data. Values are from `state.md`, "Runner record". Nothing is published.

## int8-depth-sweep (Qwen4-35B-A3B GSQ-RCO IQ3_XXS, `--kv int8`, 3.430 GiB expert cache)

| alloc | prompt target | cold input | prefill tok/s | decode tok/s | min free VRAM | recall | verdict |
|--:|--:|--:|--:|--:|--:|--:|--|
| 262144 | 260096 | 260082 | 2347.8 | 80.0 | 5469 MiB | 3/3 | clean |
| 327680 | 325632 | 325593 | 2115.7 | 76.1 | 4711 MiB | 3/3 | clean |
| 393216 | 391168 | 391122 | 2115.3 | 62.1 | 3955 MiB | not completed | stopped by host-pressure guard |

Binary search between 327680 and 393216 is pending. No ceiling is selected. No EvalPlus or simulator(mendel) results yet.
