# Run 48 results: qwen4-ista-iq3xxs-strata-f16

Unscored attempts. The coordinator scores them. Evidence is under `~/.local/share/choose-a-local-llm/evidence/run48/`.

| Block | Attempt | End | Tool calls (failed) | Peak ctx | Nudges (tool / model) | Loop | Branch | Evidence |
|---|---|---|---|---|---|---|---|---|
| 1 | mendel-guided-xhigh | complete | 308 (11) | 282557 of 380928 | 0 / 1 | ok, worst 0.28 | `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-xhigh-guided-v3.1-issue-13-run48` at `dc3bbc56` | `run48/mendel-guided-xhigh/` |
| 2 | mendel-blind-high | complete | 199 (13) | 163445 of 380928 | 0 / 0 | ok, worst 0.38 | `qwen4-35b-a3b-gsq-iq3xxs-strata-f16-high-blind-v1.2-issue-13-run48` at `8b7469af` | `run48/mendel-blind-high/` |

Both attempts used the same serving config. Block 2 had two rejected starts on a fallen-back prefill chunk (1536 instead of 2048) before a clean start. Those rejected starts are in its evidence folder and did not run.

Serving: Strata control 0.1.77, engine 0.1.77 (Strata v0.2.29), FP16 KV, `--max-context 385024`, `--expert-cache 2725`, `--prefill 2048`, drafting off, `STRATA_ROUTE_TAIL_SKIP=0` in the engine child. Pi 1.9.0 on the host and in the sandbox. Pi window 380928.

Block 1 base `470429fc`. Block 2 base `5bc3d921`.

Git history reads: every git command in both sessions reads the task branch and its base. Block 2 has one `git log --oneline --all` on a path inside the sandbox repo. That repo holds only the base and the task branch, so `--all` reads nothing beyond the attempt.

Suspend monitor: 0 suspends and 0 resumes in either block. Guard v6: no stop in either block. Host available RAM stayed above 2 GiB.
