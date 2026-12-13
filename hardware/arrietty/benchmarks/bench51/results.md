# Run 51 results

Swift Qwen4-35B-A3B `Q4_K_XL`, Strata 0.1.77, int8 KV, `xhigh`. One
section per block, in run order. Every number names its method tool and
version.

## swift-prep

- Strata 0.1.77 Control tools; sha256sum from coreutils.
- Trunk `c94074c4…1ed1e6` (24.1 GB); pack `swift-qwen4-q4-k-xl` (782 MB); profile `2d2b771d…a292c` (81,944 bytes).
- Sources and MTP runtime verified (see `state.md`).
- Deviation: none.

## swift-scout-32k

- Identity: Strata 0.1.77, Swift pack, trunk `c94074c4…`, int8 KV, `--max-context 32768`, `--expert-cache 3391` (3,738 engine slots), `xhigh`, smoke `benchmarks/evalplus-smoke.py` (repo commit `4ecb2d62` branch `run51`).
- Results (smoke, 4 problems, 16384 max tokens, 0 empty in all three):

| Candidate | Free VRAM loaded | Passed | Empty | Completion tokens | Wall |
|---|--:|--:|--:|--:|--:|
| nodraft | 3,673 MiB | 4/4 | 0 | 2,660 | 63.1 s |
| MTP K5 | 2,529 MiB | 4/4 | 0 | 2,286 | 46.0 s |
| DFlash2 K6 | 3,135 MiB | 4/4 | 0 | 1,835 | 41.1 s |

- `LARGEST` = MTP K5 (least free VRAM among the passing drafter candidates).
- Deviation: `nodraft` needs `--spec 2` (engine rule for native packs).
