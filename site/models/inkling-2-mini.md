# Inkling 2 Mini

Looped mixture-of-experts model from Thinking Machines (`26.4B` total, `3.4B` active; layers 6–17 run three times per token). Measurement is in progress on both machines.

## Verdict

- **Pending:** first results land with runs 34 (RTX 5060 Ti 16 GB) and 35 (M1 Max 32 GB).

## Configurations

<!-- gen:model-configs:start -->
| Model / Config | Ctx | tok/s | HumanEval+ | Coding | Wall |
|---|--:|--:|--:|--:|--:|
| <ModelSpec base="Inkling-2-Mini" quant="IQ3_S" server="llama-server" publisher="ISTA-DASLab" repo="ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-ista-iq3s" hide="server" top /> | **128k** | <TokCell shallow="66.23" deep="44.95" cap="mem" top-shallow top-deep /> | <ScoreCell value="pending" /> | <ScoreCell value="pending" /> | — |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q3_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="q8_0" effort="high" hardware="rtx-5060ti-16gb" page="/files/inkling2-mini-unsloth-ud-q3kxl" hide="server" top /> | **64k** | <TokCell shallow="58.40" deep="47.40" cap="mem" top-shallow top-deep /> | <ScoreCell value="pending" /> | <ScoreCell value="pending" /> | — |
| <ModelSpec base="Inkling-2-Mini" quant="UD-Q4_K_XL" server="llama-server" publisher="unsloth" repo="unsloth/Inkling-2-Mini-GGUF" kv="f16" effort="high" hardware="m1-max-32gb" page="/files/inkling2-mini-unsloth-ud-q4kxl" hide="server" top /> | pending | <TokCell shallow="pending" deep="pending" cap="mem" /> | <ScoreCell value="pending" /> | <ScoreCell value="pending" /> | — |
<!-- gen:model-configs:end -->

## Decode Speed vs Context Depth

<!-- gen:model-curves:start -->
No decode curve recorded yet.
<!-- gen:model-curves:end -->

## HumanEval+

<!-- gen:model-evalplus:start -->
No EvalPlus run yet.
<!-- gen:model-evalplus:end -->

## Mendel Agent Runs

<!-- gen:model-mendel:start -->
No agent run yet.
<!-- gen:model-mendel:end -->

## Model Files

<!-- gen:model-files:start -->
- [Inkling-2-Mini IQ3_S (ISTA GSQ-RCO)](/files/inkling2-mini-ista-iq3s) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q3_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q3kxl) — RTX 5060 Ti 16 GB
- [Inkling-2-Mini UD-Q4_K_XL (unsloth)](/files/inkling2-mini-unsloth-ud-q4kxl) — M1 Max 32 GB
<!-- gen:model-files:end -->
