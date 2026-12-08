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
#   - Copies allow-listed evidence files from <source-dir> (including
#     humaneval/*.jsonl, humaneval/*_eval_results.json, *-uncommitted.patch,
#     and session-*/.pi-agent-*/pi-config/ JSONL transcripts) into
#     $XDG_DATA_HOME/choose-a-local-llm/evidence/<run-slug>/ (default
#     ~/.local/share/choose-a-local-llm/evidence/<run-slug>/).
#   - Compresses copied text/log/JSONL/CSV/TSV/patch files >= ARCHIVE_GZIP_MIN_KB
#     using gzip -6 (unless --no-gzip is passed).
#   - Skips *-events.jsonl (unless --include-events), *-session.html,
#     pressure.jsonl, corpus-*.txt, and any file over ARCHIVE_MAX_FILE_MB.
#   - With --compress <dir>, gzips existing uncompressed text evidence files
#     in place under <dir> for closed, already-scored runs only. Prunes
#     pack/, engine/, control/, runtime/, derived*/, .git/, node_modules/,
#     and *-venv/ directories; skips HTML and files < min size.
#
# Usage:
#   archive-evidence.sh [--include-events] [--no-gzip] <source-dir> [run-slug]
#   archive-evidence.sh --compress <dir> [dir ...]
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


file_size() {
    local f="$1"
    stat -Lc '%s' "$f" 2>/dev/null \
        || stat -Lf '%z' "$f" 2>/dev/null \
        || wc -c < "$f" | tr -d ' '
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

    size=$(file_size "$file")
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
    size=$(file_size "$file")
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
    local seen=$'\n'
    local file
    for pattern in '*-session.jsonl' '*-events.jsonl' '*-meta.json' \
                   '*-worker.json' '*-loop.txt' '*-TASKS.md' \
                   '*-plan-*.json' '*-evidence.json' '*-validation.json' \
                   'prefill-gate-*.json' 'config.json' 'launch-plan.json' \
                   'finish.jsonl' 'depth-sweep.tsv' 'cache-curve.tsv' \
                   'stop-reason.txt' 'memory.csv' 'out-*.txt' \
                   '*-uncommitted.patch' '*.log'; do
        for file in "$source"/$pattern; do
            [ -f "$file" ] || continue
            case "$seen" in
                *$'\n'"$file"$'\n'*) continue ;;
            esac
            seen="${seen}${file}"$'\n'
            if archive_one "$file" "$target"; then
                copied=$(( copied + 1 ))
            fi
        done
    done

    if [ -d "$source/humaneval" ]; then
        for pattern in '*.jsonl' '*_eval_results.json'; do
            for file in "$source"/humaneval/$pattern; do
                [ -f "$file" ] || continue
                if archive_one "$file" "$target/humaneval"; then
                    copied=$(( copied + 1 ))
                fi
            done
        done
    fi

    for subdir in "$source"/session-* "$source"/.pi-agent-* "$source"/pi-config; do
        [ -d "$subdir" ] || continue
        local name rel rel_dir dst_dir
        name=$(basename "$subdir")
        while IFS= read -r -d '' file; do
            rel="${file#"$subdir"/}"
            rel_dir=$(dirname "$rel")
            if [ "$rel_dir" = "." ]; then
                dst_dir="$target/$name"
            else
                dst_dir="$target/$name/$rel_dir"
            fi
            if archive_one "$file" "$dst_dir"; then
                copied=$(( copied + 1 ))
            fi
        done < <(find "$subdir" -name '*.jsonl' -type f -print0)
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
    before=$(du -sk "$dir" | awk '{print $1}')
    while IFS= read -r -d '' file; do
        size=$(file_size "$file")
        [ "$size" -ge "$GZIP_MIN_BYTES" ] || continue
        gzip -6 -f "$file"
        count=$(( count + 1 ))
    done < <(find "$dir" \( \
        -name pack -o -name 'pack-*' -o -name engine -o -name control \
        -o -name runtime -o -name 'derived*' -o -name .git \
        -o -name node_modules -o -name '*-venv' -o -name venv \
        -o -name .venv -o -name __pycache__ \
    \) -type d -prune -o -type f \( \
        -name '*.jsonl' -o -name '*.json' -o -name '*.log' \
        -o -name '*.txt' -o -name '*.csv' -o -name '*.tsv' \
        -o -name '*.sse' -o -name '*.patch' \
    \) -print0)
    after=$(du -sk "$dir" | awk '{print $1}')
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
            shift
            [ $# -ge 1 ] || { echo "usage: $0 --compress <dir> [dir ...]"; exit 1; }
            for dir in "$@"; do
                compress_dir "$dir"
            done
            exit 0
            ;;
        -h|--help)
            sed -n '2,35p' "$0"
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
