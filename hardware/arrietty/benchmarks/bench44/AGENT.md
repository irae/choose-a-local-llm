# Run 44: fill the speed-and-depth gaps on the three engines

Owner approved Run 44 on 2026-12-10. Goal: one complete line per engine,
on its best tested configuration: prefill and decode at 128K and at its
verified depth limit. Fill only the gaps. Do not re-run any cell that
already has a result ([never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09),
[common rules](../../../../docs/agents/common-rules.md), rule 12). No
no-drafter runs, no repeats, no config changes inside a curve, no
EvalPlus or Mendel.

From the first action, arm a 20-minute heartbeat bound to your own T3
thread. **Launch every GPU job as a detached transient systemd user unit**
and end the turn; never block in the foreground. At each wakeup or step,
check real output growth and post **one short line** in your own thread
([status lines](../../../../docs/agents/status-lines.md)). Send the
coordinator only completed block receipts or blocking questions. Disable
the heartbeat at close.

- basalt-fit
- llama-fill
- strata-dflash2-wide
- retry-sweep

## Start, storage and commits

Read the [checklist](../../../../docs/agents/checklist.md) and
[status lines](../../../../docs/agents/status-lines.md) once. T3 binds your
`run44` worktree: verify `git branch --show-current` prints `run44`. Read
[state.md](./state.md) on every start.

Scratch: `RUN_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/choose-a-local-llm/runs/run44`.
Nothing under `/tmp`, nothing but HF weights on `/mnt/models`. Copy tools
you reuse from Run 39 or Run 43 scratch into `$RUN_DIR/tools/`; never edit
the originals. At each block close, update `state.md` and `results.md`,
commit only `hardware/arrietty/benchmarks/bench44/` on `run44`, and send the
receipt. Never push or publish.

## Rules for every block

- One RTX server at a time on loopback port 8888. Verify a free RTX and
  port before each start.
- **Guard v6 beside every server start, no exceptions:**
  `observe-pressure-v6.py`, SHA-256 `e663927bfcec03f06c2bd65b134ebb2e6a5e085492e34b21ad7339320813c19a`
  (copy from `~/.cache/choose-a-local-llm/runs/run43/tools/`). It stops the
  server when `MemAvailable` stays strictly below 2 GiB for 10 seconds.
  Verify the guard process is alive before the first request. A start
  without a live guard is invalid; stop it.
- Keep at least 300 MiB measured free VRAM at peak. Only n-gram (PLE)
  rows may come from the SSD. Any expert-weight file read invalidates a
  cell. Record MemAvailable minimum, swap and PSI per cell.
- Memory backoff: if RAM is short before a start, name the competing
  processes, keep the task queued and re-check every 10 minutes.
- Engines: use whatever version is installed; do not pin, install,
  upgrade or downgrade one. Record each engine's version in `state.md`.
  If it differs from the run that measured the known cells, say so in
  the receipt (owner, 2026-12-10).
- Quality-reducing settings stay off on every engine
  ([common rules](../../../../docs/agents/common-rules.md), rule 5).
- Requests: `xhigh`, temperature 1, top-p 0.95, top-k 20, min-p 0,
  preserved thinking, zero prefix reuse (verify cached tokens = 0). Speed
  probes: 128 output tokens, cold. Recall: thinking-off exact sentinel,
  64 output tokens. Strict means the reply equals the code; also record
  whether the code appears in the reply.

### Depth search (owner, 2026-12-10)

Each rung: one speed probe at the rung's prompt size and **one** recall
trial at 50% depth. Only after a recall failure, run the 15% and 85%
trials at that rung; 2/3 passes, 1/3 or 0/3 fails. A guard stop, VRAM
below 300 MiB, an expert file read or a refused start also fails the rung.

1. Start at the predicted limit given in the block.
2. Pass: go up 8K (8,192 tokens). Fail: go down 8K. Continue until the
   result flips. The limit is the deepest passing rung.
3. If three steps pass without a flip, switch to halving the remaining
   gap to the block's bound, down to 8K.

## basalt-fit

Fixed, as Run 43's best config: the installed Basalt under
`~/.local/share/basalt/releases/` (system CUDA from `/opt/cuda`), pack `jesdga/Qwen4-35B-A3B-Basalt`
`Qwen4-35B-A3B-NVFP4.basalt` at revision `4fb875b2d5464e9e0db9071a43d78f9786720b03`
(path in `~/.cache/choose-a-local-llm/runs/run43/pack-path.txt`; SHA-256
`09bc931b1a7b8e2544fcc2b9d8c567f72e778fd4b4cbad0d7c21f7a74e3d07c0`),
`--drafter dflash2 --spec 6`, `--kv int8`, `--max-running 1`,
`--ple-io direct`, expert cache `auto` and every memory setting as shipped,
no vision. The only addition is **`--fit-max-tokens`**: Basalt then trims
the output cap to the remaining context instead of refusing with HTTP 400.
It changes admission, not compute, so the curve continues.

Known (Run 43, do not repeat): 475,136 allocated clean (2/3 strict);
483,328 and 491,520 refused by admission (prompt + output cap + thinking
reserve over the context); 524,288 admitted but recall 1/3 strict (3/3
contained the code). Speed at 128K and 475K is already measured.

Reuse Run 43's `serve-basalt.sh` and `ceiling.py` (copies). The allocation
equals the rung; prompt target `alloc - 2048`. Search between 475,136
(pass) and 524,288 (fail): start at **491,520**, then the 8K rule. Record
per rung: allocation, actual input, prefill and decode tok/s, recall
`k/n`, min free VRAM, tier-3 count (must be 0), MemAvailable minimum.

Done: `basalt_limit` and its prefill and decode in `state.md`.

## llama-fill

Fixed, exactly Run 39's llama.cpp config (no change, the curve continues):
the installed official `llama-server` (mise `latest`). Weights `unsloth/Qwen4-35B-A3B-GGUF` `UD-Q4_K_XL` at
snapshot `252c8a4e6592fd0e6e9a603f0230eb55eddcbe5c`, shard 1 SHA-256
`df7f699db92f4950ec820c89925eb40d912ea6a4c3f0388610b37ffe8a9421e6`
(embedded Dec 7 MTP). Flags: `-c 262144 -np 1 --jinja -fa on -ctk q8_0
-ctv q8_0 -ngl 99 -ncmoe 40 --load-mode none --reasoning-effort xhigh
--spec-type draft-mtp --spec-draft-n-max 2 --metrics`. Reuse Run 39's
`llama-serve.sh` and `deep/llama-depth.py` (copies; change only the rungs
and the output paths).

Known (Run 39, do not repeat): 4K and 32K speed (MTP K2); near-128K speed
clean (127,132 input, prefill 518.1, decode 29.9 tok/s), but its recall
failed and guard v6 stopped the server during the recall trials. Host
RAM bounds this config; the limit lies between 32K and 128K.

Prediction: take the minimum MemAvailable from the 32K scout cells and
from the 128K speed probe (Run 39 scratch `llama-*-k2-*` and
`deep/llama-depth*.jsonl`). Fit a line and solve for 3 GiB minimum
MemAvailable (guard 2 GiB plus 1 GiB margin). Round down to an 8K
multiple. If the slope is not usable (flat or noisy), start at **98,304**.
Record the prediction and its inputs in `state.md`. Then run the 8K rule,
bounded by 32K and 128K. The server stays at `-c 262144`; only the prompt
size changes per rung. If the guard stops the server, restart it with the
guard before the next rung.

Done: `llama_limit` and its prefill and decode in `state.md`.

## strata-dflash2-wide

Fixed, Run 39's matched Strata config: the installed Strata (Control and
CUDA engine under `~/.local/share/strata/releases/`), trunk `Qwen4-35B-A3B-UD-Q4_K_XL-trunk40.gguf` (`669b6a05…`),
pack `qwen4-ud-q4-k-xl`, profile `2d2b771d…`, PLE shard 2 at snapshot
`252c8a4e` (direct), `--kv int8`, `--prefill 2048`, one slot, xhigh,
`--max-context 131072`, `--expert-cache 3391` (3,738 slots / 7,443 MiB,
rest pinned in RAM), `STRATA_ROUTE_TAIL_SKIP=0` verified in the engine
child environment. DFlash2 drafter `RadixArk/Qwen4-35B-A3B-Dflash2`, pack
SHA-256 `5998c27230a728413d0011a3f9522ea9f856b1ccd8d7f078c4a3335b62ff008b`.
Flags as Run 39: `--draft dflash2 --draft-model $DF2_PACK --draft-tap
block-input --draft-fallback none --mtp-draft-vocab
$CONTROL/data/draft_vocab.bin --spec K --draft-cap K --draft-conf 0.35`,
no MTP loaded. Reuse Run 39's `lib-df.sh`, `arm-df.sh` and
`depth-runner.sh` (copies).

Why: DFlash2 drafts 7-token blocks, and Run 39 capped it at K=5. Arms:
**K=6 and K=8**, one cell each, on the 128K probe only
(`~/.cache/choose-a-local-llm/runs/run39/depth-requests/speed-128k.request.json`,
129,085 tokens, 512 output). Record the effective width from the start
log and per-request proposals; a clamped width is not a result.

Known (Run 39, compare, do not repeat): at 128K, MTP K5 107.3 tok/s
decode, DFlash2 K4 104.8, DFlash2 K5 99.5; prefill about 2,345 tok/s.
Strata's line stays on MTP K5 (most tested; limit 196,608 verified,
2,189 prefill / 51.5 decode; 262,144 does not start with this cache).

Done: K6 and K8 decode and prefill next to those numbers in `results.md`.

## retry-sweep

Only items that needed the owner. Everything recoverable was retried
inside its block.

## Close

Release the GPU and port, disable the heartbeat, commit, and send one
receipt with three lines in this exact form, filling the measured values:

`**<Engine> (<quant>, <drafter>=<K>):** prefill X tok/s at 128K and Y at <limit>; decoding X tok/s at 128K and Y at <limit>`

Use Strata MTP K5 (128K: 2,346 / 107.3; limit 192K: 2,189 / 51.5),
Basalt DFlash2 6 and llama.cpp MTP 2. Add the DFlash2 K6/K8 result as one
extra line.
