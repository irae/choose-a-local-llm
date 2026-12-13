# Speed and memory method

A coding agent spends most of its session at `24K` to `100K` tokens of context or deeper. A decode speed measured only at a short `4K` prompt overstates real speed. It also misses the speed collapse from attention scaling and the out-of-memory cliffs.

## Depth sweeps on real text

I run the sweeps mostly with [llama-benchy](https://github.com/eugr/llama-benchy), an open source tool by eugr. It measures prompt processing and decode speed at set context depths on any OpenAI-compatible server. It builds prompts from real text, so speculative decoding sees realistic tokens. It also counts multi-token prediction chunks correctly.

The chosen configuration runs at increasing prompt depths: `4K`, `24K`, `32K`, `64K`, `96K`, `128K` and on up to the trained or memory limit.

- **Real code text, not synthetic filler.** Current measurements run llama-benchy on real code prompts at the server's own sampling settings. Earlier sweeps used my own context-creep tool. Those carry a `†` and never mix with llama-benchy numbers without the mark.
- **No silent prompt-cache reuse.** Each depth step forces a real prefill and decode pass, so the throughput shows the real KV bandwidth at that depth.
- **One configuration per curve.** Every point on a curve uses the same configuration. New depths extend the curve. A changed configuration starts a new curve.
- **Usability floor of 8 tok/s.** Below **8 tokens per second**, a multi-turn agent session is too slow to work with. The last clean step at or above `8 tok/s` sets a speed-gated window.

## Memory ceilings: unified memory and discrete VRAM

- **Servers that allocate up front, for example `llama.cpp`.** The `-c` flag allocates the context memory at start. A context ladder finds the largest `-c` that loads and completes a real request without running out of memory. On a discrete GPU, always turn off automatic layer fitting (`--fit off`). Leave about 1 GB of VRAM free if the card also drives a desktop display.
- **Servers that allocate as they go, for example MLX.** The KV cache grows each turn. Speed stays flat until memory pressure grows swap or a GPU out-of-memory error kills the generation thread. Always bound the prompt cache (`--prompt-cache-size 2`), and subtract a **5% safety margin** when you set the agent's context window.
- **Climb the ceiling on the chosen configuration only.** The climb starts at the [common drafter window](#speculative-decoding-drafters) and sends one exact-recall request per step. The limit is the last step that loads, passes recall and keeps the memory floor. The floor is `300 MiB` of free VRAM on a discrete GPU. On unified memory, swap use and heavy memory compression must not grow.

## KV cache selection policy

A quantized KV cache, `q8_0` or `q4_0` instead of `f16`, needs about half the cache memory. Its speed cost depends on the hardware.

- **Measure `f16` and `q8_0` on each hardware class** before a long run.
- On GPUs where attention kernels dequantize KV slowly, `f16` KV wins clearly, unless memory forces `q8_0` to fit a usable window.
- On GPUs with fast quantized-KV kernels, `q8_0` gives larger windows at a small speed cost. `f16` can still give better reasoning quality than `q8_0`, so test both when both fit a practical window.

## Partial offload: dense layers and MoE experts

When a weight file does not fit in GPU memory:

- **Dense layer offload (`-ngl <N>`).** Dense layers stream across PCIe for every generated token. Decode falls far below the `8 tok/s` floor.
- **Sparse MoE expert offload (`--n-cpu-moe <N>`).** Attention and shared layers stay on the GPU, and a measured number of expert layers sit in host RAM. Only a small fraction of experts activate per token, so decode stays fast at deep context.

## Tiered placement and GPU cache sizing

Some sparse architectures split weights across three tiers. The tiers are a GPU expert cache, an expert pool in host RAM, and storage for large auxiliary embedding tables.

- **Measure cold prefill, decode and exact recall together.** Expert transfers from host to GPU can slow prompt ingestion even when decode stays above `8 tok/s`. Run separate cold speed probes and exact-recall probes at each depth, with zero prompt reuse.
- **Fix the cache size before the window and drafter tests.** When the expert cache and the context share VRAM, a larger cache buys speed and costs window. I set the size from my own choice or from earlier runs of the same model family and quant. Only when neither exists does a short cache curve pick it. Reject any cell where the runtime reduces the effective prefill chunk size without notice or falls back to another weight tier.
- **Keep fixed tiers apart from the variable under test.** Log host `MemAvailable`, process swap, global swap counters and memory pressure (PSI) next to VRAM. Keep the storage tier the same unless an explicit A/B test isolates it. Report when host residency and GPU cache size change together.

## Speculative decoding drafters

A speculative drafter, such as a multi-token prediction (MTP) head, never changes greedy output quality. It changes only speed and memory use.

- **One common window.** The window fits the largest drafter under test, with the memory floor and half the floor again as margin. One long exact-recall request near the top checks it. Every drafter test uses this window and one placement.
- **Climb the width.** Each drafter family starts at width `1` and grows by `1` while each step is faster. It stops at the first step that is slower beyond noise. A width that the engine clamps counts as its effective width.
- **Three depths, one reference.** Each candidate runs at `4K`, `32K` and the deepest step in the window. Some curves dip in the middle. Each depth has one no-drafter reference.
- **The winner.** The fastest candidate at most depths wins, unless it loses badly at the deepest one. A tie goes to the smaller drafter, or to no drafter.
- Never carry drafter gains over to another architecture or hardware backend.
