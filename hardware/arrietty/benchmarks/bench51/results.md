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

## swift-drafter-climb (PLACEMENT 3391, WINDOW 188416)

- Identity: Strata 0.1.77, Swift pack, int8 KV, `--expert-cache 3391`, `--max-context 188416`, `llama-benchy 0.4.0` (`--pp 2048 --tg 128 --runs 1 --no-cache`), depths 4096, 32768, 65536.
- Results (tg tok/s, decode):

| Candidate | 4096 | 32768 | 65536 | Decision |
|---|--:|--:|--:|---|
| no drafter | 71.66 | 74.80 | 73.50 | reference |
| MTP K2 | 84.44 | 85.26 | 83.92 | faster |
| MTP K3 | 98.01 | 105.68 | 100.97 | faster |
| MTP K4 (mean of 2) | 106.11 | 109.75 | 92.95 | mixed, stop |
| DFlash2 K2 | 81.50 | 92.57 | 84.18 | faster |
| DFlash2 K3 | 82.01 | 85.00 | 78.19 | slower, stop |

- Winner: MTP K4 (`swift-qwen4-35b-a3b-q4xl-strata-mtp4`).
- Deviation: none.

### Overrule 3 (DEEP 131,072, MTP continues past K4)

| Candidate | 4096 | 32768 | 131072 | Decision |
|---|--:|--:|--:|---|
| no drafter | 71.66 | 74.80 | 65.41 | reference |
| MTP K2 | 84.44 | 85.26 | 72.25 | faster |
| MTP K3 | 98.01 | 105.68 | 86.63 | faster |
| MTP K4 | 106.11 | 109.75 | 104.24 | faster |
| MTP K5 | 87.96 | 97.81 | 93.37 | slower, stop |
| DFlash2 K2 | 81.50 | 92.57 | 73.70 | faster |
| DFlash2 K3 | 82.01 | 85.00 | 89.27 | faster |
| DFlash2 K4 | 87.77 | 89.44 | 99.43 | faster |
| DFlash2 K5 | 94.62 | 82.93 | 95.29 | mixed, stop |

- Winner: MTP K4. Summary: `output/swift-drafter-climb/summary2.json`.

## swift-mendel-blind-xhigh (attempt a1)

- Mendel blind v1.2, base `5bc3d921`, tarball SHA-256 `261fa279…`, pi 1.10.0, xhigh, MTP K4 at 204,800 (placement 3391), Strata 0.1.77, int8 KV.
- Score: **89/100**, 8 of 8 libraries (coordinator's scorer: Claude Opus 5.5 High). The receipt is `attempt-a1/score-receipt.md`, archived at `evidence/run51/swift-blind-xhigh-a1/`.
- Run: `complete`, 27.3 min, 186 tool calls (8 failed), 144 assistant messages, peak context 131,795 of 200,704, 0 compactions, 1 model nudge (not charged by the scorer: a Strata parser fault).
- Branch `…-run51-a1` at `f8810bba` in the Mendel repo.
- Guided block: skipped (blind at least 87).
- Deviation: the server exposes no `/props`; the window is the configured value.

## swift-placement

- Identity: Strata 0.1.77, Swift pack, int8 KV, no drafter (`--spec 2`), `--max-context 32768`, `llama-benchy 0.4.0`, `--pp 2048 --tg 128 --runs 1 --no-cache`, corpus `corpus-ext-v1.txt` (SHA-256 `4a3c5da5…`).
- Results (tok/s; from the benchy JSON):

| expert-cache | slots | 4K pp | 4K tg | 24K pp | 24K tg | min free |
|--:|--:|--:|--:|--:|--:|--:|
| 2048 | 2,258 | 2,145.5 | 42.07 | 2,151.7 | 53.8 | 6,565 MiB |
| 2725 | 3,003 | 2,331.6 | 55.01 | 2,295.1 | 64.31 | 5,083 MiB |
| 3391 | 3,738 | 2,039.7 | 70.88 | 2,394.7 | 65.72 | 3,623 MiB |
| 4096 | 4,514 | 2,241.8 | 71.01 | 2,600.9 | 76.04 | 2,079 MiB |

- `PLACEMENT=4096` (rule pick, see `state.md`).
- Deviation: none; start-up expert population on the warmup request is recorded in `state.md`.

## swift-common-window

- Identity: MTP K5 (`mtp-rt`), `--expert-cache 4096` (`PLACEMENT`), int8 KV, Strata 0.1.77, `recall.py` (SHA-256 `38ad177f…`, bundled Strata Python).
- Math: F32 985 MiB at 32,768; F64 567 MiB at 65,536; SLOPE 0.012756 MiB/token; WINDOW 73,728.
- Check at 73,728: recall pass on 1 of 1 request (target 69,632; prompt 69,614 tokens); minimum sampled free 415 MiB; swap no growth.
