# Ternary-Bonsai-27B

::: warning Archived model
This model is **archived**. [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) replaced it. Its measurements stay here for reference.
:::

First-generation 27B ternary model with 8 GB of weights. [Ternary-Bonsai-2-27B](/models/bonsai-2-27b) replaced it for coding agent work.

## Verdict

- **Replaced by Bonsai-2.** Its small size gave a `131k` context with `f16` KV and `2×48k` multi-slot serving on the M1 Max 32 GB. But the first generation struggled with multi-turn agent coding. MLX 2-bit reached only **37.5%**† blind and PrismML `q4_0+bias` **31.5%**† guided. Both stalled at 3 of 8 libraries at the 300-minute cap. PrismML with `f16` KV ended at **12.5%**† guided, with 1 of 8 libraries, 376 tool calls and 74 tool errors.
- **Single-turn quality.** On the PrismML fork with `Q2_g64` and `q4_0+bias` KV, fast-mode HumanEval+ scores **93.3%**, with `4/164` forced and `0` empty answers. Bonsai-2 scores 96.0% to 96.6%. MLX 2-bit scored 91.8% before fast mode with thinking on, and 91.5% with thinking off.
- **Serve gotchas.** On `mlx_lm.server`, always pass `--prompt-cache-size 2`. The default cache leaks memory and causes early Metal out-of-memory errors near `47k`, which leaves a `40k` agent window. On the PrismML fork, `q4_0+bias` KV needs a generated KV bias file and hits the speed floor at `33k` (14.7 tok/s shallow, 7.8 tok/s deep). `f16` KV removes the floor and reaches `131k` at 15.0 tok/s shallow and 9.7 tok/s deep.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" top /> | **40k** | <TokCell shallow="24.5" deep="17.3" cap="mem" stale top-shallow top-deep /> | <ScoreCell value="0.933/0.902" sub="99% completion" top /> | <ScoreCell value="37.5†" note="38%" pill="mendel-blind" top /> | <span title="HumanEval+ 19h24 · Agent coding 5h00">24h24</span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" top /> | 33k | <TokCell shallow="14.7" deep="7.8" cap="speed" top-shallow /> | <ScoreCell value="0.951/0.915" sub="100% completion" top /> | <ScoreCell value="28.35" note="38%" pill="mendel-guided" top /> | <span title="HumanEval+ 9h11 · Agent coding 5h00"><b>14h11</b></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | **2x48k** | <TokCell shallow="14.9" deep="7.8" cap="speed" stale top-shallow /> | <ScoreCell value="0.951/0.915" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 9h11 · Agent coding —">9h11†</span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" /> | **40k** | <TokCell shallow="24.5" deep="17.3" cap="mem" stale top-shallow top-deep /> | <ScoreCell value="0.927/0.902" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="HumanEval+ 0h46 · Agent coding 3h07"><b>3h53</b></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | **131k** | <TokCell shallow="15.0" deep="9.7" cap="mem" stale top-shallow top-deep /> | <ScoreCell value="pending" /> | <ScoreCell value="11.25" note="13%" pill="mendel-guided" /> | <span title="HumanEval+ — · Agent coding 3h15">3h15†</span> |

† from an earlier serving config or method; re-run pending.
<!-- gen:model-configs:end -->

## Compared with Ternary-Bonsai-2-27B

<!-- gen:model-compare:start -->
Every config of both models ranked together. Sibling model: [Ternary-Bonsai-2-27B](/models/bonsai-2-27b).

| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" top serving /> | 135k | <TokCell shallow="42.1" deep="22.4" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="82†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h05 · Agent coding 1h28"><b>3h33</b></span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" top /> | 119k | <TokCell shallow="46.3" deep="25.1" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="77†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h01 · Agent coding 1h15"><b>3h16</b></span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" adapter="refusal-ablation LoRA 1.0" kv="f16" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" top /> | 135k | <TokCell shallow="40.8" deep="22.0" cap="mem" top-deep /> | <ScoreCell value="0.976/0.945" sub="100% completion" top /> | <ScoreCell value="75†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h32 · Agent coding 1h22"><b>3h54</b></span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" top /> | **240k** | <TokCell shallow="41.7" deep="12.8" cap="mem" top-shallow /> | <ScoreCell value="0.982/0.945" sub="100% completion" top /> | <ScoreCell value="73.5†" pill="mendel-blind" top /> | <span title="HumanEval+ 2h20 · Agent coding 2h03"><b>4h23</b></span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PQ2_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="q8_0" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/bonsai2-prism-pq2" model-page="/models/bonsai-2-27b" top /> | **208k** | <TokCell shallow="46.0" deep="14.5" cap="mem" top-shallow /> | <ScoreCell value="0.988/0.945" sub="100% completion" top /> | <ScoreCell value="60.5†" pill="mendel-blind" /> | <span title="HumanEval+ 1h59 · Agent coding 1h32"><b>3h31</b></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" model-page="/models/bonsai-27b" /> | 40k | <TokCell shallow="24.5" deep="17.3" cap="mem" stale /> | <ScoreCell value="0.933/0.902" sub="99% completion" /> | <ScoreCell value="37.5†" note="38%" pill="mendel-blind" /> | <span title="HumanEval+ 19h24 · Agent coding 5h00">24h24</span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" model-page="/models/bonsai-27b" /> | 33k | <TokCell shallow="14.7" deep="7.8" cap="speed" /> | <ScoreCell value="0.951/0.915" sub="100% completion" /> | <ScoreCell value="28.35" note="38%" pill="mendel-guided" /> | <span title="HumanEval+ 9h11 · Agent coding 5h00">14h11</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="PTQ1_0" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-gguf" kv="f16" effort="xhigh" hardware="m1-max-32gb" page="/files/bonsai2-prism-ptq1" model-page="/models/bonsai-2-27b" serving /> | 160k | <TokCell shallow="17.9" deep="9.1" cap="mem" /> | <ScoreCell value="0.988/0.939" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 4h49 · Agent coding —">4h49†</span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" model-page="/models/bonsai-27b" /> | 2x48k | <TokCell shallow="14.9" deep="7.8" cap="speed" stale /> | <ScoreCell value="0.951/0.915" sub="100% completion" /> | <ScoreCell value="pending" /> | <span title="HumanEval+ 9h11 · Agent coding —">9h11†</span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" model-page="/models/bonsai-27b" /> | 40k | <TokCell shallow="24.5" deep="17.3" cap="mem" stale /> | <ScoreCell value="0.927/0.902" sub="100% completion" /> | <ScoreCell value="0" note="0%" pill="model-failed" /> | <span title="HumanEval+ 0h46 · Agent coding 3h07"><b>3h53</b></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" model-page="/models/bonsai-27b" /> | 131k | <TokCell shallow="15.0" deep="9.7" cap="mem" stale /> | <ScoreCell value="pending" /> | <ScoreCell value="11.25" note="13%" pill="mendel-guided" /> | <span title="HumanEval+ — · Agent coding 3h15">3h15†</span> |
| <ModelSpec base="Ternary-Bonsai-2-27B" quant="MLX 2-bit" server="mlx" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-2-27B-mlx-2bit" adapter="bonsai2-mlx-server.py" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai2-prism-mlx-2bit" model-page="/models/bonsai-2-27b" /> | 28k | <TokCell shallow="21.47" deep="10.45" cap="mem" /> | <ScoreCell value="not run" /> | <ScoreCell value="not run" /> | — |
<!-- gen:model-compare:end -->

## Decode speed vs context depth

<!-- gen:model-curves:start -->
<DecodeChart model="bonsai-27b" />

| arm | 4K | 8K | 16K | 24K | 32K | 40K | 48K | 64K | 80K | 96K | 128K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| m1-max-32gb, prism-ml, 2-bit, f16 KV, no drafter (MLX), wired 24000 † | <CurveCell value="24.5" /> | <CurveCell value="24.2" /> | <CurveCell value="22.9" /> | <CurveCell value="22.0" depth="24.0K" /> | <CurveCell value="20.5" depth="32.0K" /> | <CurveCell value="12.1" depth="44.0K" /> | <CurveCell value="17.69" depth="56.0K" /> | <CurveCell value="17.27" depth="58.0K" /> |  |  |  |
| m1-max-32gb, prism-ml, Q2_g64, f16 KV, no drafter (prism fork), alloc 128K, wired 25000 † | <CurveCell value="14.95" /> | <CurveCell value="16.25" /> | <CurveCell value="15.62" /> | <CurveCell value="15.07" depth="25.0K" /> | <CurveCell value="14.45" depth="33.0K" /> | <CurveCell value="13.92" depth="41.0K" /> | <CurveCell value="13.4" depth="49.0K" /> | <CurveCell value="12.5" depth="66.0K" /> | <CurveCell value="11.45" /> | <CurveCell value="10.76" /> | <CurveCell value="9.67" /> |
| m1-max-32gb, prism-ml, Q4_0 KV + bias, no drafter (prism fork), wired 24000 † | <CurveCell value="14.79" /> | <CurveCell value="13.22" /> | <CurveCell value="10.77" /> | <CurveCell value="9.08" depth="24.0K" /> | <CurveCell value="7.85" depth="32.0K" /> |  |  |  |  |  |  |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.

† measured with the earlier context-creep tool rather than `llama-benchy` on real code text. The two methods are not directly comparable.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | 8192 | 16384 | <ScoreCell value="0.951/0.915" sub="100% completion" top /> | none | 4/164 | <TokCell shallow="14.7" deep="7.8" /> | 9h11 |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" /> | —† | 10240 | <ScoreCell value="0.933/0.902" sub="99% completion" /> | 2 budget | — | <TokCell shallow="24.5" deep="17.3" /> | 19h24 |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | —† | 10240 | <ScoreCell value="0.927/0.890" sub="98% completion" /> | 4 budget | — | <TokCell shallow="14.7" deep="7.8" /> | 9h55 |

† not fast mode: a thinking budget other than 8192, or none. Kept for the record; only fast-mode rows compare across models.
<!-- gen:model-evalplus:end -->

## Agent coding runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" /> | <ScoreCell value="37.5" note="38%" top /> | **300 min** | <span class="ctxuse">**56k**<br><TokCell shallow="24.5" deep="17.3" top-shallow top-deep /></span> | <span class="ctxuse">35k<br><span class="ms-pill cs-pill cs-pill-gray">3.6M</span></span> | **87%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">2 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 135/25</span> <span class="ms-pill cs-pill cs-pill-gray">commits 4</span> <span class="ms-pill cs-pill cs-pill-red">failed commits 3</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">turns 149</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 3t 1m</span> <span class="ms-pill cs-pill cs-pill-red">loop thinking</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 13%</span></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | <ScoreCell value="12.5" note="13%" top /> | **43 min** | <span class="ctxuse">**64k**<br><TokCell shallow="14.7" deep="7.8" top-shallow top-deep /></span> | <span class="ctxuse">16k<br><span class="ms-pill cs-pill cs-pill-gray">1.7M</span></span> | **77%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">1 critical</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span> <span class="ms-pill cs-pill cs-pill-gray">2 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 76/22</span> <span class="ms-pill cs-pill cs-pill-gray">commits 2</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 4</span> <span class="ms-pill cs-pill cs-pill-gray">turns 79</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 69%</span></span> |

Guided test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="q4_0+bias" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | <ScoreCell value="31.5" note="38%" top /> | 300 min | <span class="ctxuse">**64k**<br><TokCell shallow="14.7" deep="7.8" top-shallow /></span> | 0k | <span class="ctxuse">1096%<br><span class="ms-pill cs-pill cs-pill-yellow">10 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">2 critical</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">4 medium</span> <span class="ms-pill cs-pill cs-pill-gray">2 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 343/96</span> <span class="ms-pill cs-pill cs-pill-gray">commits 3</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 352</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 35%</span></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" /> | <ScoreCell value="12.5" note="13%" top /> | 300 min | <span class="ctxuse">**56k**<br><TokCell shallow="24.5" deep="17.3" top-shallow top-deep /></span> | <span class="ctxuse">18k<br><span class="ms-pill cs-pill cs-pill-gray">3.6M</span></span> | **80%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">1 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 122/0</span> <span class="ms-pill cs-pill cs-pill-gray">commits 1</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">turns 128</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 2t</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 61%</span></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="Q2_g64" server="prism-llama" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-gguf" kv="f16" effort="on" hardware="m1-max-32gb" page="/files/bonsai-prism-q2g64" /> | <ScoreCell value="12.5" note="13%" top /> | **195 min** | <span class="ctxuse">**128k**<br><TokCell shallow="15.0" deep="9.7" top-shallow top-deep /></span> | <span class="ctxuse">65k<br><span class="ms-pill cs-pill cs-pill-gray">21.0M</span></span> | <span class="ctxuse">**197%**<br><span class="ms-pill cs-pill cs-pill-yellow">1 compaction</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">2 critical</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span> <span class="ms-pill cs-pill cs-pill-gray">2 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 376/74</span> <span class="ms-pill cs-pill cs-pill-gray">commits 2</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 307</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 1m</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 53%</span></span> |
| <ModelSpec base="Ternary-Bonsai-27B" quant="2-bit" server="mlx_lm.server" publisher="prism-ml" repo="prism-ml/Ternary-Bonsai-27B-mlx-2bit" kv="f16" effort="off" hardware="m1-max-32gb" page="/files/bonsai-mlx-2bit" /> | <ScoreCell value="0" note="0%" /> | **187 min** | <span class="ctxuse">**56k**<br><TokCell shallow="24.5" deep="17.3" top-shallow top-deep /></span> | <span class="ctxuse">13k<br><span class="ms-pill cs-pill cs-pill-gray">2.0M</span></span> | **47%** | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">1 critical</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-red">model-failed</span> <span class="ms-pill cs-pill cs-pill-gray">calls 105/93</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 0</span> <span class="ms-pill cs-pill cs-pill-gray">turns 105</span> <span class="ms-pill cs-pill cs-pill-red">loop tool call</span></span> |

Older prompt versions of these runs are on [the agent coding page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model files

<!-- gen:model-files:start -->
- [Ternary-Bonsai-27B MLX 2-bit (prism-ml)](/files/bonsai-mlx-2bit) — M1 Max 32 GB
- [Ternary-Bonsai-27B Q2_g64 (prism-ml, prism fork)](/files/bonsai-prism-q2g64) — M1 Max 32 GB
<!-- gen:model-files:end -->
