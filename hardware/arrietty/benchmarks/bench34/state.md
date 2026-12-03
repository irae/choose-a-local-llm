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

## Deviations
