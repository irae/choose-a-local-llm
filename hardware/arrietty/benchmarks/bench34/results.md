# Run 34 results

Planning data: `results/dry-run.md`, `results/sweeps/`. Block results
follow as they land.

## Reference: the daily driver on this card

Qwen3.8-27B ISTA IQ3_S-mtp (`qwen3.8-27b-ista-q8`), q8_0 KV, no drafter,
xhigh, `-c 65536`. Source: `data/setups/rtx-5060ti-16gb/models.json`,
bench17 (speed, build of 2026-09, tg256), bench21 (EvalPlus).

| depth | pp t/s | tg t/s |
|---|---|---|
| 4096 | 898 | 29.4 |
| 24576 | 836 | 25.9 |
| 64512 | 710 | 21.1 |

- VRAM 14.8 GB; ceiling 65K on this card.
- EvalPlus base/plus 0.976/0.933 (8192 budget), 175 min.
- Simulator(mendel): guided 85, blind 91, both 8/8, window 61440.

Compare a new row with these, and name the build and tg length beside
each speed: run 34 uses build 12900 and tg128.
