# Inkling 2 Mini

Looped mixture-of-experts model from Thinking Machines (`26.4B` total, `3.4B` active). Layers 6–17 run three times per token regardless of Pi effort. Our agent runs used `high`.

## Verdict

- **RTX 5060 Ti 16 GB: use ISTA `IQ3_S` with `q8_0` KV.** It fits `128k` fully on the GPU at **67.84 → 44.95 tok/s**, with **93.5 guided** and **89 blind**. The first guided attempt scored **79.5** after missing the async-glob bug. The second wrote a test that caught it before commit. Pi changed from 1.7.0 to 1.8.0, and the router no longer pinned sampling or host-cache settings; this was not a controlled repeat.
- **Other RTX configs:** ISTA `f16` fits `96k` and scored **92 guided / 86.5 blind**. Unsloth `UD-Q3_K_XL` `q8_0` fits `64k` and scored **84.5 / 83**. Its guided run needed 27 compactions and 213 minutes, versus two and 49 minutes for the faster ISTA `q8_0` attempt.
- **EvalPlus:** ISTA `q8_0` at `-c 32768` scored **0.982 / 0.945**. ISTA `f16` scored **0.970 / 0.933** (problems 0–90 at `98304`, the rest at `32768`). Context and KV both changed.
- **M1 Max 32 GB: oMLX, not `llama.cpp`.** `oQ4e` decodes **40.87 → 29.90 tok/s** at `64k` with no swap growth; llama.cpp Metal stayed below the `8 tok/s` floor. oMLX scored **72 guided** at a **61,440-token Pi window**. It left legacy rimraf references and deleted the debug manifest on exit. It also wrote outside its task worktree. The scorer verified the final task branch separately. No blind run.
- **Keep loop experts on the GPU:** see the [RTX 5060 Ti quirk](/setups/rtx-5060ti-16gb/#rtx-5060-ti-cuda-quirks).
- **Thinking cap:** `6` of `492` EvalPlus answers ran to the `16,384` output cap with no answer, past the `8,192` thinking budget.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" hide="server" top /> | **128k** | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="93.5" pill="mendel-guided" top /> | <span title="EvalPlus 1h30 · Mendel 0h49"><b>2h19</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" hide="server" top /> | **96k** | <TokCell shallow="66.48" deep="44.41" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | <ScoreCell value="92" pill="mendel-guided" top /> | <span title="EvalPlus 1h37 · Mendel 0h48"><b>2h25</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" hide="server" top /> | 64k | <TokCell shallow="58.40" deep="47.40" cap="mem" top-deep /> | <ScoreCell value="0.963/0.927" sub="98% completion" /> | <ScoreCell value="84.5" pill="mendel-guided" /> | <span title="EvalPlus 1h46 · Mendel 3h33">5h19</span> |
| <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" hide="server" /> | 64k | <TokCell shallow="40.87" deep="29.90" cap="mem" /> | <ScoreCell value="not run" /> | <ScoreCell value="72" pill="mendel-guided" /> | <span title="EvalPlus — · Mendel 2h12">2h12†</span> |
<!-- gen:model-configs:end -->

## Decode Speed vs Context Depth

<!-- gen:model-curves:start -->
<DecodeChart model="inkling-2-mini" />

| arm | 4K | 32K | 64K | 96K | 128K |
|---|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, IQ3_S (ISTA GSQ-RCO), q8_0 KV, no drafter, -c 128K | <CurveCell value="67.84" served /> | <CurveCell value="62.27" served /> | <CurveCell value="55.48" depth="64.0K" served /> |  | <CurveCell value="44.95" served /> |
| rtx-5060ti-16gb, IQ3_S (ISTA GSQ-RCO), f16 KV, no drafter, -c 96K | <CurveCell value="66.48" served /> | <CurveCell value="57.72" served /> | <CurveCell value="50.11" depth="64.0K" served /> | <CurveCell value="44.41" served /> |  |
| rtx-5060ti-16gb, UD-Q3_K_XL, q8_0 KV, no drafter, -c 64K | <CurveCell value="58.4" served /> | <CurveCell value="52.86" served /> | <CurveCell value="47.4" depth="63.0K" served /> |  |  |
| rtx-5060ti-16gb, UD-Q3_K_XL, q4_0 KV, no drafter, -c 128K | <CurveCell value="51.59" /> | <CurveCell value="38.32" /> | <CurveCell value="29.36" depth="64.0K" /> |  | <CurveCell value="20.52" /> |
| m1-max-32gb, oQ4e (oMLX), unquantized KV, no drafter, -c 64K | <CurveCell value="40.87" served /> | <CurveCell value="33.26" served /> | <CurveCell value="29.9" depth="63.0K" served /> |  |  |
| m1-max-32gb, UD-Q4_K_XL, f16 KV, no drafter (llama.cpp), -c 96K | <CurveCell value="7.31" /> |  |  |  |  |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | 1 budget | 14/164 | <TokCell shallow="67.84" deep="44.95" /> | 1h30 |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | 1 budget | 18/164 | <TokCell shallow="66.48" deep="44.41" /> | 1h37 |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | 8192 | 16384 | <ScoreCell value="0.963/0.927" sub="98% completion" /> | 4 budget | 12/164 | <TokCell shallow="58.40" deep="47.40" /> | 1h46 |
<!-- gen:model-evalplus:end -->

## Mendel Agent Runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="89" top /> | **41 min** | <span class="ctxuse">**124k**<br><TokCell shallow="67.84" deep="44.95" top-shallow top-deep /></span> | <span class="ctxuse">87k<br><span class="ms-pill cs-pill cs-pill-gray">13.1M</span></span> | <span class="ctxuse">**187%**<br><span class="ms-pill cs-pill cs-pill-yellow">1 compaction</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 238/11</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 18</span> <span class="ms-pill cs-pill cs-pill-gray">turns 239</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 69%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="86.5" top /> | **45 min** | <span class="ctxuse">**92k**<br><TokCell shallow="66.48" deep="44.41" top-shallow /></span> | <span class="ctxuse">92k<br><span class="ms-pill cs-pill cs-pill-gray">12.6M</span></span> | <span class="ctxuse">**384%**<br><span class="ms-pill cs-pill cs-pill-yellow">3 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">3 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 260/15</span> <span class="ms-pill cs-pill cs-pill-gray">commits 17</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 2</span> <span class="ms-pill cs-pill cs-pill-gray">turns 253</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 61%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | <ScoreCell value="83" /> | 56 min | <span class="ctxuse">60k<br><TokCell shallow="58.40" deep="47.40" top-deep /></span> | <span class="ctxuse">138k<br><span class="ms-pill cs-pill cs-pill-gray">8.2M</span></span> | <span class="ctxuse">674%<br><span class="ms-pill cs-pill cs-pill-yellow">6 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">6 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 260/25</span> <span class="ms-pill cs-pill cs-pill-gray">commits 18</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 260</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 59%</span></span> |

Guided test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="93.5" top /> | **49 min** | <span class="ctxuse">**124k**<br><TokCell shallow="67.84" deep="44.95" top-shallow top-deep /></span> | <span class="ctxuse">97k<br><span class="ms-pill cs-pill cs-pill-gray">15.3M</span></span> | <span class="ctxuse">**287%**<br><span class="ms-pill cs-pill cs-pill-yellow">2 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 257/14</span> <span class="ms-pill cs-pill cs-pill-gray">commits 19</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 258</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 65%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="92" top /> | **48 min** | <span class="ctxuse">**92k**<br><TokCell shallow="66.48" deep="44.41" top-shallow top-deep /></span> | <span class="ctxuse">96k<br><span class="ms-pill cs-pill cs-pill-gray">10.5M</span></span> | <span class="ctxuse">**382%**<br><span class="ms-pill cs-pill cs-pill-yellow">3 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 209/15</span> <span class="ms-pill cs-pill cs-pill-gray">commits 22</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 209</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 73%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | <ScoreCell value="84.5" /> | 213 min | <span class="ctxuse">60k<br><TokCell shallow="58.40" deep="47.40" top-deep /></span> | <span class="ctxuse">500k<br><span class="ms-pill cs-pill cs-pill-gray">21.9M</span></span> | <span class="ctxuse">2794%<br><span class="ms-pill cs-pill cs-pill-yellow">27 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 639/23</span> <span class="ms-pill cs-pill cs-pill-gray">commits 11</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 4</span> <span class="ms-pill cs-pill cs-pill-gray">turns 638</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 68%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" /> | <ScoreCell value="72" /> | 132 min | <span class="ctxuse">60k<br><TokCell shallow="40.87" deep="29.90" /></span> | <span class="ctxuse">144k<br><span class="ms-pill cs-pill cs-pill-gray">10.6M</span></span> | <span class="ctxuse">**687%**<br><span class="ms-pill cs-pill cs-pill-yellow">6 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">3 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">5 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 294/16</span> <span class="ms-pill cs-pill cs-pill-gray">commits 16</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">turns 293</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 1t</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 73%</span></span> |

Older prompt versions of these runs are on [the Mendel page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model Files

<!-- gen:model-files:start -->
- [Inkling-2-Mini IQ3_S (ISTA GSQ-RCO)](/files/inkling2-mini-ista-iq3s) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q3_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q3kxl) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q4_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q4kxl) — M1 Max 32 GB
- [Inkling-2-Mini oQ4e (mlx-community, oMLX)](/files/inkling2-mini-omlx-oq4e) — M1 Max 32 GB
<!-- gen:model-files:end -->
