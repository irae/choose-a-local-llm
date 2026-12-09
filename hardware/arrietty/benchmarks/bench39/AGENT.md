# Run 39: Qwen4 Q4_K_XL on Strata and llama.cpp

> **Scope correction (owner, 2026-12-09):** Use the installed official
> Strata and llama.cpp binaries. Cap every new draft or lookup sweep at
> K=5. Keep the owner pause until told to resume and Run 42 has handed
> back the RTX.
> Resume `q4xl-strata` at the width scout, not the earlier MTP-only depth
> checkpoint. Keep the remaining queue in order and preserve the old
> results. Do not touch Run 42's inputs while it is active. After handback
> and archive checks, retire its derived trunk and pack before preparing
> XL; keep its weights and evidence.

Use the [runner checklist](../../../../docs/agents/checklist.md) and
[status lines](../../../../docs/agents/status-lines.md). Record a short
heartbeat every 20 minutes from startup. Use bounded detached jobs with
checkpointed evidence; a disconnected coordinator does not restart work.

- q4xl-strata
- iq3s-strata-384k
- q4xl-llama

## Start and commit flow

On resume, verify Run 42 closed and released the RTX and port 8888. Use
one Luna High runner, one RTX server at a time on loopback port 8888.
The Mac queue is independent.

The coordinator commits this kit on `master` and assigns an isolated
`run39` worktree based on that commit. Start by verifying the assigned
checkout (`git branch --show-current` must print `run39`) and reading
[`state.md`](./state.md). For a manual launch, the coordinator resolves
`WORKTREE_ROOT` per [Worktree roots](../../../../docs/agents/standing-rules.md#worktree-roots)
and runs `git worktree add -b run39 "$WORKTREE_ROOT/run39" master`.

At each block close, update `state.md` and `results.md` with the measured
settings, verdicts, evidence paths, and the next action. Commit only files
under `hardware/arrietty/benchmarks/bench39/` on `run39`. Report branch,
commit and any blocker to the coordinator; the coordinator verifies and
merges each block into `master`, appends scores/index entries, and updates
the site separately. Keep live logs and sessions in
`${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run39/`. Follow
[Evidence retention](../../../../docs/agents/evidence-retention.md) at
close. On resume, replace any legacy paths from `state.md` with the
[approved storage paths](../../../../docs/agents/standing-rules.md#run-storage).
No credentials in Git. Push or publish only with owner authorization. At close, verify the
handoff service and archive the final state before removing the worktree.

## Fixed controls and gates

- Follow [Speed & Memory](../../../../site/method/speed-and-memory.md),
  [Quality](../../../../site/method/quality.md) and [Agent
  Coding](../../../../site/method/agent-coding.md). Before launch, verify
  a free RTX/port, disk for the new trunk/pack and evidence, and the
  detached worker's actual `node`/`pnpm`/Pi PATH and `gh` authentication.
  Use the installed official prebuilt binaries. Do not install, upgrade
  or build an engine. Record builds and effective arguments.
- Use Qwen4-35B-A3B from `unsloth/Qwen4-35B-A3B-GGUF`, with the target
  and drafter pins in each block; no vision, one slot. Keep only
  PLE/n-gram SSD-backed (direct on Strata,
  verified lazy read on llama.cpp). All other weights must stay resident
  across VRAM and RAM. Distinguish expert-weight file reads from PLE and
  from boot I/O. On llama.cpp, a CPU-MoE flag or mmap alone does not
  establish residency; verify it under load or stop and report the blocker.
- Run health and one discarded short warmup at each boot. Qualify cold
  prefill/decode and exact recall once at the workload size per exact
  configuration; reuse the matching sizing point in the winning sweep.
  Keep at least **300 MiB** measured VRAM headroom at peak. Use Linux guard
  v6 (or its verified equivalent): `MemAvailable` strictly below 2 GiB
  for 10 continuous seconds, no inherited manual 8 GiB cutoff. OOM and
  GPU faults are separate stops. Record host swap/PSI, and stop if expert
  residency is lost or the engine silently changes effective settings.
- For XL scoring, verify `xhigh` from the harness mapping, resolved
  request and official runtime behavior, before starting scored runs.
  Reject a silent mapping to `high`; report it rather than score and
  label a different effort as `xhigh`. Keep temperature 1, top-p 0.95,
  top-k 20, min-p 0 and preserved thinking for matched speed probes; use
  128 output tokens for the final ladder, 512 for the drafter scout,
  zero prefix reuse, and a separate thinking-off exact sentinel. Record
  actual input depth, not only allocated context.
- **No coding smokes for Qwen4** (owner, 2026-12-09). Skip four-problem
  EvalPlus and `xtend` in all blocks. Keep server health, the discarded
  warmup, and speed/recall qualification. On the first full EvalPlus
  request, confirm the effective effort, temperature 0, and the
  reasoning/output caps. Keep the full EvalPlus 0.800 base gate and the
  verified Pi window of at least 46K for Mendel.
- Derive the Pi window from the newest clean speed/recall rung with
  output/template headroom. Use the assigned Mendel kit, with a worktree
  per row under the resolved
  Mendel root. Put Mendel output and Pi config under the run scratch path.
  Use a scoped watcher. Verify
  blind `v1.2` base `5bc3d921` and guided `v3.1` base `470429fc`. Enforce
  the 300-minute wall **per attempt**, apply evidence retention rules,
  and do not retry model timeouts. Report each completed row for
  independent Neon High scoring; do not overwrite an existing valid row.

## q4xl-strata

### Verify target and draft inputs

Use the exact `UD-Q4_K_XL/` files from Unsloth revision
`85a51187d937d87d799be9a10fa30732ee31432c` for the target trunk and PLE.
Use plain `hf download` with the configured cache. Verify size and SHA-256.

| File | Bytes | SHA-256 |
|---|---:|---|
| `Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf` | 24,719,106,144 | `c70ce391c1a6bb464837e52c5c5648292cb48b7ab38fb01b2238ed0676b97cb8` |
| `Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf` | 11,520,258,240 | `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` |

The [Dec 7 MTP update](https://huggingface.co/Qwen/Qwen4-35B-A3B/commit/e45bb9529f2e6c3f4c2c91984926a3e1619f296d)
changed the draft weights. [Unsloth's XL weight commit](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/commit/9bf175881f7277a5721b020e78d42b0983b07cb1)
grafted the update into `blk.40.*`. [Its script fix](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/commit/252c8a4e6592fd0e6e9a603f0230eb55eddcbe5c)
fixes HTTP range fetching; it is not a Strata trunk conversion. The
[official splitter](https://github.com/Niko1221/Strata/blob/ecd2427a19c254c3d8a15184c368dc3c2af7bb2c/docs/QWEN4_35B.md#2-the-trunk-view-and-the-pack)
drops `blk.40` before packing, and shard 2 has the same SHA-256 at both
revisions. Do not fetch another 24.72 GB shard just to make this trunk.
Rebuild the retired XL trunk and pack from the cached target in Strata's
default data directory after [Strata preflight](../../../../docs/agents/standing-rules.md#run-storage).
Keep one trunk. Do not graft into a cached GGUF, re-quantize the target,
or reuse another quant's pack.

Use released Strata v0.2.29, Control and CUDA engine 0.1.77, for all
scout arms. Set `BASE` to the verified cached XL shard 1. Use the bundled
Control tools ([source `c6957016`](https://github.com/Niko1221/Strata/tree/c6957016d3345de2c4e1c8121cbf5f11dc6e0250/terminal))
with the default Strata data location. The `--out` arguments belong to
standalone converters; they do not override any client cache setting.
After preflight and with the old trunk and pack retired, run as a
bounded detached job. Preserve exit status and logs under Run 39 scratch.

```bash
set -euo pipefail
STRATA="$HOME/.local/share/strata"
CONTROL="$STRATA/releases/0.1.77/control"
PY="$CONTROL/python/bin/python3"
TOOLS="$CONTROL/tools"
TRUNK="$STRATA/trunks/Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf"
PACK="$STRATA/packs/qwen4-ud-q4-k-xl"
PROFILE="$STRATA/profiles/qwen4-ud-q4-k-xl-40x256.bin"
mkdir -p "$STRATA"/{trunks,packs,profiles}
"$PY" "$TOOLS/qwen4_split_gguf.py" --gguf "$BASE" --out "$TRUNK"
"$PY" "$TOOLS/iq_pack.py" --gguf "$TRUNK" --out "$PACK" --compat-bf16
PYTHONPATH="$CONTROL" "$PY" -c 'import sys; from strata_control.qwen4_family import write_uniform_profile; write_uniform_profile(sys.argv[1])' "$PROFILE"
```

Build MTP separately from Qwen's Dec 7 **BF16 MTP** tensors, not from
`$BASE`. Use a fresh work directory under Strata's default model location
and retain the logs under Run 39 scratch. Run these commands in order;
stop this arm on any nonzero exit:

```bash
set -euo pipefail
MTP_DIR="$STRATA/models/qwen4-35b-a3b/ud-q4-k-xl-dec7"
MTP_WORK="$MTP_DIR/prepare"
MTP_RT="$MTP_DIR/mtp-rt"
MTP_SOURCE="https://huggingface.co/Qwen/Qwen4-35B-A3B/resolve/e45bb9529f2e6c3f4c2c91984926a3e1619f296d/"
mkdir -p "$MTP_WORK"
"$PY" "$TOOLS/mtp_fetch.py" fetch --repo "$MTP_SOURCE" --out "$MTP_WORK"
"$PY" "$TOOLS/mtp_fetch.py" verify --repo "$MTP_SOURCE" --out "$MTP_WORK"
"$PY" "$TOOLS/mtp_pack.py" --src "$MTP_WORK" --experts q8_0 --out "$MTP_WORK/mtp-q8_0.gguf"
"$PY" "$TOOLS/mtp_rt.py" --gguf "$MTP_WORK/mtp-q8_0.gguf" --out "$MTP_RT"
cp "$CONTROL/data/draft_vocab.bin" "$MTP_RT/draft_vocab.bin"
```

Require the pinned SHA-256 check for all 31 MTP tensors and hash the
runtime, including the shipped `cjk` vocabulary. Pass the verified runtime
explicitly; a manual build has no setup-generated source stamp. Record
hashes of engine, Control, converters, target files, trunk/pack/profile,
template and active drafter. If prep fails, record the blocker and keep
eligible control work moving. An old cell is reusable only with identical
active inputs and settings and a passing receipt. The old page-out-affected
ladder on 0.1.75.1 does not meet that rule.

### Scout MTP and DFlash2 before coding

Start at the verified 131072 scout fit, with `int8` KV, effective `p2048`,
one prompt checkpoint, direct SSD PLE and one slot. Recheck the existing
`--expert-cache 3391` (3,738 actual slots / 7,443 MiB) with both drafters.
The 262144 MTP auto-fit read experts from disk and is not a valid start. Use
`--pack $PACK --native $TRUNK --native-dense-gguf $TRUNK --ple-gguf $PLE
--ple-io direct --no-prefill-borrow --conversation-cache-mib 0
--expert-profile $PROFILE --resident-experts --prompt-cache 1
--vram-reserve-mib 512`, plus the depth and KV flags. `$PLE` is the
verified original shard 2. The v6 guard is in Run 39 scratch under
`checkpoint/observe-pressure-v6.py`. If the existing fit fails, size on
the most demanding eligible arm at K=5. Verify 300 MiB VRAM free at peak
and no expert-file fallback. Use one explicit `--expert-cache N` for **all** timed arms,
including control. Pin the remaining experts in RAM. Check actual slots,
bytes and resident placement at startup and after each probe; a mismatch
is invalid. If needed, reduce the common cache or allocation and remeasure
the control. Keep any separate best-fit results out of the matched matrix.

Across arms, turn Loop off, omit `STRATA_SPEC_COST` and `STRATA_BATCH_MTP`
from the worker environment, and pass
`--suffix-draft 0 --lookup-max-t 0 --lookup-chain 0`.

- **Control:** Control `drafting: off`, `--spec 2`, no `--mtp` or
  `--draft`. `/metrics` must report `drafting: off` with zero proposals.
- **MTP:** explicitly set Control `drafting: mtp` (not `auto`); verify effective
  `--mtp $MTP_RT --spec K --spec-min-p 0.5 --mtp-max-t 0`. Sweep K=2–5,
  including released Control default K=3. K is the engine window size,
  not the number of proposals. Record `spec`, `mtp_max`, `lookup`,
  `spec_min_p`, expert slots/bytes, free VRAM, and actual proposals per
  round. `/metrics` must report `drafting: mtp`, and warmup or probe
  logs must prove nonzero proposals and acceptance. Missing mode/counters
  invalidate a cell; record net zero acceptance from actual proposals as
  an observed result, not a silent no-draft fallback. Compare threshold
  `0` around the promising widths, one change at a time.
- **DFlash2:** after disk preflight, use the bundled `strata drafting fetch
  --config "$OFF_CONFIG" --mode dflash2` with the existing Run 39 off
  config. Use the release-pinned RadixArk Qwen4 checkpoint at
  `e2d573467f835d61d460885e34eb2b0fdd52f187`. Verify the `selq4` pack's
  SHA-256 `5998c27230a728413d0011a3f9522ea9f856b1ccd8d7f078c4a3335b62ff008b`.
  Set `drafting: manual` and remove inherited `qwen4_mtp*` keys and `mtp`.
  Pass `--draft dflash2 --draft-model $DF2_PACK --draft-tap block-input
  --draft-fallback none --mtp-draft-vocab $CONTROL/data/draft_vocab.bin
  --spec K --draft-cap K --draft-conf 0.35`. Do not load MTP. Sweep
  **K=2,3,4,5**. Verify the effective width and real proposals.
  Log rejected or clamped widths; do not count fallbacks as results.
- **Lookup only:** keep MTP and DFlash2 unloaded. Test suffix matching
  with `--spec 2 --suffix-draft 3 --lookup-max-t K --lookup-sizes K
  --lookup-chain 0` at caps 3–5. Use the edit warmup to prove activation.

At every supported width, compare matched 4K and 32K prompts (real code
and agent/edit continuation; zero reused tokens, `xhigh`, fixed seed and
sampler, 512 output tokens). Require three alternating repeats for MTP
K=2, 3 and 4 and their off controls. Keep the old MTP scout provisional;
repeat any page-out-affected cells before using them to select a config.
Finish the shallow matrix before choosing deep candidates. Use three
samples for any setting advancing to a final comparison. Test the best two
widths per eligible drafter and adjacent widths within the K=5 cap at 64K,
128K, 192K and near 260K (`alloc - 2048`). If
rank changes at depth, fill in remaining safe widths there before locking
a configuration. Keep exact input/output counts, TTFT, prefill/decode
rate, end-to-end wall, proposals and acceptance by position, memory,
PSI/paging and the effective flags. A startup downgrade or a change in
resident placement invalidates a matched cell. Before selecting a mode,
verify greedy output parity on matched short and deep prompts. Keep
`xhigh` production-sampler timing separate from the greedy check.

Send the speed matrix to the coordinator to select the serving config.
A drafter needs a repeatable end-to-end gain on shallow and deep coding
prompts, safe memory and exact recall. Record material wall-time changes
for cross-run ordering review; do not overwrite historical speed rows.
Qualify the coordinator's locked config
with a fresh exact-recall and speed ladder (4K through near 260K), reusing
only fully matched passing cells. Derive the Pi window from the last clean
rung. Then run full fast-mode EvalPlus (8,192 reasoning / 16,384 total)
followed by blind v1.2 and guided v3.1 when the gates pass. Do not proceed
on the old checkpoint alone.

## iq3s-strata-384k

Autostart only if the owner is away when `q4xl-strata` closes; otherwise
wait for that decision. Use Run 37's exact `UD-IQ3_S` files at the same
revision, Strata `int8`, 393216 allocation, fully resident experts and
SSD PLE. Keep drafting off for this baseline: no MTP, DFlash2 or lookup.
Repeat Strata preflight for `UD-IQ3_S` before this switch.
For sizing, use the verified 384K full pinned arena evidence in
`~/.local/share/choose-a-local-llm/evidence/strata-sweeps-20261206/strata-context-climb-20261206-203043-M7CI/`; the 3 GiB cache
is an anchor, not proof of a faster cache or a different placement. Do
one matched sweep on the chosen settings, reusing exact matching passes.
Run both current agent prompts at the established IQ3_S `high` baseline
when the gates pass. The earlier EvalPlus 0.976 / 0.927 is the existing
quality prerequisite and stays attached to its original configuration;
it is not a new 384K score. Do not rerun it solely for this block.

## q4xl-llama

Use the updated Unsloth XL shard 1 at revision
`252c8a4e6592fd0e6e9a603f0230eb55eddcbe5c` (24,719,106,144 bytes,
SHA-256 `df7f699db92f4950ec820c89925eb40d912ea6a4c3f0388610b37ffe8a9421e6`)
from [weight commit `9bf1758`](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/commit/9bf175881f7277a5721b020e78d42b0983b07cb1),
so embedded `draft-mtp` uses the Dec 7 weights. Use the same unchanged
PLE shard. Verify `xhigh`, target 262144 allocation, one slot, text only.
Use `q8_0` K and V
and the official CUDA backend. Qualify effective CPU/GPU expert cache
and RAM residency first; keep PLE on SSD. If residency or native cache
settings cannot be shown, report blocked rather than accepting file
streaming or a fallback quant.

Use the installed official CUDA `llama-server`, b13007 (`8f50b1db9`).
Resolve and record its path and version at preflight. If it is unavailable
or the build differs, report the mismatch without changing the install.
Compare `--spec-type none` with embedded `--spec-type draft-mtp
--spec-draft-n-max K` at **K=1,2,3,4,5** on the same 4K and 32K
prompts as Strata. K here is the proposal cap, not the Strata window size.
Require three alternating repeats for K=2, 3 and 4 and their off controls.
Record actual proposals, rejections and clamps. Test lookup separately
with `ngram-simple` at caps 2–5 and no MTP. **No DFlash on llama.cpp.**
If embedded MTP is unavailable, record the blocker and keep eligible off
and lookup work moving; no substitute drafter or build. Compare the
leaders and adjacent widths at 64K and near 128K before selection. Then
run the same full speed and recall ladder, full EvalPlus, blind v1.2,
and guided v3.1 as eligible.
Call out draft and placement differences in comparisons. Restore
the coordinator-confirmed known-good service after the last block, or
leave it stopped if a device fault makes restart unsafe.
