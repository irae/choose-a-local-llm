# Run 39 state

## 2026-12-09 — updated resume point

Run 42 still owns the RTX. After handback, use the revised [runbook](./AGENT.md)
and start at the fresh `q4xl-strata` drafter scout, not the EvalPlus smoke.
No coding smokes are required. The old XL ladder is historical; only use its
logs for provenance. The live checkpoint inputs moved to
`~/.cache/choose-a-local-llm/runs/run39/checkpoint/` and the compact archive to
`~/.local/share/choose-a-local-llm/evidence/run39-checkpoint/`.
The legacy launcher and trunk paths below are retired; do not restart them.

**Starting q4xl-strata.** See [AGENT.md](./AGENT.md) for the queue, gates,
and commit flow. Coordinator clarification: the owner's explicit start
request after notification that the predecessor ISTA attempt was stopped
early authorizes Run 39 to begin immediately; no unused portion of the
300-minute wall must elapse. ISTA is stopped, and the worker/server/GPU
release was rechecked before startup.

Linux/RTX preflight at 2026-12-07 11:37 -0300: isolated branch `run39`
at `b013de1ceeace39c11090d72b65989692853eec0`, same as local `master`;
RTX 5060 Ti 2 MiB used, 0% utilization; port 8888 closed; no benchmark
server/worker processes. `/proc/meminfo`: MemAvailable 23,875,204 kB,
SwapTotal 8,388,604 kB, SwapFree 6,800,688 kB. `/mnt/models` 29% used
(68 GiB free), home/worktree filesystem 61% used (90 GiB free), inode
use below 1%; `gh auth status` passes, Pi 1.8.0, Node v26.13.1,
pnpm 12.26.0. Generic preflight reported macOS-only `apps`,
`login-items`, `wired-limit`, and `memory` checks; these are not Linux
RTX gates and were not acted on. The NVIDIA/runtime, host memory/swap,
storage, port, tools, and auth checks above govern this run.

The pinned Qwen4 UD-Q4_K_XL files resolve from the pinned Hub snapshot;
size checks pass, and SHA-256 checks match both runbook hashes. Evidence:
`/mnt/models/run39-q4xl-strata-20261207/weights.sha256` and
`weights.sizes`. The detached preparation job (`prepare-q4xl.sh`, launched
11:42 -0300) is building a new XL-specific trunk, pack, and 40x256 profile
from the XL shard; it will not reuse another quant's trunk. Logs and derived
files are under `/mnt/models/run39-q4xl-strata-20261207/`. Strata 0.2.28
control and engine 0.1.75.2 are present at the pinned release paths. The
background worker PATH check resolves Node v26.14.0, pnpm 12.26.0, Pi 1.8.0,
and `gh`; `gh auth status` passes. The Linux v6 memory guard is the verified
Run 37 implementation at
`/mnt/models/bench37-recovery-20261206-095546-uXnb/observe-pressure-v6.py`.
Recovery after power outage, 2026-12-07 14:34 -0300: current boot began
12:56:47 local. The detached preparation process did not survive reboot; no
server, guard, worker, or port-8888 listener is active. The XL shard hashes
remain verified. The checkpoint trunk output was incomplete: Strata GGUF
reader found its final tensor 1,901,664 bytes beyond EOF. Preserved it as
`Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf.interrupted-20261207T114348-0300.partial`.
GPU is 2 MiB used/0% utilization; port 8888 is free; MemAvailable is
27,926,992 kB and swap is unused. Strata control doctor reports `ok`
terminal_cli; control reports 0.2.28/build 0.1.75.2 while engine binary
reports 0.1.75.1 (version discrepancy recorded; do not substitute a build).
Linux v6 guard source was rechecked at the Run 37 evidence path; it is not
running until the serving process is launched. The only interrupted work is
the trunk conversion; it has been restarted detached via `prepare-q4xl.sh`
(recovery job PID 19233), which revalidates both shard hashes before replacing
the partial and then proceeds to the not-yet-run pack/profile steps. No server,
probe, or scored row has been started.

2026-12-07 15:21 -0300 heartbeat: recovery preparation output trunk stopped growing at 19,309,664,288 bytes; recovery PID 19233 is absent and no completion marker, pack, or profile exists. Restarted the same q4xl-strata preparation once detached as PID 30045, with output captured in `/mnt/models/run39-q4xl-strata-20261207/retry-prepare.log`. No scored measurement has landed. GPU 2 MiB/0%, port 8888 closed. Linux v6 guard source is present and its strict `<2048 MiB for 10 seconds` rule is verified; no guard is active before serving starts.

2026-12-07 17:01 -0300 heartbeat: retry output trunk is 15,459,536,896 bytes (mtime 15:22:53); retry PID 30045 is absent. Retry log ends at 960 tensors, with no pack/profile or `preparation-complete` marker. No measurement landed. GPU 2 MiB/0%, port 8888 closed, MemAvailable 28,169,948 kB and swap free 8,370,288 kB. Linux v6 guard source still verifies the strict `<2048 MiB for 10 continuous seconds` threshold; guard inactive because serving has not started. No restart issued; next detached check 17:21 -0300.

2026-12-07 17:21 -0300 heartbeat: `retry-prepare.log` still ends at 960 tensors; trunk remains 15,459,536,896 bytes with unchanged mtime 15:22:53. Retry PID 30045 is absent; no pack, profile, completion marker, server, or scored measurement exists. GPU 2 MiB/0%, port 8888 closed, MemAvailable 28,189,992 kB and SwapFree 8,369,876 kB. Rechecked Linux v6 source: strict `<2048 MiB for 10 continuous seconds`; guard remains inactive before serving starts. No process started or altered. Next detached check 17:41 -0300.

2026-12-07 18:01 -0300 heartbeat: retry log remains 341 bytes, ending at 960 tensors; trunk remains 15,459,536,896 bytes (mtime 15:22:53). Retry PID 30045 is absent; no pack, profile, completion marker, server, or scored measurement exists. GPU 2 MiB/0% at 32.75 C; port 8888 closed; MemAvailable 28,183,084 kB and SwapFree 8,367,752 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving starts. No process started or altered. Next detached check 18:21 -0300.

2026-12-07 18:21 -0300 heartbeat: retry log remains 341 bytes through 960 tensors; XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). Retry PID 30045 is absent; no pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.75 C; port 8888 closed; MemAvailable 28,174,192 kB and SwapFree 8,367,764 kB. Rechecked Linux v6 source: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving starts. No process started or altered. Next detached check 18:42 -0300.

2026-12-07 19:22 -0300 heartbeat: preparation remains stalled with no verified output-file growth: `retry-prepare.log` is still 341 bytes through 960 tensors, and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); retry PID 30045 is absent. No pack, profile, completion marker, server, or scored measurement exists. GPU 2 MiB/0%; port 8888 closed; MemAvailable 28,160,896 kB and SwapFree 8,367,912 kB. Rechecked Linux v6 guard source: strict `<2048 MiB for 10 continuous seconds`; guard remains inactive because serving has not started. No process started or altered. Next detached check 19:42 -0300.

2026-12-07 19:42 -0300 heartbeat: q4xl-strata preparation remains stalled with no output-file growth: `retry-prepare.log` is still 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); retry PID 30045 is absent. No pack, profile, or completion marker; no server or scored measurement. GPU 2 MiB/0%; port 8888 closed; MemAvailable 28,168,044 kB and SwapFree 8,367,916 kB. Linux v6 guard source rechecked: MemAvailable strictly below 2048 MiB for 10 continuous seconds; inactive before serving. No process started or altered. Next detached check 20:02 -0300.

2026-12-07 20:42 -0300 heartbeat: q4xl-strata preparation remains stalled with no output-file growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); retry PID 30045 is absent. No pack, profile, completion marker, or scored measurement. GPU 2 MiB/0% at 32.75 C; port 8888 closed; MemAvailable 28,148,220 kB and SwapFree 8,367,944 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 21:02 -0300.

2026-12-07 21:02 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output-file growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); detached PID file says 30045 but no matching process exists. No pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.73 C; port 8888 closed; MemAvailable 28,168,948 kB and SwapFree 8,367,964 kB. Linux v6 guard source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 21:22 -0300.

2026-12-07 21:42 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output-file growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); detached PID file says 30045 but no matching process exists. No pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.75 C; port 8888 closed; MemAvailable 28,173,660 kB and SwapFree 8,367,968 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 22:02 -0300.

2026-12-07 22:02 -0300 heartbeat: q4xl-strata preparation has no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). Detached PID file still says 30045 but no matching process exists. No pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.70 C; port 8888 closed; MemAvailable 28,071,256 kB and SwapFree 8,368,004 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving starts. No process started or altered. Next detached check 22:22 -0300.

2026-12-07 22:22 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); PID file says 30045 but no matching process exists. No pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.75 C; port 8888 closed; MemAvailable 28,100,228 kB and SwapFree 8,368,008 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 22:42 -0300.

2026-12-07 22:42 -0300 heartbeat: q4xl-strata remains in stalled preparation; no output growth verified. `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); PID file says 30045 but no matching process exists. Derived directory contains only the incomplete trunk and preserved interrupted partial; no pack/profile/completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.59 C; port 8888 closed; MemAvailable 28,132,640 kB and SwapFree 8,368,008 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 23:02 -0300.

2026-12-07 23:02 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` is 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk is 15,459,536,896 bytes (mtime 15:22:53); PID file says 30045 but no matching process exists. No pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.45 C; port 8888 closed; MemAvailable 28,085,512 kB and SwapFree 8,368,012 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 23:22 -0300.

2026-12-07 23:22 -0300 heartbeat: q4xl-strata remains in stalled preparation with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No matching preparation process, pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.37 C; port 8888 closed; MemAvailable 28,163,800 kB and SwapFree 8,368,032 kB. Linux v6 source rechecked: strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. No process started or altered. Next detached check 23:42 -0300.

2026-12-07 23:42 -0300 heartbeat: q4xl-strata remains in stalled preparation with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). PID file says 30045 but no matching preparation process exists; derived directory has no pack, profile, or completion marker, and no scored measurement has landed. GPU 2 MiB/0% at 32.37 C; port 8888 closed; MemAvailable 28,050,832 kB and SwapFree 8,368,048 kB. Linux v6 guard source rechecked: strict `<2048 MiB for 10 continuous seconds`; inactive before serving. No process started or altered. Next detached check 2026-12-08 00:02 -0300.

2026-12-08 00:02 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No matching preparation process; derived directory contains only the incomplete trunk and preserved interrupted partial, with no pack/profile/completion marker or scored measurement. GPU 2 MiB/0% at 32.26 C; port 8888 closed; MemAvailable 27,487 MiB and SwapFree 8,171 MiB. Linux v6 guard source rechecked: strict `<2048 MiB for 10 monotonic seconds`; inactive before serving. No process started or altered. Next detached check 00:22 -0300.

2026-12-08 00:22 -0300 heartbeat: q4xl-strata remains in stalled preparation with no verified output-file growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). PID file says 30045 but no matching preparation process exists; derived output has only the incomplete trunk and preserved interrupted partial, no pack/profile/completion marker, and no scored measurement has landed. GPU 2 MiB/0% at 32 C; port 8888 closed; MemAvailable 27,467 MiB and SwapFree 8,172 MiB. Linux v6 source verified: strict `<2048 MiB for 10 monotonic seconds`; guard inactive because serving has not started. No process started or altered. Next detached check 00:42 -0300.

2026-12-08 00:42 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 15:22:27), and the XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). PID file says 30045 but no matching preparation process exists; derived output has only the incomplete trunk and preserved interrupted partial, with no pack/profile/completion marker or scored measurement. GPU 2 MiB/0% at 32.20 C; port 8888 closed; MemAvailable 27,249 MiB and SwapFree 8,170 MiB. Linux v6 source verified: strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. No process started or altered. Next detached check 01:02 -0300.

2026-12-08 01:42 -0300 heartbeat: q4xl-strata preparation remains stalled; `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27), and the incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No preparation process matches; no pack, profile, completion marker, or scored measurement exists. GPU 2 MiB/0% at 32.15 C; port 8888 closed; MemAvailable 27,208 MiB and SwapFree 8,170 MiB. Rechecked Linux v6 guard source: strict `<2048 MiB for 10 monotonic seconds`; inactive before serving. Nothing started or altered. Next detached check 02:02 -0300.

2026-12-08 02:02 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors, mtime 2026-12-07 15:22:27; incomplete XL trunk remains 15,459,536,896 bytes, mtime 15:22:53. PID file says 30045 but no matching preparation process; no pack, profile, completion marker, or scored measurement. GPU 2 MiB/0% at 32.15 C; port 8888 closed; MemAvailable 27,226 MiB and SwapFree 8,170 MiB. Linux v6 source rechecked: strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 02:22 -0300.

2026-12-08 02:22 -0300 heartbeat: q4xl-strata is still stalled in preparation; verified no output growth since the prior check. `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27); incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No matching preparation process, pack/profile/completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.15 C; port 8888 closed; MemAvailable 27,927,288 kB and SwapFree 8,366,212 kB. Linux v6 guard source rechecked: strict `<2048 MiB for 10 monotonic seconds`; inactive before serving. No process started or altered. Next detached check 02:44 -0300.

2026-12-08 02:44 -0300 heartbeat: q4xl-strata remains stalled in preparation; verified no output-file growth since the prior check. `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27), and the incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No matching preparation process, pack/profile/completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.09 C; port 8888 closed; MemAvailable 27,285 MiB and SwapFree 8,170 MiB. Linux v6 source rechecked (`e663e...`): strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. No process started or altered. Next detached check 03:04 -0300.

2026-12-08 03:04 -0300 heartbeat: q4xl-strata remains stalled in preparation; verified no output-file growth since the prior check. `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27), and the incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53); the retry PID file names 30045 but no matching process exists. Derived output contains only the incomplete trunk and preserved interrupted partial; no pack/profile/completion marker or scored measurement. GPU 2 MiB/0% at 32.12 C; port 8888 closed; MemAvailable 27,287 MiB and SwapFree 8,170 MiB. Linux v6 guard source rechecked (`e663e...`): strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 03:24 -0300.

2026-12-08 03:25 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output-file growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27), and the incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). PID file says 30045 but no matching process exists; only the incomplete trunk and preserved partial are present—no pack/profile/completion marker or scored measurement. GPU 2 MiB/0% at 32.12 C; port 8888 closed; MemAvailable 27,873,704 kB and SwapFree 8,366,240 kB. Linux v6 guard source hash `e663927b...` verifies strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 03:45 -0300.

2026-12-08 03:45 -0300 heartbeat: q4xl-strata preparation is still stalled with no output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27); incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No matching preparation/server/guard process; no pack, profile, completion marker, or scored measurement. GPU 2 MiB/0% at 32.09 C; port 8888 closed; MemAvailable 27,898,332 kB and SwapFree 8,366,244 kB. Linux v6 source hash `e663927b...` confirms strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 04:05 -0300.

2026-12-08 04:25 -0300 heartbeat: q4xl-strata preparation remains stalled with no output-file growth: `retry-prepare.log` is 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27); the incomplete XL trunk is 15,459,536,896 bytes (mtime 15:22:53). Retry PID file says 30045, but `/proc/30045` is absent. Derived output has only the incomplete trunk and preserved partial; no pack, profile, completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.07 C; port 8888 closed. Linux v6 source hash `e663927b...` confirms strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 04:46 -0300.

2026-12-08 04:47 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output-file growth since the prior check: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27); incomplete XL trunk remains 15,459,536,896 bytes (mtime 15:22:53). No preparation, server, or guard process matches; no pack, profile, completion marker, or scored measurement. GPU 2 MiB/0% at 32.07 C; port 8888 has no listener; MemAvailable 27,259 MiB and SwapFree 8,170 MiB. Linux v6 source hash `e663927b...` confirms strict `<2048 MiB for 10 monotonic seconds`; guard inactive before serving. Nothing started or altered. Next detached check 05:07 -0300.

2026-12-08 05:08 -0300 heartbeat: q4xl-strata preparation remains stalled with no verified output growth: `retry-prepare.log` remains 341 bytes through 960 tensors (mtime 2026-12-07 15:22:27); incomplete XL trunk remains 15,459,536,896 bytes (mtime 2026-12-07 15:22:53). Retry PID file says 30045, but `/proc/30045` is absent. Derived output contains only the incomplete trunk and preserved interrupted partial; no pack/profile/completion marker, server, or scored measurement. GPU 2 MiB/0% at 32.04 C; port 8888 has no listener; MemAvailable 27,805,900 kB and SwapFree 8,365,832 kB. Linux v6 source hash `e663927b...` confirms strict `<2048 MiB for 10 continuous seconds`; guard inactive before serving. Nothing started or altered. Next detached check 05:28 -0300.

2026-12-08 05:19 -0300: Run39 checkout verified as branch `run39`, HEAD `b013de1c`; original uncommitted state log retained. Preflight: Linux RTX and port gates pass, GPU 2 MiB/0%, port 8888 closed; `MemAvailable` 27,568 MiB, `SwapFree` 8,352 MiB. Generic preflight also printed `ask apps` (no machine file), `fix login-items`, `ask wired-limit`, and `ask memory`; these are macOS-only checks on this Linux runner and were not acted on. User journal shows prior `t3code-pi-6faf065f.scope` ended at 15:22:53 with 24.9G peak; kernel journal has no matching OOM, I/O, or NVIDIA Xid entry. This supports a job-lifetime failure, not a proven OOM. Preserved both old invalid trunks and logs under `/mnt/models/run39-q4xl-strata-20261207/`; no pack/profile/valid benchmark exists. `/mnt/models` has 32 GiB free (87% used), insufficient for a safe retry with old partials preserved. Disk-only preflight passed for the home evidence destination, which has 89 GiB free; projected trunk, pack and evidence fit while leaving reserve. The exact runbook recipe was verified. A corrected fresh-output preparation runs as transient user service `run39-q4xl-prep-corrected.service`, independent of this agent scope. It reads both original pinned shards on `/mnt/models`, leaves the PLE there, and writes new trunk/pack/profile under `/home/irae/bench-evidence/run39-q4xl-strata/`. Job log: `/home/irae/bench-evidence/run39-q4xl-strata/prep-corrected.log`. At launch the service was active; GPU remained free and port 8888 closed. No measurements started. Linux v6 guard remains verified and will be armed with serving. Deviation: preparation output moved to the qualified home filesystem to preserve invalid evidence and avoid the low-space SSD; model identity and settings are unchanged.

2026-12-08 05:21 -0300 prep recovery: first detached service `run39-q4xl-prep-corrected.service` exited 1 before producing a trunk. Its log shows the source-tree splitter imported `strata_gguf`, which is absent in that source-tree setup; this is a tooling-path issue, not a model failure or OOM. The installed pinned Control tools provide the matching module. Confirmed splitter and packer `--help` under Control Python; profile tool is in the pinned source terminal. Started a corrected, fresh-output service `run39-q4xl-prep-corrected2.service`, log `/home/irae/bench-evidence/run39-q4xl-strata/prep-corrected2.log`, output directory `/home/irae/bench-evidence/run39-q4xl-strata/derived-corrected2/`. Prior evidence remains untouched. Service active at launch; GPU 2 MiB/0%, port 8888 closed, MemAvailable 28,079,708 kB, SwapFree 8,063,120 kB. Disk-only preflight still passes; 89 GiB home free. No measurement started.

2026-12-08 05:26 -0300 prep: corrected Control-tool service finished successfully (`run39-q4xl-prep-corrected2.service`, exit 0). Both pinned source hashes passed again. Fresh XL trunk: 1,021 tensors, 40 trunk layers, 320 splits, 24,125,226,112 bytes. Pack: 901 indexed tensors, 252 served natively, 0.75 GiB arena; 382 conversions (80 exact, 302 rounded), 0.65 GiB compatibility-BF16; profile has 10,240 ranked pairs. PLE remains shard 2 on `/mnt/models`; completion marker present. Evidence under `/home/irae/bench-evidence/run39-q4xl-strata/derived-corrected2/`, service log `prep-corrected2.log`. Home has 66 GiB free (72% used). No benchmark started. Derived XL expert layout: 10,240 experts, 21,390,950,400 total expert bytes, largest expert blob 2,301,952 bytes (three layer blob sizes); adaptive cache is `--expert-cache auto`, with all remaining experts pinned in RAM. The plan validated these flags and paths. Guard v6 SHA-256 is `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`. Idle baseline 05:30 -0300: free RTX 15,909 MiB, `MemAvailable` 27,764 MiB, `SwapFree` 7,460 MiB, `pswpin` 21,191, `pswpout` 226,985, memory PSI full avg10 0.00. First start reached v6 guard but Strata serve exited 2 before model load because `--output json` is plan-only; server log records exact error. This is a launch-argument error, not a model attempt. Preserved cell logs under `strata-cell/`; no HTTP request or GPU allocation occurred. Retried with the documented foreground `jsonl` mode in fresh `strata-cell-2/`.

### q4xl-strata qwen4-35b-a3b q4xl/int8 ctx 256k — running

`unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL` revision `85a51187d937d87d799be9a10fa30732ee31432c`, Strata control 0.2.28 / CUDA engine 0.1.75.1, one slot, `--kv int8`, `--expert-cache auto`, `--prefill 2048`, `--max-context 262144`, direct PLE shard 2, pinned resident experts, no draft, 512 MiB adaptive reserve. Profile has 10,240 pairs; expert bytes total 21,390,950,400, largest expert blob 2,301,952 bytes. Auto cache selected 3,597 experts (7.00 GiB); pinned RAM complement 12.92 GiB. PLE probe 33,541 rows/s. The engine reports no file expert blob reads after resident load. Startup free VRAM 1,320 MiB; current sampled minimum 1,263 MiB. Guard v6 active, threshold strictly below 2,048 MiB for 10 continuous seconds. Detached service `run39-strata-q4xl-2.service` is healthy on loopback 8888. Health/model checks passed; one discarded 34-token warmup returned 16 reasoning tokens, zero drafts, 0 cached tokens. Warmup/request and logs: `/home/irae/bench-evidence/run39-q4xl-strata/strata-cell-2/`.

One cold near-260K sizing probe is running in detached service `run39-q4xl-sizeprobe-260k.service`. It uses the existing Run37 real-code corpus `quick-254k-high/request.json`, with only the model ID changed; `cache_prompt=false`, 128 output tokens, temperature 1, top-p 0.95, top-k 20, min-p 0, preserved thinking. Request: `strata-cell-2/sizeprobe-260k.request.json`; streamed output: `sizeprobe-260k.result.sse`; service log: `sizeprobe-260k.log`. Started 05:35 -0300. Completed at 05:37 -0300: actual input 260,081 tokens, 0 reused, prompt 123,897 ms / 2,099.2 tok/s, 128 generated in 2,619 ms / 48.9 tok/s, draft accepted 0/0. VRAM free stayed at 1,263 MiB; the resident RAM complement stayed 12.92 GiB with 0 expert blob reads; high-depth decode hit rate 82.1%. PLE direct read probe was 33,541 rows/s. The 128-token cap ended during thinking, with no answer; valid as a speed sizing point, not a quality or recall result. Reuse this matching speed point in the full ladder rather than repeating it. Global `pswpout` rose from 234,778 to 250,302 pages (+60.6 MiB); record this host paging as a deviation, separate from zero expert-file reads. The v6 guard did not fire; MemAvailable remained above 9.4 GiB. Health stayed ok. Evidence: streamed response `strata-cell-2/sizeprobe-260k.result.sse`, request `sizeprobe-260k.request.json`, server log `engine.log`, guard records `memory.csv` and `pressure.jsonl`, service exit `sizeprobe-260k.curl-exit` = 0. The cold speed/recall ladder started at 05:45 -0300 in detached service `run39-q4xl-ladder.service`, using int8/p2048/one slot/no drafting and zero cache reuse; near-260K speed is reused, with its exact-recall sentinel still queued. Completed so far: 4K (4080 input, 1880.4/69.7 tok/s; 4087-token sentinel exact), 16K (16378, 2441.8/69.7; 16367 sentinel exact), 32K (32749, 2413.6/71.1; 32756 sentinel exact), 64K speed (65526, 2373.4/72.2) and 65529-token sentinel exact. The 128K speed request is now in progress. All speed cells had 128 reasoning tokens and no drafts; recall outputs matched `DUNE-3145-EMBER`. A local parser initially compared the bundle UUID instead of the stated audit code; corrected expected values in the manifest and metrics, while preserving initial parser outputs as `*-metrics-parser-initial.json` and all original SSE. Queue files/evidence: `strata-cell-2/ladder/`; next rungs 64K recall through 260K exact recall. Owner correction: the coordinator's temporary `cc71305` ISTA scout queue addition was reverted locally in `run39` by commit `7d96a8cf` after `c6088d6c`; net `AGENT.md` matches the original Run 39 queue. No ISTA download, preparation, server, or scout measurement was started. Continue only the original authorized queue.

2026-12-08 05:49 -0300 heartbeat: preparation service `run39-q4xl-prep-corrected2.service` is inactive with successful exit; its completion marker and fresh trunk/pack/profile remain present. Ladder output grew: 128K speed completed at 2,291.0/65.0 tok/s and 128K exact-recall passed (131,064 input tokens); 160K speed is now running. Corrected recall metrics through 128K all pass; initial parser records remain preserved. Strata server and v6 guard remain active; GPU 14,648 MiB used / 1,263 MiB free at 98%, port 8888 listening on loopback, MemAvailable 9.77 GiB, SwapFree 7.29 GiB. No new block is eligible until this ladder closes. Next check in 20 minutes.

### q4xl-strata qwen-4-35b-a3b q4xl/int8 ctx 256k — ladder complete, run paused

Pinned XL revision `85a51187d937d87d799be9a10fa30732ee31432c`; Strata control 0.2.28 / CUDA engine 0.1.75.1, one slot, int8 KV, p2048, no drafting, 262144 allocation, 512 MiB reserve, direct SSD PLE, resident RAM experts and adaptive VRAM cache. The serving identity and placement are as recorded above. Ladder ran 2026-12-08 05:45–05:56 -0300; cold, zero prefix reuse, temperature 1, top-p .95, top-k 20, min-p 0, 128 reasoning output tokens for speed rows. Near-260K sizing point (260,081 actual tokens) was reused.

| actual input | prefill tok/s | decode tok/s | exact recall | note |
|--:|--:|--:|:--:|---|
| 4,080 | 1,880.4 | 69.7 | pass | 4,087-token sentinel |
| 16,378 | 2,441.8 | 69.7 | pass | parser target correction retained |
| 32,749 | 2,413.6 | 71.1 | pass | |
| 65,526 | 2,373.4 | 72.2 | pass | |
| 131,065 | 2,291.0 | 65.0 | pass | 131,064-token sentinel |
| 163,829 | 2,249.2 | 67.1 | pass | |
| 196,590 | 2,208.2 | 73.0 | pass | 196,592-token sentinel |
| 260,081 | 2,099.2 | 48.9 | fail | sizing speed; 260,080-token recall returned the correct code with extra prose, so not exact |

Largest exact-recall clean point: 196,592 tokens. 260K exact sentinel failed its exact-match check. All ladder metrics, requests, SSE and raw logs remain under `/home/irae/bench-evidence/run39-q4xl-strata/strata-cell-2/`; sizing evidence is under `strata-cell-2/sizeprobe-260k.*`. Corrected 4K/16K parser records are preserved alongside initial parser files. Expert residency remained 12.92 GiB in RAM with zero expert blob reads; no OOM/guard event. During ladder, host `pswpout` rose 226,985→250,302 pages; cgroup swap stayed zero, `MemAvailable` stayed above 9.9 GiB, and host full PSI was 0. The runbook treats swap growth as a speed-validity deviation; keep speed evidence but do not publish these tok/s as clean until coordinator review.

**Pause receipt (owner-directed, 2026-12-08 06:07 -0300):** stopped at the completed ladder checkpoint before any EvalPlus smoke or scored cell. Run 39 remains open; no push, merge, branch deletion, or worktree removal. Exact next action on resume: run the runbook's four-problem EvalPlus smoke for this XL/int8 configuration, then the full fast-mode EvalPlus only if its gate allows; keep the current server recipe. To restore the owned server and its v6 guard after an explicit resume: `systemctl --user start run39-strata-q4xl-2.service` (launcher `/home/irae/bench-evidence/run39-q4xl-strata/serve-q4xl-guarded2.sh`). At pause, `run39-q4xl-prep-corrected2.service` had exited successfully, `run39-q4xl-ladder.service` had exited successfully, and all ladder result files were complete. Deviation: host page-outs grew during the ladder; no new measurement was started after owner pause.

## 2026-12-09 — owner-approved resume

The latest owner order supersedes the pause receipt above. Start a fresh
`q4xl-strata` drafter scout after preflight; do not run EvalPlus or `xtend`
smokes for any Qwen4 arm. Run 42's scratch and evidence remain untouched
under `~/.cache/choose-a-local-llm/runs/run42/`. No Run42 service, benchmark
process, open file handle on its derived IQ3_XXS trunk or pack, or listener on
port 8888 was found. Its IQ3_XXS trunk and matching pack were retired from
`~/.local/share/strata/`; the shared profile, weights, and all Run42 evidence
were retained. The canonical XL HF snapshot files remain in place. Both file
sizes and pinned SHA-256 values pass. Strata Control and CUDA engine 0.1.77
are installed. Disk-only preflight passes for the HF cache, Strata data,
Run39 scratch, and evidence paths.

At 00:44 -0300, `MemAvailable` was 7.97 GiB, `SwapFree` 1.77 GiB, and memory
PSI full avg10/avg60 was 0.13/1.02. Earlier checks showed `MemAvailable`
4.48 GiB and `SwapFree` 5.72 GiB, then `MemAvailable` 9.20 GiB with
`SwapFree` 1.77 GiB. This indicates active host pressure despite the free RTX
(2 MiB used, 15,909 MiB free, 0%) and closed port 8888. No XL conversion,
server, arena load, or measurement has started. Hold GPU work; recheck memory,
swap, and PSI before any load. Linux guard v6 remains intact. Coordinator was
notified of the memory blocker.

At 01:29 -0300, the coordinator confirmed a clear memory gate and approved
bounded preparation. Rechecked locally: `MemAvailable` 17.1 GiB, `SwapFree`
5.1 GiB, PSI avg10/avg60 0.00, RTX 2 MiB used, and port 8888 closed. Started
`run39-q4xl-prep.service` detached with the reviewed Strata 0.2.29 / engine
0.1.77 recipe. It writes to the default `~/.local/share/strata` paths and
uses the pinned cached XL target and Dec 7 BF16 MTP source. The service is
bounded by `MemoryHigh=8G`, `MemoryMax=12G`, `CPUQuota=200%`, and `IOWeight=20`.
Logs: `~/.cache/choose-a-local-llm/runs/run39/q4xl-prep.log`; script:
`~/.cache/choose-a-local-llm/runs/run39/prepare-q4xl-strata.sh`. Both XL
shards passed the pinned size and SHA-256 checks. The trunk split is active;
log shows progress through 960 tensors and the trunk output is growing
(3,077,774,464 bytes at last check). The job uses 8.0 GiB cgroup memory under
the 12 GiB cap; host `MemAvailable` is 24.5 GiB, `SwapFree` 5.1 GiB, and PSI
avg10/avg60 remains 0.00. No server, arena load, or benchmark has started.
The coordinator received the start receipt. At 01:31 -0300, the splitter
log remains current and the trunk has grown to 13,144,104,064 bytes. Both
pinned shard checks passed. Host `MemAvailable` is 24.3 GiB, `SwapFree` 5.1
GiB, and PSI avg10/avg60 is 0.01/0.03; the bounded service remains active and
no RTX server is running.

At 01:35 -0300, prep completed with exit 0. The XL trunk has 1,021 tensors,
40 trunk layers, and 320 splits (24,125,226,112 bytes). The pack has 901
indexed tensors, 252 served natively, a 0.75 GiB arena, and 382 conversions
(80 exact, 302 rounded). The profile has 10,240 pairs. MTP fetch/verify passed
for all 31 pinned tensors; the Q8_0 MTP pack and runtime completed. The runtime
SHA-256 manifest includes the shipped CJK `draft_vocab.bin`. The released
q4-lite engine reports `mtp=1`, `dflash2=1`, and no DSpark feature. No matching
Strata-compatible public Qwen4 DSpark checkpoint was found. Do not substitute
DFlash2. A plan-only Control run resolved MTP K=8, `--spec-min-p 0.5`,
`--mtp-max-t 0`, xhigh effort config, 262144/int8/p2048, one slot, and direct
PLE. It did not start a server. Post-prep gate at 01:37 -0300: MemAvailable
17.6 GiB, SwapFree 5.1 GiB, PSI full avg10/avg60 0.00/0.01, GPU 2 MiB used,
port 8888 closed. The MTP-K8 auto-cache fit may proceed under Linux guard v6.

Startup attempts at 01:40 -0300 are preserved in separate scratch cells. The
first used `component:strata-q4-lite`, but the 0.1.77 release directory is not
registered in the separate component store, so Control stopped before model
load. The second used the released `strata-q4-lite` binary; it rejected the
GGUF `--pack` option before model load. Both attempts left the GPU free and
caused no measurement. The release manifest identifies the sibling `strata`
binary as the GGUF engine. Its SHA-256 matches the 0.1.77 manifest and
`--version` reports 0.1.77. Control plan-only validation with that binary
resolved all pinned Q4_K_XL/MTP K=8 flags. The full runner then started under
Linux guard v6 at 01:44 -0300.

Control `/metrics` confirmed `drafting: mtp`, `spec=8`, `mtp_max=0`,
`spec_min_p=0.50`, 2,905 expert slots / 5,784 MiB VRAM cache, and 1,258 MiB
free VRAM. The discarded 35-token warmup offered 12 MTP proposals and
accepted 11. The residency gate failed: the engine pinned 12.61 GiB of the
14.27 GiB expert complement, then fell back to file reads for 827 expert
blobs (7,299.3 MB) during the warmup, with 3,460 ms waiting on expert reads.
The engine log reports 2.9 GiB free RAM and says the whole resident mode does
not fit. No scored probe ran. Stopped only the Run39 server at 01:48 -0300;
port 8888 closed, GPU returned to 2 MiB used, and v6 exited without an OOM or
Xid. At handback, MemAvailable was 18.9 GiB, SwapFree 3.69 GiB, and PSI full
avg10/avg60 0.00/0.09. A new fit must keep every expert in GPU or pinned RAM
and retain at least 300 MiB of VRAM headroom. The coordinator received the
failure receipt. No Qwen4 coding smoke was run.

2026-12-09 02:49 -0300 — explicit-cache MTP scout block closed. The
262144 auto-fit selected 2,905 slots / 5,784 MiB and is invalid because its
warmup read expert blobs from the file tier. Separately, the 131072 auto-fit
reported 3,739 slots (7.27 GiB) but was stopped before warmup. The subsequent
explicit `--expert-cache 3739` request at 131072 exceeded that intended
byte budget and produced pageable fallback; that cell was stopped and
excluded. Following the owner instruction, did not rerun auto-fit. From the
actual cache bytes (7,443 MiB) divided by the pack's
2,301,952-byte maximum expert stride, the matched explicit request is
`--expert-cache 3391`; it resolved to 3,738 slots / 7,443 MiB. Both arms
report 12.65 GiB of pinned resident expert RAM, no expert-file reads, and the
same actual cache. Allocation is 131072; all MTP/control requests use xhigh,
zero prefix reuse, and four 512-token prompts at actual 4,081 / 4,112 /
32,750 / 32,788 tokens. Linux v6 guard remained active for every model cell.

Completed MTP K2–8 vs drafting-off controls at 4K/32K. Initial one-sample
scout for K2–7 is under the paired cells in Run39 scratch; K8 uses the
matched `q4xl-mtp-k8-ctx131072-n3391` and
`q4xl-control-ctx131072-n3391` cells. Repeated the promising K5 and K6 arms
and their matched controls twice more, alternating, for three independent
samples per arm. Aggregate decode speedups (geometric mean over the four
prompt ratios): K2 1.343x, K3 1.322x, K4 1.367x, K5 1.378x (n=3), K6
1.422x (n=3), K7 1.265x, K8 1.267x. K6 leads; its average MTP/control
rates are 84.8/67.2 tok/s at 4K real-code, 104.8/76.8 at 4K edit,
121.8/73.1 at 32K real-code, and 99.1/69.3 at 32K edit. K5 is the runner-up
at 1.378x. The full per-prompt matrix and repeat evidence paths are in
[results.md](./results.md); raw TTFT, prefill, wall-time, proposal/acceptance,
residency, memory, PSI, and per-request summaries remain in
`~/.cache/choose-a-local-llm/runs/run39/` under the corresponding MTP/control
cell directories and `sweep-k2-k7.log` / `sweep-repeat-k5-k6.log`.

Every K2–8 request had 0 expert-file blobs and 0 reused tokens. MTP minimum
sampled free VRAM was 1,185 MiB (K8); repeated K5/K6 minima were 1,231 /
1,221 MiB. Matched controls had 2,489 MiB minimum free VRAM. The model
processes' `VmSwap` and Run39 cgroup `memory.swap.current` stayed zero.
Host-wide used swap, from guard `memory.csv`, ranged about 3.0–5.1 GiB and
was about 3.0 GiB at close; host `pswpout` rose 23,624 pages (~92 MiB) across
the recorded cells. This is a speed-validity caveat; submit rates for
coordinator review rather than calling them clean. Memory PSI rose
transiently during resident loading but settled near zero between cells. No
v6 trip, OOM, GPU fault, or expert-file fallback occurred in valid 131072
cells. Final close: repeat orchestrator exited success; no Run39 server/guard
is active, port 8888 is closed, RTX is 2 MiB used / 15,909 MiB free, and
MemAvailable is 26,787,076 kB (~25.5 GiB). Run 42 was not touched; no
site/public data or Qwen4 coding smoke was run.

Operational detail: the first manual K8/control service units had the
transient default `TimeoutStopSec=2s`; the idle control stop was escalated
from SIGTERM to SIGKILL after its 2-second timeout, then GPU/port/memory were
verified free. Subsequent sweep units set `TimeoutStopSec=90s` and exited
cleanly. K2 logged Strata's prior-unclean-exit warning but then loaded,
passed the resident gate, and completed valid requests; all later starts were
clean. The first sweep-controller invocation exited on an unbound local
before any model load; fixed before re-launch, with no GPU allocation or
measurement. Both scratch logs are retained.

**Coordinator decision (2026-12-09 05:48 -0300):** lock K6 as the candidate
for 64K/128K qualification only, at matched 131072 allocation, explicit
`--expert-cache 3391` (3,738 actual slots / 7,443 MiB), int8 KV, p2048, one
slot, xhigh, pinned resident complement, direct SSD PLE, and matched
drafting-off control. K6 won all four 4K/32K comparisons versus control and
leads the aggregate at 1.422x; scout rates remain provisional because of host
paging, despite zero Run39 cgroup swap and zero expert-file reads. This is a
candidate for depth qualification, not a final serving selection or score.

**Hold:** no GPU launch until the owner authorizes depth work and Run42 is
confirmed not to contend for the device. Do not start services, change serving
settings, run smokes or scores, or attempt 192K/near-260K. Keep detached
observation only. Once separately authorized, run only the 64K/128K candidate
qualification against the matched control; record its request-level residency,
paging, swap, PSI, and timing evidence. Existing 131072 scout evidence does
not qualify deeper contexts. No greedy parity, exact recall, or quality
qualification is implied by the completed speed scout.

## 2026-12-09 15:51 -0300 — XL trunk rebuild receipt; GGUF update hold

**Finding:** the XL trunk and pack recorded complete at 01:35 were absent from
`~/.local/share/strata/` at 15:43 (only the profile and MTP runtime remained).
The profile (`2d2b771d…`) and MTP runtime (`runtime.sha256`) were verified present
and unchanged. The Run 42 IQ3_XXS trunk and pack are still present; they are
Run 42 inputs and were not touched.

**Rebuild:** `run39-q4xl-rebuild-xl.service` (script
`~/.cache/choose-a-local-llm/runs/run39/rebuild-xl-trunk-pack.sh`, log `rebuild-xl.log`,
outputs `rebuild-xl/`) rebuilt the trunk and pack from the **old** XL shard 1
(`c70ce391…`, still the cached file at start), with the shard-2 PLE
`419b9385…` checked and unchanged. Trunk: 1,021 tensors, 24,125,226,112 bytes,
SHA-256 `669b6a05…`, which matches the 01:40 manifest, so the split is
deterministic. Pack: 382 conversions (80 exact, 302 rounded). Completed 15:51 -0300.

**Status:** this derived trunk and pack are old-shard-1 outputs. They are NOT
reusable for timed work. The owner's correction holds all GGUF downloads, changes,
evictions, target rebuilds and new timed requests until the coordinator's receipt.
The coordinator owns the update to `252c8a4e…` shard 1 (`df7f699d…`) through
`hf download`. The old shard-1 link retirement is also the coordinator's.
Preserved, not deleted: trunk, pack, `rebuild-xl/*` hashes.

**Downloads:** the runner started no download. Coordinator units
`run39-xl-gguf-dec7-coordinator` and `run39-xl-gguf-retire-coordinator` were
observed active and were not touched.

**Heartbeat:** the 20-minute heartbeat stays active. Its ticks report only the hold,
the coordinator receipt wait and the rule that no timed work starts before it.

**Next action:** wait for the coordinator's verified receipt for the updated
shard 1, then compare the derived trunk's unaffected payloads with the new source
or rebuild one trunk from the updated shard only, with the Dec 7 MTP runtime
unchanged. Then update the active Strata target pins on `run39`. The scout
controller `sweep-scout2-k2-5.sh` (MTP K=2–5, matched drafting-off controls,
3 alternating repeats, `STRATA_ROUTE_TAIL_SKIP=0` pinned and verified in the
engine child environment) is staged and has not run.

## 2026-12-09 16:00 -0300 — scout launched on updated XL shard 1 snapshot

**Owner correction (16:00):** start Strata now with the existing derived trunk and
pack, the Dec 7 MTP runtime, tail-skip off, and the K cap. No rebuild for the file
update.

**Inputs.** Derived trunk `Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf`
(`669b6a05…`) and pack `packs/qwen4-ud-q4-k-xl`, built 15:50 from the **old**
shard 1 (`c70ce391…`). **Provenance only:** no byte comparison of the derived
trunk against the updated shard 1 (`df7f699d…`) has been performed, and none is
claimed. The owner ruled that comparison out during timed work. Profile
`2d2b771d…` and MTP runtime (Dec 7, `runtime.sha256`) are unchanged.
PLE: shard 2 is the same blob, `419b9385…`, at both snapshot revisions (inode
3801102). The scout's PLE path is the new snapshot `252c8a4e…/UD-Q4_K_XL/…00002-of-00002.gguf`.
Updated shard 1 is the coordinator's and is not referenced by the scout.

**Launch.** Detached controller `run39-scout2-k2-5.service`, script
`sweep-scout2-k2-5.sh`, base configs `scout2-base-{mtp,ctl}.json`
(`STRATA_ROUTE_TAIL_SKIP=0` in env). Matrix: MTP K=2,3,4,5 and matched drafting-off
controls, three alternating repeats, 131072, `--expert-cache 3391`.

**Gates and checks.** Pre-load gate passed. Child env verified on the engine
process (`child-env.txt`): `STRATA_ROUTE_TAIL_SKIP=0`. Warmup passed with
drafting `mtp`. The first launch stopped before warmup on a checker bug, which
counted the v6 guard process as an engine process. Fixed to match the engine
executable only. No timed request came from the failed launch. The stray unit
was not present when rechecked.

**Progress at 16:00:** MTP K=2 r1 complete; its control is in its timed speed
requests. Log grows. GPU 14.6 GiB, 97%.

**Deferred:** catch-up to runbook commit `8221494e` (pinned GGUF text,
"coordinator byte-check-before-reuse" wording) waits for a safe boundary
between arms, and the GPU must not wait for it. The llama.cpp arm uses the new
snapshot later.

## 2026-12-09 16:05 -0300 — heartbeat tick, scout MTP K2–5 — running

Job: `run39-scout2-k2-5.service` (controller `sweep-scout2-k2-5.sh`, log
`sweep-scout2-k2-5.log`). One controller active; no second job started; no
replacement.

Output growth since last tick: `sweep-scout2-k2-5.log` 28,372 B / 133 lines
(16:04:31) → 30,222 B / 147 lines (16:04:51), +1,850 B / +14 lines in 20 s.
This is real output growth, not process liveness. Baseline recorded for the
next tick: 30,222 B / 147 lines at 16:04:51.

Progress: 24 cells planned (3 alternating repeats × K2–5 × {MTP, drafting-off
control}). Complete: rep1 MTP K2, control K2, MTP K3, control K3, MTP K4 (5/24).
Running: rep1 control K4 (cell 6/24), `run39-scout2-ctl-k4-r1.service`.

Latest complete cell (MTP K4 r1), decode tok/s: 4K real-code 96.0, 4K edit
104.2, 32K real-code 106.8, 32K edit 98.9. Each request had 0 file blobs and 0
reused tokens. Engine: 3,738 slots / 7,443 MiB, `spec` 4, min sampled VRAM
1,243 MiB.

Gates at tick:
- GPU: 16:04:46 2 MiB / 0% (pre-load); 16:04:58 12,396 MiB used, 3,515 MiB
  free, 0% while the K4 control loads.
- Port 8888: no listener yet; the control server is still loading
  (`FileExpertSource: allocating 12.65 GiB page-locked cache complement`).
  Recheck next tick.
- MemAvailable 26,317,956 kB (about 25.1 GiB). SwapFree 5,229,844 kB of
  8,388,604 kB (host swap used about 3.2 GiB; inside the recorded 3.0–5.1 GiB range).
- PSI memory: some avg10/avg60/avg300 0.06/1.90/2.35; full 0.03/1.05/1.38.
- Host `pswpin` 1,791,675 and `pswpout` 6,660,327 (cumulative since boot;
  not compared against the earlier per-run counters).
- Linux v6 guard: PID 2190011 active on `scout2-ctl-k4-r1`; script
  `checkpoint/observe-pressure-v6.py` SHA-256 `e663927b…` matches the verified hash.
  Guard check at tick: MemAvailable strictly below 2,048 MiB for 10 continuous
  seconds not met (26 GiB available); no trip.
- Run 42 not touched; no site or published data changed.

Coordinator: no completed task or block receipt this tick (the K2–5 scout
block is still running), so nothing sent.

Naming: `status-lines.md` has no task word for a drafter width scout. The
chat line uses `scout(mtp-k2-5)`. Variant `q4xl/int8/xhigh`; the drafter
arm is in the numbers. Deviation: none to the run itself.

Working tree: this tick is appended uncommitted to `state.md`, as the 16:00
launch entry was. Block-close commit follows the coordinator flow.

Next check: 16:25 -0300.

## 2026-12-09 16:25 -0300 — heartbeat tick, scout MTP K2–5 — running

Job: `run39-scout2-k2-5.service` (controller `sweep-scout2-k2-5.sh`, log
`sweep-scout2-k2-5.log`). One controller active; the engine on the loopback is
`run39-scout2-ctl-k3-r3.service`. No second job started; no replacement.

Output growth: the last tick's baseline was 30,222 B / 147 lines (16:04:51).
Now 111,612 B / 499 lines (16:24:22) and 112,671 B / 502 lines (16:24:50).
That is +82,449 B / +355 lines since the baseline and +1,059 B / +3 lines within
this tick. This is real output growth, not process liveness.

Progress: 24 cells planned. Complete 19/24: rep1 all 8 (MTP and control, K2–K5),
rep2 all 8, rep3 MTP K2, control K2, MTP K3. Running: rep3 control K3 (cell 20,
4K edit probe started 16:24:26). Remaining after it: rep3 MTP K4, control K4,
MTP K5, control K5.

Latest complete cell (MTP K3 r3), decode tok/s: 4K real 89.6, 4K edit 103.8,
32K real 110.4, 32K edit 94.2. Each request had 0 file blobs and 0 reused tokens.
Engine: 3,738 slots / 7,443 MiB, `spec` 3.

Gates at tick:
- GPU: 13,422 / 16,311 MiB used, 2,489 MiB free, 93% util. Sampled min VRAM in
  this cell 1,257 MiB; the 300 MiB gate was not hit.
- Port 8888: listening on 127.0.0.1 (pid 2232156, Strata control serving the K3 r3 control).
- MemAvailable 8,814,748 kB (about 8.4 GiB). It fell from about 26.5 GB at
  16:23:53 while the control engine loaded (engine RSS 22.8 GB). It is above the
  2 GiB guard threshold; no trip.
- SwapFree 5,270,504 kB of 8,388,604 kB (about 3.0 GiB used), inside the 3.0–5.1 GiB range.
- PSI memory: 16:24:22 some/full avg10 10.12/5.85 (during load); 16:24:50
  some avg10/avg60/avg300 3.05/4.11/3.56, full 1.76/2.31/2.05.
- Host `pswpin` 1,800,999 and `pswpout` 6,660,327 (cumulative since boot).
- Linux v6 guard: PID 2232163 active on `scout2-ctl-k3-r3`; script SHA-256
  prefix `e663927b` matches the verified hash.
- Run 42: no process found; not touched.

Coordinator XL units (not runner-owned, not touched): `run39-xl-gguf-dec7-coordinator`,
`run39-xl-gguf-verify-coordinator` and `run39-xl-gguf-retire-coordinator` show
`failed` (exit 1). The dec7 download finished, and its `verified` marker is dated
15:55. `gguf-dec7-upgrade/compare-and-retire.log` shows shard 2 `OK` at
252c8a4e, then an `AttributeError` (`ReaderField` has no `parts`) in the
coordinator's `compare-and-retire.py`. The old shard-1 link was not retired.
The running scout uses the derived trunk and the shard-2 PLE, not updated shard 1,
so this does not affect the running job. Coordinator action needed.

Coordinator: no completed task or block receipt this tick (the K2–5 block is still
running), so nothing was sent.

Naming: task `scout(mtp-k2-5)`, model `qwen-4-35b-a3b`, variant `q4xl/int8/xhigh`;
the drafter arm is in the numbers. Deviation: none to the run itself.
Working tree: this tick is appended uncommitted to `state.md`.

Next check: 16:45 -0300.

## 2026-12-09 16:44 -0300 — heartbeat tick, scout(mtp-k2-5) — block complete

Job: `run39-scout2-k2-5.service` (controller `sweep-scout2-k2-5.sh`, log `sweep-scout2-k2-5.log`).
Completed at 16:30:44 (`sweep-scout2-k2-5.completed`). No job active; no replacement started.

Output growth: last tick baseline 111,612 B / 499 lines (16:24:22). Final 139,128 B / 614 lines
(16:30:44), so +27,516 B / +115 lines since the last tick. Real growth, not process liveness.

Progress: 24/24 cells complete (3 alternating repeats × K2–5 × {MTP, drafting-off control}). Every
probe has 0 file blobs and 0 reused tokens. Every MTP probe has accepted drafts; every control has
0 offered. Engine: 3,738 slots / 7,443 MiB, 131072 allocation, int8 KV, p2048, one slot, xhigh.

Gates at tick (16:44:21–16:44:28):
- GPU: 2 MiB / 16,311 MiB used, 0% (RTX idle). Min sampled VRAM across all 24 cells 1,231 MiB; the 300 MiB gate held.
- Port 8888: no listener (engine stopped).
- MemAvailable 26,152,780 kB (about 24.9 GiB), above the 2 GiB guard threshold. Guard v6 never tripped
  (`checkpoint/observe-pressure-v6.py`, SHA-256 prefix `e663927b`). Low point during control loads was about 8.4 GiB (16:24).
- SwapFree 5,312,976 kB of 8,388,604 kB (about 3.0 GiB used), inside the 3.0–5.1 GiB range.
- PSI memory: some avg10/avg60/avg300 0.00/0.00/0.16; full 0.00/0.00/0.08.
- Host `pswpin` 1,809,345 and `pswpout` 6,666,049 (cumulative; +5,722 pages since the 16:25 tick).
- Run 42: no process found; not touched.
- Coordinator XL units (`run39-xl-gguf-dec7/verify/retire-coordinator`) still show `failed`. The
  compare-and-retire step, not the runner, is what failed, and the old shard-1 link is not retired.
  Coordinator action still needed before the llama.cpp arm. Not touched.

Block result (MTP / drafting-off control, decode tok/s, mean of 3 alternating repeats; geometric mean over the four probes):

| K | 4K real code | 4K edit | 32K real code | 32K edit | geometric mean |
|--:|--:|--:|--:|--:|--:|
| 2 | 81.5 / 67.5 | 94.6 / 75.3 | 100.5 / 74.6 | 86.1 / 68.8 | 1.265x |
| 3 | 88.2 / 67.2 | 103.7 / 76.6 | 105.9 / 74.6 | 90.0 / 69.8 | 1.343x |
| 4 | 92.2 / 67.7 | 102.3 / 76.2 | 104.4 / 74.4 | 96.9 / 70.2 | 1.372x |
| 5 | 93.8 / 66.6 | 104.6 / 72.0 | 114.8 / 73.2 | 91.0 / 72.7 | 1.415x |

Per-repeat geometric means: K2 1.274 / 1.263 / 1.254; K3 1.321 / 1.318 / 1.389; K4 1.423 / 1.310 / 1.377; K5 1.427 / 1.459 / 1.366.
Ranking: K5 leads, K4 is second, and the K3 and K2 gaps are about 0.03–0.07x. Spread between repeats is about 0.1x. K5 and K4 are not separated beyond that spread.
Scout 1 (results.md) had K6 at 1.422x and K5 at 1.378x. K6 is not in scout 2. The K5 result here (1.415x) and the earlier K6 lead differ by about the repeat spread. Coordinator review is needed to choose the width.

Engine-logged defaults, recorded and not changed by the runner: the prefill CPU share is ON by default for prompt chunks up to 3072 tokens, and the expert cache adaptive defaults apply. Flagged for coordinator review of speed validity, as with scout 1.

Verdict: block `scout(mtp-k2-5)` complete as a speed scout at 131072 only. No greedy parity, exact recall, quality or coding smoke run. No depth above 131072 is qualified. Nothing is selected. Coordinator selection needed before any 64K/128K qualification (separately authorized).
Evidence: `~/.cache/choose-a-local-llm/runs/run39/scout2-{mtp,ctl}-k<K>-r<R>/probes/*.summary.json`, `sweep-scout2-k2-5.log`, `sweep-scout2-k2-5.completed`.
Deviation: none to the run itself.

Coordinator: block receipt sent for `scout(mtp-k2-5)` (completed block only). Commit on `run39` (state.md and results.md only, not pushed). The XL and llama.cpp blockers stay in this file, not in the receipt.

Next action: no timed work. Wait for coordinator selection (K-width and depth authorization) and the verified XL shard-1 receipt for the llama.cpp arm.

Naming: task `scout(mtp-k2-5)`, model `qwen-4-35b-a3b`, variant `q4xl/int8/xhigh`, ctx 128k.

Next check: 17:04 -03:00.

## 2026-12-09 17:49 -0300 — Strata depth block (64K, 128K), results

Arms ran on the existing derived trunk `669b6a05…` (verified valid by the
coordinator), PLE at the same bytes on snapshot `252c8a4e…`, 131072 allocation,
explicit `--expert-cache 3391` (3,738 slots / 7,443 MiB), int8 KV, p2048, one
slot, xhigh, zero prefix reuse, 512 output tokens, `STRATA_ROUTE_TAIL_SKIP=0`
verified in the engine child env on each arm. Each treatment is followed by its
matched drafting-off control. Rung prompts: 64K = 65,527 tokens; 128K = 129,085
tokens (the 2026-12-08 128K request trimmed by 8,000 characters from its middle,
so the rung sits near alloc − 2048). n = 1 per arm.

| arm | 64K tok/s | off 64K | 128K tok/s | off 128K |
|---|--:|--:|--:|--:|
| MTP K=5 | 79.9 (1.16x) | 68.6 | 107.3 (1.43x) | 75.0 |
| MTP K=4 | 81.4 (1.24x) | 65.8 | 102.1 (1.36x) | 75.3 |
| MTP K=3 | 93.6 (1.36x) | 68.7 | 88.4 (1.17x) | 75.8 |
| DFlash2 K=5 | 93.6 (1.39x) | 67.5 | 99.5 (1.36x) | 73.2 |
| DFlash2 K=4 | 90.0 (1.36x) | 66.3 | 104.8 (1.45x) | 72.3 |

Deviation: the 128K rung is 129,085 tokens, not exactly alloc − 2048. Lookup
was not run at depth (dropped by the coordinator as not an eligible drafter).
Off-control runs for K=3,4,5 used the same configuration, one boot each.

**Owner directive withdrawn (17:xx):** a `maxspeed(mtp-k5)` sizing block was
relayed to the runner by the coordinator as owner-authorized and then withdrawn
as not authorized. It was NOT started, and no measurement, cache sizing, or
allocation was run for it. This note is the record that it was withdrawn.

**Next:** the llama.cpp arm per the runbook (official `llama-server` b13007,
shard 1 `df7f699d…` and shard 2 `419b9385…` at snapshot `252c8a4e…`). Embedded
`draft-mtp` against `--spec-type none` at K=1–5 on the same 4K/32K prompts.

## 2026-12-09 19:28 -0300 — heartbeat tick, scout(llama-mtp-k1-5) — running

Job: `run39-llama-driver.service` (script `llama-driver.sh`, arm `llama-arm.sh`, output `llama-arms.log`). One driver active; no second job started; no replacement.

Output growth: `llama-arms.log` 14,413 B / 160 lines (19:27 snapshot) → 14,752 B / 164 lines (19:28:17 → 19:28:37). Real growth, not process liveness.

Progress: driver cells 19/21 complete (rep1 9/9, rep2 6/6, rep3 4/6), plus the earlier `mtp K5 r1`. Running: `llama-mtp-k4-r3` (server unit `run39-llama-mtp-k4-r3-srv.service`, loading at 19:28). Pending: `llama-off-k4-r3`.

Gates at tick (19:28): GPU 2 MiB / 16,311 MiB at 19:28:17, then 3,072 MiB during the K4 r3 load at 19:28:56. Port 8888 closed at 19:28:17, open at 19:28:56 (K4 server). MemAvailable 25.3 GB, SwapFree 5.44 GB (about 2.9 GiB used), PSI memory avg10 0.02 / avg300 1.16 (full 0.02 / 1.16). v6 guard PID 2428717 active on the K4 r3 server. Between-arm gap at 19:28:17 had no guard process; it was running again by 19:28:56.

Coordinator: no completed task or block receipt this tick (the llama block is still running), so nothing sent.

Naming: `scout(llama-mtp-k1-5)`, model `qwen-4-35b-a3b`, variant `q4xl/q8/xhigh`. Llama's `-c 262144` allocation and `-ncmoe 40` are the llama arm's settings, not the Strata matched set.

Working tree: this tick is appended uncommitted to `state.md`. Commits and pushes are not part of this tick.

## 2026-12-09 19:44 -0300 — heartbeat tick, scout(llama-mtp-k1-5) — stopped (driver failed)

Job: `run39-llama-driver.service` (script `llama-driver.sh`, arm `llama-arm.sh`, log `llama-arms.log`). The unit is `failed` (exit 1) since 19:29:20. No llama, Strata or guard process is running. No replacement was started, and the driver was not restarted in this tick.

Output growth: the 19:28 tick baseline was 14,752 B / 164 lines. The final write, in the stop sequence at 19:29, brought it to 14,892 B / 166 lines. It has been flat since: 14,892 B / 166 lines at 19:44:58. The driver is producing no output.

Progress: 19/21 driver cells complete (rep1 9/9, rep2 6/6, rep3 4/6: MTP K2, off K2, off K3, MTP K3). The driver stopped at `llama-mtp-k4-r3` (cell 20/21). `llama-off-k4-r3` is pending. No timed row exists for K4 r3: its `probes/` directory is empty.

Stop cause: the arm's pre-speed gate (`llama-arm.sh` line 39) read `MemAvailable` below 2 GiB before `speed-4k-realcode` and exited 22. The driver then stopped with `rc=22` and exited 1. While the K4 r3 server loaded and warmed up, `MemAvailable` fell from about 24 GB to a minimum of 463 MiB (19:29:18). The warmup completed and health was `ok`. The longest continuous run below 2,048 MiB in `memory.csv` (172 rows) was 6.83 s. The v6 rule (10 continuous seconds) was not met. The scope OOM and oom_kill counters stayed 0, and there was no GPU fault. So this stop came from the arm's instantaneous gate, not from the v6 guard. The llama load peaks near 21.5 GB of tree RSS at `-c 262144` with `-ncmoe 40`.

Gates at tick (19:44:58): GPU 2 MiB used / 15,909 MiB free, 0%. Port 8888 has no listener. `MemAvailable` 25,942,496 kB (about 24.7 GiB). `SwapFree` 5,159,516 kB of 8,388,604 kB (about 3.1 GiB used). PSI memory full avg10/avg60/avg300 0.00/0.00/0.06. Host `pswpin` 2,372,120 and `pswpout` 7,800,401 (cumulative since boot). Run 42 was not touched.

Coordinator: no completed task or block receipt this tick. The llama block is not complete (19/21), so nothing was sent. The blocker is recorded here and in the chat line.

Naming: task `scout(llama-mtp-k1-5)`, model `qwen-4-35b-a3b`, variant `q4xl/q8/xhigh`, n/N 19/21. The `-c 262144` allocation and `-ncmoe 40` are arm settings, not the Strata matched set.

Working tree: this tick is appended uncommitted to `state.md`, as before. No commit, no push, no edit to `results.md`.

Next check: 20:04 -03:00. Observation only. Resuming the K4 r3 and K4 off cells needs a runner or coordinator decision on the memory gate.

## 2026-12-09 20:05 -0300 — heartbeat tick, scout(llama-mtp-k1-5) — stopped (no job active)

Job: none active. `run39-llama-driver.service` failed at 19:29 (rc 22, pre-speed gate), and the K4 r3 retry unit `run39-llama-retry-k4-r3.service` (script `llama-retry-k4-r3.sh`, written 19:46:11) failed at 19:49:48 with `stopped at mtp 4 3 rc=18`. The retry was started by a unit that this file does not record; it is recorded here from the filesystem. No replacement was started at this tick.

Output growth: 19:44 tick baseline 14,892 B / 166 lines. Now `llama-arms.log` 15,467 B / 172 lines, last write 19:49. The +575 B / +6 lines came only from the failed retry (19:46–19:49). Zero growth since 19:49:48.

Progress: 19/21 driver cells complete (unchanged). `llama-mtp-k4-r3` is NOT a complete cell. Its `probes/` directory holds speed-4k-realcode, speed-4k-edit and speed-32k-realcode, and the 32k-edit probe was cut off at the stop. These three rows are partial evidence only: not counted, not published, and no matched off cell exists. `llama-off-k4-r3` never ran. Remaining: 2 cells (K4 r3 MTP, K4 r3 off).

Stop cause (K4 r3 retry, mtp): the v6 guard wrote `stop-reason.txt` at 19:49:35: "MemAvailable 0.0 MiB strictly below 2048 MiB for 10.06 s". `memory.csv` agrees: available RAM 0.0 MiB over the final rows, tree RSS about 250 MiB, host swap about 5.39 GiB used (above the earlier 3.0–5.1 GiB band). Teardown then ran: `run39-llama-mtp-k4-r3-srv.service` was stopped at 19:49:46, and systemd-oomd SIGKILLed 27 processes in that unit at 19:49:48 (peak 23.1G, swap peak 1.4G). The scope OOM counters and the GPU were not the trigger. Guard v6 SHA-256 is `e663927b…`, as before. This is the second memory stop on K4 r3 MTP (the first was the 19:44 pre-speed gate, MemAvailable below 2 GiB at 19:29 start); a third resume would repeat it at the same settings.

Gates at tick (20:04:47–20:05): GPU 2 MiB used / 15,909 MiB free, 0%, no compute processes. Port 8888: no listener. MemAvailable 25,732,472 kB (about 24.5 GiB). SwapFree 5,123,860 kB of 8,388,604 kB (about 3.2 GiB used). PSI memory some avg10/avg60/avg300 0.00/0.12/1.29, full 0.00/0.12/1.25. No Run 39 server or guard process. Run 42 was not touched.

Coordinator: no completed task or block receipt this tick. The llama block is stopped at 19/21, not complete, so nothing was sent.

Naming: task `scout(llama-mtp-k1-5)`, model `qwen-4-35b-a3b`, variant `q4xl/q8/xhigh`, n/N 19/21. The `-c 262144` allocation and `-ncmoe 40` are arm settings, not the Strata matched set.

Verdict: stopped, not failed in the scoring sense. Resuming K4 r3 MTP and off needs a runner or coordinator decision on the memory gate. Deviation: none to the run's settings; the stop is an environmental memory stop recorded above.

Working tree: appended uncommitted, as in earlier ticks. No commit, no push, no edit to `results.md`.

Next check: 20:25 -03:00. Observation only.

## 2026-12-09 20:20 -0300 — coordinator decision: close Run 39, release the GPU

**Decision (coordinator, 20:20):** close Run 39 now. Do not retry MTP K=4 rep 3.

**Reason:** the llama arm `-c 262144 -ncmoe 40` keeps every expert layer on the CPU through
mmap, with about 23 GB of mapped GGUF pages in its own cgroup. MemAvailable fell to about 0
at 32K in the K=4 rep 3 retry and systemd-oomd killed the unit (33.4 GB of 33.4 GB, swap
over 90%). Probes show file reads (`read_bytes` delta about 1.36 GB at 32K real code) and
swap-ins. The llama residency gate is not reliably met. The competing consumer is
llama-server's own mapped model, not another process. About 6.7 GB of VRAM was unused.

**Llama status:** `scout(llama-mtp-k1-5)` is **partial, provisional**: 20 of 22 planned arm
cells completed (the coordinator's count was 19/21; the difference is the off-K1 control,
which completed). Missing: MTP K=4 rep 3 and off K=4 rep 3. Table in results.md.

**Paused, pending a refit (not failed, not run):**
- MTP K=4 rep 3 and its off control.
- ngram-simple caps 2–5 (driver `llama-ngram-driver.sh` never started; the retry did not complete).
- llama 64K and near-128K depth for the leaders.
- llama recall ladder.
The refit needs fewer CPU expert layers to use the idle VRAM, and a residency check under load.

**Teardown:** the retry unit stopped at rc 18 and the `run39-llama-*` units are in failed
state. At 20:16: GPU 2 MiB and 0%, port 8888 closed, no llama or engine process, MemAvailable
25.6 GB. Strata units and the llama driver have no active unit. Heartbeat disabled after commit.
