# Run 50 results: EvalPlus retry on four Qwen4 configs

Fast mode (temperature 0, 8192 reasoning budget, 16384 output cap).

| Config id | Effort | Base/plus | Forced | Empty | Wall | Engine | Notes |
|---|---|---|---|---|---|---|---|
| qwen4-35b-a3b-basalt-nvfp4-df2 | xhigh | 0.939/0.878 | 3 | 0 | 11.8 min codegen (sum of wall_s) | Basalt 0.7.2 | Earlier xhigh 0.957/0.890. Forced count by thinking-budget.py with budget message. Evidence: output/basalt-xhigh/ |
| qwen4-35b-a3b-basalt-nvfp4-df2 | high | 0.951/0.890 | 1 | 0 | 10.3 min (03:14:28 to 03:24:49) | Basalt 0.7.2 | Earlier high 0.957/0.896. Forced count by thinking-budget.py with budget message. Evidence: output/basalt-high/ |
| qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2 | xhigh | 0.963/0.896 | 3 | 0 | 19.9 min codegen (sum of wall_s) | Strata 0.1.77 | Earlier xhigh 0.951/0.890. Forced count by thinking-budget.py with budget message. Evidence: output/ista-df2-xhigh/ |
| qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2 | high | 0.957/0.915 | 2 | 0 | 16.4 min codegen (sum of wall_s) | Strata 0.1.77 | Earlier high 0.963/0.902. Forced count by thinking-budget.py with budget message. Evidence: output/ista-df2-high/ |
| qwen4-35b-a3b-ud-q4xl-strata-mtp5 | xhigh | 0.982/0.921 | 1 | 0 | 24.9 min codegen (sum of wall_s) | Strata 0.1.77 | Earlier xhigh 0.970/0.909. Forced count by thinking-budget.py with budget message. Evidence: output/q4xl-mtp5-xhigh/ |
| qwen4-35b-a3b-ud-q4xl-strata-mtp5 | high | 0.963/0.902 | 3 | 0 | 26.2 min codegen (sum of wall_s) | Strata 0.1.77 | Earlier high 0.982/0.921. Forced count by thinking-budget.py with budget message. Evidence: output/q4xl-mtp5-high/ |
| qwen4-ud-iq3s-q8-moecache8g (llama) | xhigh | 0.957/0.896 | 0 | 0 | 39.2 min codegen (sum of wall_s) | llama-server build 13007 | No earlier xhigh score. Forced count by thinking-budget.py with budget message. Swap deviation, see state.md. Evidence: output/llama-iq3s-xhigh/ |
| qwen4-ud-iq3s-q8-moecache8g (llama) | high | 0.970/0.909 | 0 | 0 | 37.4 min codegen (sum of wall_s) | llama-server build 13007 | Earlier high 0.970/0.909 (same). One completion hit the 16384 output cap (HumanEval/123), not the budget, not empty. Evidence: output/llama-iq3s-high/ |

## Round 2: deterministic configs

Round 2 replaces the round 1 EvalPlus readings of the ISTA and q4xl configs on the site. Llama.cpp keeps the round 1 command. Basalt is out of this round. Rows are filled as each block closes.

| Config id | Effort | Base/plus | Forced | Empty | Wall | Engine | Notes |
|---|---|---|---|---|---|---|---|
| qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2 | xhigh | 0.951/0.890 | 4 | 0 | 23.7 min codegen (sum of wall_s) | Strata 0.1.77 | Round 2, first of the ISTA xhigh pair. Earlier xhigh 0.951/0.890. Forced ids 32, 76, 103, 145. Evidence: output/r2-ista-df2-xhigh/ |
| qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2 | xhigh (repeat, -b) | 0.951/0.890 | 4 | 0 | 23.7 min codegen (sum of wall_s) | Strata 0.1.77 | Round 2, second of the ISTA xhigh pair. Pair with r2-ista-df2-xhigh: raw samples identical (164 lines, 385712 bytes); base/plus identical; forced/empty identical. Evidence: output/r2-ista-df2-xhigh-b/ (pair-compare.txt). |
| qwen4-35b-a3b-gsq-iq3xxs-strata-int8-df2 | high | 0.945/0.884 | 2 | 0 | 20.9 min codegen (sum of wall_s) | Strata 0.1.77 | Round 2, once. Earlier high 0.963/0.902. Forced ids 36, 81. Evidence: output/r2-ista-df2-high/ |
| qwen4-ud-q4xl-strata-mtp5 | xhigh (resumed) | 0.945/0.896 | 1 | 0 | 32.5 min codegen (sum of wall_s, both server runs) | Strata 0.1.77 | Round 2, single reading, recovered 100% after a guard stop at HumanEval/160 (competing processes). HumanEval/0 to /159 from the first server; HumanEval/160 (the one in flight) and /161 to /163 from a restarted server. Not part of the repeat proof. Forced id 145. Earlier xhigh 0.970/0.909. Evidence: output/r2-q4xl-mtp5-xhigh/ |
| qwen4-ud-q4xl-strata-mtp5 | high (resumed) | 0.957/0.902 | 2 | 0 | 31.1 min codegen (sum of wall_s, both server runs) | Strata 0.1.77 | Round 2, single reading, resumed from HumanEval/18 after a manual stop at 17:33 (no fault). HumanEval/0 to /17 from the first server; HumanEval/18 to /163 from a server started 19:08. Not part of the repeat proof. Forced ids 84, 127. Earlier high 0.982/0.921. Evidence: output/r2-q4xl-mtp5-high/ |
| qwen4-35b-a3b-basalt-nvfp4-df2 | xhigh | 0.963/0.902 | 2 | 0 | 12.3 min codegen (sum of wall_s) | Basalt 0.7.2 | Round 3, first of the third run. Earlier xhigh 0.957/0.890. Forced ids 32, 118. Evidence: output/r3-basalt-xhigh/ |
| qwen4-35b-a3b-basalt-nvfp4-df2 | high | 0.951/0.890 | 2 | 0 | 10.9 min codegen (sum of wall_s) | Basalt 0.7.2 | Round 3, third run at high. Earlier high 0.957/0.896. Forced ids 145, 163. Evidence: output/r3-basalt-high/ |
