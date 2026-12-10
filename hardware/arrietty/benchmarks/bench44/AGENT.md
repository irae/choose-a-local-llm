# Run 44: complete curves on each engine's best config

Owner approved Run 44 on 2026-12-10 and amended it the same night.

**Your goal: every data point of one curve per engine, on that engine's
best configuration.** The site draws one curve per configuration, so a
curve with a missing depth, or with points from another configuration,
cannot be drawn. The depths are 4K, 24K, 32K, 64K, 96K, 128K, then 64K
steps (192K, 256K, 320K, ...) up to the verified limit, plus the limit
itself.

The run has two phases:
1. **Choose the best config.** Only Strata is open (`strata-dflash2-wide`).
   Basalt (DFlash2, width 6), llama.cpp (MTP K=2) and ISTA IQ3_XXS on
   Strata (int8 KV, no drafter, Run 42) are already chosen.
2. **Fill every missing point for the chosen configs** (the `*-gaps`
   blocks). Each block lists what already exists; measure only the rest.
   Never re-run a cell that already has a result
   ([never plan repeated work](../../../../docs/agents/planning.md#never-plan-repeated-work-owner-rule-2026-12-09),
   [common rules](../../../../docs/agents/common-rules.md), rule 12).
   Never change a config inside a curve.

No no-drafter runs, no repeats, no EvalPlus or Mendel. **When you close,
the coordinator checks every curve. Any gap comes back to you to fill
before any other run starts**, so close only when every listed point has
a result or a recorded bound.

From the first action, arm a 20-minute heartbeat bound to your own T3
thread. **Launch every GPU job as a detached transient systemd user unit**
and end the turn; never block in the foreground. At each wakeup or step,
check real output growth and post **one short line** in your own thread
([status lines](../../../../docs/agents/status-lines.md)). Send the
coordinator only completed block receipts or blocking questions. Disable
the heartbeat at close.

- strata-dflash2-wide
- basalt-gaps
- llama-gaps
- strata-gaps
- ista-int8-gaps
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
  probes: cold, output length as in Fill points. Recall: thinking-off exact sentinel,
  64 output tokens. Strict means the reply equals the code; also record
  whether the code appears in the reply.

### Fill points

A fill point is one cold speed probe at the target depth, on the curve's
existing allocation rule (given per block). Match the curve's existing
output length: 512 tokens at 128K and below, 128 above 128K. No
recall at fill points. Build each prompt from the Run 42 real-code corpus
(`~/.cache/choose-a-local-llm/runs/run42/output/int8-depth-sweep-v1/`,
verify `.sha256`), as Run 43 did, at the target depth minus the output
and reserve room the engine needs. Record actual input tokens, prefill
and decode tok/s, min free VRAM, file reads and MemAvailable minimum.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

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

## basalt-gaps

Fixed, as Run 43's best config: the installed Basalt under
`~/.local/share/basalt/releases/` (system CUDA from `/opt/cuda`), pack
`jesdga/Qwen4-35B-A3B-Basalt` `Qwen4-35B-A3B-NVFP4.basalt` at revision
`4fb875b2d5464e9e0db9071a43d78f9786720b03` (path in
`~/.cache/choose-a-local-llm/runs/run43/pack-path.txt`; SHA-256
`09bc931b1a7b8e2544fcc2b9d8c567f72e778fd4b4cbad0d7c21f7a74e3d07c0`),
`--drafter dflash2 --spec 6`, `--kv int8`, `--max-running 1`,
`--ple-io direct`, expert cache `auto` and every memory setting as
shipped, no vision. **No `--fit-max-tokens`**: the first attempt showed it
does not avoid the refusal (483,328 and 491,520 still returned HTTP 400),
and it is not part of the curve's config. Reuse Run 43's `serve-basalt.sh`
and `ceiling.py` (copies).

Allocation rule (Run 43): `--max-context 131072` for points up to 128K;
above 128K the allocation equals the rung (for example 196,608 for 192K).
Prompt target: allocation minus 4,096 (output cap plus Basalt's thinking
reserve; the old `alloc - 2048` target was refused near the limit).

Have (Run 43, do not repeat): 4K, 32K, 64K, 128K at 131072; 256K, 384K,
448K and 464K (475,136 allocated, the current limit, 2/3 strict); 524,288
failed recall (1/3 strict).

Measure:
1. Fill points 24K, 96K (at 131072), 192K (196,608) and 320K (327,680).
2. A second 64K prompt from the Run 42 corpus at 131072. Run 43's 64K
   prefill (3,640 tok/s on every run) is far below its 128K prefill
   (9,650). Record both; the coordinator decides which the graph uses.
3. The limit: depth search between 475,136 (pass) and 524,288 (fail),
   starting at **491,520**, with the prompt target above.

Done: all points and `basalt_limit` in `state.md` and `results.md`.

## llama-gaps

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

Also measure fill points 24K and 64K (and 96K if the limit search did
not already pass it), on the same server (`-c 262144`). Have (do not
repeat): 4K and 32K (Run 39 scout, MTP K2 cells) and the 128K speed.

Done: all points and `llama_limit` in `state.md` and `results.md`.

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
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

Known (Run 39, compare, do not repeat): at 128K, MTP K5 107.3 tok/s
decode, DFlash2 K4 104.8, DFlash2 K5 99.5; prefill about 2,345 tok/s.
Strata's line stays on MTP K5 (most tested; limit 196,608 verified,
2,189 prefill / 51.5 decode; 262,144 does not start with this cache).

Decision (record it in `state.md`): if K6 or K8 decodes **more than 5%
faster than 107.3 tok/s** at 128K, the faster one becomes
`strata_config` and gets a full curve in `strata-gaps`. Otherwise
`strata_config` stays MTP K5 and DFlash2 K6/K8 stay single comparison
points.

## strata-gaps

Fixed: `strata_config` from `state.md`, with everything else as in
`strata-dflash2-wide` (cache 3391). Allocation rule (Run 39): `-c 131072`
for points up to 128K; above 128K the allocation equals the rung.

If `strata_config` is MTP K5: have 4K, 32K, 64K, 128K (131072) and the
limit 192K (196,608 clean; 262,144 does not start). Measure only the fill
points 24K and 96K.

If `strata_config` is DFlash2 K6 or K8: have its 128K point. Measure 4K,
24K, 32K, 64K and 96K (131072, the Run 39 probes for 4K/32K/64K), then the
limit with the depth search starting at **196,608**, bounded above by the
first allocation that does not start.

Done: all points and `strata_limit` in `state.md` and `results.md`.

## ista-int8-gaps

Added by the owner on 2026-12-10. Run 42's ISTA curve starts at 256K, so
its shallow points are missing.

Fixed, exactly Run 42's config (no drafter): `ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF`
at revision `57c1c9fe6aeb68330d48cbe970f17e514896ba88` (shard 1 `IQ3_XXS`,
BF16 n-gram PLE), Strata trunk `qwen4-35b-a3b-gsq-rco-iq3xxs-trunk40.gguf`,
pack `qwen4-35b-a3b-gsq-rco-iq3xxs`, profile `expert-profile-40x256.bin`,
`--expert-cache 2725` (3,115 slots / 3.430 GiB), `--kv int8`,
`--prefill 2048`, `--no-prefill-borrow`, `--prompt-cache 1`,
`--conversation-cache-mib 0`, `--ple-io direct`, `--spec 2
--suffix-draft 0 --lookup-max-t 0`, `drafting: off`, `STRATA_ARENA_*=0`
and `STRATA_ARENA_PIN_GIB=0`, `STRATA_ROUTE_TAIL_SKIP=0` verified in the
engine child environment. Use Run 42's run config
`~/.cache/choose-a-local-llm/runs/run42/config/ctx262144/config.json` and
its `scratch/rung_probe.py` (copies; change only the prompt sizes and
output paths).

Allocation: 262,144 for every point (Run 42's first rung), so one server
start covers them all. Speed probes as Run 42: `xhigh`, 128 output tokens,
cold, zero reuse, drafts must stay 0. Build prompts from the Run 42
corpus.
> **Replaced (owner, 2026-12-10):** do not copy this. Speed at depth is measured with `llama-benchy`; scope changes its flags (`--runs 1`, fewer depths), never the tool. See [common rules](../../../../docs/agents/common-rules.md), rule 13.

Have (Run 42, do not repeat): 256K, 320K, 384K, 448K, 512K, 576K, 640K and
the 688K limit (704,512 allocated). Measure the fill points 4K, 24K, 32K,
64K, 96K, 128K and 192K, one speed probe each. No recall; the limit is
known.

Done: the seven points in `state.md` and `results.md`.

## retry-sweep

Only items that needed the owner. Everything recoverable was retried
inside its block.

## Close

Release the GPU and port, disable the heartbeat, commit, and send one
receipt: per engine, the chosen config, a table of every depth point
(input, prefill, decode) and the limit with what bounded it. Mark any
missing point and why. The coordinator verifies the curves; gaps come
back to this run.
