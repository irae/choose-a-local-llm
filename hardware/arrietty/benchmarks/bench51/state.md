# Run 51 state

## Coordinator notes (2026-12-13)

- **Approval:** the owner approved Run 51 on 2026-12-13: Swift
  Qwen4-35B-A3B `Q4_K_XL` on Strata, `xhigh` only, one reading of every
  step of the new-model order, by the book.
- **Disk at planning:** root 40 GB free before the trunk eviction; the two
  old trunks and packs free about 41 GB more.
- **Downloads done by the coordinator:** the `Q4_K_XL/` folder (shard 2 is
  a hardlink of the Unsloth blob) and the small `tokenizer-compat/` files
  of `ukisai/Swift-Qwen4-35B-A3B` for `llama-benchy --tokenizer`.
- **Run-local tool:** `$RUN_DIR/tools/recall.py`, SHA-256 `38ad177f…7545`,
  checked against the Run 42 corpus before launch (calibration ok).
- **GPU and port 8888** free at planning; no other run active.

## Derived values

## Runner record
