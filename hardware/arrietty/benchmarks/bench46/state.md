# Run 46 state

## Coordinator notes (2026-12-10)

- **Approval:** the owner approved this run on 2026-12-10. The owner's
  Dec 10 condition was that ISTA beat every Qwen4 row on quality alone.
  Basalt at `high` (95.35) and ISTA int8 at `xhigh` (95.15) are within
  noise, and the owner ruled it a tie. ISTA gets the speed work for its
  depth, its lower power use, and the host RAM it leaves free for coding
  agents on the same machine.
- **Sandbox:** Mendel runs in the standard sandbox. The sandbox was reset
  and checked clean at the close of the
  `qwen4-basalt-nvfp4-df2-s6` Mendel run (Run 47). The coordinator sends
  the private reset command before the first Mendel block.
- **Engines:** Strata as installed (control 0.2.29, engine 0.1.77 on
  2026-12-10). Host Pi 1.8.0; sandbox Pi is the newest from npm.

## Runner record

(empty)
