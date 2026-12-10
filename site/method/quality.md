# Coding quality method

A single-turn coding benchmark checks that a model and its quantization keep strong code synthesis and reasoning before I spend hours on multi-turn agent runs.

## Benchmark and gate

- **Suite.** EvalPlus **HumanEval+** has 164 Python programming problems. Each answer runs against the `base` tests and the stricter `plus` edge-case tests.
- **Sampling.** Greedy decoding at `temperature = 0` makes runs repeatable.
- **Quality gate.** A model needs **80% base pass@1** with thinking on. A model below 80% does not go on to full agent runs.
- **Reported score.** Prose on this site gives one HumanEval+ percentage, the mean of the base and plus pass@1. Tables keep both numbers as `base/plus`.
- **A gate, not a predictor.** A high HumanEval+ score proves single-turn syntax and algorithm skill. It does not prove multi-turn tool use, planning discipline or loop resistance. Models above 98% base on HumanEval+ can still score 0% on real agent tasks.

## Fast mode (`8192` thinking budget, `16384` output cap)

A reasoning model with a fixed `max_tokens` cap and no server-side thinking budget fails badly on single-turn benchmarks. When the model loops in its thinking block until `max_tokens` runs out, the final answer is empty and scores zero.

All comparable scores use **fast mode**. It removes the empty answers and still shows real reasoning failures.

- **Server reasoning budget.** The budget is `8,192` tokens (`--reasoning-budget 8192`). When a completion reaches `8,192` reasoning tokens without closing its thought block, the server injects a fixed stop message. The model must then write its final code answer.
- **Total output cap.** The cap is `16,384` tokens (`max_tokens = 16384`). This leaves room for the forced answer after thinking closes.
- **No calibration pass.** Every model and quant runs under the same `8192 / 16384` limits. Scores compare directly across machines, and runs take less time.
- **Validation.** I re-ran forced-answer failures without a thinking budget, up to `30,000` tokens. The forced failures did not recover with more thinking. Each one looped to the `30,000` cap or reached the same wrong solution.

## Empty answers and forced answers

Every EvalPlus row reports three integrity signals next to the `base/plus` pass@1.

- **Completion rate and empty answers (`0/164`).** Each non-zero empty count gets a cause: `budget`, `model`, or `† unproven` for older logs without finish reasons. Fast-mode runs have `0/164` empty answers.
- **Forced count (`N/164`).** This counts the problems that hit the `8,192` thinking cap and had to answer. At equal pass@1, a lower forced count means cleaner reasoning.
- **Active wall time.** This is the GPU time spent on generating answers. A fast-mode run can reuse unchanged answers from an earlier run with the same weights, KV and prompt, when thinking ended under `8,192` tokens. Then only the regenerated problems count as net active compute.

## Sharing a score across runtimes and quants

- **Same weights, same KV precision and same thinking mode** share one quality score across slot counts and drafter settings. At `temperature = 0`, speculative decoding does not change the output.
- **A different quantization, KV cache precision or server backend**, for example GGUF against MLX, gets its own score. Weight packing, chat templates and runtime kernels can change how the model converges.
- A runtime that ignores the server-side reasoning budget cannot give a comparable fast-mode score. Its scores carry a `†`.
