# Qwen4-35B-A3B

Mixture-of-experts model from Qwen (`35B` total, `3B` active) with an n-gram embedding table (engram) and a native `1M` context. Thinking effort `high` is its published default. Our runs used `high`.

## Verdict

- **RTX 5060 Ti 16 GB: Strata with `int8` KV leads.** Both engines read the same Unsloth `UD-IQ3_S` files and reached `260k` with exact recall. Strata held about **1,200 tok/s** prefill from `128k` to `260k`, so a `260k` prompt starts answering in **218 s**. llama.cpp read the same prompt at **590 tok/s** and decoded at **24.5 tok/s**.
- **Where each part lives:** the attention KV stays on the GPU. The engram stays on the NVMe drive and is read on demand. Experts not held in the GPU expert cache stay in host RAM: Strata keeps the hottest `6 GiB` in a fixed RAM pool and maps the rest from the GGUF.
- **Strata needs a manual setup for this quant.** Release `v0.2.28` does not list `UD-IQ3_S`. We built the trunk view and pack with its own tools from the same files; no weights were converted or re-quantized.
- **KV:** Strata `int8` read a `16k` prompt **17–20%** faster than `fp8`; both returned exact recall.
- **Speeds are from 128-token probes,** not `llama-benchy`. Treat small decode differences as noise.
- **EvalPlus (fast mode):** Strata scored **0.976 / 0.927** in 31 minutes; llama.cpp scored **0.970 / 0.909** in 38 minutes. Neither run had empty answers. Mendel scores are pending.

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" top /> | **260k** | <TokCell shallow="59.45" deep="72.5" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="EvalPlus 0h31 · Mendel —">0h31†</span> |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" top /> | **260k** | <TokCell shallow="69.30" deep="24.52" cap="mem" top-shallow top-deep /> | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | <ScoreCell value="pending" /> | <span title="EvalPlus 0h38 · Mendel —">0h38†</span> |
<!-- gen:model-configs:end -->

## Decode Speed vs Context Depth

<!-- gen:model-curves:start -->
<DecodeChart model="qwen4-35b-a3b" />

| arm | 4K | 16K | 32K | 64K | 128K | 160K | 192K | 256K |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| rtx-5060ti-16gb, UD-IQ3_S, q8_0 KV, 8 GiB MoE cache (llama.cpp), -c 256K | <CurveCell value="69.3" served /> | <CurveCell value="69.72" served /> | <CurveCell value="47.01" served /> | <CurveCell value="48.63" served /> | <CurveCell value="37.09" served /> |  | <CurveCell value="29.59" served /> | <CurveCell value="24.52" served /> |
| rtx-5060ti-16gb, UD-IQ3_S (Strata), int8 KV, 6 GiB RAM pool, -c 256K | <CurveCell value="59.45" served /> | <CurveCell value="75.75" served /> | <CurveCell value="68.1" served /> | <CurveCell value="74.3" served /> | <CurveCell value="56.2" served /> | <CurveCell value="59.7" served /> | <CurveCell value="73.5" served /> | <CurveCell value="72.5" served /> |

The served arm of each config is in bold. A pill under a reading shows its exact depth when arms in that column differed.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
| config | think | budget | Scores | empties | forced | tok/s | wall |
|---|--:|--:|--:|--:|--:|--:|--:|
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="strata" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="6 GiB RAM pool" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s-strata" /> | 8192 | 16384 | <ScoreCell value="0.976/0.927" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="59.45" deep="72.5" /> | 0h31 |
| <ModelSpec base="Qwen4-35B-A3B" quant="UD-IQ3_S" server="llama-server" publisher="unsloth" repo="unsloth/Qwen4-35B-A3B-GGUF" offload="cpu-moe, 8 GiB cache" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-unsloth-ud-iq3s" /> | 8192 | 16384 | <ScoreCell value="0.970/0.909" sub="100% completion" top /> | none | 3/164 | <TokCell shallow="69.30" deep="24.52" /> | 0h38 |
<!-- gen:model-evalplus:end -->

## Mendel Agent Runs

<!-- gen:model-mendel:start -->
No agent run yet.
<!-- gen:model-mendel:end -->

## Model Files

<!-- gen:model-files:start -->
- [Qwen4-35B-A3B UD-IQ3_S (unsloth)](/files/qwen4-unsloth-ud-iq3s) — RTX 5060 Ti 16 GB
- [Qwen4-35B-A3B UD-IQ3_S (unsloth, Strata)](/files/qwen4-unsloth-ud-iq3s-strata) — RTX 5060 Ti 16 GB
<!-- gen:model-files:end -->
