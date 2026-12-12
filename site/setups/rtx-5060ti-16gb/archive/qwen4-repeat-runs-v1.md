# Qwen4 repeat runs, first version (2026-12-12)

This is the frozen first version of the experiment; the live results are on [Qwen4-35B-A3B](/models/qwen4-35b-a3b).

I ran four configs three times per effort level on blind agent coding, and twice on HumanEval+. The best model available at scoring time scored each attempt alone.

Agent coding (blind), every attempt in order, and the mean. Rows sort by their better mean:

| Model / Config | high | mean | xhigh | mean |
|---|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" hide="effort" mark="serving" /> | 89.5, 89, 84.5 | <ScoreCell value="87.7" /> | 92.5, 92.5, 97 | <ScoreCell value="94.0" top /> |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" hide="effort" /> | 95, 94.5, 85.5 | <ScoreCell value="91.7" top /> | 89.5, 92, 84 | <ScoreCell value="88.5" /> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" hide="effort" mark="serving" /> | 86.5, 81.5, 94 | <ScoreCell value="87.3" /> | 92.5, 90, 90.5 | <ScoreCell value="91.0" /> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" hide="effort" /> | 92, 82.5, 90 | <ScoreCell value="88.2" /> | 88, 89.5, 91.5 | <ScoreCell value="89.7" /> |

HumanEval+ (base/plus), earlier reading and retry. Configs sort by their best reading:

| Model / Config | Earlier | Retry | Change (problems out of 164) |
|---|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" /> | <ScoreCell value="0.982/0.921" top /> | <ScoreCell value="0.963/0.902" /> | −3 / −3 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-Q4_K_XL" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" drafter="mtp/5" offload="3391 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-q4kxl-strata" mark="serving" quiet /> | <ScoreCell value="0.970/0.909" top /> | <ScoreCell value="0.982/0.921" top /> | +2 / +2 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | <ScoreCell value="0.970/0.909" top /> | <ScoreCell value="0.970/0.909" top /> | same |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" /> | <ScoreCell value="0.963/0.902" /> | <ScoreCell value="0.957/0.915" /> | −1 / +2 |
| <ModelSpec base="Qwen4-35B-A3B" quant="IQ3_XXS-GSQ-RCO" server="strata" publisher="ISTA-DASLab" repo="ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF" drafter="dflash2/4" offload="2725 requested cache slots" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-ista-iq3xxs-strata" mark="serving" quiet /> | <ScoreCell value="0.951/0.890" /> | <ScoreCell value="0.963/0.896" /> | +2 / +1 |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | <ScoreCell value="0.957/0.896" /> | <ScoreCell value="0.951/0.890" /> | −1 / −1 |
| <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | <ScoreCell value="0.957/0.890" /> | <ScoreCell value="0.939/0.878" /> | −3 / −2 |

- **High quality, unstable results.** Every config averages 87% or more at each effort level. Attempts of one config differ by up to 12.5 points.
- **`xhigh` is steadier.** Three configs stay within 2.5 to 4.5 points at `xhigh`. Basalt does not.
- **HumanEval+ moves too.** Even at temperature 0, a retry moved the score by up to 1.8 points. I treat smaller gaps between configs as noise.
- **In real work.** Qwen4 is very good and very fast, but I expect it to need more review rounds. I will test that as I work with it.
- **Basalt is faster, and I do not serve it.** [Basalt NVFP4](/files/qwen4-basalt-nvfp4) is the fastest build, at 178.0 tok/s shallow and 91.2 tok/s at `482k` in short probes. It scores 84% to 95%, and its HumanEval+ dropped on both retries. Faster and unstable is not good enough. I stay with Strata for now, or I try new engines.
- **I have not chosen between the two Strata configs.** Unsloth `UD-Q4_K_XL` gives steady quality, with the steadiest `xhigh` attempts and the highest HumanEval+ readings. ISTA `IQ3_XXS-GSQ-RCO` has a longer context and much more speed. It also averages 94% against 91% at `xhigh` on agent coding. That task is a JavaScript codebase, and I work with JavaScript most often. I will try both and decide later.
