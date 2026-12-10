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
