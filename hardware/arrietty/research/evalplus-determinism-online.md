# EvalPlus determinism: online research

Filed 2026-12-13. Origin: the owner, after Run 50. Branch `research2`.
Web and source research only. No engine ran. Companion to
[evalplus-determinism.md](evalplus-determinism.md) (the question and
the hardware plan).

## Correction 2026-12-13: the smoke result

The local smoke ran after this page was written ([run2/results.md](run2/results.md)). Scope: 4
problems, 2 runs per arm, effort `xhigh` only. It supersedes these items of the owner summary:

- **Item 8 is wrong for Basalt.** ISTA, q4xl and llama.cpp repeat byte for byte. Basalt does
  not. Its best setting (`--reproducible --expert-cache 6875 --diag-tier-frozen --prompt-cache 0
  --spec 0`) repeats 3 of 4 problems and costs about 56% of speed.
- **Item 2 failed.** `--reproducible --expert-cache 6875` did not repeat. Neither did the
  `--diag-tier-frozen` fallback.
- **Item 1 holds for Strata only.** The Strata switch fixed the drift, so timing decisions were
  the cause there. The Basalt cause is not known.
- **Item 3 cost:** measured about 15% (ISTA) and 14% (q4xl) of decode speed. This is inside the
  5 to 25% estimate.
- **Item 4:** `--no-cache-prompt` is not needed. The current row already repeats on the smoke.
  The flag changes the text, so it is not free.
- **Item 7:** the current llama.cpp row now has a byte-level repeat, on 4 problems.

The items below stay as written. Read them with this correction.

## Owner summary

1. **Greedy is already on.** The client sends `temperature` 0, `top_p` 0.95, `n` 1, `max_tokens` 16384. It sends no `seed` and no `top_k`. All three engines treat `temperature` 0 as argmax, so a seed changes nothing. The drift in Run 50 came from timing-based engine decisions and from a different server history, not from sampling.
2. **Basalt:** (superseded: did not repeat, see the correction) add `--reproducible --expert-cache 6875` to the serve line. Fallback: also `--diag-tier-frozen`. Cost: unmeasured, expected small. Confidence: medium. The docs promise exactly this case: "greedy requests replayed one at a time from the same start".
3. **Strata, both rows:** export `STRATA_DETERMINISTIC=1`. It sets `--pcie-frac 1`, `STRATA_SPEC_FIXED=1` and `STRATA_PREFILL_CPU_SHARE=0`. Keep `STRATA_ADAPT_FETCH=0` on the ISTA row. Cost: 3% decode on the vendor's A6000 test; expect 5 to 25% here (estimate, a 16 GB card pulls missed experts over PCIe). Confidence: medium. The vendor never measured DFlash2 on a small card.
4. **llama.cpp build 13007:** no deterministic flag exists. The row should already repeat: one slot, no drafter, `--moe-cache-cpu-share` 0. Add `--no-cache-prompt`. Cost: about 0. Confidence: medium-high.
5. **For every engine:** restart the server before each repeat. Send the same warmup request first. Send one request at a time, in the same order. Keep the effort and the 8192 budget fixed between repeats. Run 50 broke this: high ran on the server that had just run xhigh.
6. **Owner's memory is right.** Qwen3.8-27B on llama.cpp (one slot, no drafter) repeated byte for byte: 156 of 156 non-forced problems between bench19 and bench28. The 8 problems that differ are exactly the 8 budget-forced ones.
7. **Run 50's "llama.cpp repeated exactly" is a score match only.** No Qwen4 raw outputs of the earlier run exist on disk. Nobody compared bytes.
8. (Superseded: Basalt did not repeat, see the correction.) **Can all three be deterministic? Likely yes.** llama.cpp is the surest. Basalt and Strata each have a vendor switch built for this. A smoke test must prove each one. Strata is the riskiest.

## Evidence

### The request the client sends

- `evalplus/gen/util/openai_request.py` (installed EvalPlus 0.3.1) sends `temperature`, `top_p=0.95`, `n`, `max_tokens`, system and user messages. No `seed`, no `top_k`.
- `benchmarks/run_codegen_wrapper.py` merges `EVALPLUS_EXTRA_BODY` into the body. Run 50 sets `{"reasoning_effort": "<effort>", "reasoning_budget_tokens": 8192}` (`hardware/arrietty/benchmarks/bench50/AGENT.md`).
- `--greedy` forces `temperature` 0, `bs` 1, `n_samples` 1 (`evalplus/codegen.py`).
- llama.cpp: at `temperature` 0 with `n_probs` 0 the sampler chain ends in `llama_sampler_init_greedy`. Source: `common/sampling.cpp` at commit 8f50b1db9 (build 13007), <https://github.com/ggml-org/llama.cpp/blob/8f50b1db9/common/sampling.cpp>. The llama row gets its budget from `--reasoning-budget 8192` (`runs/run50/tools/serve-llama.sh`).
- Basalt: "`temperature` 0 is greedy. Greedy requests stay exact under every other setting" (installed `docs/configuration/sampling.md`).
- Strata: "`temperature=0` means the same thing [as greedy], so it is not forwarded" (installed `control/serve/server.py`, class `StrataEngine`). Requests run through a FIFO, one at a time.
- Strata `reasoning_loop_recovery` would raise the temperature to 1.0 on a looping reasoning trace. Its default is `False` (`server.py` line 4702, config key at line 10457). No "repeated reasoning detected" line exists in the Run 50 logs. Keep it off.

### What the repo records say about repeats

- Run 50 repeats moved up to 3 of 164 problems (`hardware/arrietty/benchmarks/bench50/results.md`). Only llama.cpp `high` read the same pair twice (0.970/0.909). The earlier readings came from Run 49 servers. Run 50 ran `high` on the server that had just run `xhigh` (`bench50/state.md`). So the two readings never shared one server history.
- Byte-level check of old raw outputs, done offline on `raw.jsonl` files in this repo:

| Pair | Config | Identical raw outputs | Differing problems |
|---|---|---|---|
| `bench19/results/qwen38-iq3s-evalplus-xhigh` against `bench28/results/fast-qwen38-iq3s-xhigh` | Qwen3.8-27B UD-IQ3_S, llama.cpp, `n_slots` 1, no drafter, default prompt cache, server restarted | 156 of 164 | 10, 32, 39, 99, 116, 129, 137, 145. These are exactly the 8 forced ids listed in `bench28/results.md`. |
| `bench21/results/qwen38-ista-budget-xhigh` against `...budget8192-xhigh` | Qwen3.8-27B ISTA, llama.cpp, no drafter, budget 30000 against 8192 | 154 of 164 | 10 problems. The 8192 run forced 11 and the 30000 run forced 6 (`bench21/results.md`). |

- So a no-drafter llama.cpp run with a default prompt cache and one slot repeated byte for byte at every problem the budget did not touch. This confirms the owner's memory. It is the only byte-level repeat in the repo. It covers Qwen3.8 dense, not Qwen4 MoE with `--cpu-moe`.
- No EvalPlus repeat of one config exists for Basalt or Strata before Run 50 (grep of `hardware/*/benchmarks/INDEX.md` and `results.md`).

### Why timing decisions break repeats

- A forward pass is run-to-run deterministic for a fixed batch shape. Outputs change when the batch shape changes. <https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/>
- A one-client sequential server keeps batch shapes fixed. What is left is any decision that follows a clock or a memory reading: draft window size, where an expert runs (GPU or CPU), and cache or prefix state.
- arXiv 2612.01085 (vLLM, Blackwell): same-server concurrency one reproduced every text. Warm restarts flipped 2.7% of answers on a consumer RTX 5080 and 0 to 0.013% on three other GPUs. <https://arxiv.org/abs/2612.01085>. That is vLLM compile-cache behaviour, not these engines. It shows a consumer Blackwell card can add its own noise. Unverified for the 5060 Ti.

### Basalt v0.7.2

- Source of the drift: `docs/precision/quality.md`, "Greedy identity": "Pin the placement first, or experts moving between the CPU pool and the GPUs will round differently". `docs/configuration/adaptive.md`: "Moving experts changes rounding, so a token's output depends on where the experts were when it ran". `docs/platforms.md` (line 113): a display-attached card has VRAM that moves between starts, "pin `expert-cache`". The Run 50 card has the display off (`nvidia-smi`: `display_active` Disabled).
- `--reproducible` is in the 0.7.2 binary (`strings` match of `bin/basalt`) and in `docs/configuration/diagnostics.md`. It uses fixed costs where timings would decide: the draft policy, batch rounds, the adaptive tier rounds, the prompt split, the expert split link rate. Quote: "Greedy requests replayed one at a time from the same start then repeat their text and expert placement". It is marked "For benchmarks" and it lists `qwen4exp` packs (Qwen4-35B-A3B) as covered. It was added in 0.7.0 and extended in 0.7.2 (`docs/changelog/0.7.0.md`, `0.7.2.md`).
- `--diag-tier-frozen` is also in the binary. "No bus fetches and no promotions, so which experts run on the card never changes after load. A repeatability knob" (`diagnostics.md` line 71). It turns the adaptive tier off. Expect lower expert hit rates.
- The drafter is not a source of drift: "Greedy output is bitwise the same with drafting on or off" (`docs/models/qwen4-35b-a3b.md`, "Drafting"). A batch window above 8 rows no longer depends on other slots' drafts (`0.7.2.md`). Keep `--drafter dflash2 --spec 6`.
- Engine flags go through `basalt serve`: "the server passes them on in order and asks the engine which it accepts" (`docs/configuration/index.md`). Unknown flags stop the start, so a typo fails loudly.
- Auto expert cache: Run 50 logs show `expert cache auto: 12.42 GiB free ... -> 6875 slots` (`~/.cache/basalt/*/engine.log`, Dec 9). A pinned count "is honoured exactly or the start is refused" (`configuration/index.md`). The `auto` line also reads free RAM (`[server] ram floor ... of 19.1 GiB free`). Pin the count to remove that input.
- Prompt reuse does not happen here: every `pp=N/0c` line in the Run 50 Basalt server log shows 0 cached tokens (330 lines, 0 with a nonzero cache).
- Unverified: whether `--reproducible` alone repeats the 164-problem sequence. The docs speak of "replayed one at a time from the same start". A warmup request counts as part of the history.

### Strata 0.1.77 (CLI 0.2.29)

- Vendor doc: <https://github.com/Niko1221/Strata/blob/main/docs/DETERMINISTIC.md> (read in full). Two causes: where an expert runs (CPU and GPU round differently, and the split follows timing) and the verify window size (the speculative policy reads round times).
- `--deterministic` / `STRATA_DETERMINISTIC=1` does three things: every missed expert computes on the GPU (`--pcie-frac 1` unless set), the prompt uses no CPU experts (`STRATA_PREFILL_CPU_SHARE=0`), window sizes follow a fixed cost table (`STRATA_SPEC_FIXED=1`). Measured on an RTX A6000, Flash-Next IQ3_S, MTP 4: 4 of 4 runs identical tokens, 2 of 2 identical logits dumps, decode 49.3 against 50.9 tok/s. Setting only the first two items still gave different answers. `--pcie-frac 1` alone gave three answers in three runs.
- Build 0.1.77 has all of it. The engine binary contains the three names and the text "deterministic mode ON (--deterministic / STRATA_DETERMINISTIC=1)". `control/data/settings-register.json` lists `STRATA_DETERMINISTIC` and `STRATA_SPEC_FIXED`.
- `strata serve` has no `--deterministic` option. Only `strata launch` has it (`strata_cli/launch/cmd.py`). Use the environment variable. Run 50 already passes `STRATA_*` through `export` in the serve script, and `env-check.txt` shows it reaches the engine child. A profile `env` block in `config.json` also works.
- Independent test on Qwen4-35B-A3B, MTP 4: without `--deterministic` five runs of one binary gave five outputs, the first two differing at token 13. With it, two runs agreed. A DFlash2 branch (`--spec 6 --draft-conf 0.35`) with `--deterministic` matched on 3 prompts. <https://github.com/Niko1221/Strata/pull/8491>. That test used the `generate` CLI, an RTX 4090 and all experts resident.
- A user thread confirms the mechanism and one more factor: the first round after a fresh start differed (cold against hot expert cache) and a reused prefix is not bit-identical to a fresh read. <https://github.com/Niko1221/Strata/issues/7700>, <https://github.com/Niko1221/Strata/issues/7526>. So restart the server before every repeat and run the same warmup.
- The ISTA row sets `STRATA_ADAPT_FETCH=0`. Good. The engine log says the 16 GB sm_12x default `ADAPT_FETCH=2` "does not give bit-for-bit the same text" (`runs/run50/output/q4xl-mtp5-xhigh/engine.log`, line 2). The q4xl row logs "ADAPT_FETCH=2 ... is not used in this run (the resident RAM mode)". Setting `STRATA_ADAPT_FETCH=0` on both rows costs nothing and removes the doubt.
- Other switches that break greedy repeats, none set here: `STRATA_BF16_TC=1` <https://github.com/Niko1221/Strata/issues/9397>, `STRATA_VERIFY_DEVICE_PLAN=1` <https://github.com/Niko1221/Strata/issues/6357>. Both are off by default on this card (settings register).
- Cost estimate for this card: the ISTA log shows 7 to 14% of routed experts over PCIe at 164 tok/s (`runs/run50/output/ista-df2-xhigh/engine.log`). `--deterministic` moves the CPU share of those misses onto the GPU. The vendor measured 12 MB per token with the model mostly cached and 550 MB per token with a small cache. The result here is an estimate, not a measurement.
- Unverified: DFlash2 `--draft-conf` drafting is clock-free (the PR suggests so). Whether `STRATA_SPEC_FIXED` reads a learned cost file (`strata-draft-costs`, strings of the engine). No such file exists on this host. Whether `--prompt-cache 1` (ISTA row) and `--prompt-cache 1` (q4xl row) keep the repeat identical. The vendor says a reused prefix is not bit-identical to a fresh read, but a replayed identical history should reuse identically.

### llama.cpp build 13007 (commit 8f50b1db9, 2026-12-05)

- `llama-server --help` of the installed build has no `--deterministic` or `--batch-invariant`. Its `--spec-type` default is `none`, `--cache-prompt` is on, `--cache-ram` is 8192, `--moe-cache-cpu-share` is 0.
- Upstream determinism work is not merged: `--batch-invariant` <https://github.com/ggml-org/llama.cpp/pull/32081> (open) and CUDA deterministic mode <https://github.com/ggml-org/llama.cpp/pull/16016> (open). The first slows N=1 matmul 3 to 5 times in a tester's run.
- Known cause of server drift: batch size changes the kernel and the rounding. "The only way to get repeatable result out of CUDA backend is to configure one slot and turn prompt cache off". A maintainer agreed, and the reporter later confirmed identical results with one slot and no cache. <https://github.com/ggml-org/llama.cpp/issues/7228>
- `cache_prompt` cannot give bit-identical results, because cached generated tokens came from batch size 1. <https://github.com/ggml-org/llama.cpp/pull/7745>
- Drafters: speculative output can differ from vanilla on quantised targets. <https://github.com/ggml-org/llama.cpp/issues/25618>. Not relevant: this row runs no drafter.
- `--cpu-moe --moe-cache-mib`: hits run on the device. With `--moe-cache-cpu-share` 0 misses upload and run on the device, so the math path does not depend on what is cached (`docs/moe-cache.md` at the commit, <https://github.com/ggml-org/llama.cpp/blob/8f50b1db9/docs/moe-cache.md>). Large batches (prefill) upload what they use. The in-graph cache lookup (PR #33963) merged on 2026-12-09, after this build. Unverified: no source or issue states that this cache is repeat-safe. The Run 50 `high` score match is the only sign.
- Prompt cache with one slot: the Qwen3.8 repeat above ran with the default prompt cache on and still matched. `--no-cache-prompt` removes the last history dependence (the first request after a warm server). The prefill cost is about 0.2 s per request on 150 to 250 token prompts (Run 50 Basalt `pp` lines, same prompts).

### Not confirmed

- Whether Basalt `--reproducible` and Strata `--deterministic` hold across a full 164-problem run on this card.
- Any measured cost for the three switches on the RTX 5060 Ti.
- Whether the llama.cpp moe-cache row repeats at byte level. The Run 50 `high` match is score only.
- Whether the 5060 Ti adds noise of the kind the vLLM Blackwell paper saw on the RTX 5080.

## Smoke proof plan

Use the first 40 problems (`--id_range=[0,40]`, half open; it holds loop-prone problems 32, 36, 39). Add `[110,150]` if the first pass matches (it holds forced ids 116, 123, 145). Run one config at a time on the idle GPU. For each run: stop the server, confirm the GPU and port 8888 are free, start the server, send the same one short warmup request, then run the client once. Use a new `--root` directory per run, because EvalPlus resumes from an existing samples file.

Client, per run (set `EFFORT` to `high`; use the same value in every run):

```bash
EXTRA='{"reasoning_effort":"high","reasoning_budget_tokens":8192}'
OPENAI_API_KEY=none EVALPLUS_MAX_NEW_TOKENS=16384 EVALPLUS_EXTRA_BODY="$EXTRA" \
EVALPLUS_FINISH_LOG=$OUT/finish.jsonl \
$PYBIN benchmarks/run_codegen_wrapper.py --model <alias> --dataset humaneval --backend openai \
  --base_url http://127.0.0.1:8888/v1 --greedy --id_range='[0,40]' --root $OUT
```

`$PYBIN` is the interpreter of `evalplus.codegen` (the first line of `run-humaneval.sh` computes it). `$OUT` is `runs/<n>/smoke/<config>-<arm>-<repeat>`.

Per config, four runs: baseline A1, A2 (the current row) and deterministic D1, D2.

| Engine | Baseline (A) | Deterministic (D) |
|---|---|---|
| Basalt | The row as in `models.json`: `--expert-cache auto`, no extra flag | Row plus `--reproducible --expert-cache 6875`. If D1 and D2 differ, add `--diag-tier-frozen`. If they still differ, add `--prompt-cache 0` and `--spec 0` to find the layer. |
| Strata ISTA DFlash2 s4 | Run 50 serve script (`serve-ista.sh`) | Same script plus `export STRATA_DETERMINISTIC=1`. If D1 and D2 differ, set `--prompt-cache 0` in `config.json` args, then remove the `--draft*` and `--spec` args of the drafter. |
| Strata UD-Q4_K_XL MTP K5 | Run 50 serve script (`serve-q4xl.sh`) | Same plus `export STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0`. Fallbacks as above. The server holds about 23 GB of host RAM, so start it on a quiet host. |
| llama.cpp UD-IQ3_S | `serve-llama.sh` (row flags plus `--reasoning-budget 8192`) | Same plus `--no-cache-prompt`. If D1 and D2 differ, add `-t 6 -tb 6` and `--cache-ram 0`. Last resort: `--ubatch-size 512 --batch-size 512` pinned (they are defaults). |

Check the server applied the setting. Strata prints `deterministic mode ON` in `engine.log` (the string is in the engine binary). For Basalt and llama.cpp, read the start lines of the server log and the engine log. Unverified: the exact text they print.

What to compare (A1 against A2, then D1 against D2):

1. **Raw outputs byte for byte:** `cmp A1/humaneval/*.raw.jsonl A2/humaneval/*.raw.jsonl`. For a per-problem count, load both files and count `task_id`s with equal `solution`. The pass line is 40 of 40 identical.
2. **Token counts:** the `completion_tokens` and `reasoning_tokens` columns of `finish.jsonl` must match per `task_id`. A match here with a text mismatch would mean a detokenizer difference, not a model difference.
3. **Pass or fail:** `evalplus.evaluate --dataset humaneval --samples <sanitized jsonl>` on both runs. The base and plus scores must match, and so must the list of failing ids.
4. **First differing problem:** if D1 and D2 differ, report the first `task_id` in file order and the character offset of the first difference. Early divergence (problem 0 to 2) points to the warmup or a cold cache. Late divergence points to history-dependent state.
5. **Power check:** the baseline A1 against A2 is expected to differ on Basalt and Strata. If A1 equals A2 on all 40 problems, the subset cannot show a gain; extend to `[110,150]`.
6. **Cost:** from the `wall_s` column of `finish.jsonl`, sum per run. Report D against A for each engine.
7. **Cross-effort and cross-server:** do not compare a run against one at another effort or after another effort on the same server.

Pass criterion for the full goal: D1 equals D2 byte for byte on all 40 problems on all four rows. Then run the full 164 twice on the best config and compare again before the owner relies on one run per model.
