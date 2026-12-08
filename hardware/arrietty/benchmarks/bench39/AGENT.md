# Run 39: Qwen4 on Strata and llama.cpp

Use the [runner checklist](../../../../docs/agents/checklist.md) and
[status lines](../../../../docs/agents/status-lines.md). Record a short
heartbeat every 20 minutes from startup. Use bounded detached jobs with
checkpointed evidence; a disconnected coordinator does not restart work.

- q4xl-strata
- ista-iq3xxs-strata-scout
- iq3s-strata-384k
- q4xl-llama

## Start and commit flow

Start only after the current Qwen3.8 ISTA guided retry finishes or reaches
its 300-minute hard wall, and both its worker and GPU server release the
machine. Preserve its evidence. Do not retry the Qwen3.8 ISTA row. Run 39
uses one fresh Luna High worker, one server at a time, the RTX only and
loopback port 8888. The Mac queue is independent.

The coordinator commits this kit on `master` and assigns an isolated
`run39` worktree based on that commit. Start by verifying the assigned
checkout (`git branch --show-current` must print `run39`) and reading
[`state.md`](./state.md). For a manual launch, the coordinator can prepare
it with `git worktree add -b run39 ../choose-a-local-llm-run39 master`;
a managed launch supplies the worktree instead. Never run from the main
checkout or use the owner's Mendel worktree.

At each block close, update `state.md` and `results.md` with the measured
settings, verdicts, evidence paths, and the next action. Commit only files
under `hardware/arrietty/benchmarks/bench39/` on `run39`. Report branch,
commit and any blocker to the coordinator; the coordinator verifies and
merges each block into `master`, appends scores/index entries, and updates
the site separately. Keep raw logs and sessions outside the worktree, and
archive with `tools/archive-evidence.sh` before cleanup. No credentials in
Git. Push or publish only with owner authorization. At close, verify the
handoff service and archive the final state before removing the worktree.

## Fixed controls and gates

- Follow [Speed & Memory](../../../../site/method/speed-and-memory.md),
  [Quality](../../../../site/method/quality.md) and [Agent
  Coding](../../../../site/method/agent-coding.md). Before launch, verify
  a free RTX/port, disk for the new trunk/pack and evidence, and the
  detached worker's actual `node`/`pnpm`/Pi PATH and `gh` authentication.
  Use official released binaries. Record builds and effective arguments.
- For the Unsloth blocks, use `unsloth/Qwen4-35B-A3B-GGUF` at
  `85a51187d937d87d799be9a10fa30732ee31432c`. The ISTA scout lists its
  own files. All blocks use text only and one slot. Use
  exact weights and keep only PLE/n-gram SSD-backed (direct on Strata,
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
  128 output tokens, zero prefix reuse and a separate thinking-off exact
  sentinel. Record actual input depth, not only allocated context.
- Derive the Pi window from the newest clean speed/recall rung with
  output/template headroom. Run isolated `xtend` before the agent rows.
  Use the sibling `mendel-benchmark` worker with distinct evidence and
  Pi config directories, per-row worktrees, and a scoped watcher. Verify
  blind `v1.2` base `5bc3d921` and guided `v3.1` base `470429fc`. Enforce
  the 300-minute wall **per attempt**, preserve valid/invalid evidence,
  and do not retry model timeouts. Report each completed row for
  independent Neon High scoring; do not overwrite an existing valid row.

## q4xl-strata

Use these exact files under `UD-Q4_K_XL/` of the pinned snapshot. Both
are already cached on `/mnt/models`; verify size and SHA-256 before use.

| File | Bytes | SHA-256 |
|---|---:|---|
| `Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf` | 24,719,106,144 | `c70ce391c1a6bb464837e52c5c5648292cb48b7ab38fb01b2238ed0676b97cb8` |
| `Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf` | 11,520,258,240 | `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` |

Shard 2 is the same cached PLE blob as Q4_K_M and IQ3_S. Build the new
XL trunk/pack/profile with the [official Strata recipe](https://github.com/Niko1221/Strata/blob/ecd2427a19c254c3d8a15184c368dc3c2af7bb2c/docs/QWEN4_35B.md#2-the-trunk-view-and-the-pack)
and use the original PLE shard directly. Do not re-quantize or reuse
another quant's trunk. Start from the Run 38
split: adaptive GPU cache and a pinned complement of the remaining
experts, not a duplicate full-RAM copy. Use `int8` KV, p2048, one prompt
checkpoint, and direct SSD PLE. Keep drafting off for the baseline;
`--spec 2` alone is not proof MTP ran. Planning allocation is 262144.
Derive actual cache bytes from this quant's layout, not old slot counts.

Do one or two cold near-260K sizing probes, then one full cold speed and
exact-recall ladder on a safe setting (4K through near-260K). Use the
largest verified useful context, not an untested allocation. Run EvalPlus
4-problem smoke, then full fast-mode EvalPlus (8,192 reasoning / 16,384
total), then `xtend`, blind v1.2 and guided v3.1. Keep the same selected
configuration and report each completed score without blocking the GPU.

## ista-iq3xxs-strata-scout

Run at the next block boundary, not during an active measurement. When
`q4xl-strata` closes, record the owner-availability decision for
`iq3s-strata-384k` before starting this scout. If this scout is blocked,
record the gate and continue to the next eligible block.

Use `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF` at
`57c1c9fe6aeb68330d48cbe970f17e514896ba88` (the December 7 MTP update).
The [model card](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF/blob/57c1c9fe6aeb68330d48cbe970f17e514896ba88/README.md)
shows no clear quality gain from IQ3_S and lists 1.08 GB more GPU
weights. Scout IQ3_XXS only. Verify both sizes and hashes:

| File | Bytes | SHA-256 |
|---|---:|---|
| `Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf` | 15,537,914,144 | `6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033` |
| `ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf` | 21,760,487,616 | `537fac733dd303202d4d13e517fd27eb0726b4e6452a45ae6540fa5db067ba0e` |

Use the Q8_0 table only. The Unsloth Q6/Q8 PLE with the same hash is a
valid match. The cached Run 39 IQ4_NL table is not a match. Do not fetch
BF16. Label the scout Q8_0 PLE; the model card's scores used BF16.
Check the actual cache, tool, and output filesystems before download.
Budget both input files if absent, the 15.05 GB trunk, about 1.8 GB for
the pack, the release assets and extraction, and a 10 GiB evidence and
worker reserve. Do not delete earlier run evidence to make room.

Use the [Strata v0.2.29 release](https://github.com/Niko1221/Strata/releases/tag/v0.2.29),
Linux x86-64 CUDA engine and Control **0.1.77**, in separate run-local
paths. Do not upgrade the running or handoff service. If the release
cannot be staged under the hardware setup rules, record it as blocked.
Use the [official GSQ-RCO recipe](https://github.com/Niko1221/Strata/blob/v0.2.29/docs/QWEN4_35B.md#14-ista-das-gsq-rco-files-iq2_s-iq3_xxs-iq3_s):
make a fresh trunk, `iq_pack.py --compat-bf16` pack, and 40 × 256
profile. Set `--native` and `--native-dense-gguf` to that trunk and
`--ple-gguf` to the verified Q8_0 file. Do not load a drafter. Use the
`q4xl-strata` baseline settings and guards: `int8`, p2048, one prompt
checkpoint, adaptive GPU cache with a pinned RAM complement, and a
planning allocation of 262144. Size from this quant's layout.

Verify `xhigh` as in the XL blocks, to match the model card and the XL
comparison. After health and a discarded warmup, take one cold 4K speed
cell and a separate exact-recall check at that depth. Run the four-problem
EvalPlus smoke at the fast-mode budget. Record effective settings, peak
VRAM, expert residency, actual prefill/decode speed, recall, and smoke
outcomes. Reuse the 4K point if a later sweep verifies the same config.
Do not start full EvalPlus or Mendel in this scout. Record the engine
and PLE differences against the Unsloth arms, commit the outcome, and
start the next eligible block.

## iq3s-strata-384k

Autostart only if the owner is away when `q4xl-strata` closes; otherwise
wait for that decision. Use Run 37's exact `UD-IQ3_S` files at the same
revision, Strata `int8`, 393216 allocation, fully resident experts and
SSD PLE. For sizing, use the verified 384K full pinned arena evidence in
`/mnt/models/strata-context-climb-20261206-203043-M7CI/`; the 3 GiB cache
is an anchor, not proof of a faster cache or a different placement. Do
one matched sweep on the chosen settings, reusing exact matching passes.
Run `xtend` and both current agent prompts at the established IQ3_S
`high` baseline. The earlier EvalPlus 0.976 / 0.927 stays attached to
its original configuration; it is not a new 384K score. Do not rerun it
solely for this block.

## q4xl-llama

Same XL files, `xhigh` verification, target 262144 allocation, one slot,
text-only config and workload order as `q4xl-strata`. Use `q8_0` K and V
and the official CUDA backend. Qualify effective CPU/GPU expert cache
and RAM residency first; keep PLE on SSD. If residency or native cache
settings cannot be shown, report blocked rather than accepting file
streaming or a fallback quant.

Qualify a no-draft baseline, then check official support for MTP with
these files. If available, compare off against a small set of supported
MTP depths with matched cold prompts; record actual accepted drafts
and select only a stable measured speed win. If it requires a new
sidecar or a different build, ask before substituting; the no-draft
baseline is still usable if it qualifies. Then run the same full speed
and recall ladder, EvalPlus smoke/full, `xtend`, blind v1.2, and guided
v3.1. Call out draft and placement differences in comparisons. Restore
the coordinator-confirmed known-good service after the last block, or
leave it stopped if a device fault makes restart unsafe.
