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

### Session start (2026-12-13, runner)

- Heartbeat: schedule `scheduled-task:2c3de053-9813-42c2-98fe-40db893dff7a`, 1,200,000 ms, bound to this thread. Webhook wake: `scheduled-task:f760eda8-3ee0-40e2-9a8d-707330f393df`, URL in `$RUN_DIR/wake-url` (mode 600, never in git); one test POST delivered.
- Versions: `llama-benchy 0.4.0`; Strata engine `0.1.77`; `pi 1.8.0` (`/usr/bin/pi`, pacman package); mendel-benchmark `f0bb51a5`; local-llm-eval-tools `204acec`.
- Preflight (Linux host, no machine file): `ok` for hf-cache, models-volume, disk-space (home 83%, models 86%, Strata 83% before eviction), evidence-bloat, gpu-free (no llama-server, no mlx_lm, no LM Studio, no Docker), little-snitch (port 8888 closed), reboot, gh-auth, claude-auth (487 h), llama-benchy. Not applicable on Linux, recorded and not acted on: apps (no machine file), login-items (macOS `mac-services.sh`), wired-limit (sysctl), memory sysctl page-size line.
- Preflight `fix pi-version`: `1.8.0 -> 1.10.0` via `npm install -g`. Not run: `/usr/bin/pi` is a root-owned pacman package and the npm prefix is `/usr`, so the command needs root and would bypass pacman. Owner or coordinator action. No block before Mendel uses pi; Mendel blocks wait for it. Non-blocking; the GPU queue goes on.
- Starting memory: MemAvailable 23,577,156 kB; swap 3,943 MiB used of 8 GiB (SwapFree 4,351,972 kB). Judged by growth.
- GPU at start: RTX 5060 Ti, 2 MiB used, 15,909 MiB free, 0 % util. Port 8888 closed.
- Deviation: none.

### swift-prep — closed 2026-12-13

- Identity: Swift-Qwen4-35B-A3B `Q4_K_XL` (`ukisai/Swift-Qwen4-35B-A3B-GGUF` rev `660ec6cb…`), split by `qwen4_split_gguf.py` and packed by `iq_pack.py --compat-bf16` from Control 0.1.77. Profile by `write_uniform_profile`. Job `run51-prep`, exit 0. Output: `$RUN_DIR/output/swift-prep/`.
- Values:

| Item | Value |
|---|---|
| Trunk | `~/.local/share/strata/trunks/Swift-Qwen4-35B-A3B-Q4_K_XL-trunk40.gguf`, 24,125,225,984 bytes, SHA-256 `c94074c4b09912922a6efeeffd3f17af52443f8bfaa6ba57cb73e703ba1ed1e6` |
| Pack | `~/.local/share/strata/packs/swift-qwen4-q4-k-xl`, 782 MB |
| Profile | `~/.local/share/strata/profiles/swift-qwen4-q4-k-xl-40x256.bin`, 81,944 bytes, SHA-256 `2d2b771dcf90d3a9d56b0ebb4180717eade94adbf4392308dfe90782040a292c` |
| Source shards | both match the table |
| MTP runtime `ud-q4-k-xl-dec7/mtp-rt` | 5 of 5 files OK |
| Trunk eviction | old trunks and packs deleted; models dir kept |

- Pack log: 1021 tensors in the trunk, 252 served natively; 382 tensors converted (80 exact, 302 rounded, max error 0.00781); compat-bf16 302 tensors, 0.65 GiB.
- Strata disk after prep: 76% used.
- Tools: `qwen4_split_gguf.py`, `iq_pack.py`, `write_uniform_profile` from Control 0.1.77; sha256sum (coreutils).
- Deviation: none for this block. `pi 1.8.0` upgrade is pending (see Session start).

- Eviction (owner, 2026-12-13): deleted both old trunks and both old packs. Before and after listings: `output/swift-prep/eviction-before.txt`, `eviction-after.txt`. Strata disk 83% then 67%.
- Source SHA-256: both shards match the table (`output/swift-prep/sha256-sources.txt`).
- MTP runtime `ud-q4-k-xl-dec7/mtp-rt`: 5 of 5 files OK against `runtime.sha256`.
- Build: detached unit `run51-prep` (`output/swift-prep/prep.sh`, log `prep.log`); wake unit `run51-wake-prep`.
- Deviation: none.
