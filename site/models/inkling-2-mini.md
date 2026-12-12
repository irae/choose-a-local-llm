# Inkling 2 Mini

Looped mixture-of-experts model from Thinking Machines, with `26.4B` total and `3.4B` active parameters. Layers 6 to 17 run three times per token at any Pi effort. My agent runs used `high`.

## Findings

- **On the RTX 5060 Ti 16 GB, use ISTA `IQ3_S-GSQ-RCO` with `q8_0` KV.** It fits `128k` fully on the GPU and decodes **67.84 tok/s** shallow and **44.95 tok/s** at `128k`. It scores **96.3%** on HumanEval+ at `-c 32768`, and **93.5%**† guided and **89%**† blind on agent coding. The first guided attempt scored 79.5%† after it missed the async-glob bug. The second attempt caught the bug with a test before its commit. ISTA `f16` reaches `96k` and scores 92%† guided, 86.5%† blind and 95.1% on HumanEval+. Unsloth `UD-Q3_K_XL` with `q8_0` KV reaches `64k` and scores 84.5%† guided and 83%† blind. Its guided run needed 27 compactions in 213 min, against 2 compactions in 49 min for ISTA `q8_0`. Both trail ISTA `q8_0`.
- **On the M1 Max 32 GB, use oMLX, not `llama.cpp`.** `oQ4e` decodes **40.87 tok/s** shallow and **29.90 tok/s** at `64k`, with no swap growth. `llama.cpp` on Metal stayed below the `8 tok/s` floor, at `7.31 tok/s`. `oQ4e` scored **72%**† guided with a `61,440`-token Pi window. It left legacy rimraf references, deleted the debug manifest on exit and wrote outside its task worktree. The final branch was verified separately. It has no blind or HumanEval+ run yet.
- **Serve gotchas and the HumanEval+ budget.** Keep the experts of the looped layers 6 to 17 on the GPU ([RTX 5060 Ti quirks](/setups/rtx-5060ti-16gb/#rtx-5060-ti-cuda-quirks)). In the three RTX HumanEval+ runs, `6` of `492` answers hit the `16,384` output cap with no final answer after the `8,192` thinking budget. ISTA `f16` ran problems 0 to 90 at `-c 98304` and the rest at `32768`.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" top mark="serving" /> | **128k** | <TokCell shallow="67.84" deep="44.95" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | <ScoreCell value="89†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h30 · Agent coding 0h41"><b>2h11</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" top /> | **96k** | <TokCell shallow="66.48" deep="44.41" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | <ScoreCell value="86.5†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h37 · Agent coding 0h45"><b>2h21</b></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" top /> | 64k | <TokCell shallow="58.40" deep="47.40" cap="mem" top-deep /> | <ScoreCell value="0.963/0.927" sub="98% completion" /> | <ScoreCell value="83†" pill="mendel-blind" top /> | <span title="HumanEval+ 1h46 · Agent coding 0h56">2h42</span> |
| <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" mark="best" /> | 64k | <TokCell shallow="40.87" deep="29.90" cap="mem" /> | <ScoreCell value="not run" /> | <ScoreCell value="64.8" pill="mendel-guided" /> | <span title="HumanEval+ — · Agent coding 2h12">2h12†</span> |
<!-- gen:model-configs:end -->

## Decode speed vs context depth

<!-- gen:model-curves:start -->
<DecodeChart model="inkling-2-mini" />

| arm | 4K | 32K | 64K | 96K | 128K |
|---|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, IQ3_S-GSQ-RCO (ISTA), q8_0 KV, no drafter, alloc 128K <span class="ms-pill ms-serving" title="The config I serve for this model file on this hardware">serving</span> | <CurveCell value="67.84" served /> | <CurveCell value="62.27" served /> | <CurveCell value="55.48" depth="64.0K" served /> |  | <CurveCell value="44.95" served /> |
| rtx-5060ti-16gb, IQ3_S-GSQ-RCO (ISTA), f16 KV, no drafter, alloc 96K | <CurveCell value="66.48" served /> | <CurveCell value="57.72" served /> | <CurveCell value="50.11" depth="64.0K" served /> | <CurveCell value="44.41" served /> |  |
| rtx-5060ti-16gb, unsloth, UD-Q3_K_XL, q8_0 KV, no drafter, alloc 64K | <CurveCell value="58.4" served /> | <CurveCell value="52.86" served /> | <CurveCell value="47.4" depth="63.0K" served /> |  |  |
| rtx-5060ti-16gb, unsloth, UD-Q3_K_XL, q4_0 KV, no drafter, alloc 128K | <CurveCell value="51.59" /> | <CurveCell value="38.32" /> | <CurveCell value="29.36" depth="64.0K" /> |  | <CurveCell value="20.52" /> |
| m1-max-32gb, mlx-community, oQ4e (oMLX), unquantized KV, no drafter, alloc 64K <span class="ms-pill ms-best" title="The best config for this model file on this hardware">best</span> | <CurveCell value="40.87" served /> | <CurveCell value="33.26" served /> | <CurveCell value="29.9" depth="63.0K" served /> |  |  |
| m1-max-32gb, unsloth, UD-Q4_K_XL, f16 KV, no drafter (llama.cpp), alloc 96K | <CurveCell value="7.31" /> |  |  |  |  |

The served arm of each config is in bold. `alloc` is the server setting or the last passing ladder rung. A pill gives the measured input depth when it differs from the column or between arms.

A shaded row tagged `serving` is the config I serve.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" mark="serving" /> | 8192 | 16384 | <ScoreCell value="0.982/0.945" sub="99% completion" top /> | 1 budget | 14/164 | <TokCell shallow="67.84" deep="44.95" /> | 1h30 |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.933" sub="99% completion" top /> | 1 budget | 18/164 | <TokCell shallow="66.48" deep="44.41" /> | 1h37 |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | 8192 | 16384 | <ScoreCell value="0.963/0.927" sub="98% completion" /> | 4 budget | 12/164 | <TokCell shallow="58.40" deep="47.40" /> | 1h46 |
<!-- gen:model-evalplus:end -->

## Agent coding runs

<!-- gen:model-mendel:start -->
Blind test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" mark="serving" /> | <ScoreCell value="89" top /> | **41 min** | <span class="ctxuse">**124k**<br><TokCell shallow="67.84" deep="44.95" top-shallow top-deep /></span> | <span class="ctxuse">87k<br><span class="ms-pill cs-pill cs-pill-gray">13.1M</span></span> | <span class="ctxuse">**187%**<br><span class="ms-pill cs-pill cs-pill-yellow">1 compaction</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 238/11</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">commits 18</span> <span class="ms-pill cs-pill cs-pill-gray">turns 239</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 69%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="86.5" top /> | **45 min** | <span class="ctxuse">**92k**<br><TokCell shallow="66.48" deep="44.41" top-shallow /></span> | <span class="ctxuse">92k<br><span class="ms-pill cs-pill cs-pill-gray">12.6M</span></span> | <span class="ctxuse">**384%**<br><span class="ms-pill cs-pill cs-pill-yellow">3 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">3 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 260/15</span> <span class="ms-pill cs-pill cs-pill-gray">commits 17</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 2</span> <span class="ms-pill cs-pill cs-pill-gray">turns 253</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 61%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | <ScoreCell value="83" /> | 56 min | <span class="ctxuse">60k<br><TokCell shallow="58.40" deep="47.40" top-deep /></span> | <span class="ctxuse">138k<br><span class="ms-pill cs-pill cs-pill-gray">8.2M</span></span> | <span class="ctxuse">674%<br><span class="ms-pill cs-pill cs-pill-yellow">6 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">6 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 260/25</span> <span class="ms-pill cs-pill cs-pill-gray">commits 18</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 260</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 59%</span></span> |

Guided test:

| Model / Config | Score | Wall | Ctx / speed | Out/Total | Ctx use | Bugs | Stats |
|---|--:|--:|--:|--:|--:|---|---|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" mark="serving" /> | <ScoreCell value="93.5" top /> | **49 min** | <span class="ctxuse">**124k**<br><TokCell shallow="67.84" deep="44.95" top-shallow top-deep /></span> | <span class="ctxuse">97k<br><span class="ms-pill cs-pill cs-pill-gray">15.3M</span></span> | <span class="ctxuse">**287%**<br><span class="ms-pill cs-pill cs-pill-yellow">2 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 257/14</span> <span class="ms-pill cs-pill cs-pill-gray">commits 19</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 258</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 65%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S-GSQ-RCO" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="f16" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" /> | <ScoreCell value="92" top /> | **48 min** | <span class="ctxuse">**92k**<br><TokCell shallow="66.48" deep="44.41" top-shallow top-deep /></span> | <span class="ctxuse">96k<br><span class="ms-pill cs-pill cs-pill-gray">10.5M</span></span> | <span class="ctxuse">**382%**<br><span class="ms-pill cs-pill cs-pill-yellow">3 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 209/15</span> <span class="ms-pill cs-pill cs-pill-gray">commits 22</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 1</span> <span class="ms-pill cs-pill cs-pill-gray">turns 209</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 73%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" /> | <ScoreCell value="84.5" /> | 213 min | <span class="ctxuse">60k<br><TokCell shallow="58.40" deep="47.40" top-deep /></span> | <span class="ctxuse">500k<br><span class="ms-pill cs-pill cs-pill-gray">21.9M</span></span> | <span class="ctxuse">2794%<br><span class="ms-pill cs-pill cs-pill-yellow">27 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">1 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">4 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 639/23</span> <span class="ms-pill cs-pill cs-pill-gray">commits 11</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-red">failed commits 4</span> <span class="ms-pill cs-pill cs-pill-gray">turns 638</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 68%</span></span> |
| <ModelSpec base="Inkling-2-Mini" quant="oQ4e" server="omlx" publisher="mlx-community" repo="mlx-community/Inkling-2-Mini-oQ4e-mtp" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-omlx-oq4e" mark="best" /> | <ScoreCell value="72" /> | 132 min | <span class="ctxuse">60k<br><TokCell shallow="40.87" deep="29.90" /></span> | <span class="ctxuse">144k<br><span class="ms-pill cs-pill cs-pill-gray">10.6M</span></span> | <span class="ctxuse">**687%**<br><span class="ms-pill cs-pill cs-pill-yellow">6 compactions</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-yellow">3 medium</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">5 minor</span></span> | <span class="pills"><span class="ms-pill cs-pill cs-pill-gray">calls 294/16</span> <span class="ms-pill cs-pill cs-pill-gray">commits 16</span></span><br><span class="pills"><span class="ms-pill cs-pill cs-pill-gray">turns 293</span> <span class="ms-pill cs-pill cs-pill-yellow">nudges 1t</span> <span class="ms-pill cs-pill cs-pill-gray">trimmed 73%</span></span> |

Older prompt versions of these runs are on [the agent coding page](/benchmarks/mendel#older-prompt-versions).
<!-- gen:model-mendel:end -->

## Model files

<!-- gen:model-files:start -->
- [Inkling-2-Mini IQ3_S-GSQ-RCO (ISTA-DASLab)](/files/inkling2-mini-ista-iq3s) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q3_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q3kxl) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q4_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q4kxl) — M1 Max 32 GB
- [Inkling-2-Mini oQ4e (mlx-community, oMLX)](/files/inkling2-mini-omlx-oq4e) — M1 Max 32 GB
<!-- gen:model-files:end -->
