# Run 35 state

Planned 2026-12-02. No block has started.

## Derived values

Format `NAME = value (source)`.

- `WORKTREE = /Users/irae/code/choose-a-local-llm-run35` (run35 worktree).
- `LLAMA = /Users/irae/.local/share/choose-a-local-llm/llama.cpp-b12909` (verified build 12909).
- `TOKENIZER = /Users/irae/code/choose-a-local-llm/scratchpad/run35-setup/tokenizer` (six files at the pinned snapshot).
- `HOOK = unavailable` (webhook task created, but T3 returned no URL).
- `HEARTBEAT = scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` (20-minute interval).

Setup verified the model file at 17,629,760,736 bytes with the required SHA-256. The 8K load and benchy test passed. It stopped its server before this run.

`machine-setup` preflight results are in `results/machine-setup-preflight.log`, `results/machine-setup-preflight-after-docker.log`, and `results/machine-setup-final.log`. I quit Docker and Maestral with AppleScript. The final preflight still reports `ask little-snitch` and `fix reboot`. The copied Homebrew Node probe fails to load `@rpath/libnode.147.dylib`; setting `DYLD_LIBRARY_PATH` did not change the failure. The disabled Backblaze user menu item and system daemon still run. Per coordinator decision, I left Backblaze running and did not reboot. I did not change Little Snitch or use sudo. Wired is 25000, free memory is 17.0 GB, swap is 0, and disk has 57 GB free. GH auth passes; pi is 1.7.0; llama-benchy is 0.4.0. Docker and Maestral are off. No benchmark server is running.

## Deviations

- T3 created the webhook wake task `scheduled-task:ca0ed2a2-42c5-4b32-8125-4d4c9ab89410`, but returned no URL. Per coordinator decision, I deleted it. The 20-minute heartbeat `scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` is active. Long jobs will run under `nohup`.
- `iogpu.wired_limit_mb` read 0 at setup start, then 25000 after the model test. I did not set it.
- The preflight `ask little-snitch` is a copied-Node dynamic-library failure, not a confirmed Little Snitch deny. Per coordinator decision, I recorded it and made no firewall change.
- The preflight `fix reboot` is due to disabled services still running. Per coordinator decision, I did not reboot because the owner is asleep and reboot resets the wired limit.
