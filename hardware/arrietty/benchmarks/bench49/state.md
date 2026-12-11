# Run 49 state

## Coordinator notes (2026-12-11)

- **Approval:** the owner approved this run on 2026-12-11 (about 01:30
  -03): Mendel blind on four Qwen4 configs, one attempt each, then repeat
  rounds through the night to measure score variance. The owner may
  average the attempts or keep the best per config later.
- **Configs:** `qwen4-basalt-nvfp4-df2-s6-high` and
  `qwen4-ista-iq3xxs-strata-int8-df2-s4` (the two serving configs),
  `qwen4-ud-q4xl-strata-int8-mtp5` (best Unsloth Q4 on Strata: blind 92.5
  `xhigh`, against UD-Q4_K_M f16 at 77.5), and
  `qwen4-ud-iq3s-q8-moecache8g` (fastest llama.cpp curve: 69.3 tok/s at
  4K to 24.5 at 260K, against the UD-Q4_K_XL MTP K2 curve at 39.4 to
  35.8 limited to 81,920).
- **Sandbox:** reset and clean at the close of Run 48; check a clean home
  before the first attempt.
- **Host at planning:** GPU idle (2 MiB used), port 8888 free.

## Runner record
