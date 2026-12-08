# Run 41 state

Owner approved the [runbook](./AGENT.md) on 2026-12-08 and authorized the
Run 39 pause. Run the scored `xhigh` blocks first, then full EvalPlus and
both Mendel modes at `high` on the same configuration. Do not repeat the
smokes. Confirm the Run 39 checkpoint and GPU release before starting
Run 41 jobs.

## 2026-12-08 06:32 -03 — pinned inputs staged

Managed worktree verified at branch `run41`, commit
`6d15fa7842b2e3cbbc1309ca5991e3783d888cc9`; clean before this checkpoint.
Run 39 pause commit `ac4a77a43bb4c0734af8cb1750e629358ecae601` is clean.
Run 39 transient units are inactive; RTX 5060 Ti is 2 MiB used / 15,909
MiB free, 0% utilization, and port 8888 is closed. No Run 39 process or
GPU allocation was stopped by this runner.

The full preflight reported a false-positive GPU server match on its own
shell and generic macOS checks because this Linux machine has no machine
file. The NVIDIA compute list, process list, port check and user services
confirmed the Linux handoff was clear. `gh auth status` and Pi 1.8.0 pass.
Disk-only preflight passed for the worktree, cache, staging, output and
dependency paths. The files are split across filesystems: BF16 PLE and
trunk on home; shard 1, runtime and pack on `/mnt/models`. At checkpoint,
both filesystems report 95% used with more than 14 GB available; retain
the runbook's 10 GiB home reserve and stop before any projected write
crosses the 95% limit.

Pinned repo `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF`, revision
`57c1c9fe6aeb68330d48cbe970f17e514896ba88`, passed size and SHA-256 checks:
PLE 40,960,917,696 bytes, `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49`;
shard 1 15,537,914,144 bytes,
`6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033`.
Receipts: `/home/irae/bench-evidence/run41/pinned-inputs.*`. No alternate
weights were used.

Staged Strata v0.2.29 Control 0.1.77 (commit
`c6957016d3345de2c4e1c8121cbf5f11dc6e0250`) and Linux x86-64 CUDA 13
engine 0.1.77 separately from the handoff install. GitHub release digests
match the assets; every engine component matches `engine-component.json`.
Executable hashes and release metadata are under
`/home/irae/bench-evidence/run41/`. `strata doctor` reports terminal CLI
and monitor TUI ok. The RTX is PCI `00000000:01:00.0`, compute capability
12.0, NVIDIA driver 620.73.04; the release supports this architecture and
its minimum driver is 580.65.

Prepared with the release Control Python tools. Trunk is 15,051,128,128
bytes (1,021 tensors; 40 layers and 320 splits). The IQ3_XXS pack has
1,868,714,496-byte dense data and 1.74 GiB of expert arena; compatibility
BF16 converted 241 projections (0.63 GiB, max error 0.0156), leaving
expert and PLE bytes unchanged. The 40x256 profile is 81,944 bytes,
10,240 pairs. Control 0.1.77 omits the runbook's `make_profile.py`, so
used its bundled `write_uniform_profile` API to emit the STRP v1 profile.
The official v0.2.29 split and pack tools completed successfully. Prep
log and output hashes: `/home/irae/bench-evidence/run41/prep-v1.log` and
`prep-v1.exit`.

## 2026-12-08 07:30 -03 — expert-cache curve complete

The v6 guard source hash is
`e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`; it
was armed before each server and enforced `<2048 MiB` MemAvailable for 10
continuous seconds. The real-code speed corpus is the prior full-arena
file, SHA-256
`3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`;
probe source SHA-256 is
`8ff19b80f26e978cceec842ce4bc129d862cfd59f80ffa347e6b67eca79436d0`,
tool repository HEAD `204acec2eac642de14cbe8f0216dc807906014a4`.

Eight matched points completed at allocation 262144 / prompt target 260096.
The engine counted 260082 input tokens in each, generated 128 tokens at
`xhigh`, used zero cached prompt tokens and reported zero draft tokens. The
rendered Qwen4 header says `Reasoning effort is set to xhigh`; the request
and model alias were resolved and saved per cell. Actual cache points range
from 1.144 to 6.011 GiB; the selected point is 3.430 GiB actual
(3115 slots / 3,682,951,168 expert bytes), the smallest matched point at
90% or more of both safe peaks. Peak prefill/decode were 1913.4 / 94.8
tok/s; selected rates were 1809.2 / 91.5 with 2989 MiB minimum free.
Every cell passed the effective-p2048 gate. No fallback or speed cliff was
observed. The next ~100 MiB actual step was projected below the runbook's
300 MiB headroom floor and was not launched; no capacity-failure cell was
attempted.

Guard traces recorded scope swap peak 0 and engine VmSwap 0 on every point;
global host paging deltas, PSI, MemAvailable, process RSS and VRAM minima
are in `cache-curve.tsv`. Do not read this as zero global paging: host
`pswpin`/`pswpout` changed during some cells. The first two Control
profiles accidentally shared an engine-log destination; the combined
original, isolated per-cell logs and extraction provenance are retained.

Added `tools/placement_study_prefill_gate.py` and tests. It recognizes the
pre-allocation `a 2048-token chunk's prompt buffers need ...: N-token chunks`
line and checks later engine/Control request logs; downgraded or missing
positive effective prefill is `unmatched`, with raw diagnostics retained.
Six unit tests pass. Code commits: `30389eef84cface1afc5fcfe8b3e552714256262`
and `1c0cd76776ec6a10cd89e17db3470f304807de18`.

Evidence: `/home/irae/bench-evidence/run41/output/expert-cache-curve-v1/`.

## FP16 depth sweep — pre-start checkpoint, 2026-12-08 07:46 -03

Lock the selected cache at 3115 actual slots / 3,682,951,168 expert bytes
(3.430 GiB), requested as 2725 slots. The 1,048,576-token GGUF context
limit was read from `qwen4exp.context_length`; the pinned Control source
says CUDA engines at or above 0.1.75 support the 1M context feature, and
the staged engine is 0.1.77. Cap allocation at 1,048,576; add no RoPE
settings. Keep every other Run 41 control fixed and change only
`--max-context` between allocation configurations. The disk-only preflight
passed; home and `/mnt/models` each show 14 GiB free at 95% use, so retain
the 10 GiB home reserve and stop before any projected write crosses 95%.

At allocation 262144, target 260096 reuses the expert-cache curve's speed
receipt. Test speed and exact recall at 4096, 16384, 32768, 65536, 98304,
131072, 163840, 196608 and 229376; run the thinking-off, 64-token exact
sentinel at 260096. Above that, raise allocation in 32768-token steps and
test speed plus recall at `allocation - 2048`. If safe, refine the first
headroom stop in 8192-token allocation steps. Keep at least 300 MiB measured
free VRAM; record the actual cold prompt length, zero reuse, recall verdict,
process/host memory, paging, PSI, PLE I/O, and whole-arena residency for
every request.

The fetched `~/code/local-llm-eval-tools` master is at `204acec`
(`204acec2eac642de14cbe8f0216dc807906014a4`); it is 14 commits ahead of
its remote master, and its unrelated untracked `issue-simulator-bench/PLAN.md`
was preserved. Its `slow-context-creep` runner reads macOS `vm_stat` and
cannot collect Linux memory, so do not run it here. Use the already pinned
Run 41 `probe.py` (`8ff19b80f26e978cceec842ce4bc129d862cfd59f80ffa347e6b67eca79436d0`)
for cold speed and exact recall, the separate v6 guard and per-request Linux
memory/arena snapshots. Use the Linux 5-second default pause between steps.
Record both tool hashes beside the sweep results. No depth-sweep server has
started yet.

Next: run the FP16 depth sweep. The coding smokes, full EvalPlus and both
high-effort Mendel modes remain.
