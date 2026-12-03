# Run 34 state

Planned 2026-12-02. No block has started. Plan approved by the owner
2026-12-03; started unattended overnight.

## Coordinator preparation

- All model files fetched and hashed during planning
  (`results/dry-run.md`, `results/sweeps/`).
- Pending rows and pi entries for `inkling-2-mini-ista-iq3s` and
  `inkling-2-mini-ud-q3kxl`: on `master` before the run starts.

## Start gate

The coordinator's sweep queues 2 and 3 hold the GPU until their systemd
units `inkling-sweeps2` and `inkling-sweeps3` are inactive and
`scratchpad/inkling2mini/dry/queue3.status` (main checkout) ends with
`queue exit`. Do `machine-setup` meanwhile; then end the turn and let
the wake paths return until the gate opens.

## ISTA KV pin (coordinator rule, 2026-12-03)

From queue 3's SMOKE lines in `queue3.status`
(`ista-q8-c131k-smoke`, `ista-f16-c98304`, `ista-f16-c65536`):

1. The f16 arm is `ista-f16-c98304` if it loaded with every speed cell,
   else `ista-f16-c65536`.
2. If the f16 arm passes more smoke problems than q8_0: `ista_kv = f16`,
   `ista_c` = that arm's `-c`, `ista_window` = its deepest clean cell
   rounded down to 4096.
3. If q8_0 passes more: keep the q8_0 values below.
4. On a tie: f16 (owner: f16 can hold quality q8_0 loses), as in 2.
5. If no f16 arm loaded: q8_0.

Record the pick with the SMOKE lines here, then start `ista-tool-smoke`.

## Derived values

Format `NAME = value (source)`. The coordinator fills the planning
values from `results/sweeps/README.md` before the run.

- `ista_kv = q8_0` until the KV pin; no `-ot`, default `-ub`
- `ista_spec = none` (sweeps: DSpark n2/n3 no gain at 4K-32K, slower at 64K, +1.4 GB VRAM; ngram-mod within 2% at 4K and 64K, its 32K cell is a corpus-repeat artifact)
- `ista_c = 131072` (sweeps; queue 2 tests 163840 and 196608 on build 12909)
- `ista_window = 126976` (clean 130048 at 45.0 tok/s)
- `uq3_kv = q8_0`, no `-ot`, default `-ub` (sweeps `uq3-q8-c65536-b12909`; 96K OOM)
- `uq3_spec = none` (DSpark did not pay on ISTA)
- `uq3_c = 65536` (sweeps)
- `uq3_window = 61440` (clean 64512 at 47.4 tok/s)

## Run start (agent, 2026-12-03)

- Worktree: `/home/irae/code/choose-a-local-llm-run34`, branch `run34` at `9c7d3e46` (master).
- HOOK: none. The webhook task (`scheduled-task:2d44b19b-…`) was deleted on the coordinator's order (webhook URLs need T3 Connect). The 20-minute heartbeat is the only wake path.
- Heartbeat: `scheduled-task:7c394f9c-829c-49b5-9f43-39ec8005b884`, interval 1200000 ms, bound to this thread.
- Start gate: NOT met as written. Units `inkling-sweeps2` and `inkling-sweeps3` do not exist, and nothing is running. `scratchpad/inkling2mini/dry/queue3.status` does not exist. `queue2.status` ends with `queue exit` at 2026-12-03T01:35:12Z. `queue3.sh` (mtime 22:33 local) has no run record. The coordinator must say whether queue 3 was cancelled, never started, or is held elsewhere.
- Queue 3 never started (the sweep runner missed it). Coordinator launched it at 2026-12-03T01:37:25Z as unit `inkling-sweeps3` (`systemd-run --user --collect --same-dir scratchpad/inkling2mini/dry/queue3.sh`). Status: `scratchpad/inkling2mini/dry/queue3.status`. The router is inactive.
- ISTA KV pin: pending. Applied at `queue exit`, from queue 3's SMOKE lines.
- GPU at start: RTX 5060 Ti, 975 / 16311 MiB used (1Password GPU processes only).

## machine-setup (agent, 2026-12-03)

- `tools/preflight.sh` exit 1, saved in `results/machine-setup/preflight.txt`:
  - `ok`: gpu-free, little-snitch, reboot, gh-auth, pi-version (1.7.0).
  - `fix login-items`: a macOS check (`tools/mac-services.sh`). Not applicable on this Linux machine; not run.
  - `ask apps`, `ask wired-limit`, `ask memory`: no machine file at `~/.config/choose-a-local-llm/machine.md`, no `iogpu.wired_limit_mb` (macOS). Not applicable; not run.
  - `warn claude-auth`: the Claude login cannot be read. Reported to the coordinator; the run goes on.
- Binary: `~/.local/share/mise/installs/llama-cpp/12909/llama-server`, `version: 1.1.0-dev (build 12909, commit 04586184c)`.
- SHA-256 verified: ISTA `8a3515374c3cd9b65a1677b17e805bb1e32df8e98756e5f0d2fe1837d62aa4cb`, uq3 `e2d03e8c92ac21cff0e3309b95f40dfd27d1825184f0d2bc09db249797273639`. Both match the fixed identity.
- Versions: pi 1.7.0; llama-benchy 0.4.0. gh: logged in as `irae`.
- Memory: 25.4 GiB available of 31.1 GiB. Swap 25.6 of 31.2 GiB free.
- Disk: `/` 231G, 218G used, **12G available (95%)**. Owner decision needed before any model fetch or large cache write.
- Facts: `results/machine-setup/facts.txt`, `sha256.txt`.

## Deviations
