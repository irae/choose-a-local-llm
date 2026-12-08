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

Run 41 has not started a server or GPU probe yet. The v6 guard source
hash is `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`;
its strict `<2048 MiB` for 10 continuous seconds policy was verified.
The real-code speed corpus is staged from the prior full-arena run and
matches corpus SHA-256
`3b0b187829463c9d1f981fa267b371fc730a7bb327f60c695145e15abb1ed07f`;
probe source SHA-256 is
`8ff19b80f26e978cceec842ce4bc129d862cfd59f80ffa347e6b67eca79436d0`,
tool repository HEAD `204acec2eac642de14cbe8f0216dc807906014a4`.
Next: start the expert-cache curve at the runbook's 262144 allocation /
260096 target, after recording a fresh host-memory and paging baseline.
