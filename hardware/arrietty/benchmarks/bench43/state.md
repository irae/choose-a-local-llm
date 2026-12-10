# Run 43 state

## Coordinator notes (2026-12-09)

- Planned by the owner with the coordinator. Starts after Run 39 closes.
- Owner decisions: Basalt defaults plus two widths each side (6–10)
  for MTP and DFlash2; no DMTP; pack download only while no timed work
  runs; context ceiling for the fastest configuration; expert cache as
  shipped. NVFP4 pack only (MXFP8 does not fit RAM for a speed run).

## Runner record

Runner: run43 thread (T3 heartbeat 3ab05c36). Worktree
`run43-ae42b4cbe3dbdfe8` on branch `run43`, checked out by T3. Scratch:
`$RUN_DIR` = `~/.cache/choose-a-local-llm/runs/run43` (logs, requests,
cells, tools). Nothing under `/tmp`; the pack lives in the HF cache on
`/mnt/models`.

### Run 39 close check (block basalt-setup, step 1)

Run 39 close commit `78e4d206` is present. Its three units are failed,
none active. The RTX read 2 MiB used with no compute apps. Port 8888
was free. `preflight.sh --disk-only` passed for the worktree, `$RUN_DIR`,
`~/.local/share` and `/mnt/models` (all below 95%).

### basalt-setup — done (2026-12-09 20:40 -03)

Identity: pack `jesdga/Qwen4-35B-A3B-Basalt` rev `4fb875b2`, file
`Qwen4-35B-A3B-NVFP4.basalt`, 34,384,266,513 bytes, SHA-256
`09bc931b…07c0` verified. Engine Basalt v0.7.2 (archive 83,105,208
bytes, SHA-256 `2fea0afd…aa04` verified), extracted to
`~/.local/share/basalt/releases/0.7.2/basalt-v0.7.2-linux-x64`.
`bin/basalt --version` prints `v0.7.2`.

| check | result |
|---|---|
| venv | `.venv` on Python 3.12.16 (uv managed), `requirements.txt` installed |
| CUDA | `cuda 13.5.0-1`; `ldd bin/basalt` resolves `libcudart.so.13` and `libcublas.so.13` from `/opt/cuda/lib64`. No `LD_LIBRARY_PATH` set |
| clean start | `--max-context 131072 --kv int8 --ple-io direct --expert-cache auto --max-running 1 --port 8888`; `kv 0.1/1.5GiB cuda0 elastic slots=1 ceiling=131072`; `placed cuda0 13.6GiB`, `ram 6.0GiB`, loaded 19.6 GiB in 28.6 s |
| start settings | start header `spec=8` (default), `lookup 3` in `/metrics`; no `--suffix-draft` flag passed |
| warmup | one discarded 16-token request, returned `OK.` |
| requests | six Run 39 bodies copied, model id changed only; SHA-256 in `results/requests-sha256.txt`. Actual input tokens: 4k `4081` and `4112`; 32k `32750` and `32788`; 64k `65527`; 128k `129085` |

Deviation: the first start stopped during the RAM load check ("RAM ran
out loading (891 MiB free)", needs 1024 MiB free plus a 2048 MiB
reserve). MemAvailable was 23.6 GB again within minutes. The retry ran at
once, with guard v6 beside it, and loaded clean. The cause was not
identified; the free-memory drop happened during the load and is not
attributed to a process.

### basalt-scout — done (2026-12-09 21:17 -03)

Identity: Basalt v0.7.2, pack as above, `--max-context 131072`,
`--kv int8`, `--ple-io direct`, `--expert-cache auto`, one slot, port
8888, no vision, no suffix-draft flag. Probes: `speed-4k-realcode`,
`speed-4k-edit`, `speed-32k-realcode`, `speed-32k-edit`; 512 output
tokens, `xhigh`, preserved thinking, `cache_prompt: false`; every timed
request reported `cached 0`. Guard v6 (SHA-256 `e663927b…c19a`) beside
every server. Driver: `$RUN_DIR/tools/scout_driver.py` (runner scratch,
not a repo tool). Raw per-probe rows in `results/scout-cells.tsv`;
per-arm means in `results/scout-summary.tsv`.

Passes: first pass 14 cells (4 `off`, 10 drafter arms), then repeats
`r2` and `r3` for the selected arms (3 `off` cells each pass, the 6
selected drafter arms once each). Every cell ran all four probes. No
invalid cell, no tier-3 expert, no guard stop, no recoverable failure
after the setup start. Min free VRAM 809 MiB.

Selection (geometric mean of the arm's decode speed over the four
probes, against the mean of all `off` cells, all passes):

| arm | cells | 4k real | 4k edit | 32k real | 32k edit | geomean vs off | max tier3 | min free VRAM |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| off | 10 | 101.4 | 102.4 | 100.8 | 99.9 | 1.000 | 0 | 813 MiB |
| mtp-s10 | 3 | 185.8 | 201.8 | 218.0 | 177.4 | 1.929 | 0 | 809 MiB |
| mtp-s6 | 1 | 184.7 | 209.7 | 219.0 | 160.5 | 1.899 | 0 | 809 MiB |
| mtp-s9 | 1 | 194.4 | 194.3 | 201.2 | 176.9 | 1.893 | 0 | 809 MiB |
| mtp-s8 | 3 | 181.6 | 191.5 | 210.3 | 174.5 | 1.869 | 0 | 809 MiB |
| mtp-s7 | 3 | 185.9 | 182.6 | 215.1 | 158.2 | 1.823 | 0 | 809 MiB |
| df2-s6 | 3 | 178.0 | 196.9 | 202.1 | 166.7 | 1.833 | 0 | 813 MiB |
| df2-s8 | 3 | 190.8 | 170.5 | 189.9 | 169.1 | 1.778 | 0 | 813 MiB |
| df2-s10 | 3 | 177.5 | 178.4 | 202.1 | 150.4 | 1.742 | 0 | 813 MiB |
| df2-s9 | 1 | 168.0 | 164.8 | 205.5 | 160.6 | 1.720 | 0 | 813 MiB |
| df2-s7 | 1 | 198.4 | 164.0 | 185.2 | 152.0 | 1.719 | 0 | 813 MiB |

> **Correction (coordinator, 2026-12-10):** the `df2-s7` and `df2-s9` labels in the two rows above are swapped. The raw cells in `results/scout-cells.tsv` carry each server's start-log width: `df2-s7` (start spec 7) is 168.0 / 164.8 / 205.5 / 160.6 (1.719x) and `df2-s9` is 198.4 / 164.0 / 185.2 / 152.0. Use the raw cells.

Repeat set: `off`, `mtp-s10`, `mtp-s7`, `mtp-s8`, `df2-s6`, `df2-s10`,
`df2-s8` (top two per drafter, plus the spec-8 arm of each drafter).

**depth_arms = off mtp-s10 mtp-s8 df2-s6 df2-s8.** The top two MTP
widths inside the repeat set are `mtp-s10` (1.929) and `mtp-s8` (1.869);
the top two DFlash2 widths are `df2-s6` (1.833) and `df2-s8` (1.778).
`mtp-s6`, `mtp-s9`, `df2-s7` and `df2-s9` have one cell each and are
not compared.

Greedy parity (4K real code, temperature 0, 256 tokens, one server per
arm, `results/greedy-parity.json`): `off` vs `mtp-s8` first divergence at
character 47; `off` vs `df2-s8` at character 107. Neither matches
`off`. The API returns text, not token ids, so the comparison is on text
(text plus reasoning content). Basalt documents bitwise-equal greedy
output; this result does not show it. Recorded, not resolved.

Width above 8 (coordinator decision, 2026-12-09 21:30 -03). No window
length is recorded in the logs or the timings: the per-token timing
fields are absent (`timings_per_token` gives no `accept_pos`, `accept_hist`
or `dl`), so the longest window cannot be read. `/metrics` `engine.spec`
is not the active width: it reads 8 for `df2-s6` as well, and `mtp_max`
reads 6 on the DFlash2 arm and 8 on the default (MTP) server. Drafts offered per
window, from the TSV (`draft_n / decode_windows`), do not rise with the
width:

| arm family | widths | drafts per window |
|---|---|--:|
| MTP | 6, 7, 8, 9, 10 | 1.42, 1.34, 1.45, 1.58, 1.52 |
| DFlash2 | 6, 7, 8, 9, 10 | 1.44, 1.32, 1.35, 1.17, 1.31 |

So the width does not set what the drafter proposes, and a window above 8
is not shown either way. Under the coordinator's rule (no window above 8
shown): `mtp-s9`, `mtp-s10`, `df2-s9`, `df2-s10` are recorded as clamped
to 8, not results. Their cells stay in `scout-cells.tsv`, marked here.
`mtp-s10` leaves `depth_arms`; the next distinct MTP width is `mtp-s7`.

**depth_arms (revised) = off mtp-s8 mtp-s7 df2-s6 df2-s8.** The `mtp-s10`
cells that ran in depth pass `d1` (64K and 128K) are kept as recorded
rows and are not results. The driver's arm map (`mtp-s10` to `mtp-s7`) took
effect at the next arm boundary, which is pass `d2`. The `mtp-s7` pass `d1`
cell runs after the depth unit, so that arm gets three passes.

Correction to an earlier status line: the `off` control did not have
lookup windows. `/metrics` reads `lookup 0` on `off`, and its 494 windows
for 496 tokens mean one token per window. The drafter arms run with
lookup 3 (the shipped default).

Deviation (scout): greedy parity not bitwise-equal (above). Also an
unconfirmed effective width above 8 (above). Host CPU has no AVX-512; the
header warns the expert kernels run on AVX-2. This applies to every arm.

### basalt-depth — done (2026-12-09 21:52 -03)

Identity: as the scout (Basalt v0.7.2, NVFP4 pack, `int8` KV, one slot,
`--max-context 131072`, `--expert-cache auto`, no `--reproducible`).
Probes `speed-64k` (65,527 input tokens) and `speed-128k` (129,085).
512 output tokens, `xhigh`, zero reuse. Passes `d1`, `d2`, `d3` plus
`d1b` (the `mtp-s7` first pass, run after the unit). 24 cells, 48
probe rows, all ok. No invalid cell, no tier-3 expert, no guard stop.
Min free VRAM 811 MiB. Raw rows: `results/depth-cells.tsv`.

Arms: `depth_arms` (revised) = off, mtp-s8, mtp-s7, df2-s6, df2-s8.
`mtp-s10` ran in `d1` only (two rows, 64K 150.3 and 128K 169.7 tok/s);
its rows are kept and are not results (clamped to 8 per the width
decision).

| arm | depth | n | mean decode tok/s | min | max | spread | vs off | max tier3 |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| off | 64k | 11 | 95.9 | 95.6 | 96.0 | 0.4% | 1.000 | 0 |
| off | 128k | 11 | 96.1 | 95.6 | 96.3 | 0.7% | 1.000 | 0 |
| mtp-s8 | 64k | 3 | 155.8 | 152.5 | 158.5 | 3.9% | 1.625 | 0 |
| mtp-s8 | 128k | 3 | 160.7 | 135.3 | 174.8 | 24.6% | 1.672 | 0 |
| mtp-s7 | 64k | 3 | 160.5 | 156.8 | 165.8 | 5.6% | 1.673 | 0 |
| mtp-s7 | 128k | 3 | 171.9 | 167.8 | 174.7 | 4.0% | 1.789 | 0 |
| df2-s6 | 64k | 3 | 167.0 | 163.6 | 169.2 | 3.4% | 1.742 | 0 |
| df2-s6 | 128k | 3 | 182.3 | 177.9 | 188.6 | 5.9% | 1.897 | 0 |
| df2-s8 | 64k | 3 | 160.2 | 138.3 | 172.6 | 21.4% | 1.671 | 0 |
| df2-s8 | 128k | 3 | 179.7 | 178.4 | 180.9 | 1.4% | 1.870 | 0 |

Spread is (max − min) over the mean. Windows per token (`decode_windows`
/ `decode_window_tokens`) is 0.996 for `off` (one token per window) and
0.33 to 0.40 for the drafter arms.

**ceiling_config = df2-s6** (mean decode over all six 64K and 128K
repeats: 174.7 tok/s; df2-s8 170.0; mtp-s7 166.2; mtp-s8 158.2).

### greedy parity with `--reproducible` — done (21:55 -03)

Parity only, not timed. 4K real code, temperature 0, top_p 1, top_k 0,
256 output tokens. The body sent is the Run 39 body with those values
changed. The API returns text, so the comparison is on content plus
reasoning text. Raw: `results/greedy-parity-repro.json`. Earlier
plain-run parity: `results/greedy-parity.json`.

| pair | first divergence (char) |
|---|--:|
| off plain, run 1 vs run 2 (back to back) | identical |
| off plain, now vs the earlier scout parity boot | 249 |
| off plain vs off `--reproducible` | 0 |
| off plain vs mtp-s8 plain (earlier run) | 47 |
| off plain vs df2-s8 plain (earlier run) | 107 |
| off `--reproducible` vs mtp-s8 `--reproducible` | 0 |
| off `--reproducible` vs df2-s8 `--reproducible` | 0 |
| off plain vs mtp-s8 `--reproducible` | 33 |
| off plain vs df2-s8 `--reproducible` | 47 |

Findings. (a) Plain `off` matched itself on two back-to-back boots, but
an earlier boot diverged from them at character 249. So plain `off` is
not a stable reference across boots. (b) `--reproducible` changes the
`off` arm's own output from character 0. No speculative arm matches
`off` in either mode. The release note's greedy-identity claim is for a
layer split with `--adapt-every`, and this run is single-card and does
not test it. The config index marks `adapt-every` Flash-Next only, so
the adaptive tier may be inactive here.

#### Follow-up: token-level view of the `--reproducible` pairs (data only, no new cells)

The earlier "char 0" divergence was a comparison artifact. It compared
`content + reasoning_content`, and `content` comes first in that string,
so the first character of the answer decided the result. Compared
separately, `reasoning_content` and `content` diverge at different
points. Token ids are not in the API response, so each field was
re-encoded with the pack's own tokenizer (`tokenizer/` sections of the
`.basalt` file, round trip checked). Re-encoded tokens equal the generated
tokens only if the encoding is canonical, so the indices are indicative.

| pair | field | first differing token index | token x | token y | text x | text y |
|---|---|--:|---|---|---|---|
| off plain 1 vs off plain 2 | both | none | | | | |
| off plain 1 vs off `--reproducible` | reasoning | 2 | 6587 | 369 | "The user wants" | "The user is" |
| off plain 1 vs off `--reproducible` | content | 0 | 36948 | 550 | "Below" | "##" |
| off `--reproducible` vs mtp-s8 `--reproducible` | reasoning | 2 | 369 | 682 | "The user is" | "The user has" |
| off `--reproducible` vs mtp-s8 `--reproducible` | content | 0 | 550 | 36948 | "##" | "Below" |
| off `--reproducible` vs df2-s8 `--reproducible` | reasoning | 2 | 369 | 6587 | "The user is" | "The user wants" |
| off `--reproducible` vs df2-s8 `--reproducible` | content | 0 | 550 | 36948 | "##" | "Below" |
| off plain 1 vs mtp-s8 `--reproducible` | reasoning | 2 | 6587 | 682 | "The user wants" | "The user has" |
| off plain 1 vs mtp-s8 `--reproducible` | content | 7 | 1669 | 421 | "...operations found" | "...operations that" |

Reading: under `--reproducible`, the `off` arm starts its reasoning with
"The user is" and its answer with a Markdown heading. The speculative arms
under the same flag start with "The user has" or "The user wants" and
answer "Below are 25 ...", as plain `off` does. The flag changes the
baseline's first answer tokens, and the three repro runs disagree from the
first reasoning tokens on. The two plain `off` runs match token for token.

Start logs. The `--reproducible` boots differ from the plain boots only in
the header line, which adds the word `reproducible` before `max-running`.
Placement (`placed cuda0 14.1GiB`, `placed ram 5.5GiB`), the KV line, the
expert-cache setting and the kernel warning are identical in the `off` pair.
The `mtp-s8` boots match the same way. No line names an adaptive tier or a
reproducible kernel path. The flag is not visible in the start logs beyond
the header.

Thinking budget (observed on every timed cell). Each request logs
`thinking budget 240 tokens, output cap 512 (answer-room auto)` (the parity
requests carry a 256 cap). When the budget is reached, the log prints
`thinking budget reached (240 tokens), wrapping up`. So the speed numbers
are for replies whose reasoning the server cut at 240 tokens. The arms share
this workload, so the comparison holds, but absolute tok/s describe capped
replies. The budget was set by the server, not by the runbook. Not
examined further.

#### basalt-ceiling — done (2026-12-09 22:58 -03)

Calibration history, kept as records. The first rung at 262144 cut the
prompt with a tokens-per-character ratio from a 200 KB sample. The cut came
out at 242,016 input tokens against a 260,096 target. Its recall was 1/3
strict (two replies wrapped the code in prose; the code was present in all
three). That row is marked superseded. The second attempt scaled the cut
with an exact count, but the scale could only shrink, so it was also
short. Also superseded. The corrected driver sends a one-token request
with the cut text to read the server's exact `prompt_tokens`, then
rescales the cut from the corpus. Rows are in `ceiling/rungs.jsonl`; a row
with `superseded` is not a result.

Rungs, df2-s6, int8 KV, auto expert cache, cold speed probe (128 output
tokens, xhigh, thinking on) and three cold thinking-off recall trials (strict
equality, runbook rule). Target is alloc minus 2048. Prompt is the server's
reported input.

| rung (`--max-context`) | input tokens | decode tok/s | recall | min free VRAM | tier3 | result |
|--:|--:|--:|--:|--:|--:|---|
| 262144 | 259,853 | 123.8 | 3/3 | 789 MiB | 0 | clean |
| 393216 | 389,053 | 101.4 | 3/3 | 787 MiB | 0 | clean |
| 458752 | 457,358 | 92.0 | 3/3 | 787 MiB | 0 | clean |
| 475136 | 474,993 | 97.8 | 2/3 | 789 MiB | 0 | clean (bisect) |
| 483328 | - | - | - | - | - | refused: admission |
| 491520 | - | - | - | - | - | refused: admission |
| 524288 | 522,241 | 86.0 | 1/3 | 787 MiB | 0 | unclean: recall |

Bisect: 458,752 clean, 491,520 refused, 475,136 clean (recall 2/3),
483,328 refused. The bracket is 475,136 clean and 483,328 refused, width
8,192. Rungs above 524,288 were not run (the ladder stops at the first
unclean rung).

**ceiling_alloc = 475,136** (input about 475k tokens). Speed at the ceiling:
97.8 tok/s decode, 6,531 tok/s prefill (cold, df2-s6).

What bounded it: the engine's admission check, not memory. At 483,328 the
speed request had a prompt of about 481k tokens. The engine refused it
(`prompt plus max tokens exceeds the context`) with a thinking-mode reserve of
about 3.5k, which is more than the 2,048 the runbook's target leaves. Min
free VRAM at the ceiling was 789 MiB; min MemAvailable 2.6 GB during the
rung; no tier-3 expert in any rung. The 524,288 rung failed recall (1/3), and
its speed probe was admitted. The engine option `--fit-max-tokens` was not
tested; it could change the admission bound and is not part of this run.

Deviations (ceiling): three calibration misses (superseded rows). A driver
error: the engine's 400 refusal was first treated as a blocker, then fixed
to an unclean rung, and the bisect resumed from the recorded bracket. Strict
recall counts prose-wrapped answers as fails; the code was present in every
reply, and `recall_contains_code` is recorded beside the strict verdict.

### Close

All five runbook blocks ran: basalt-setup, basalt-scout, basalt-depth,
basalt-ceiling, retry-sweep. retry-sweep had no item that needed a human, so it
recorded nothing. The coordinator-requested greedy parity ran between depth
and ceiling. Run 43 is closed here. Raw evidence is in the repo's `results/`
folder (tables, JSON, compact server-log tails). The scratch directory keeps
the per-cell logs for the coordinator's audit. Not checked: the `--reproducible` log line shows
only the flag in the start header; the resolved request was not
recorded, only the body sent (temperature 0, top_p 1, top_k 0, min_p 0,
256 tokens, stream false). Not resolved: whether the speculative arms
are greedy-identical to `off` at all. The timed speed results are not
changed by this, but the drafter arms have no verified output
equivalence to `off`.
