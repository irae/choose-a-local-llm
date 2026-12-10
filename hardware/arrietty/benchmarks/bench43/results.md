# Run 43 results

Basalt v0.7.2, Qwen4-35B-A3B NVFP4 pack, `int8` KV, one slot, port 8888,
`--max-context 131072`. Speed only; quality is Run 44. Raw evidence and
decisions are in the [state](./state.md). Nothing here is published:
the coordinator writes `models.json` after the publish step.

## basalt-scout (done)

Decode tok/s, mean of all cells of each arm (`results/scout-summary.tsv`).
Geomean is the speedup against the mean of all `off` cells. Clamped
widths are not results (see [state](./state.md)): `mtp-s9`, `mtp-s10`,
`df2-s9`, `df2-s10` are shown for the record only.

| arm | cells | 4k real | 4k edit | 32k real | 32k edit | geomean vs off |
|---|--:|--:|--:|--:|--:|--:|
| off | 10 | 101.4 | 102.4 | 100.8 | 99.9 | 1.000 |
| mtp-s8 | 3 | 181.6 | 191.5 | 210.3 | 174.5 | 1.869 |
| mtp-s7 | 3 | 185.9 | 182.6 | 215.1 | 158.2 | 1.823 |
| df2-s6 | 3 | 178.0 | 196.9 | 202.1 | 166.7 | 1.833 |
| df2-s8 | 3 | 190.8 | 170.5 | 189.9 | 169.1 | 1.778 |
| mtp-s10 (clamped, record only) | 3 | 185.8 | 201.8 | 218.0 | 177.4 | 1.929 |
| df2-s10 (clamped, record only) | 3 | 177.5 | 178.4 | 202.1 | 150.4 | 1.742 |

Greedy parity, first pass (plain, 4K real code, temperature 0, 256
tokens): `mtp-s8` first diverges from `off` at character 47, `df2-s8`
at character 107. Not bitwise-equal.

## basalt-depth (done)

Mean decode tok/s over the repeats, 64K and 128K (`results/depth-cells.tsv`).
Speedup is against the `off` mean at the same depth.

| arm | 64K mean | 64K vs off | 128K mean | 128K vs off | repeats |
|---|--:|--:|--:|--:|--:|
| off | 95.9 | 1.000 | 96.1 | 1.000 | 11 |
| mtp-s8 | 155.8 | 1.625 | 160.7 | 1.672 | 3 |
| mtp-s7 | 160.5 | 1.673 | 171.9 | 1.789 | 3 |
| df2-s6 | 167.0 | 1.742 | 182.3 | 1.897 | 3 |
| df2-s8 | 160.2 | 1.671 | 179.7 | 1.870 | 3 |

`ceiling_config` = df2-s6 (mean 174.7 tok/s over six 64K and 128K repeats;
df2-s8 170.0). Spread of 128K for `mtp-s8` is 24.6% (135 to 175 tok/s),
so its mean is loose. Zero tier-3 experts in every cell.

## greedy parity with `--reproducible` (done, parity only)

| pair | first divergence |
|---|--:|
| off plain, two back-to-back boots | identical |
| off plain, earlier boot | char 249 |
| off plain vs off `--reproducible` | char 0 |
| off `--reproducible` vs mtp-s8 `--reproducible` | char 0 |
| off `--reproducible` vs df2-s8 `--reproducible` | char 0 |

No speculative arm matches `off` in either mode. Details and the limits
of this check are in [state](./state.md).

## basalt-ceiling (done)

`ceiling_config` = df2-s6, `--kv int8`, auto expert cache. Cold speed probe
and three strict recall trials per rung; see [state](./state.md) for the
rung table and the bisect.

| quantity | value |
|---|--:|
| ceiling (`--max-context` bound, last clean) | 475,136 |
| first refused (admission) | 483,328 |
| input tokens at ceiling | 474,993 |
| decode tok/s at ceiling | 97.8 |
| prefill tok/s at ceiling | 6,531 |
| min free VRAM at ceiling | 789 MiB |
| bounded by | engine admission (prompt plus thinking reserve), not memory |

First unclean rung on the ladder: 524,288 (recall 1/3). Rungs above it were
not run.

Budget-capped replies: every timed reply logged `thinking budget 240 tokens`
and hit it, so all speed numbers in this run describe capped replies.
