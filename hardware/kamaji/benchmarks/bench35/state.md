# Run 35 state

Planned 2026-12-02; work is on `/Users/irae/code/choose-a-local-llm-run35`, branch `run35`.

## Derived values

- `WORKTREE = /Users/irae/code/choose-a-local-llm-run35` (run35 worktree).
- `LLAMA = /Users/irae/.local/share/choose-a-local-llm/llama.cpp-b12909` (verified build 12909).
- `TOKENIZER = /Users/irae/code/choose-a-local-llm/scratchpad/run35-setup/tokenizer` (pinned tokenizer files).
- `HOOK = unavailable` (T3 did not return a webhook URL).
- `HEARTBEAT = scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` (20-minute interval).
- `KIT = hardware/kamaji/benchmarks/bench35` (`AGENT.md`).
- `BUDGET_MSG = Thinking budget reached. Give the final answer now.` (`AGENT.md`).
- `EVALPLUS_PYTHON = /Users/irae/.local/pipx/venvs/evalplus/bin/python` (`evalplus.codegen` shebang).
- `UQ4_C = 98304` (largest tested f16 server context with no additional swap growth; coordinator decision).
- `UQ4_WINDOW = 90112` (95% of 98304 rounded down to a 4096-token boundary; coordinator's >=46K-window selection).

Setup verified the model at 17,629,760,736 bytes with SHA-256 `e64276656f072e9b2197a61723667cbdb71da66a716ffd966e572c21088f3cd3`. The 8K load and benchy setup test passed. `machine-setup` was committed as `af9eb73f` and pushed to `origin/run35`.

## uq4-depth — complete, commit `afdec608` pushed to `origin/run35`

Weights: `/Users/irae/.cache/huggingface/hub/models--unsloth--Inkling-2-Mini-GGUF/snapshots/8078d149286eec7193795413b9e0643da6d11fa1/Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file`; llama.cpp build 12909, f16 KV, one slot, thinking high, vendor sampling. All listed cells are pp512/tg128 at depth 4096 with two runs.

| server `-c` | KV | pp512 tok/s | tg128 tok/s | Swap | Outcome |
|---:|---|---:|---:|---:|---|
| 131072 | f16 | 179.14 ± 0.24 | 7.32 ± 0.20 | grew 0.25 → 93.81 MB | fail: swap growth |
| 32768 | f16 | 179.34 ± 0.26 | 7.12 ± 0.39 | no further growth | comparison; below 46K window |
| 98304 | f16 | 178.50 ± 0.31 | 7.31 ± 0.09 | no further growth | selected: largest tested non-swapping f16 context with a >=46K window |
| 65536 | f16 | 178.88 ± 0.26 | 7.50 ± 0.02 (peak 8.00) | no further growth | recorded; not extended |

Swap was 0.25 MB before the first 131072 trial and increased to 93.81 MB during it. Later comparisons started at 93.81 MB and did not increase it. The 98304 server loaded, completed a real 4096 cell and shut down with wired memory at 2707 MB; the 65536 server also loaded, completed a real 4096 cell and shut down with wired memory at 2671 MB. The coordinator concluded that similar ~7 tok/s results at 32K and 96K indicate an M1 llama.cpp engine limit rather than a context-size effect. Per the latest coordinator instruction, no additional llama.cpp depth cells will be run; in particular, the 65536/32768 cell is omitted. q8_0 was not tested because the selected f16 context already provides the required window without additional swap growth.

The selection is `-c 98304` f16, `window=90112`: it is the largest tested f16 context below the swap-growing 128K setting, has no additional swap growth on its comparison cell, and leaves more than the required 46K window. Decode is still only about 7.3 tok/s; engine selection for agent rows awaits the oMLX and Ollama speed lines.

Cell evidence and memory/process logs are under `results/uq4-depth-4096*`, `results/uq4-depth-c*`, and the corresponding `server-uq4-depth-*` files. Benchy used `hardware/kamaji/research/run4/results/corpus-mendel-js.txt` (613339 bytes; SHA-256 `f4cbe063ef231d753e736b60107b6601705a1acb448b05d9f8b8afbdfcec583c`), served by the local HTTP server on port 8089. The corpus HTTP server is still running as PID 71296 for the next speed blocks. The llama-server has been stopped.

## Updated order

Coordinator decision, 2026-12-03: after closing `uq4-depth`, move the two speed blocks to the top, then continue with the existing agent rows:

1. `omlx-speed`
2. `ollama-speed`
3. `uq4-tool-smoke`
4. `uq4-guided`
5. `uq4-blind`
6. `uq4-quality-high`
7. `retry-sweep`

### omlx-speed — queued next

Use official oMLX v0.8.4 or newer (GitHub latest checked: v0.8.4). README macOS Homebrew method: `brew tap jundot/omlx https://github.com/jundot/omlx && brew install jundot/omlx/omlx` (without `--with-custom-kernel`; README says that option requires full Xcode and it is not needed for this model). Not yet installed. After stopping llama-server, serve on port 8080. Fetch `mlx-community/Inkling-2-Mini-oQ4e-mtp` via oMLX's Hugging Face Admin API/downloader if possible (README documents `POST /admin/api/hf/download`); otherwise ask the coordinator. Use BF16 activations because the M1 FP16 path returns `!!!!` (oMLX issue #5493). Run no-draft and DSpark/MTP-draft variants at depths 4096 and 32768, same benchy/tokenizer method. Record version, install command, BF16 setting, speed, memory and swap. Do not stop any running row to start this block.

### ollama-speed — queued after oMLX

GitHub latest checked: v0.40.19; no Ollama install has started. Install the newest official release, at least v0.40.19; test the default `inkling-2-mini` tag with high thinking, vendor sampling, and no draft. Read depths 4096 and 32768 with the same llama-benchy command against Ollama's OpenAI endpoint, plus one `is_prime` answer check. Record a crash or M1 kernel error as the result and move on. Stop Ollama afterward. Neither speed block gets EvalPlus or Mendel.

## machine-setup notes

Preflight records are in `results/machine-setup-preflight.log`, `results/machine-setup-preflight-after-docker.log`, and `results/machine-setup-final.log`. I quit Docker and Maestral normally and left Backblaze running. The copied Homebrew Node probe for `ask little-snitch` failed with `Library not loaded: @rpath/libnode.147.dylib`; setting `DYLD_LIBRARY_PATH` did not fix it. This is not a confirmed firewall deny. Preflight `fix reboot` was due to disabled services still running; per coordinator direction I did not reboot, change Little Snitch, use sudo, or alter the wired limit. Setup final reported wired limit 25000, free memory 17.0 GB, swap 0, and 57 GB disk free.

## Deviations / wake

- Webhook task `scheduled-task:ca0ed2a2-42c5-4b32-8125-4d4c9ab89410` returned no URL and was deleted. The 20-minute heartbeat `scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` is active; long jobs run under `nohup`.
- `iogpu.wired_limit_mb` read 0 at setup start, then 25000 after the model test; I did not set it.
- The Little Snitch and reboot preflight items remain recorded as above; no firewall change or reboot was made.
