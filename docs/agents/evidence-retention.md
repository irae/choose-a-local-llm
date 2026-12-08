# Evidence retention and cleanup

Keep only auditable proof behind published and candidate measurements:
**kilobytes to low megabytes per run**. Keep live files in
[run scratch](./standing-rules.md#run-storage). After scoring, archive
from each attempt's output directory:

```bash
tools/archive-evidence.sh "$ATTEMPT_DIR" "$RUN_SLUG/$ATTEMPT_SLUG"
```

Use distinct attempt slugs so files with the same name do not overwrite
one another. The tool does not walk arbitrary output subdirectories.
Check that the archive contains every required audit file and stays compact
before you delete the scratch directory.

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
- **Client artifacts:** Keep model weights, runtime files, and derived
  packs and trunks in their [client storage locations](./standing-rules.md#run-storage),
  outside the archive.
- **Tooling clutter:** Keep virtualenvs, dependency stores, checkouts, and
  temporary downloads out of evidence. Remove disposable copies at close.

## Runs that go astray or are superseded

When a run fails, stalls, goes invalid, is dropped at a scout gate, or
is superseded by a clean retry:

1. **Preserve during active debugging only** if a resume or post-mortem is still in progress.
2. **Once superseded or closed as invalid,** keep a receipt of at most
   1 MB total. Keep the stop reason, run metadata, and relevant log tails
   or a `state.md` entry. Do not archive the whole attempt.
3. **Immediately delete the rest of the attempt's scratch**, including
   raw streams, duplicate corpora, and temporary dependency stores.
   Remove its disposable checkout after recording the commit. Remove
   unused derived trunks from the client store. Keep shared model weights.

## Compression

`tools/archive-evidence.sh` compresses archived text, log, JSON, JSONL,
CSV, TSV, and patch files at or above `16 KiB` with `gzip -6`, and refuses
single files over `50 MiB`. Across real benchmark evidence in this
project, gzip shrinks JSONL by ~93%, CSV by ~89%, logs by ~85%, and
total text evidence by ~90% (over 10× smaller), while staying directly
readable with `zcat`, `zgrep`, `gzip -dc`, and Python `gzip.open`.

Compression rules:

- **Archive and compress only closed, already-scored attempts.** Run
  `--compress` on an evidence directory only. It compresses files in
  place. It skips engine and tooling directories; it does not remove them.
- **Tool compatibility:** `benchmarks/loop-check.py` and
  `benchmarks/thinking-budget.py` read `.gz` files transparently.
  External Mendel scoring tools (`count-tool-calls.mjs`, `score.mjs`)
  read plain UTF-8 `*-session.jsonl`, `*-meta.json`, and `*-worker.json`:
  run them before compressing. To re-audit, use `gzip -dc` to decompress
  copies into run scratch and remove those copies when done.

## Verification

Run `tools/preflight.sh --disk-only` before and after cleanup. Its
`evidence-bloat` check warns whenever any file over `500M` or any single
run directory over `500M` (`PREFLIGHT_EVIDENCE_DIR_MAX_MB`) sits inside
an evidence root. Pass machine-local extra evidence roots via
`PREFLIGHT_EXTRA_EVIDENCE_DIRS` (colon-separated).
