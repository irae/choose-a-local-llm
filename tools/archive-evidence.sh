#!/bin/bash
#
# archive-evidence.sh — copy and gzip-compress a benchmark run's canonical
# audit evidence into ~/.local/share/choose-a-local-llm/evidence/<run-slug>/.
#
# Why this exists: published numbers need compact, auditable proof (KB to low
# MB per run), without leaking tens of GB of raw streaming dumps, HTML copies,
# virtualenvs, weights, or derived trunks into persistent evidence storage.
# See docs/agents/evidence-retention.md for the keep/drop rules.
#
# What it changes:
#   - Copies allow-listed evidence files from <source-dir> into
#     $XDG_DATA_HOME/choose-a-local-llm/evidence/<run-slug>/ (default
#     ~/.local/share/choose-a-local-llm/evidence/<run-slug>/).
#   - Compresses copied text/log/JSONL/CSV/TSV files >= ARCHIVE_GZIP_MIN_KB
#     using gzip -6 (unless --no-gzip is passed).
#   - Skips *-events.jsonl (unless --include-events), *-session.html,
#     pressure.jsonl, corpus-*.txt, and any file over ARCHIVE_MAX_FILE_MB.
#   - With --compress <dir>, gzips existing uncompressed text evidence files
#     in place under <dir> (never modifies .gz files or files < min size).
#
# Usage:
#   archive-evidence.sh [--include-events] [--no-gzip] <source-dir> [run-slug]
#   archive-evidence.sh --compress <dir>
#   archive-evidence.sh --list
#
# Environment variables:
#   XDG_DATA_HOME        base data dir (default ~/.local/share)
#   ARCHIVE_GZIP_MIN_KB  minimum file size in KiB to gzip (default 16)
#   ARCHIVE_MAX_FILE_MB  maximum single file size in MiB allowed (default 50)

set -u

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
EVIDENCE_DIR="$DATA_HOME/choose-a-local-llm/evidence"
GZIP_MIN_KB="${ARCHIVE_GZIP_MIN_KB:-16}"
MAX_FILE_MB="${ARCHIVE_MAX_FILE_MB:-50}"
MAX_FILE_BYTES=$(( MAX_FILE_MB * 1024 * 1024 ))
GZIP_MIN_BYTES=$(( GZIP_MIN_KB * 1024 ))
INCLUDE_EVENTS=0
USE_GZIP=1


show_list() {
    if [ ! -d "$EVIDENCE_DIR" ]; then
        echo "Nothing archived yet. Would use: $EVIDENCE_DIR"
        return 0
    fi

    echo "Archived runs in $EVIDENCE_DIR"
    for dir in "$EVIDENCE_DIR"/*/; do
        [ -d "$dir" ] || continue
        local count size
        count=$(find "$dir" -type f | wc -l | tr -d ' ')
        size=$(du -sh "$dir" | cut -f1)
        printf "  %-52s %4s files  %6s\n" "$(basename "$dir")" "$count" "$size"
    done
}


should_skip_file() {
    local file="$1"
    local base size
    base=$(basename "$file")

    case "$base" in
        *-session.html|pressure.jsonl|corpus-*.txt|*.gguf|*.safetensors|*.tar.gz|*.partial|*.incomplete)
            echo "skip (excluded): $base"
            return 0
            ;;
        *-events.jsonl)
            if [ "$INCLUDE_EVENTS" -eq 0 ]; then
                echo "skip (events; pass --include-events if needed): $base"
                return 0
            fi
            ;;
    esac

    size=$(stat -Lc '%s' "$file" 2>/dev/null || echo 0)
    if [ "$size" -gt "$MAX_FILE_BYTES" ]; then
        echo "skip (over ${MAX_FILE_MB}M cap: ${size} bytes): $base"
        return 0
    fi

    return 1
}


maybe_gzip() {
    local file="$1"
    [ "$USE_GZIP" -eq 1 ] || return 0
    local size
    size=$(stat -Lc '%s' "$file" 2>/dev/null || echo 0)
    [ "$size" -ge "$GZIP_MIN_BYTES" ] || return 0

    case "$file" in
        *.jsonl|*.json|*.log|*.txt|*.csv|*.tsv|*.sse|*.patch)
            gzip -6 -f "$file"
            ;;
    esac
}


archive_one() {
    local src="$1"
    local dst_dir="$2"
    [ -f "$src" ] || return 1
    if should_skip_file "$src"; then
        return 1
    fi
    mkdir -p "$dst_dir"
    local dst="$dst_dir/$(basename "$src")"
    cp -p "$src" "$dst"
    maybe_gzip "$dst"
    return 0
}


copy_evidence() {
    local source="$1"
    local slug="$2"
    local target="$EVIDENCE_DIR/$slug"

    if [ ! -d "$source" ]; then
        echo "No such directory: $source"
        exit 1
    fi

    mkdir -p "$target"

    local copied=0
    local file
    for pattern in '*-session.jsonl' '*-events.jsonl' '*-meta.json' \
                   '*-worker.json' '*-runner.log' '*-loop.txt' '*-TASKS.md' \
                   '*-plan-*.json' '*-evidence.json' 'finish.jsonl' \
                   'evaluate.log' 'codegen.log' 'depth-sweep.tsv' \
                   'cache-curve.tsv' '*-validation.json' 'stop-reason.txt' \
                   'memory.csv' 'prefill-gate-*.json' 'config.json' \
                   'launch-plan.json' 'out-*.txt' 'server-*.log' '*.log'; do
        for file in "$source"/$pattern; do
            [ -f "$file" ] || continue
            if archive_one "$file" "$target"; then
                copied=$(( copied + 1 ))
            fi
        done
    done

    for subdir in "$source"/session-* "$source"/.pi-agent-*; do
        [ -d "$subdir" ] || continue
        local name
        name=$(basename "$subdir")
        while IFS= read -r file; do
            if archive_one "$file" "$target/$name"; then
                copied=$(( copied + 1 ))
            fi
        done < <(find "$subdir" -name '*.jsonl' -type f)
    done

    if [ "$copied" -eq 0 ]; then
        echo "Found nothing to archive in $source"
        rmdir "$target" 2>/dev/null
        exit 1
    fi

    date -u +"archived %Y-%m-%dT%H:%M:%SZ" > "$target/ARCHIVED"
    echo "from $source" >> "$target/ARCHIVED"

    echo "Archived $copied files to $target ($(du -sh "$target" | cut -f1))"
}


compress_dir() {
    local dir="$1"
    if [ ! -d "$dir" ]; then
        echo "No such directory: $dir"
        exit 1
    fi

    local before after count=0 file size
    before=$(du -sk "$dir" | cut -f1)
    while IFS= read -r file; do
        size=$(stat -Lc '%s' "$file" 2>/dev/null || echo 0)
        [ "$size" -ge "$GZIP_MIN_BYTES" ] || continue
        gzip -6 -f "$file"
        count=$(( count + 1 ))
    done < <(find "$dir" -type f \( \
        -name '*.jsonl' -o -name '*.json' -o -name '*.log' \
        -o -name '*.txt' -o -name '*.csv' -o -name '*.tsv' \
        -o -name '*.sse' -o -name '*.patch' -o -name '*.html' \
    \))
    after=$(du -sk "$dir" | cut -f1)
    echo "Compressed $count files under $dir (${before} KiB -> ${after} KiB)"
}


while [ $# -gt 0 ]; do
    case "$1" in
        --include-events)
            INCLUDE_EVENTS=1
            shift
            ;;
        --no-gzip)
            USE_GZIP=0
            shift
            ;;
        --list)
            show_list
            exit 0
            ;;
        --compress)
            [ -n "${2:-}" ] || { echo "usage: $0 --compress <dir>"; exit 1; }
            compress_dir "$2"
            exit 0
            ;;
        -h|--help)
            sed -n '2,31p' "$0"
            exit 0
            ;;
        *)
            break
            ;;
    esac
done

if [ $# -lt 1 ]; then
    echo "usage: $0 [--include-events] [--no-gzip] <source-dir> [run-slug]"
    echo "       $0 --compress <dir>"
    echo "       $0 --list"
    echo "store: $EVIDENCE_DIR"
    exit 1
fi

SOURCE="$1"
SLUG="${2:-$(date -u +%Y%m%d)-$(basename "$(dirname "$SOURCE")")}"
copy_evidence "$SOURCE" "$SLUG"
