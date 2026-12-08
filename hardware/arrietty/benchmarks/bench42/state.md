# Run 42 state

Owner planned Run 42 on 2026-12-08 as the `int8` KV version of ISTA
`IQ3_XXS` using Run 41's selected 3.430 GiB actual GPU expert cache
(`--expert-cache 2725`, 3,115 slots). Run `high` first, then `xhigh`
(owner may drop `xhigh` based on timing and Run 41 results). Queued
behind Run 41.

## Coordinator handoff — 2026-12-08

Run 41 closed at `c7ba7a63`. The RTX was idle (0%, 15,909 MiB free),
and port 8888 was closed. The coordinator verified the Run 41 archive,
removed the legacy trunks and scratch, and kept the pinned GGUFs in the
configured Hugging Face cache. Run 39 stays paused at `ac4a77a4`.

`$RUN_DIR/tools/` contains the verified v6 guard and Run 41 corpus
builder. `$RUN_DIR/output/int8-depth-sweep-v1/` contains the 260096-token
target speed corpus and checksum. Disk preflight passed after cleanup:
83 GiB free on home and 60 GiB on `/mnt/models`. No Run 42 jobs have
started. Stage the pinned Strata release through its own defaults on
start; do not recreate the legacy runtime layout.
