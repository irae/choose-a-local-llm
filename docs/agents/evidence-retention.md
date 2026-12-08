# Evidence retention and cleanup

Evidence directories hold only small, auditable proof behind published
and candidate measurements: **kilobytes to low megabytes per run, never
tens of gigabytes**. Store persistent run evidence under
`~/.local/share/choose-a-local-llm/evidence/<run-slug>/` via
`tools/archive-evidence.sh`.

## What to keep (canonical allow-list)

Keep only the files needed to reproduce, audit, or defend a number:

- **Simulator(mendel) scored rows (published or candidate):**
  - `*-session.jsonl.gz` — authoritative agent transcript (`count-tool-calls.mjs` and rubric audits). If a run aborted before exporting `*-session.jsonl`, keep the fallback `pi-config/*/sessions/*.jsonl.gz` (or `session-*/`, `.pi-agent-*/`) transcript instead.
  - `*-meta.json` and `*-worker.json` — run identity, branch, base commit, nudges, timestamps, and end reason.
  - `*-runner.log.gz`, `*-loop.txt`, `*-TASKS.md`, `*-plan-before.json`, `*-plan-after.json`, and `*-uncommitted.patch` (when a run left uncommitted edits).
  - Compact memory trace (`*-mem.log.gz` or `memory.csv.gz`).
- **EvalPlus scored rows:**
  - `finish.jsonl.gz` — per-problem completion tokens, reasoning tokens, finish reason, and `wall_s`.
  - `evaluate.log`, `codegen.log.gz`, `humaneval/*.jsonl.gz` (sanitized and raw samples), and `humaneval/*_eval_results.json.gz` (for `thinking-budget.py` audits).
- **Depth sweeps and placement curves:**
  - Aggregated tables (`depth-sweep.tsv`, `cache-curve.tsv`, validation JSON).
  - Exact serving `config.json`, `launch-plan.json`, prefill-gate receipts, and `memory.csv.gz`.
  - Record corpus SHA-256 and generator revision; do not archive multi-MB generated `corpus-*.txt` files after close.
- **KV calibration / bias files:** small files required to re-serve a published configuration.

## What to drop on run close (or never place in evidence)

- **Raw streaming event dumps (`*-events.jsonl`, 25–45 MB each):** exclude from normal archives. Keep temporarily only when investigating a confirmed parser or streaming bug (pass `--include-events` to `archive-evidence.sh`), and delete once the finding is recorded.
- **Rendered session HTML (`*-session.html`):** regenerable from `*-session.jsonl`; do not archive.
- **High-frequency raw guard streams (`pressure.jsonl`, 20+ MB per server):** keep `memory.csv.gz` and `stop-reason.txt` instead.
- **Model weights (`.gguf`, `.safetensors`, `.bin`):** belong only in the machine's default Hugging Face or llama.cpp cache (`~/.cache/huggingface`, `~/.cache/llama.cpp`).
- **Model storage volume is models-only (zero run/bench/Mendel I/O):** when the owner symlinks `~/.cache/huggingface` or `~/.cache/llama.cpp` onto a dedicated model SSD, keep ONLY model weight caches on that volume. Never place `bench*`, `run*`, `mendel*`, `strata-*`, derived packs/trunks, runtime binaries, staging files, logs, evidence, or worktrees there — direct-I/O model/n-gram reads must not share the drive with run I/O.
- **Derived engine artifacts (`trunk40.gguf`, `pack/`, uniform profiles):** rebuildable from cached weights. They belong in the client's own default location (Strata: `~/.local/share/strata/`), never in evidence directories, never in `~/.cache/choose-a-local-llm/`, and never on the model storage volume. Keep at most one active Strata trunk at a time: evict any other trunk during runbook preflight before creating a new one.
- **Tooling clutter:** Python virtualenvs (`*-venv`), `node_modules`, cloned repo copies (`site-verification/`), downloaded `.tar.gz` tarballs once extracted, and `.incomplete` downloads.

## Runs that go astray or are superseded

When a run fails, stalls, goes invalid, is dropped at a scout gate, or
is superseded by a clean retry:

1. **Preserve during active debugging only** if a resume or post-mortem is still in progress.
2. **Once superseded or closed as invalid:** keep at most a tiny post-mortem receipt (`<= 1 MB` total: `stop-reason.txt`, `*-meta.json`, `*-runner.log.gz`, and the tail of the server log or the `state.md` entry).
3. **Delete all other artifacts from the astray attempt immediately** (raw `*-events.jsonl`, `*-session.html`, `pressure.jsonl`, duplicate corpora, temporary package-manager/worktree dirs, and unused derived trunks). Do not leave failed attempts accumulating across runs.

## Compression

`tools/archive-evidence.sh` compresses archived text, log, JSON, JSONL,
CSV, TSV, and patch files at or above `16 KiB` with `gzip -6`, and refuses
single files over `50 MiB`. Across real benchmark evidence in this
project, gzip shrinks JSONL by ~93%, CSV by ~89%, logs by ~85%, and
total text evidence by ~90% (over 10× smaller), while staying directly
readable with `zcat`, `zgrep`, `gzip -dc`, and Python `gzip.open`.

Compression rules:

- **Archive and compress only closed, already-scored runs.** Never run
  `--compress` on an active run or on an engine/runtime/pack directory
  (`--compress` prunes `pack/`, `engine/`, `control/`, `runtime/`,
  `derived*`, `.git/`, `node_modules/`, and `*-venv/`).
- **Tool compatibility:** `benchmarks/loop-check.py` and
  `benchmarks/thinking-budget.py` read `.gz` files transparently.
  External Mendel scoring tools (`count-tool-calls.mjs`, `score.mjs`)
  read plain UTF-8 `*-session.jsonl`, `*-meta.json`, and `*-worker.json`:
  run them before compressing, or decompress a temporary copy
  (`gzip -dc run-session.jsonl.gz > /tmp/run-session.jsonl`) when
  re-auditing an archived run.

## Verification

Run `tools/preflight.sh --disk-only` before and after cleanup. Its
`evidence-bloat` check warns whenever any file over `500M` or any single
run directory over `500M` (`PREFLIGHT_EVIDENCE_DIR_MAX_MB`) sits inside
an evidence root. Pass machine-local extra evidence roots via
`PREFLIGHT_EXTRA_EVIDENCE_DIRS` (colon-separated).
