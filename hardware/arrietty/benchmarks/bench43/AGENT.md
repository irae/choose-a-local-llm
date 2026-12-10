# Run 43: Qwen4 on Basalt (NVFP4 pack), drafter speed and context ceiling

Owner planned Run 43 on 2026-12-09. Goal: the highest decode tok/s
Basalt gives on this RTX 5060 Ti 16 GB, then the deepest `int8` context
for the fastest configuration. Speed only: EvalPlus and Mendel for Qwen4
are Run 44.

Do not start until Run 39 closes and releases the RTX and port 8888.
From the first action, arm a 20-minute heartbeat bound to the runner's
own T3 thread. **Launch every long job in the background** (transient
user systemd unit) and end the turn right after arming the wakeup; never
block the turn in the foreground. At each wakeup or step, check real
output growth, not process liveness, and post **one short line** in the
runner thread ([status lines](../../../../docs/agents/status-lines.md)).
Send the coordinator only completed block receipts or blocking
questions. Stop the timer on close.

- basalt-setup
- basalt-scout
- basalt-depth
- basalt-ceiling
- retry-sweep

## Start and commit flow

Read [checklist](../../../../docs/agents/checklist.md) and
[status lines](../../../../docs/agents/status-lines.md) once per session.
Resolve `WORKTREE_ROOT` per
[Worktree roots](../../../../docs/agents/standing-rules.md#worktree-roots)
and run `git worktree add -b run43 "$WORKTREE_ROOT/run43" master`; work
only there (`git branch --show-current` prints `run43`). Read
[state.md](./state.md) first on every start or resume.

Scratch: `RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run43`
(logs, requests, server output). Nothing under `/tmp`; nothing but the
HF weight cache on `/mnt/models`. At each block close update `state.md`
and `results.md`, commit only `hardware/arrietty/benchmarks/bench43/` on
`run43`, and send the receipt (branch, commit, table, deviations). Never
push or publish. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md) at
close.

## Fixed controls and gates

- **Engine (fixed):** Basalt **v0.7.2** release archive
  `basalt-v0.7.2-linux-x64.tar.gz` (83,105,208 bytes, SHA-256
  `2fea0afddfc95f6860628905c8001d6bb1e65e4514ff6e923c8cc241346aa04d`).
  No source build, no other version.
- **Weights (fixed):** `jesdga/Qwen4-35B-A3B-Basalt`, revision
  `4fb875b2d5464e9e0db9071a43d78f9786720b03`, file
  `Qwen4-35B-A3B-NVFP4.basalt` (34,384,266,513 bytes, SHA-256
  `09bc931b1a7b8e2544fcc2b9d8c567f72e778fd4b4cbad0d7c21f7a74e3d07c0`).
  NVFP4 routed experts, int8 dense, IQ4_NL n-gram table, MTP and
  DFlash2 drafters inside. Not the MXFP8 pack.
- **Serving (fixed):** one slot (`--max-running 1`), `--kv int8`,
  `--ple-io direct` (n-gram rows from SSD), `--expert-cache auto` and
  every other memory setting as shipped (`--ram-reserve-mib`,
  `--vram-reserve-mib`, `--mtp-window`, `--prompt-cache` defaults),
  `--host 127.0.0.1 --port 8888`, no vision. Drafting and prompt
  lookup as shipped (owner, 2026-12-09): do not pass `--suffix-draft`.
  Its documented default (3) fills a verify window from an earlier repeat
  in the context and stacks with the MTP or DFlash2 drafter; that stacked
  default is what this run measures; no lookup-off arms (owner: one
  dimension fewer). Record the start log's lookup
  setting and, per request, `timings.decode_windows` and
  `decode_window_tokens`, and say whether lookup windows occurred,
  including on the `--spec 0` control.
- **Quality-reducing settings off** ([common rules](../../../../docs/agents/common-rules.md),
  rule 5): never pass `--route-tail-skip`, `--route-prior` or
  `--relaxed-drafting`, and never set them in a config file. Record the
  effective argv and the start log's settings lines for every arm and
  confirm none is active. If one is reported on, stop and report.
- **Requests (fixed):** `xhigh`, verified on the resolved request and in
  the server log; temperature 1, top-p 0.95, top-k 20, min-p 0,
  preserved thinking; 512 output tokens for scout and depth probes;
  zero prefix reuse on every timed request (check cached prompt tokens).
- **Residency:** only n-gram rows may be read from the SSD. Expert
  blobs live in VRAM or RAM: `/metrics` `experts_map` must show no
  expert in tier 3 (file) during or after each probe. A file-tier expert
  makes that cell invalid; record it and stop the arm.
- **Safety:** keep ≥300 MiB measured free VRAM at peak. Run Linux guard
  v6 (`observe-pressure-v6.py`, SHA-256 `e663927b…c19a`, copy from
  `~/.cache/choose-a-local-llm/runs/run42/tools/`) beside every server:
  `MemAvailable` strictly below 2 GiB for 10 continuous seconds. OOM, Xid
  and GPU faults are separate stops. Record swap, PSI and paging deltas.
  Memory backoff: name the competing processes as the reason, keep the
  task queued, and re-check RAM every 10 minutes until it can resume
  ([common rules](../../../../docs/agents/common-rules.md)).
- Health and one discarded short warmup at each boot. A recoverable
  failure (dead server, killed cell) is retried at once inside its block.

## basalt-setup

Fixed: archive and pack pins above. Derived: disk free space.

1. Verify Run 39 closed: no Run 39 units active, RTX idle, port 8888
   closed. Run `tools/preflight.sh --disk-only` on the worktree, `$RUN_DIR`,
   `~/.local/share` and `/mnt/models`. Stop before any write would cross
   95% use.
2. **Pack:** `PACK=$(hf download jesdga/Qwen4-35B-A3B-Basalt
   Qwen4-35B-A3B-NVFP4.basalt --revision 4fb875b2d5464e9e0db9071a43d78f9786720b03)`
   into the default HF cache (no `--local-dir`, no `--cache-dir`). Check
   size and SHA-256. Start this download only when no timed work runs on
   the machine (SSD contention).
3. **Engine:** download the archive from the v0.7.2 GitHub release
   (`gh release download v0.7.2 -R jesdga95/basalt -p
   'basalt-v0.7.2-linux-x64.tar.gz'`), check SHA-256, and extract to
   `BASALT=~/.local/share/basalt/releases/0.7.2/` (coordinator choice:
   Basalt has no install default). Create the archive's `.venv` with
   Python 3.12 (`uv venv --python 3.12 "$BASALT/.venv"`) and install
   `requirements.txt` into it. **CUDA runtime comes from the system**
   (owner, 2026-12-09): the Arch `cuda` package in `/opt/cuda`, installed
   by the owner and updated with Omarchy system updates. Verify it is
   installed (`pacman -Q cuda`, CUDA 13.x) and that `ldd bin/basalt`
   resolves `libcudart.so.13` and `libcublas.so.13` from it; only if
   they do not resolve, set `LD_LIBRARY_PATH=/opt/cuda/lib64` in the
   serve wrapper. If `cuda` is missing or not 13.x, stop and report; never
   install packages, use `sudo`, or substitute pip CUDA wheels or another
   engine's bundled libraries. Driver 620.73.04 and glibc 2.44 meet the
   release's needs.
4. Run `bin/basalt --version` (or the start banner) and one plan-only or
   short start at `--max-context 131072` with defaults; record the
   engine commit, CUDA libraries loaded, expert cache slots, RAM tier
   bytes, `kv` line and VRAM reserve. Stop the server.
5. Stage requests: copy Run 39's probe bodies into `$RUN_DIR/requests/`,
   changing only the model id: `speed-4k-realcode`, `speed-4k-edit`,
   `speed-32k-realcode`, `speed-32k-edit` from
   `~/.cache/choose-a-local-llm/runs/run39/q4xl-control-ctx131072-n3391/requests/`,
   and `speed-64k`, `speed-128k` from `.../run39/depth-requests/`.
   Record SHA-256 of each staged file and the actual input tokens Basalt
   reports.
   > **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

Done: pack and archive verified, venv works, one clean start recorded.

## basalt-scout

Fixed: `--max-context 131072` (matches Run 39), the four 4K/32K probes.
Derived: effective draft width per arm, the top widths per drafter.

Arms (one server start each, matched settings, `--spec` sets the
verify-window width; the shipped default is 8):

- `off`: `--spec 0`
- `mtp-s6` … `mtp-s10`: `--drafter mtp --spec 6|7|8|9|10`
- `df2-s6` … `df2-s10`: `--drafter dflash2 --spec 6|7|8|9|10`

Owner, 2026-12-09: test the default and two steps on each side. Run 39's
K≤5 cap does not apply to Basalt. DFlash2 drafts a fixed block of 7, so
widths above 8 may be clamped: record the start log's effective width
and the per-request `acc`, `dl`, `accept_pos` and `decode_windows`. A
refused or clamped width is recorded as such and is not a result.

> **Replaced (owner, 2026-12-09):** do not copy this. Do not plan widths the engine caps; the `s9` and `s10` arms may be clamped. See [Never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09) and common rules, rule 12.

1. **First pass:** each arm once, all four probes, interleaving an `off`
   cell after every third drafter arm.

> **Replaced (owner, 2026-12-09):** do not copy this. Do not interleave `off` cells between arms; one no-drafter run per engine, configuration and depth serves every width. See [Never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09) and common rules, rule 12.

2. **Repeats:** for `off`, the best two widths of each drafter by
   geometric-mean decode speedup over the matched `off` cells, and both
   `spec 8` arms if not among them: three alternating repeats in total
   (first pass counts as one).

> **Replaced (owner, 2026-12-09):** do not copy this. Repeat only the top two candidates, and only when they are within noise. Compare them with the one no-drafter run, not with matched `off` cells. See [Never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09) and common rules, rule 12.

3. **Greedy parity:** at 4K real code, temperature 0, 256 tokens, compare
   token ids of `off` against `mtp-s8` and `df2-s8`. Basalt documents
   bitwise-equal greedy output; record identical or the first
   divergence.

Record per cell: actual input, prefill and decode tok/s (request
`timings`), acceptance, effective width, min free VRAM, expert slots,
RAM tier, tier-3 count, MemAvailable, PSI. In `results.md` give per-arm
means and geometric-mean speedup vs `off`. Write to `state.md`:
`depth_arms = off + top two widths per drafter` (by geometric mean
from the repeats).

## basalt-depth

Fixed: `--max-context 131072`, `speed-64k` and `speed-128k` probes.
Derived: `depth_arms` from `state.md`.

Run each `depth_arms` entry at 64K then 128K, **three alternating
repeats** each, with `off` cells interleaved. Same records as the scout.
In `results.md` give mean decode tok/s per arm and depth, speedup vs
`off`, and the spread. Write to `state.md`:
`ceiling_config = the drafting arm with the highest mean decode tok/s
over all 64K and 128K repeats` (ties: the lower width).

> **Replaced (owner, 2026-12-09):** do not copy this. Do not run three alternating repeats for every width with `off` cells interleaved; repeat only the top two within noise, against one no-drafter run per depth. See [Never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09) and common rules, rule 12.

## basalt-ceiling

Fixed: `ceiling_config` from `state.md`, `--kv int8`, auto expert
cache. Derived: max clean allocation.

Reuse Run 42's method and tools (adapt copies in `$RUN_DIR/tools/`;
do not edit Run 42 files): `~/.cache/choose-a-local-llm/runs/run42/scratch/`
(`ladder.py`, `rung_probe.py`, `rung_bisect.py`, `build_ext_corpus.py`)
and the corpora in `.../run42/output/int8-depth-sweep-v1/`
(`corpus-260096-speed.txt`, `corpus-ext-v1.txt`; verify each against its
`.sha256`). Model id and port change; nothing else.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

1. Rungs (`--max-context`): `262144`, `393216`, `524288`, `655360`,
   `786432`, `917504`, `1048576` (Basalt's Qwen4 maximum). Prompt target
   `alloc - 2048`.
2. Per rung: one cold speed probe (128 output tokens, `xhigh`, preserved
   thinking, zero reuse) and **three** cold thinking-off exact-sentinel
   recall trials (needles near 15%, 50%, 85%; distinct codes). Strict:
   the reply equals the code. `2/3` or `3/3` passes.
   > **Replaced (owner, 2026-12-09):** do not copy this. One recall trial per rung; three only after the first recall failure. See [Never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09).
3. A rung is clean when recall passes, decode is ≥8 tok/s, free VRAM at
   peak is ≥300 MiB, no expert is in tier 3, and the guards did not
   stop it. On the first unclean rung, bisect between the last clean and
   first unclean allocation on an 8,192 grid (Run 42's rule) until the
   bracket is ≤8,192. If 1,048,576 is clean, the model limit bounds it.
4. Record per rung: allocation, actual input, prefill/decode tok/s,
   recall `k/3`, min free VRAM, expert slots and RAM tier (auto cache
   shrinks as KV grows), MemAvailable, PSI, paging, stop reason.

Write to `state.md`: `ceiling_alloc`, what bounded it, and the speed at
the ceiling.

## retry-sweep

Only items that needed a human: refused permissions, owner decisions, an
owner-ordered stop. Everything recoverable was retried in its block.
