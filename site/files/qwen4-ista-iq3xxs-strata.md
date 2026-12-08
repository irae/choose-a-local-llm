---
editLink: false
generated: true
---

# Qwen4-35B-A3B IQ3_XXS (ISTA-DASLab, Strata)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `IQ3_XXS` |
| Publisher | ISTA-DASLab |
| Server | `strata` |
| Hugging Face Repo | [ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) |
| File | `Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf` |
| Pinned Revision | `57c1c9fe6aeb68330d48cbe970f17e514896ba88` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

Partial study on RTX 5060 Ti 16 GB (not yet ranked). Both xhigh coding smokes passed, the Pi window is 380,928 tokens, and full xhigh EvalPlus scored `0.976` base (`160/164`) and `0.915` plus (`150/164`) with `0` empty and `3` forced (`2,174.4 s` active / `37m 51s` wall). Mendel and `high` rows remain pending. Reproducible weights at the pinned revision pair shard 1 (`15,537,914,144` bytes, SHA-256 `6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033`) with the BF16 auxiliary shard `ngram/Qwen4-35B-A3B-ngram-BF16.gguf` (`40,960,917,696` bytes, SHA-256 `7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49`). Using Strata v0.2.29 and engine 0.1.77 with FP16 KV, `3.430 GiB` actual GPU expert cache across 3,115 slots, a full `11.28 GiB` pinned RAM arena, and `p2048`, it passed 16/16 thinking-off exact recall through 382,959 recall input tokens. At allocation 385,024 and 382,965 `xhigh` speed input tokens, it reached `1,696.7` prefill and `85.8` decode tok/s with `407 MiB` minimum free VRAM. The next 393,216 allocation was not run because the KV slope projected `269 MiB` free VRAM, below the `300 MiB` floor. That stop is a headroom limit, not an OOM, recall failure, or model-window limit. See [Qwen4 Experts Placement](/studies/qwen4-experts-placement) for all 16 depth readings, cache sizing, and fixed controls.

## Serve presets

No served command recorded for this file.

## HumanEval+ runs

No EvalPlus run yet.

## Mendel runs

No Mendel run yet.
