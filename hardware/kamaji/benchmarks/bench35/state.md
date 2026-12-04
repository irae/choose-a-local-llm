# Run 35 state

Planned 2026-12-02; work is on `/Users/irae/code/choose-a-local-llm-run35`, branch `run35`.

## Derived values

- `WORKTREE = /Users/irae/code/choose-a-local-llm-run35` (run35 worktree).
- `LLAMA = /Users/irae/.local/share/choose-a-local-llm/llama.cpp-b12909` (verified build 12909).
- `TOKENIZER = /Users/irae/code/choose-a-local-llm/scratchpad/run35-setup/tokenizer` (pinned tokenizer files).
- `HOOK = unavailable` (event-webhook task `scheduled-task:360e091b-1546-4a83-88bc-6b568df2f4a9` returned no URL and is disabled; scoring watcher not started).
- `HEARTBEAT = scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` (20-minute interval; enabled after the 2026-12-04 resume).
- `KIT = hardware/kamaji/benchmarks/bench35` (`AGENT.md`).
- `BUDGET_MSG = Thinking budget reached. Give the final answer now.` (`AGENT.md`).
- `EVALPLUS_PYTHON = /Users/irae/.local/pipx/venvs/evalplus/bin/python` (`evalplus.codegen` shebang).
- `UQ4_C = 98304` (largest tested f16 server context with no additional swap growth; coordinator decision).
- `UQ4_WINDOW = 90112` (95% of 98304 rounded down to a 4096-token boundary; coordinator's >=46K-window selection).
- `OMLX_WINDOW = 61440` (coordinator selection: 64512 no-draft cell reached 29.90 tok/s, above the 8 tok/s floor, with no additional swap growth).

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

Cell evidence and memory/process logs are under `results/uq4-depth-4096*`, `results/uq4-depth-c*`, and the corresponding `server-uq4-depth-*` files. Benchy used `hardware/kamaji/research/run4/results/corpus-mendel-js.txt` (613339 bytes; SHA-256 `f4cbe063ef231d753e736b60107b6601705a1acb448b05d9f8b8afbdfcec583c`), served by the local HTTP server on port 8089. Both the corpus HTTP server and the llama-server have been stopped.

## Updated order

Coordinator decision, 2026-12-03: oMLX is the Mac engine based on the 4096 decode comparison (40.9 vs 7.3 tok/s llama.cpp). `omlx-speed` is complete: 4096, 32768, and 64512 no-draft cells passed; 64512 at the 65536 cap reached 29.90 tok/s with no additional swap growth. Selected `OMLX_WINDOW = 61440`. After the speed-block push, proceed directly to agent rows:

1. `omlx-tool-smoke`
2. `omlx-guided`
3. `omlx-blind`

Skip the DSpark/MTP draft arm and `ollama-speed` for now; revisit after the blind row only if time allows. `uq4-quality-high` and `retry-sweep` remain lower priority.

### omlx-speed — complete; commit `19353839` pushed to `origin/run35`

Installed official oMLX v0.8.4 (GitHub latest stable release checked: v0.8.4) from `oMLX-0.8.4-macos26-27.dmg`, appropriate for macOS 27.2.1. README macOS app method executed in the user Applications folder: `curl -fL https://github.com/jundot/omlx/releases/download/v0.8.4/oMLX-0.8.4-macos26-27.dmg -o ~/Downloads/run35-oMLX-0.8.4-macos26-27.dmg`; mounted read-only and copied `oMLX.app` to `~/Applications/oMLX.app` with `ditto`. DMG SHA-256 `445c3d42b1ac5dbdd1d8f1eadca0ad4e35dded846026b3ca3d8537dd7ce08a0b`; app signature verifies. Version and command logs: `results/omlx-official-release-install*.log`.

The README's Homebrew tap unexpectedly offered pre-release formula `0.8.5rc1`, not the latest official release. I removed only that formula; Homebrew auto-removed the build dependencies it had just installed. The install also upgraded several existing Homebrew libraries, which I left in place; see `results/omlx-install.log`. Nothing else was removed.

Serving headlessly on port 8080 via the app CLI, `--max-concurrent-requests 1`, server PID in `results/omlx-server.pid`; API key is local-only at `~/.omlx/run35-api-key` and is not committed. oMLX Admin API downloaded `mlx-community/Inkling-2-Mini-oQ4e-mtp`, revision `3eea042751cd296b7266628a8342c1749242e1fe`, 16,873,811,514 bytes; task `463493b2-5d14-4c4e-9a7c-d4b9ce650ab0` completed. Model ID `Inkling-2-Mini-oQ4e-mtp`, path `~/.omlx/models/mlx-community/Inkling-2-Mini-oQ4e-mtp`.

The first no-draft 4096 warmup was rejected by the default balanced memory guard (~90 MB above its prefill limit). Set the live oMLX `memory_guard_tier` to `aggressive` through its Admin API; `iogpu.wired_limit_mb` remains 25000 and swap remains at 93.81 MB. The first successful 4096 attempt without `--no-cache` is excluded because prompt reuse made pp512 invalid. Valid no-draft 4096 row: `activation_fp16_enabled=false` (BF16), `mtp_enabled=false`, context cap 65536, high thinking, temp 1/top-p 1/top-k 0/min-p 0, two runs with `llama-benchy 0.4.0 --no-cache`; tg128 `40.87 ± 0.13 tok/s`, peak 41.00; e2e TTFT 12,492.97 ± 186.44 ms for 4608 input tokens (~369 effective tok/s). oMLX pp512 estimate is invalid because its streaming API sends response headers before first token. Warmup/coherence passed and swap did not grow. No-draft 32768 completed two no-cache runs: tg128 `33.26 ± 0.11 tok/s` (peak 34.00); e2e TTFT `97,682.51 ± 1,240.36 ms` for 33,280 input tokens (~341 effective tok/s). The pp512 estimate is invalid for oMLX streaming. Warmup/coherence passed; swap stayed 93.81 MB. See `results/omlx-no-draft-32768*`.

Valid no-draft depth 64512 result: one `--no-cache` run at context cap 65536, high thinking and vendor sampling, `tg128=29.90 tok/s` (peak 30.00), e2e TTFT 192,769.98 ms for 65,024 input tokens (~337 effective tok/s). The pp512 estimate is invalid for oMLX streaming. The pre-cell swap baseline was 3048.56 MB; post-cell use fell to 1205.75 MB, so no swap growth. Warmup and coherence passed. Coordinator gate passed; selected `OMLX_WINDOW = 61440`. Evidence is in `results/omlx-no-draft-64512*` and `results.md`.

**Resume gate — stopped before `omlx-tool-smoke` (2026-12-04).** Owner/coordinator approved the earlier setup deviation: leave Backblaze and Little Snitch unchanged; no reboot, sudo, login-item change, download, or wired-limit change. Resume preflight exited 1 with `ask little-snitch` because the copied Node probe failed to load `libnode.147.dylib` before any network request (not a confirmed firewall deny), and `fix reboot` because disabled Backblaze items were still running. `warn claude-auth` could not read the Claude login; the checklist says it blocks nothing. No system changes were made. Evidence: `results/omlx-resume-preflight-connection.log`.

Fresh pre-load baseline: free memory 16,781 MB, swap used 989.75 MB, wired limit 25,000 MB (`results/omlx-resume-preload-memory.log`). oMLX 0.8.4 loaded the pinned model/revision with BF16 activations, MTP off, context cap 65536, aggressive memory guard, and one concurrent request. Swap remained 989.75 MB after load and warmup; no guard rejection occurred. The first 64-token warmup returned HTTP 200 but ended at the output limit with no visible text; the 256-token retry completed `READY` (HTTP 200, `finish_reason=stop`, 44.24 tok/s). Evidence is in `results/omlx-resume-api-warmup-*` and `results/omlx-resume-load*`.

The canonical API model ID `Inkling-2-Mini-oQ4e-mtp` works on `127.0.0.1:8080`. The old Pi alias `inkling-2-mini-omlx-oq4e` is not an API-visible oMLX model alias (`/v1/models` reports alias null; requesting it returned 404); no persistent oMLX settings were changed. Per coordinator direction, use the canonical API ID in run-local Pi config and worker arguments, with `inkling-2-mini-omlx-oq4e` only as the site/config lookup ID and evidence label. The existing generator could not map that lookup ID: `node tools/gen-pi-models.mjs --run-dir ... --id inkling-2-mini-omlx-oq4e --window 61440 --as Inkling-2-Mini-oQ4e-mtp --setup kamaji` exited 1 with `no pi id "inkling-2-mini-omlx-oq4e" in data/setups/m1-max-32gb/models.json`. The matching pending row seen on `origin/master` has no `pi` entry; no merge, shared-data edit, or shared-tool edit was made. Exact probe: `results/omlx-tool-smoke-mac/config-map-probe.log`.

Coordinator then authorized `inkling-2-mini-ud-q4kxl` as the generator source only, with `--window 61440 --as Inkling-2-Mini-oQ4e-mtp --setup kamaji`. Generation succeeded and preserved the canonical API model ID and 61440 context window. The exact endpoint-only adaptation changed `providers.llama.baseUrl` from `http://127.0.0.1:8888/v1` to `http://127.0.0.1:8080/v1`; provenance is `results/omlx-tool-smoke-mac/endpoint-only.diff`, and the generated pre-adaptation file is `results/omlx-tool-smoke-mac/models-generated-default.json`. The resulting model entry has no `maxTokens` or `reserveTokens` override.

The coordinator then approved completion of the isolated config using the Inkling effort map from Linux Run 34 and the existing API key through the Pi environment-variable reference. The run-local launcher applies the approved values immediately after config generation; its exact diff is `results/omlx-tool-smoke-mac/run-local-launcher.diff`, and the generated-model diff is `results/omlx-tool-smoke-mac/pi-config-after-generation.diff`. Verified effective model `Inkling-2-Mini-oQ4e-mtp`, endpoint `http://127.0.0.1:8080/v1`, context 61440, `reasoning: true`, high effort mapping and chat-template kwarg, API key reference `${OMLX_API_KEY}`, with no `maxTokens`/`reserveTokens` override. The key was read from the mode-0600 `~/.omlx/run35-api-key` only into the private launch environment; no credential value was logged or committed. No persistent oMLX settings, operator Pi settings, or shared tools/data were changed.

Authenticated warmup through the generated Pi config returned `READY`; the session recorded canonical model ID and `thinking_level_change=high`. The `/v1/models` route returned HTTP 200 with the canonical ID visible and the lookup alias absent. Swap remained 989.75 MB before and after warmup, smoke, and server stop; wired limit remained 25000 MB. `omlx-tool-smoke` passed (unscored gate): `SMOKE-MENDEL model=Inkling-2-Mini-oQ4e-mtp level=high task=xtend window=61440 pi=1.8.0 calls=7 distinct=7 longest_run=1 loop=ok:1.00 compactions=0 splits=0 peak=5509 commits=1 clean=yes end=stop wall_s=42 verdict=pass`. The site/evidence label is `inkling-2-mini-omlx-oq4e`; the separately authorized Q4KXL row was used only as config scaffolding, never as the tested model or a score label. The block-started server (PID 93860) and run watcher (PID 93909) were stopped; ports 8080/8089 are closed. Evidence is under `results/omlx-tool-smoke-mac/`. The 20-minute heartbeat remains enabled. Next: proceed to `omlx-guided`, then `omlx-blind` according to the run gate; use canonical API ID `Inkling-2-Mini-oQ4e-mtp`, window 61440, high thinking, BF16 activations, MTP off, 65536 oMLX context cap, aggressive guard.

Heartbeat 2026-12-03 08:37 -03: `omlx-no-draft-32768` PID 2752 is alive. Real output growth: first 33280-token prompt completed 128 tokens in 102.13 s (32.5 tok/s); second request started at 08:36:53 and server log shows prefill reached 6048 tokens by 08:37:09. Progress JSONL and oMLX log timestamps advanced; result markdown is not written yet. Swap remains 93.81 MB; memory log reports 22.4 GB wired pages. Job left running; no limit changes.

Heartbeat 2026-12-03 11:19 -03: `omlx-no-draft-64512` PID 25207 completed: progress JSONL records request_end (128 generated tokens, 65024 prompt tokens) and `bench_complete`; result is 29.90 tok/s, e2e TTFT 192769.98 ms (`results/omlx-no-draft-64512.md`). Compared with the recorded pre-run swap baseline of 3048.56 MB, swap did not grow (end status reports 1317.75 MB; memory log start/end 1205.75 MB). It meets the >=8 tok/s condition; set `OMLX_WINDOW = 61440` and proceed to close/push `omlx-speed` per runbook. No new job started.

### Deferred — after `omlx-blind` only if time allows

The coordinator deferred the DSpark/MTP draft arm and `ollama-speed`. No Ollama install has started. Do not resume either before the blind row and a new coordinator decision.

## machine-setup notes

Preflight records are in `results/machine-setup-preflight.log`, `results/machine-setup-preflight-after-docker.log`, and `results/machine-setup-final.log`. I quit Docker and Maestral normally and left Backblaze running. The copied Homebrew Node probe for `ask little-snitch` failed with `Library not loaded: @rpath/libnode.147.dylib`; setting `DYLD_LIBRARY_PATH` did not fix it. This is not a confirmed firewall deny. Preflight `fix reboot` was due to disabled services still running; per coordinator direction I did not reboot, change Little Snitch, use sudo, or alter the wired limit. Setup final reported wired limit 25000, free memory 17.0 GB, swap 0, and 57 GB disk free.

## Deviations / wake

- Webhook task `scheduled-task:ca0ed2a2-42c5-4b32-8125-4d4c9ab89410` returned no URL and was deleted. On resume, event-webhook task `scheduled-task:360e091b-1546-4a83-88bc-6b568df2f4a9` also returned no URL and was disabled. The 20-minute heartbeat `scheduled-task:5d35d783-dc43-42b9-bec1-f49d24ca7c8d` is enabled; long jobs run under `nohup`.
- `iogpu.wired_limit_mb` read 0 at setup start, then 25000 after the model test; I did not set it.
- The Little Snitch and reboot preflight items remain recorded as above; no firewall change or reboot was made.

Heartbeat 2026-12-04 00:49 -03: `omlx-tool-smoke` remains blocked before start by the missing site/config mapping (`results/omlx-tool-smoke-mac/config-map-probe.log`). Checked every recorded run PID and ports 8080/8089: no benchmark job or server is active. No run output has grown since the stopped resume attempt; no limits or machine settings changed. Next check 01:09 -03.

**Guided/blind stop (2026-12-04 01:27 -03).** The smoke gate passed, but the official Mendel worker requires a fresh sibling worktree and a real `pnpm install`. `/Users/irae/code/mendel-benchmark` has no `node_modules`; its lockfile is present, but the local pnpm store is only 172 KB. The shell PATH has no `pnpm`; the installed Vite Plus fallback reports pnpm 12.26.0. No worker worktree or install was started because satisfying the install would require package downloads, which remain prohibited. Guided and blind rows are not started. oMLX and the smoke watcher remain stopped; no run is active. Resume these rows only with authorization to download dependencies or a pre-populated local dependency cache.

Heartbeat 2026-12-04 01:29 -03: `simulator(mendel-guided) Inkling-2-Mini-oQ4e-mtp high`: 0 tasks completed; no output growth. The worker has not started because dependencies are unavailable without downloads. Process and port checks found no active benchmark job or server; no run limits or machine settings changed. Next check 01:49 -03.

**Dependency setup stop (2026-12-04 01:32 -03).** Coordinator approved fetching locked project dependencies in the isolated benchmark worktree only. Free disk before setup was 22 GiB. The benchmark lockfile is v9.0 and `package.json` pins `pnpm@11.11.0`; the Vite Plus fallback reports 12.26.0 outside that repository. A version check inside the repository caused the pnpm shim to select 11.11.0 and create a verified cached manager entry under `~/.local/share/vite-plus/package_manager/pnpm/.verified-v1/11.11.0` plus `11.11.0.lock`. This is a package-manager cache change, which the authorization explicitly forbids. I stopped before `pnpm install`, created no Mendel worktree, and started no guided/blind row. I did not remove or alter the manager cache. Server and watcher remain stopped. Await guidance on whether the already-installed 12.26.0 binary may be invoked directly against the frozen v9 lockfile without package-manager switching, or another approved path.
