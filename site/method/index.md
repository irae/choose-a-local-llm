# Scientific method

This project answers one practical question for each machine. **Which local model, runtime and configuration does the best real coding work on this computer?**

Every method page in this section is independent of hardware and model. Machine picks, commands and numbers are on the [home page](/) and under [Models](/models/).

## Gated testing funnel

Full coding agent runs on every quant and runtime would take hundreds of GPU hours. So each candidate goes through four stages, and each stage costs more than the one before. A failure at any gate stops further tests of that configuration.

1. **Speed and memory ceiling ([Speed & Memory](/method/speed-and-memory)).** Pick the KV cache type and the drafter, find the largest context `-c` that loads, and sweep real-text decode speed from `4K` to the usable ceiling. A configuration fails this gate when it drops below **8 tok/s** or cannot hold a practical coding window.
2. **Single-turn coding quality ([Coding Quality](/method/quality)).** Run all 164 HumanEval+ problems in fast mode, with an `8192` reasoning budget, a `16384` output cap and temperature `0`. A configuration below **80% base pass@1** fails the quality gate.
3. **Tool-calling smoke ([Agent Coding](/method/agent-coding)).** Run a short, fixed dependency swap across several files with the coding agent. A configuration is dropped before any agent coding run when it emits malformed tool calls, has no tool-calling chat template, corrupts git state or loops at once.
4. **Full agent coding challenge ([Agent Coding](/method/agent-coding)).** Run the full multi-file repository task blind first. Guided runs only when the blind score is below `87%`. The run has live repetition-loop detection and compaction tracking. The best model available at scoring time grades it on a 100-point rubric against the git diffs, test logs and session telemetry.

## Core measurement rules

- **Measure the context a run uses, not only the allocated `-c`.** A `256K` KV cache allocation proves only that the weights and buffers fit at idle. Usable context ends where memory pressure grows swap, causes an out-of-memory error or drops decode below `8 tok/s`.
- **Do not let the prompt cache fake a speed.** A repeated prompt measures cache hits instead of compute. Every depth step uses fresh real code text.
- **Pin everything.** Every published row names the exact model file revision, server build, KV cache type, drafter flag, offload count and reasoning effort. A change to any one of these makes a new configuration row.
- **Never rescue a failing agent.** When a model enters a repetition loop or breaks git state, the run records the failure and stops. Prompt patches or sampler workarounds would hide the defect instead of measuring it.

## What this project does not measure

- **Power draw and energy efficiency.** These matter for datacenters. They do not decide which model codes better on a desktop or laptop I already own.
- **Concurrent throughput for many users.** One developer runs one main agent at a time. Multi-slot tests check headroom for round-robin sub-agents, not total batch throughput.
- **Custom weight quantization.** Making and validating new quantization schemes is separate work. I test published community weights at pinned revisions.
- **Complete model catalogs.** The goal is to find the few configurations worth coding with on real hardware. Ranking dozens of old checkpoints is not.

To run this process on your own machine, see the [operator documentation on GitHub](https://github.com/irae/choose-a-local-llm/blob/master/docs/repo/README.md).
