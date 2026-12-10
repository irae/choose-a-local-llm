# Run 47 state

## Coordinator notes (2026-12-10)

- **Approval:** the owner approved this run after the sandbox was ready
  (pi and zstd in the image).
- **Scope:** Basalt Mendel blind at `xhigh`, then at `high`. The task runs
  in the sandbox, and only Basalt runs on this host.
- **Sandbox state:** the coordinator reset the sandbox before launch
  (2026-12-10 ~09:55 -03). Afterwards the home directory held only
  dotfiles. The sandbox has Pi 1.9.0 and zstd 1.5.7, and no global git
  identity.
- **First attempt:** do not reset the sandbox or delete anything from it.
  The coordinator verifies the evidence, resets, and then clears the
  runner to reset on its own.

## Runner record

(empty)
