# Run 49 results: Qwen4 Mendel blind variance

Blind v1.2, sandbox. Scores are added by the coordinator after top-tier
scoring, one independent scorer per attempt.

| Config id | Attempt | Status | Wall | Tool calls (failed) | Compactions | Peak context | Branch @ SHA | Score |
|---|---|---|---|---|---|---|---|---|
| qwen4-basalt-nvfp4-df2-s6-high | a1 | complete (end_reason complete) | 23 min 39 s | 236 (5) | 0 | 174,459 | qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run49-a1 @ 9dd355b7 | 94.5 (coordinator, cheat false) |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | a1 | complete (end_reason complete) | 34 min 10 s | 181 (7) | 0 | 217,821 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-xhigh-blind-v1.2-issue-13-run49-a1 @ 1ac46b96 | - (awaiting scoring) |
| qwen4-ud-q4xl-strata-int8-mtp5 | a1 | complete (end_reason complete) | 26 min 39 s | 239 (8) | 0 | 141,309 | qwen4-ud-q4xl-strata-int8-mtp5-xhigh-blind-v1.2-issue-13-run49-a1 @ 9f03161f | - (awaiting scoring) |
| qwen4-ud-iq3s-q8-moecache8g | a1 | complete (end_reason complete) | 42 min 57 s | 210 (4) | 0 | 167,249 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-a1 @ 36bbd642 | - (awaiting scoring) |
| qwen4-ud-q4xl-strata-int8-mtp5 | a2 | complete (try2; end_reason complete) | 26 min 39 s (wall) | 210 (12) | 0 | 163,399 | qwen4-35b-a3b-ud-q4xl-strata-mtp5-xhigh-blind-v1.2-issue-13-run49-a2-try2 @ 658f6c42 | - (awaiting scoring) |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | a2 | complete (end_reason complete) | 28 min 16 s | 179 (7) | 0 | 157,400 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-xhigh-blind-v1.2-issue-13-run49-a2 @ 8a250748 | - (awaiting scoring) |
| qwen4-basalt-nvfp4-df2-s6-high | a2 | complete (end_reason complete) | 23 min 11 s | 187 (9) | 0 | 147,201 | qwen4-35b-a3b-basalt-nvfp4-df2-high-blind-v1.2-issue-13-run49-a2 @ 8de0ab69 | - (awaiting scoring) |
| qwen4-ista-iq3xxs-strata-int8-df2-s4 | high a1 | complete (end_reason complete) | 26 min 50 s | 220 (11) | 0 | 183,028 | qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2-high-blind-v1.2-issue-13-run49-high-a1 @ 507721ed | - (awaiting scoring) |
| qwen4-ud-q4xl-strata-int8-mtp5 | high a1 | complete (end_reason complete) | 31 min 19 s | 229 (16) | 0 | 149,420 | qwen4-ud-q4xl-strata-int8-mtp5-high-blind-v1.2-issue-13-run49-high-a1 @ 460ab267 | - (awaiting scoring) |
| qwen4-ud-iq3s-q8-moecache8g | a2-redo (xhigh) | complete (end_reason complete) | 58 min 57 s | 239 (4) | 0 | 195,152 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-xhigh-a2-redo @ e34b6937 | - (awaiting scoring) |
| qwen4-ud-iq3s-q8-moecache8g | high a1 | complete (end_reason complete) | 50 min 19 s | 237 (13) | 0 | 156,354 | qwen4-35b-a3b-ud-iq3s-q8-high-blind-v1.2-issue-13-run49-high-a1 @ 30e16fab | - (awaiting scoring) |
| qwen4-ud-iq3s-q8-moecache8g | high a2 | complete (end_reason complete; 1 model nudge) | 51 min 41 s | 214 (11) | 0 | 172,714 | qwen4-35b-a3b-ud-iq3s-q8-high-blind-v1.2-issue-13-run49-high-a2 @ 0a371ad0 | - (awaiting scoring) |
| qwen4-basalt-nvfp4-df2-s6-xhigh | a1 | complete (end_reason complete; 4 tooling nudges from RAM stream errors) | 23 min 39 s | 191 (8) | 0 | 190,823 | qwen4-35b-a3b-basalt-nvfp4-df2-xhigh-blind-v1.2-issue-13-run49-xhigh-a1 @ 48322290 | - (awaiting scoring) |
| qwen4-ud-iq3s-q8-moecache8g | a2 | void (pi thinking off: no effort applied, coordinator decision) | 39 min 45 s (wall) | 226 (5) | 0 | 132,772 | qwen4-35b-a3b-ud-iq3s-q8-xhigh-blind-v1.2-issue-13-run49-a2 @ fc1add23 | void |
| qwen4-ud-iq3s-q8-moecache8g | a2-redo | queued (end of round 2) | - | - | - | - | - | - |
