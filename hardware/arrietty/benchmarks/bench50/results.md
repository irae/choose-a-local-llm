# Run 50 results: EvalPlus retry on four Qwen4 configs

Fast mode (temperature 0, 8192 reasoning budget, 16384 output cap).

| Config id | Effort | Base/plus | Forced | Empty | Wall | Engine | Notes |
|---|---|---|---|---|---|---|---|
| qwen4-35b-a3b-basalt-nvfp4-df2 | xhigh | 0.939/0.878 | 3 | 0 | 11.8 min codegen (sum of wall_s) | Basalt 0.7.2 | Earlier xhigh 0.957/0.890. Forced count by thinking-budget.py with budget message. Evidence: output/basalt-xhigh/ |
| qwen4-35b-a3b-basalt-nvfp4-df2 | high | 0.951/0.890 | 1 | 0 | 10.3 min (03:14:28 to 03:24:49) | Basalt 0.7.2 | Earlier high 0.957/0.896. Forced count by thinking-budget.py with budget message. Evidence: output/basalt-high/ |
