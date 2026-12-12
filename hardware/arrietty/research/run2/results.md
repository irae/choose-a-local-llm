# Research run 2: EvalPlus determinism, smoke proof

Measured 2026-12-13 on the RTX 5060 Ti host. Smoke set only (HumanEval/53, 45, 34, 129),
effort `xhigh`, extra body `{"reasoning_effort":"xhigh","reasoning_budget_tokens":8192}`,
`temperature` 0, `top_p` 0.95, `max_tokens` 16384. One server per run, restarted before every
run, same warmup ("Say OK.", 64 tokens, same effort) before every run. Guard v6 beside every
server (SHA-256 checked). Engines as installed: Basalt 0.7.2, Strata 0.1.77, llama.cpp 13007.
`STRATA_ROUTE_TAIL_SKIP=0` throughout.

## Owner summary

**Three of the four configs repeat byte for byte on the smoke set. Basalt does not.** No switch
that the online research named makes Basalt repeat.

Scope: 4 problems, 2 runs per arm, effort `xhigh` only. The plan asked for 40 problems at `high`.
This is a smoke result. It does not prove that a full 164-problem run repeats.

| Config | Repeats on the smoke (D1 = D2) | Final config |
|---|---|---|
| `qwen4-ista-iq3xxs-strata-int8-df2-s4` | **yes** (4 of 4 problems) | Current row plus `export STRATA_DETERMINISTIC=1` (`STRATA_ADAPT_FETCH=0` was already set). Request unchanged. |
| `qwen4-ud-q4xl-strata-int8-mtp5` | **yes** (4 of 4) | Current row plus `export STRATA_DETERMINISTIC=1 STRATA_ADAPT_FETCH=0`. Request unchanged. |
| `qwen4-ud-iq3s-q8-moecache8g` | **yes** (4 of 4). The **current row already repeats** (A1 = A2). | The Run 50 serve script as is (row plus `--reasoning-budget 8192`). `--no-cache-prompt` also repeats, but it changes the text and is not needed (see below). |
| `qwen4-basalt-nvfp4-df2-s6` | **no** | Not found. Best result: `--reproducible --expert-cache 6875 --diag-tier-frozen --prompt-cache 0 --spec 0` repeats 3 of 4 problems (53, 45, 34) and fails on 129. |

Cost on the smoke. This is a rough figure from 2 runs of 4 problems. Generation speed is
completion tokens over request wall seconds. A and D produce different text, so compare speed,
not wall time.

| Config | Current (A1, A2) | Deterministic (D1, D2) | Change |
|---|---|---|---|
| ISTA Strata | 152.2, 155.6 tok/s; smoke wall 45.5, 40.6 s | 130.6, 130.6 tok/s; 45.6, 45.6 s | about -15% speed |
| q4xl Strata | 97.7, 99.1 tok/s; 48.5, 48.7 s | 84.5, 84.5 tok/s; 53.9, 53.9 s | about -14% speed |
| llama.cpp | 69.0, 70.2 tok/s; 68.8, 67.8 s | 70.1, 70.1 tok/s; 65.3, 65.3 s | none (A already repeats) |
| Basalt `--reproducible` | 226.0, 231.8 tok/s; 39.6, 34.4 s | 243.0, 238.5 tok/s; 33.6, 34.7 s | none, but it does not repeat |
| Basalt strongest (H) | as above | 100.3, 100.3 tok/s; 57.6, 57.0 s | about -56% speed, 3 of 4 repeat |

### Per config

- **ISTA Strata.** A1 and A2 differ at problem 53 (byte 49 of the content, byte 188 of the
  reasoning; 971 against 709 tokens). That is the proof the current row drifts. With
  `STRATA_DETERMINISTIC=1`, D1 and D2 match byte for byte (content, reasoning, token counts,
  pass/fail, and wall to 0.1 s). The engine log prints "deterministic mode ON". Cost 15% of
  decode speed (the plan estimated 5 to 25%).
- **q4xl Strata.** A1 and A2 differ at problem 53, byte 0 (467 against 221 tokens). D1 and D2
  match byte for byte. Cost about 14%. Note that D is a different run from A: the D text is not
  the A1 text, so a published number from the deterministic row is a new reading, not a
  repeat of Run 50.
- **llama.cpp.** A1 and A2 already match byte for byte (3220 tokens, all four problems), with
  the cache-prompt default and a restart between. D1 and D2 (`--no-cache-prompt`) also match.
  D differs from A (3042 against 3220 tokens, problem 53: 363 against 918 tokens), so
  `--no-cache-prompt` is not free of effect: it changes which text comes out. It is not needed.
  Recommendation: keep the row as is. Cost zero. Note: A1 = A2 covers 4 problems only. The Run 50
  full-set match was a score match, not a byte match.
- **Basalt.** Every Basalt arm diverged:
  - A1 against A2: problem 45 (reasoning byte 15), also 34 and 129.
  - D (`--reproducible --expert-cache 6875`): D1 against D2 differ at problem 45, content byte 237;
    also 34 and 129. Problem 53 matches. The server log confirms `reproducible expert-cache=6875`.
  - F (D plus `--diag-tier-frozen`): differ at problem 45, content byte 139; also 34 and 129.
  - H (F plus `--prompt-cache 0 --spec 0`): problems 53, 45, 34 are identical (885, 269, 675
    tokens). Problem 129 differs: reasoning byte 64, 1750 against 1690 tokens. Speed falls to
    100 tok/s because the drafter is off.
  - H also changes the text of problem 53 (885 tokens, against 329 in D and F). So
    `--prompt-cache 0` or `--spec 0` changes the output. This run cannot tell which one. The
    vendor claim that drafting leaves greedy text unchanged is not confirmed here.
  - Likely cause: not expert placement and not the drafter. H pins the cache, freezes the tier
    and turns the drafter off, and it still diverges. The remaining difference shows only on the long answer (about 1700 tokens), after
    a stable start. That fits a GPU kernel whose rounding changes with sequence length or with a
    non-deterministic reduction in the decode path. Unproven. The server prints
    `temp=1.0 top_p=0.95 top_k=20` as its defaults; the requests carry `temperature` 0, and the
    first 3 problems repeat under H, so greedy is applied. I did not isolate the cause further.
    The next probes, if the owner wants them: the same problem 129 repeated on one server without
    restart (separates history from kernel), and `--prompt-cache 0 --spec 0` without
    `--reproducible`. Report to the vendor with the H logs.

Recommendation: use the settings above for ISTA, q4xl and llama.cpp. Do not rely on one run per
model yet. The three repeats come from a 4-problem smoke at `xhigh`. The plan's next step is the
full 164 problems twice per config, compared byte for byte (not run, by instruction). Basalt
cannot carry one run per model on any setting tested here.

## Run table

Problems in order 53 / 45 / 34 / 129. All runs: 4 passed, 0 empty, every problem `finish_reason` stop.
Arms: A current, D plan deterministic, F D + `--diag-tier-frozen`, H F + `--prompt-cache 0 --spec 0`.

| Run | Completion tokens | Request wall (s) | Total tokens | Gen tok/s | Smoke wall (s) | Versus pair |
|---|---|---|---|---|---|---|
| basalt-A1 | 281 / 279 / 598 / 2593 | 1.7 / 1.1 / 2.6 / 11.2 | 3751 | 226.0 | 39.6 | |
| basalt-A2 | 281 / 199 / 496 / 1922 | 1.7 / 0.9 / 2.3 / 7.6 | 2898 | 231.8 | 34.4 | diff at 45 (reasoning byte 15) |
| basalt-D1 | 329 / 202 / 590 / 1722 | 1.8 / 0.9 / 2.5 / 6.5 | 2843 | 243.0 | 33.6 | |
| basalt-D2 | 329 / 214 / 697 / 1765 | 1.9 / 1.0 / 2.8 / 6.9 | 3005 | 238.5 | 34.7 | diff at 45 (content byte 237) |
| basalt-F1 | 329 / 289 / 879 / 1817 | 1.8 / 1.2 / 3.6 / 6.6 | 3314 | 251.1 | 36.1 | |
| basalt-F2 | 329 / 212 / 688 / 1919 | 1.9 / 1.0 / 2.8 / 7.6 | 3148 | 236.7 | 35.2 | diff at 45 (content byte 139) |
| basalt-H1 | 885 / 269 / 675 / 1750 | 9.0 / 2.8 / 6.7 / 17.2 | 3579 | 100.3 | 57.6 | |
| basalt-H2 | 885 / 269 / 675 / 1690 | 9.0 / 2.8 / 6.7 / 16.6 | 3519 | 100.3 | 57.0 | diff at 129 (reasoning byte 64) |
| ista-A1 | 971 / 346 / 780 / 1389 | 6.7 / 2.6 / 5.2 / 8.4 | 3486 | 152.2 | 45.5 | |
| ista-A2 | 709 / 343 / 345 / 1481 | 4.9 / 2.6 / 2.4 / 8.6 | 2878 | 155.6 | 40.6 | diff at 53 (content byte 49) |
| ista-D1 | 909 / 360 / 371 / 1428 | 7.2 / 3.1 / 3.2 / 10.0 | 3068 | 130.6 | 45.6 | |
| ista-D2 | 909 / 360 / 371 / 1428 | 7.2 / 3.1 / 3.2 / 10.0 | 3068 | 130.6 | 45.6 | **match** |
| q4xl-A1 | 467 / 234 / 337 / 1502 | 6.0 / 2.9 / 3.7 / 13.4 | 2540 | 97.7 | 48.5 | |
| q4xl-A2 | 221 / 232 / 529 / 1635 | 3.3 / 2.6 / 5.5 / 15.0 | 2617 | 99.1 | 48.7 | diff at 53 (content byte 0) |
| q4xl-D1 | 353 / 196 / 253 / 1878 | 5.4 / 2.9 / 3.4 / 20.0 | 2680 | 84.5 | 53.9 | |
| q4xl-D2 | 353 / 196 / 253 / 1878 | 5.4 / 2.9 / 3.4 / 20.0 | 2680 | 84.5 | 53.9 | **match** |
| llama-A1 | 918 / 297 / 441 / 1564 | 13.7 / 4.5 / 6.8 / 21.7 | 3220 | 69.0 | 68.8 | |
| llama-A2 | 918 / 297 / 441 / 1564 | 13.7 / 4.4 / 6.3 / 21.5 | 3220 | 70.2 | 67.8 | **match** (wall differs by 0.1 to 0.5 s) |
| llama-D1 | 363 / 146 / 878 / 1655 | 6.2 / 2.6 / 12.1 / 22.5 | 3042 | 70.1 | 65.3 | |
| llama-D2 | 363 / 146 / 878 / 1655 | 6.2 / 2.6 / 12.1 / 22.5 | 3042 | 70.1 | 65.3 | **match** |

Method notes: the comparison covers the raw `content`, the raw `reasoning`, and the `usage`
completion count of the full response, saved per problem under
`~/.cache/choose-a-local-llm/runs/research2/smoke/out/<config>-<arm><run>/raw/`. The run-local
tool copy is `.../smoke/tools/evalplus-smoke-raw.py` (the repo's smoke tool is unchanged).
Pass/fail came from `evalplus.evaluate` on the sanitized solutions: all 20 runs passed all four
problems on base and plus, so pass/fail matched everywhere and cannot tell the arms apart.
Smoke wall includes the evaluator (a few seconds). Strata D wall matching to 0.1 s on all four
problems is real (distinct response ids and timestamps). Basalt prints no "reproducible"
confirmation beyond its start line. The Basalt end-of-run log shows host RAM down to 969 MiB
free at server stop (a Basalt shutdown effect, no guard stop).
