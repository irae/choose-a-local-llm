# Qwen4-35B-A3B

Mixture-of-experts model from Qwen (`35B` total, `3B` active) with an n-gram embedding table (engram) and a native `1M` context. Thinking effort `high` is its published default. Our runs used `high`.

## Verdict

- **RTX 5060 Ti 16 GB: Strata `UD-Q4_K_M` with `f16` KV leads on guided coding (`94.5/100`, `v3.1`).** With a `6.86 GiB` GPU expert cache and full `11.91 GiB` pinned RAM complement (`0` SSD expert reads), it reached `142k` with exact recall (`1,746 tok/s` prefill, `75.0 tok/s` decode, `1,209 MiB` free VRAM), scored **94.5/100 guided `v3.1`** (64.6 min, 0 code bugs, 2 compactions at `128k`), **77.5/100 blind `v1.2`** (26.2 min, 0 critical), and **0.945 / 0.896 EvalPlus** (40m).
- **260k `UD-IQ3_S`:** Both engines read the same Unsloth `UD-IQ3_S` files and reached `260k` with exact recall. Strata held about **1,200 tok/s** prefill from `128k` to `260k`, so a `260k` prompt starts answering in **218 s**. llama.cpp read the same prompt at **590 tok/s** and decoded at **24.5 tok/s**.
- **Full-RAM Strata (experimental, no EvalPlus/Mendel scores):** At `8.50 GiB` cache (`256K`): **2,287.6 / 87.8 tok/s** at `260K` (`+92%` prefill, **8/8** exact recall, `361 MiB` free). See the [placement study](/studies/qwen4-full-ram-placement); scored rows below use the original setup.
- **Where each part lives:** Attention KV stays on GPU; the engram stays on NVMe, read on demand. Original Strata held a `6 GiB` RAM expert pool and mapped the rest from GGUF.
- **Manual Strata setup:** Release `v0.2.28` omits `UD-IQ3_S`; we built the trunk and pack with its tools from the exact Unsloth files, without re-quantization.
- **KV:** Strata `int8` read a `16k` prompt **17–20%** faster than `fp8`; both returned exact recall.
- **Speeds are from 128-token probes,** not `llama-benchy`. Treat small decode differences as noise.
- **EvalPlus (fast mode):** Strata scored **0.976 / 0.927** in 31 minutes; llama.cpp scored **0.970 / 0.909** in 38 minutes. Neither run had empty answers.
- **Mendel blind:** Strata scored **80.5/100** in 23.5 minutes. llama.cpp scored **75.5/100** in 24.7 minutes. Both completed all eight tasks. Strata left a runtime bug in the async glob migration. llama.cpp missed a legacy dependency and deleted a debug manifest on exit. Strata used a pinned 6 GiB expert pool and two prompt checkpoints for the blind run; its speed sweep used a pageable pool.
- **Mendel guided:** llama.cpp scored **91/100** in 58.3 minutes; Strata scored **87/100** in 54.1 minutes with one prompt checkpoint. Both completed all eight tasks and added an exit hook that deleted the debug manifest they had just reported.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" top /> | **260k** | <TokCell shallow="69.30" deep="24.52" cap="mem" top-shallow /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="91" pill="mendel-guided" top /> | <span title="EvalPlus 0h38 · Mendel 0h58"><b>1h36</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" top /> | **260k** | <TokCell shallow="59.45" deep="72.5" cap="mem" top-deep /> | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="87" pill="mendel-guided" top /> | <span title="EvalPlus 0h31 · Mendel 0h54"><b>1h25</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | **142k** | <TokCell shallow="64.0" deep="75.0" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="pending" /> | <span title="EvalPlus 0h40 · Mendel —">0h40†</span> |
<!-- gen:model-configs:end -->

## Decode Speed vs Context Depth

<!-- gen:model-curves:start -->
<DecodeChart model="qwen4-35b-a3b" />

| arm | 4K | 16K | 32K | 64K | 96K | 128K | 160K | 192K | 256K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, UD-IQ3_S (Strata), int8 KV, full RAM, 8.50 GiB cache, experimental, -c 256K | <CurveCell value="94.4" /> | <CurveCell value="91.0" /> | <CurveCell value="107" /> | <CurveCell value="107" /> |  | <CurveCell value="105" depth="128.0K" /> | <CurveCell value="103" /> | <CurveCell value="102" /> | <CurveCell value="87.8" /> |
| rtx-5060ti-16gb, UD-IQ3_S, q8_0 KV, 8 GiB MoE cache (llama.cpp), -c 256K | <CurveCell value="69.3" served /> | <CurveCell value="69.72" served /> | <CurveCell value="47.01" served /> | <CurveCell value="48.63" served /> |  | <CurveCell value="37.09" depth="128.0K" served /> |  | <CurveCell value="29.59" served /> | <CurveCell value="24.52" served /> |
| rtx-5060ti-16gb, UD-Q4_K_M (Strata), f16 KV, full pinned RAM, 6.86 GiB cache, -c 144K | <CurveCell value="64.0" served /> | <CurveCell value="65.4" served /> | <CurveCell value="65.3" served /> | <CurveCell value="71.5" served /> | <CurveCell value="68.4" served /> | <CurveCell value="75.0" depth="138.6K" served /> |  |  |  |
| rtx-5060ti-16gb, UD-IQ3_S (Strata), int8 KV, 6 GiB RAM pool, -c 256K | <CurveCell value="59.45" served /> | <CurveCell value="75.75" served /> | <CurveCell value="68.1" served /> | <CurveCell value="74.3" served /> |  | <CurveCell value="56.2" depth="128.0K" served /> | <CurveCell value="59.7" served /> | <CurveCell value="73.5" served /> | <CurveCell value="72.5" served /> |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" /> | none | 1/164 | <TokCell shallow="64.0" deep="75.0" /> | 0h40 |
<!-- gen:model-evalplus:end -->

## Mendel Agent Runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | <ScoreCell value="80.5" top /> | **24 min** | <span class="ctxuse">**240k**<br><TokCell shallow="59.45" deep="72.5" top-shallow top-deep /></span> | <span class="ctxuse">57k<br><span class="ms-pill cs-pill cs-pill-gray">11.5M</span></span> | **48%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">1 critical</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">6 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 194/15</span> <span class="ms-pill cs-pill cs-pill-gray">commits 19</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 173</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 63%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | <ScoreCell value="75.5" top /> | **25 min** | <span class="ctxuse">**240k**<br><TokCell shallow="69.30" deep="24.52" top-shallow top-deep /></span> | <span class="ctxuse">42k<br><span class="ms-pill cs-pill cs-pill-gray">6.0M</span></span> | **33%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">2 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">6 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 162/7</span> <span class="ms-pill cs-pill cs-pill-gray">commits 17</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 144</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 77%</span></span> |

Guided test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | <ScoreCell value="91" top /> | **58 min** | <span class="ctxuse">**240k**<br><TokCell shallow="69.30" deep="24.52" top-shallow top-deep /></span> | <span class="ctxuse">76k<br><span class="ms-pill cs-pill cs-pill-gray">14.6M</span></span> | **57%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 244/12</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 18</span> <span class="ms-pill cs-pill cs-pill-gray">turns 205</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 86%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | <ScoreCell value="87" top /> | **54 min** | <span class="ctxuse">**240k**<br><TokCell shallow="59.45" deep="72.5" top-shallow top-deep /></span> | <span class="ctxuse">136k<br><span class="ms-pill cs-pill cs-pill-gray">38.4M</span></span> | **92%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">5 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 347/13</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 17</span> <span class="ms-pill cs-pill cs-pill-gray">turns 315</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 79%</span></span> |

Older prompt versions of these runs are on [the Mendel page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model Files

<!-- gen:model-files:start -->
- [Qwen4-35B-A3B UD-IQ3_S (unsloth)](/files/qwen4-unsloth-ud-iq3s) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B UD-IQ3_S (unsloth, Strata)](/files/qwen4-unsloth-ud-iq3s-strata) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B UD-Q4_K_M (unsloth, Strata)](/files/qwen4-unsloth-ud-q4km-strata) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
