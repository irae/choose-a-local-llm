# Can a fast-mode EvalPlus run repeat exactly?

Filed 2026-12-12. Origin: the owner, after Run 50. Needs hardware: yes,
the RTX 5060 Ti 16 GB, research run 2.

## Answer so far (2026-12-13)

On a 4-problem smoke at `xhigh`, with 2 runs per arm, three configs repeat byte for byte: ISTA
and UD-Q4_K_XL on Strata with `STRATA_DETERMINISTIC=1`, and llama.cpp as it is. Basalt does not
repeat with any switch tested. A full 164-problem repeat is not done yet. Details:
[run2/results.md](run2/results.md) and
[evalplus-determinism-online.md](evalplus-determinism-online.md).

## The owner's question (verbatim)

> I was under the impression the same configs on EvalPlus, because of
> temperature 0, would always have the same results. The results not
> being the same might be missconfiguration from us. Maybe new engines
> rely on the seed param, etc. Researcher end-goal, is to have a config
> for the 3 engines that makes it have exactly the same result, if at all
> possible. I think it was consistent and always the same with old llama
> and Qwen3.8. If not possible and if it was never possible, this is a
> learning point for me. The research should follow the old "research/"
> path way, it keeps stored and I'll review later. The summary is the
> more important for now.

## What we know

- Run 50 (`../benchmarks/bench50/results.md`) repeated fast-mode EvalPlus
  (temperature 0, greedy, 8192 reasoning budget, 16384 cap) on four Qwen4
  configs and three engines. Repeats moved by up to 3 problems out of 164.
  Only llama.cpp `qwen4-ud-iq3s-q8-moecache8g` high repeated exactly. (Correction 2026-12-13:
  the scores matched. Nobody compared the bytes.)
- Engines and configs: Basalt v0.7.2 (NVFP4, DFlash2 width 6), Strata
  v0.2.29 / build 0.1.77 (ISTA IQ3_XXS DFlash2 width 4; Unsloth
  UD-Q4_K_XL MTP K5), llama-server build 13007 (UD-IQ3_S, no drafter,
  `--cpu-moe --moe-cache-mib 8192`). Serving commands: the rows in
  `data/setups/rtx-5060ti-16gb/models.json`; Run 50 serve scripts in
  `~/.cache/choose-a-local-llm/runs/run50/output/*/` and the Run 49 ones in
  `runs/run49/output/*/`.
- The EvalPlus client: `benchmarks/run-humaneval.sh`,
  `benchmarks/run_codegen_wrapper.py` (what request body it sends).
- Earlier repeats on the Mac or with Qwen3.8 on llama.cpp: search the run
  records under `hardware/*/benchmarks/` and `benchmarks/` for repeated
  EvalPlus readings of one config before you claim it was or was not
  stable then.

## What to find out

1. Does each engine actually decode greedily at temperature 0 in this
   setup? Check the request the client sends and what the server applies
   (top_k/top_p/min_p, seed, sampler chain, `temperature: 0` handling).
2. Sources of nondeterminism per engine, from docs, source code and
   issue trackers: batching or prefix/prompt cache, speculative decoding
   (DFlash2, MTP, lookup) and its acceptance with floating point ties,
   GPU kernel nondeterminism (atomics, split-K, cuBLAS workspace), expert
   caches or host/GPU expert placement, reasoning budget injection,
   thread counts. Which have a switch?
3. Measure, on the idle GPU: run a fixed small subset of HumanEval
   problems (for example 10) twice per engine with the current config,
   compare outputs token for token (not only pass/fail), then change one
   setting at a time (drafter off, prompt cache off, fixed seed, one
   thread setting, etc.) until two runs match exactly, or until the
   options are exhausted.
4. Result: for each of the three engines, either a config that gives
   byte-identical outputs on repeat (with its cost: speed, quality), or
   the evidence that it is not possible and why.
