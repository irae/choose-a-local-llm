# Hardware Setup

Prepare your machine once before running benchmarks so memory readings and ceilings are repeatable. Never commit your machine's local config or service lists to git.

## Local Config Directory

Store machine-specific configuration outside the repository under `~/.config/choose-a-local-llm/`:

- `machine.md` — Apps to quit before runs, thresholds (`iogpu.wired_limit_mb`, free-memory skip threshold), ports, tool paths (including optional `Worktrees` under `## Ports and paths`), and observed baselines. Read by `tools/preflight.sh`.
- `services-user-agents.conf` / `services-system-daemons.conf` — macOS launchd labels toggled by `tools/mac-services.sh` (see `tools/README-mac-services.md` for how to build your own list safely from BTM and launchctl baselines).

Store persistent run evidence (session logs, generated KV bias files) under `~/.local/share/choose-a-local-llm/`, never `/tmp`. Store only disposable scratch (temporary git worktrees, smoke fixtures — safe to evict when no run is active) under `~/.cache/choose-a-local-llm/` (default worktree root `~/.cache/choose-a-local-llm/worktrees/`, overridable via `CHOOSE_WORKTREES_DIR`, `MENDEL_WORKTREES_DIR`, or `Worktrees` in `machine.md`) — never in the repository's parent directory (`../`) and never on the model storage volume. Each inference client owns its own standard XDG directories (e.g. Strata uses `~/.local/share/strata/` and `~/.config/strata/`).

## Runtime and Model Files

Use the language runtimes already installed on the machine. The owner manages
Python, Node.js and other languages. Do not install or fetch language runtimes,
package managers, or environments in a repository or `scratchpad/`. If the
existing tools do not suffice, stop and ask. Install only the benchmark binaries
the owner approves.

Before every run or download, run `tools/preflight.sh --disk-only` with the
worktree, cache, and output destinations. Stop if any filesystem is over 95%
used. Check that projected writes fit before starting. On `ENOSPC`, stop the
queue and report the failure before attempting recovery.

**Honor official client defaults — and model volume is models-only:** Always
let official clients (`hf`, `llama-server`, `strata`, `mlx_lm`, etc.) use
their own configured default paths so every user's custom setup is honored at
all times. Never pass path or cache override flags (`--cache-dir`,
`--local-dir`, custom pack/trunk paths outside client defaults) or override
env vars (`HF_HOME`, `HF_HUB_CACHE`, `HUGGINGFACE_HUB_CACHE`, `LLAMA_CACHE`,
`STRATA_HOME`, `STRATA_RUNTIME_DIR`, `STRATA_PROFILE_DIR`) unless explicitly
instructed by the owner — never infer an override. Machine owners who store
models on a dedicated volume configure that outside the repository (by
symlinking `~/.cache/huggingface` and `~/.cache/llama.cpp`). That volume holds
**only** model weight caches: never place benchmark runs, evidence, logs,
derived packs/trunks, runtime binaries, staging files, worktrees, or Mendel
outputs on the model storage volume, so direct-I/O model and n-gram table
reads never compete with other reads or writes. Keep at most one active Strata
trunk in `~/.local/share/strata/`, evicting older trunks during preflight
before switching models. Keep evidence directories to small audit files (logs,
JSONL, receipts, session logs).

For llama.cpp:

- **One llama.cpp build per machine:** the newest official
  `ggml-org/llama.cpp` release asset for your platform, through `mise`
  where available, else unpacked from the release page. An update
  removes the previous build, its CUDA runtime included.
- **llama.cpp fetches the models:** `llama-server -hf <repo> --hf-file <file>`.
  Before the first measurement, match the cached file's size and
  SHA-256 to the repository page.

## macOS (Apple Silicon)

Do these steps in order, with the owner present:

1. **Services list:** Build `services-user-agents.conf` and `services-system-daemons.conf` following `tools/README-mac-services.md`, disable background items with `tools/mac-services.sh turn-off`, and reboot.
2. **Wired memory limit (`iogpu.wired_limit_mb`):**
   - `sudo sysctl iogpu.wired_limit_mb=<MB>` caps the Metal/IOGPU wired allocation. Confirm the value took effect via `recommendedMaxWorkingSetSize` in `llama-server` startup logs.
   - Start above the default (~2/3 of RAM) and step up by 500–1000 MB using your largest model at its largest loadable `-c` with a slow depth sweep (60 s per step).
   - Stop at the first rung that panics, glitches, grows swap earlier than the rung below, or fails to raise the clean depth ceiling (meaning physical RAM now binds before the sysctl).
   - Pick the highest rung that passed cleanly twice, minus one rung of safety margin. Note that `0` resets on reboot; record the chosen value in `machine.md`.
   - Redo only after a macOS update, a new model size class, or a change to your background services list.
3. **Preflight check:** Run `tools/preflight.sh` before every benchmark session to confirm GPU availability, wired limit, and resting memory.

## Linux (Dedicated GPU / CUDA)

- **VRAM isolation:** Close heavy GPU consumers or measure with your real desktop baseline if the card drives your display (for example, leaving ~1–1.2 GB VRAM headroom on a shared 16 GB card prevents driver watchdog timeouts during long agent runs).
- **Explicit offload flags:** Always pass `-ngl 999 --fit off -fa on` to `llama-server` so automatic layer fitting does not silently alter placement between runs. Use explicit `--n-cpu-moe <N>` when measuring partial MoE expert offload.
- **Router service:** Use `tools/llama-router.sh` (`start`, `status`, `stop`, `install`) to serve presets from `hardware/<id>/models.ini` on port `8888`, one loaded model at a time.
