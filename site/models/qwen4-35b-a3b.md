# Qwen4-35B-A3B

Mixture-of-experts model from Qwen (`35B` total, `3B` active) with an n-gram embedding table (engram) and a native `1M` context. Published default effort is `high`. Scored runs used `high`; the unscored ISTA depth sweep used `xhigh` for speed and thinking off for exact recall.

## Verdict

- **RTX 5060 Ti 16 GB guided coding leader.** Strata `UD-Q4_K_M` with `f16` KV, `6.86 GiB` GPU expert cache, and `11.91 GiB` pinned RAM (`0` SSD expert reads) reached `142k` with exact recall (`1,746` prefill and `75.0` decode tok/s, `1,209 MiB` free VRAM). It scored **94.5/100 guided `v3.1`** (`65 min`, 1 minor, 2 compactions at `128k`), **77.5/100 blind `v1.2`** (`26 min`, 0 critical), and **0.945 / 0.896 EvalPlus** (`40m`).
- **ISTA `IQ3_XXS` `FP16` KV study (partial, not ranked).** With `3.430 GiB` actual GPU expert cache (`3,115` slots) and `11.28 GiB` pinned RAM on `Strata v0.2.29`, [ISTA IQ3_XXS](/files/qwen4-ista-iq3xxs-strata) passed `16/16` thinking-off exact recall through `382,959` recall tokens (`382,965` `xhigh` speed tokens, `385,024` allocated, `1,696.7` prefill and `85.8` decode tok/s, `407 MiB` min free VRAM). Allocation `393,216` was not run (`269 MiB` projected free, below the `300 MiB` floor), a headroom stop rather than an OOM, recall failure, or `1M` window limit. Both `xhigh` smokes passed, the Pi window is `380,928` tokens, and full `xhigh` EvalPlus scored **0.976 / 0.915** (`0` empty, `3` forced, `37m 51s` wall). Mendel and `high` rows remain pending. See [Qwen4 Experts Placement](/studies/qwen4-experts-placement).
- **260k `UD-IQ3_S`.** Both engines reached `260k` with exact recall on the same Unsloth files. Strata held about **1,200 tok/s** prefill from `128k` to `260k` (`218 s` TTFT); llama.cpp read at **590 tok/s** and decoded at **24.5 tok/s**.
- **Memory layout and setup.** Attention KV stays on GPU, and the engram stays on NVMe. Original Strata used a `6 GiB` RAM expert pool; release `v0.2.28` omits `UD-IQ3_S`, so we built the trunk and pack from the exact Unsloth files without re-quantization.
- **KV and speed method.** Strata `int8` read `16k` prompts **17 to 20%** faster than `fp8` with exact recall. Speeds use 128-token probes, not `llama-benchy`; treat small decode gaps as noise.
- **Unsloth `UD-IQ3_S` coding scores.** Fast-mode EvalPlus reached **0.976 / 0.927** on Strata (`31 min`) and **0.970 / 0.909** on llama.cpp (`38 min`), zero empties. Blind Mendel scored **87.5/100** on Strata (`30 min`, `v1.2`) and **75.5/100** on llama.cpp (`25 min`, `v1.1`). Guided Mendel (`v3.0`) scored **91/100** on llama.cpp (`58 min`) and **87/100** on Strata (`54 min`), both `8/8`.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" top /> | 142k | <TokCell shallow="64.0" deep="75.0" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.945/0.896" sub="100% completion" /> | <ScoreCell value="94.5" pill="mendel-guided" top /> | <span title="EvalPlus 0h40 · Mendel 1h05">1h45</span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" top /> | **260k** | <TokCell shallow="69.30" deep="24.52" cap="mem" top-shallow /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="91†" pill="mendel-guided" top /> | <span title="EvalPlus 0h38 · Mendel 0h58"><b>1h36</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" top /> | **260k** | <TokCell shallow="59.45" deep="72.5" cap="mem" top-deep /> | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="87.5" pill="mendel-blind" /> | <span title="EvalPlus 0h31 · Mendel 0h30"><b>1h01</b></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | **383k** | <TokCell shallow="98.9" deep="85.8" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="EvalPlus 0h38 · Mendel —">0h38†</span> |
<!-- gen:model-configs:end -->

## Decode Speed vs Context Depth

<!-- gen:model-curves:start -->
<DecodeChart model="qwen4-35b-a3b" />

| arm | 4K | 16K | 32K | 64K | 96K | 128K | 160K | 192K | 224K | 256K | 288K | 320K | 352K | 360K | 368K | 376K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, IQ3_XXS (ISTA-DASLab, Strata), f16 KV, full pinned RAM, 3.43 GiB cache, xhigh, -c 376K | <CurveCell value="98.9" served /> | <CurveCell value="104" served /> | <CurveCell value="101" served /> | <CurveCell value="99.5" served /> | <CurveCell value="101" served /> | <CurveCell value="97.8" depth="128.0K" served /> | <CurveCell value="99.5" served /> | <CurveCell value="97.9" served /> | <CurveCell value="95.9" served /> | <CurveCell value="91.5" served /> | <CurveCell value="86.5" served /> | <CurveCell value="86.7" served /> | <CurveCell value="84.9" served /> | <CurveCell value="82.7" served /> | <CurveCell value="84.7" served /> | <CurveCell value="85.8" served /> |
| rtx-5060ti-16gb, unsloth, UD-Q4_K_M (Strata), f16 KV, full pinned RAM, 6.86 GiB cache, -c 144K | <CurveCell value="64.0" served /> | <CurveCell value="65.4" served /> | <CurveCell value="65.3" served /> | <CurveCell value="71.5" served /> | <CurveCell value="68.4" served /> | <CurveCell value="75.0" depth="138.6K" served /> |  |  |  |  |  |  |  |  |  |  |
| rtx-5060ti-16gb, unsloth, UD-IQ3_S (Strata), int8 KV, 6 GiB RAM pool, -c 256K | <CurveCell value="59.45" served /> | <CurveCell value="75.75" served /> | <CurveCell value="68.1" served /> | <CurveCell value="74.3" served /> |  | <CurveCell value="56.2" depth="128.0K" served /> | <CurveCell value="59.7" served /> | <CurveCell value="73.5" served /> |  | <CurveCell value="72.5" served /> |  |  |  |  |  |  |
| rtx-5060ti-16gb, unsloth, UD-IQ3_S (Strata), int8 KV, full RAM, 8.50 GiB cache, experimental, -c 256K | <CurveCell value="94.4" /> | <CurveCell value="91.0" /> | <CurveCell value="107" /> | <CurveCell value="107" /> |  | <CurveCell value="105" depth="128.0K" /> | <CurveCell value="103" /> | <CurveCell value="102" /> |  | <CurveCell value="87.8" /> |  |  |  |  |  |  |
| rtx-5060ti-16gb, unsloth, UD-IQ3_S, q8_0 KV, 8 GiB MoE cache (llama.cpp), -c 256K | <CurveCell value="69.3" served /> | <CurveCell value="69.72" served /> | <CurveCell value="47.01" served /> | <CurveCell value="48.63" served /> |  | <CurveCell value="37.09" depth="128.0K" served /> |  | <CurveCell value="29.59" served /> |  | <CurveCell value="24.52" served /> |  |  |  |  |  |  |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" offload="full pinned RAM, 3.43 GiB cache" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.915" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="98.9" deep="85.8" /> | 0h38 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="full pinned RAM, 6.86 GiB cache" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | 8192 | 16384 | <ScoreCell value="0.945/0.896" sub="100% completion" /> | none | 1/164 | <TokCell shallow="64.0" deep="75.0" /> | 0h40 |
<!-- gen:model-evalplus:end -->

## Mendel Agent Runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | <ScoreCell value="87.5" top /> | 30 min | <span class="ctxuse">**240k**<br><TokCell shallow="59.45" deep="72.5" top-deep /></span> | <span class="ctxuse">90k<br><span class="ms-pill cs-pill cs-pill-gray">19.1M</span></span> | 72% | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">1 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 254/12</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 19</span> <span class="ms-pill cs-pill cs-pill-gray">turns 191</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 75%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | <ScoreCell value="77.5" top /> | **26 min** | <span class="ctxuse">**128k**<br><TokCell shallow="64.0" deep="75.0" top-shallow top-deep /></span> | <span class="ctxuse">32k<br><span class="ms-pill cs-pill cs-pill-gray">8.6M</span></span> | **63%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">2 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 246/18</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 15</span> <span class="ms-pill cs-pill cs-pill-gray">turns 199</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 78%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | <ScoreCell value="75.5" /> | **25 min** | <span class="ctxuse">**240k**<br><TokCell shallow="69.30" deep="24.52" top-shallow /></span> | <span class="ctxuse">42k<br><span class="ms-pill cs-pill cs-pill-gray">6.0M</span></span> | **33%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">2 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">6 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 162/7</span> <span class="ms-pill cs-pill cs-pill-gray">commits 17</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 144</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 77%</span></span> |

Guided test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_M" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4km-strata" /> | <ScoreCell value="94.5" top /> | 65 min | <span class="ctxuse">**128k**<br><TokCell shallow="64.0" deep="75.0" top-shallow top-deep /></span> | <span class="ctxuse">149k<br><span class="ms-pill cs-pill cs-pill-gray">18.7M</span></span> | <span class="ctxuse">288%<br><span class="ms-pill cs-pill cs-pill-yellow">2 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">1 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 330/11</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 18</span> <span class="ms-pill cs-pill cs-pill-gray">turns 296</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 85%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | <ScoreCell value="91" top /> | **58 min** | <span class="ctxuse">**240k**<br><TokCell shallow="69.30" deep="24.52" top-shallow /></span> | <span class="ctxuse">76k<br><span class="ms-pill cs-pill cs-pill-gray">14.6M</span></span> | **57%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 244/12</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 18</span> <span class="ms-pill cs-pill cs-pill-gray">turns 205</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 86%</span></span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | <ScoreCell value="87" /> | **54 min** | <span class="ctxuse">**240k**<br><TokCell shallow="59.45" deep="72.5" top-deep /></span> | <span class="ctxuse">136k<br><span class="ms-pill cs-pill cs-pill-gray">38.4M</span></span> | **92%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">5 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 347/13</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 17</span> <span class="ms-pill cs-pill cs-pill-gray">turns 315</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 79%</span></span> |

Older prompt versions of these runs are on [the Mendel page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model Files

<!-- gen:model-files:start -->
- [Qwen4-35B-A3B UD-IQ3_S (unsloth)](/files/qwen4-unsloth-ud-iq3s) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B UD-IQ3_S (unsloth, Strata)](/files/qwen4-unsloth-ud-iq3s-strata) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B UD-Q4_K_M (unsloth, Strata)](/files/qwen4-unsloth-ud-q4km-strata) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B IQ3_XXS (ISTA-DASLab, Strata)](/files/qwen4-ista-iq3xxs-strata) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
