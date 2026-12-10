# Run 44 results

Run 44 fills the speed-depth gaps for Basalt, llama.cpp, Strata and ISTA int8. Engine versions matched the earlier curves.

## Basalt — Qwen4-35B-A3B NVFP4, DFlash2 6, int8 KV

Basalt 0.7.2. The best-tested config remains DFlash2 width 6, with expert cache auto and direct PLE. The final limit is allocation 483,328. Run 44 ran the reopened search without `--fit-max-tokens`; target prompt was allocation minus 4,096.

| point | allocation | actual input | prefill tok/s | decode tok/s | output | free VRAM min MiB | MemAvailable min MiB | tier-3 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 4K (Run 43) | 131,072 | existing Run 43 result | existing Run 43 result | existing Run 43 result | 128 | — | — | 0 |
| 24K | 131,072 | 23,478 | 8,797.9 | 193.5 | 512 | 813 | 4,770 | 0 |
| 32K (Run 43) | 131,072 | existing Run 43 result | existing Run 43 result | existing Run 43 result | 128 | — | — | 0 |
| 64K comparison | 131,072 | 64,483 | 9,850.9 | 158.8 | 512 | 813 | 3,625 | 0 |
| 64K (Run 43) | 131,072 | existing Run 43 result | existing Run 43 result | existing Run 43 result | 128 | — | — | 0 |
| 96K | 131,072 | 97,118 | 9,129.3 | 176.7 | 512 | 813 | 3,063 | 0 |
| 128K (Run 43) | 131,072 | existing Run 43 result | existing Run 43 result | existing Run 43 result | 128 | — | — | 0 |
| 192K | 196,608 | 191,034 | 8,040.0 | 91.7 | 128 | 787 | 2,799 | 0 |
| 320K | 327,680 | 322,780 | 6,802.0 | 107.9 | 128 | 787 | 2,609 | 0 |
| Limit | 483,328 | 481,814 | 6,517.2 | 91.2 | 128 | 785 | 2,546 | 0 |

The 320K allocation is 327,680. Other Run 43 points on the curve include 256K, 384K, 448K and 464K. At 483,328 recall was 2/3 strict. The next bracket rung, 491,520, had a strict 1/1 recall but SwapFree fell 168,388 KiB, which invalidates its speed/ceiling number; it is classified as a failed rung. Allocation 499,712 had recall 1/3 strict and failed. The bound is 8,192 tokens. All valid Run 44 cells had zero cached input tokens and zero tier-3 experts. The comparison 64K row is separate: the coordinator decides whether to plot it instead of Run 43's existing 64K cell.

## llama.cpp — Qwen4-35B-A3B GGUF UD-Q4_K_XL, MTP K2, q8_0 KV

Official llama-server 1.1.1-dev, build 13007 (`8f50b1db9`). Context 262,144, one slot, `-ncmoe 40`, exact Run 39 serving config. Prediction used the fallback 98,304 because host-memory minima did not give a useful slope: the 32K scout cells ranged from 2,660 to 2,884 MiB; the 127,132-input speed cell was 2,978 MiB.

| point | actual input | prefill tok/s | decode tok/s | output | free VRAM min MiB | MemAvailable min MiB | read bytes delta MiB | swap-in delta |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 4K (Run 39) | existing Run 39 result | existing | existing | 512 | — | — | — | — |
| 24K | 22,033 | 511.4 | 40.83 | 512 | 6,765 | 2,868 | 765 | 971 |
| 32K (Run 39) | existing Run 39 result | existing | existing | 512 | — | — | — | — |
| 64K | 64,558 | 515.5 | 37.60 | 512 | 6,765 | 2,771 | 1,806 | 4,448 |
| 81,920 limit | 79,915 | 517.5 | 35.80 | 512 | 6,765 | 2,966 | 2,018 | 18,418 |
| 90,112 | no speed result | — | — | — | — | 1,386 / 1,443 across two attempts | — | — |
| 98,304 | no speed result | — | — | — | — | 1,878 / 1,260 across two attempts | — | — |
| 128K (Run 39) | 127,132 | 518.1 | 29.89 | 128 | 6,759 | 2,978 | — | — |

The limit is allocation 81,920. Its 50% recall trial was strict (1/1; the code appeared). Two guarded attempts at 90,112 and two at 98,304 stopped under the 2 GiB pressure threshold. No interrupted rung was rerun after its result. The per-request read-byte deltas are recorded; llama metrics did not distinguish expert-weight reads from other file reads.

## Strata — Qwen4-35B-A3B UD-Q4_K_XL, MTP K5, int8 KV

Strata control/engine 0.1.77 (Control reports Strata 0.2.29), 3,391 expert cache, one slot. Run 44 compared DFlash2 at K6 and K8 against Run 39 MTP K5 at 128K. K6 decoded 81.8 tok/s (2,272.8 prefill); K8 decoded 90.2 tok/s (2,275.7 prefill). Neither exceeds the 112.7 tok/s selection threshold (5% above 107.3), so MTP K5 remains the chosen config. K6 effective width was 6; K8 effective width was 8. Both had 0 cached tokens and 0 file-tier expert blobs.

| point | actual input | prefill tok/s | decode tok/s | output | free VRAM min MiB | MemAvailable min MiB | file-tier expert blobs |
|---|---:|---:|---:|---:|---:|---:|---:|
| 4K (Run 39) | existing Run 39 result | existing | existing | 512 | — | — | 0 |
| 24K | 22,283 | 2,270.6 | 92.7 | 512 | 1,231 | 8,203 | 0 |
| 32K (Run 39) | existing Run 39 result | existing | existing | 512 | — | — | 0 |
| 64K (Run 39) | existing Run 39 result | existing | existing | 512 | — | — | 0 |
| 96K | 95,740 | 2,315.3 | 85.1 | 512 | 1,231 | 8,223 | 0 |
| 128K (Run 39) | 129,085 | 2,346 | 107.3 | 512 | — | — | 0 |
| 192K limit (Run 39) | existing Run 39 result | 2,189 | 51.5 | — | — | — | 0 |

Run 39 verified allocation 196,608 clean and found allocation 262,144 would not start. The 24K fill landed 1,269 tokens below its target; it is retained as measured and was not repeated. The 96K fill landed 1,540 tokens below target.

## ISTA — IQ3_XXS, int8 KV, no drafter

Run 42 supplies the 256K–688K curve and the verified 688K limit (704,512 allocated). Run 44 filled the seven shallow points on Strata control/engine 0.1.77, with the Run 42 profile at context 262,144 and 128 output tokens. All had zero cached tokens, zero drafts, zero file-tier expert blobs, and at least 5,469 MiB free VRAM.

| point | actual input | prefill tok/s | decode tok/s | output | free VRAM min MiB | MemAvailable min MiB | swap used delta KiB | PSI some avg10 max |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 4K | 1,992 | 1,345.9 | 84.8 | 128 | 5,469 | 9,703 | -8 | 0.92 |
| 24K | 22,493 | 2,893.8 | 99.6 | 128 | 5,469 | 9,631 | -36 | 0.62 |
| 32K | 30,672 | 2,875.4 | 93.3 | 128 | 5,469 | 9,625 | -176 | 0.27 |
| 64K | 63,448 | 2,785.4 | 96.2 | 128 | 5,469 | 8,729 | -2,268 | 0.08 |
| 96K | 96,220 | 2,736.7 | 99.5 | 128 | 5,469 | 9,335 | -128 | 0.00 |
| 128K | 128,972 | 2,689.2 | 94.7 | 128 | 5,469 | 9,297 | -32 | 0.00 |
| 192K | 194,534 | 2,555.5 | 95.5 | 128 | 5,469 | 8,782 | -10,700 | 0.00 |

All seven points are clean. Run 42 supplies the remaining deeper curve points and the 688K limit.
