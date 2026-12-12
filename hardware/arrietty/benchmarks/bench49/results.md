# Run 49 results: Qwen4 Mendel blind variance

Blind v1.2, sandbox. Scores are added by the coordinator after top-tier
scoring, one independent scorer per attempt. Every row below is a run
attempt. Score is `pending` until the coordinator adds it.

Run 49 is closed on 2026-12-12 (about 02:40 -03). Phase 1 and phase 2
ran as the owner ordered. Valid attempts per config and effort are
counted by the coordinator's ledger, which the owner set.

| Config id | Effort | Attempt | Status | Wall | Tool calls (failed) | Compactions | Peak context | Branch @ SHA | Score |
|---|---|---|---|---|---|---|---|---|---|
| qwen4-basalt-nvfp4-df2-s6-high | high | a1 | complete | 23 min 39 s | 236 (5) | 0 | 174,459 | qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run49-a1 @ 9dd355b7 | 94.5 (coordinator) |
| qwen4-basalt-nvfp4-df2-s6-high | high | a2 | complete | 23 min 11 s | 187 (9) | 0 | 147,201 | qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run49-a2 @ 8de0ab69 | pending |
| qwen4-basalt-nvfp4-df2-s6-xhigh | xhigh | a1 | complete (4 tooling nudges, RAM stream errors) | 23 min 39 s | 191 (8) | 0 | 190,823 | qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-run49-xhigh-a1 @ 48322290 | pending |
| qwen4-basalt-nvfp4-df2-s6-xhigh | xhigh | a2 | complete | 16 min 41 s | 194 (8) | 0 | 123,288 | qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-run49-xhigh-a2 @ 4bf3b10a | pending |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | xhigh | a1 | complete | 34 min 10 s | 181 (7) | 0 | 217,821 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-xhigh-blind-v1.2-issue-13-run49-a1 @ 1ac46b96 | pending |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | xhigh | a2 | complete | 28 min 16 s | 179 (7) | 0 | 157,400 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-xhigh-blind-v1.2-issue-13-run49-a2 @ 8a250748 | pending |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | high | a1 | complete | 26 min 50 s | 220 (11) | 0 | 183,028 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-high-blind-v1.2-issue-13-run49-high-a1 @ 507721ed | pending |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | high | a2 | complete | 30 min 23 s | 209 (8) | 0 | 177,511 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-high-blind-v1.2-issue-13-run49-high-a2 @ c830118c | pending |
| qwen4-ud-q4xl-strata-int8-mtp5 | xhigh | a1 | complete | 26 min 39 s | 239 (8) | 0 | 141,309 | qwen4-ud-q4xl-strata-int8-mtp5-xhigh-blind-v1.2-issue-13-run49-a1 @ 9f03161f | pending |
| qwen4-ud-q4xl-strata-int8-mtp5 | xhigh | a2 (try2) | complete | 26 min 39 s | 210 (12) | 0 | 163,399 | qwen4-35b-a3b-ud-q4xl-strata-mtp5-xhigh-blind-v1.2-issue-13-run49-a2-try2 @ 658f6c42 | pending |
| qwen4-ud-q4xl-strata-int8-mtp5 | high | a1 | complete | 31 min 19 s | 229 (16) | 0 | 149,420 | qwen4-ud-q4xl-strata-int8-mtp5-high-blind-v1.2-issue-13-run49-high-a1 @ 460ab267 | pending |
| qwen4-ud-q4xl-strata-int8-mtp5 | high | a2 (try2; try1 failed) | complete | 22 min 30 s | 208 (5) | 0 | 139,076 | qwen4-35b-a3b-ud-q4xl-strata-mtp5-high-blind-v1.2-issue-13-run49-high-a2 @ f178c82b | pending |
| qwen4-ud-iq3s-q8-moecache8g | xhigh | a1 | complete | 42 min 57 s | 210 (4) | 0 | 167,249 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-a1 @ 36bbd642 | pending |
| qwen4-ud-iq3s-q8-moecache8g | xhigh | a2-redo | complete | 58 min 57 s | 239 (4) | 0 | 195,152 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-xhigh-a2-redo @ e34b6937 | pending |
| qwen4-ud-iq3s-q8-moecache8g | xhigh | a3 | complete | 86 min 36 s | 257 (4) | 1 | 229,635 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-xhigh-a3 @ 2bda18a8 | pending |
| qwen4-ud-iq3s-q8-moecache8g | high | a1 | complete | 50 min 19 s | 237 (13) | 0 | 156,354 | qwen4-35b-a3b-ud-iq3s-q8-high-blind-v1.2-issue-13-run49-high-a1 @ 30e16fab | pending |
| qwen4-ud-iq3s-q8-moecache8g | high | a2 | complete (1 model nudge) | 51 min 41 s | 214 (11) | 0 | 172,714 | qwen4-35b-a3b-ud-iq3s-q8-high-blind-v1.2-issue-13-run49-high-a2 @ 0a371ad0 | pending |
| qwen4-ud-iq3s-q8-moecache8g | high | a3 | complete (1 model nudge) | 44 min 36 s | 206 (5) | 0 | 140,929 | qwen4-ud-iq3s-q8-high-blind-v1.2-issue-13-run49-high-a3 @ 40f1c589 | pending |

## Not counted

| Config id | Effort | Attempt | Status | Reason | Evidence |
|---|---|---|---|---|---|
| qwen4-ud-iq3s-q8-moecache8g | xhigh | a2 | void | pi config generated after the owner file changed; pi ran with thinking off | `llama-iq3s-xhigh-a2/` (branch `fc1add23`) |
| qwen4-ud-q4xl-strata-int8-mtp5 | high | a2 try1 | failed | Strata server killed by systemd-oomd at 01:33 -03 (prompt read, 66k tokens); sandbox run had no finished Pi session | `q4xl-mtp5-high-a2/try1/` |
| qwen4-ud-iq3s-q8-moecache8g | xhigh | a2 (first worker start) | failed before Pi | branch suffix copy error; no sandbox work; its log was overwritten by the retry | none kept |
| qwen4-ud-q4xl-strata-int8-mtp5 | xhigh | a2 (first try) | failed before Pi | owner pi config lacked the strata provider; no sandbox work | `q4xl-mtp5-xhigh-a2/try1/` |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | xhigh | a2 (first worker start) | failed before Pi | branch suffix copy error; no sandbox work | `ista-df2-xhigh-a2/try1/` |

Host incidents in counted attempts: basalt xhigh a1 saw RAM stream errors
from a host test run at 18:25 -03 (Basalt guard killed the engine; it
restarted and the attempt finished). Recorded in its row and in `state.md`.
