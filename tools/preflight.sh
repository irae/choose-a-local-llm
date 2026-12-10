#!/bin/bash
#
# preflight.sh — read the machine and say if a run can start.
#
# It changes NOTHING. No sudo, no launchctl write, no reboot, no
# process start or stop. It only reads, and it prints one line per
# check:
#
#   ok    the machine is ready for this check
#   warn  the run goes on; the owner acts later
#   fix   a step is needed; the line says the exact command
#   ask   the script cannot decide; a human must look
#
# Exit 0 when every line is "ok", 1 otherwise. A machine that prints
# all "ok" starts the run with no question and no turn-off.
#
# The machine's own values come from the machine file,
# ~/.config/choose-a-local-llm/machine.md. See
# tools/README-mac-services.md for the file and its tables.
#
# Environment variables:
#   PREFLIGHT_MACHINE_FILE   machine file path
#                            (default $XDG_CONFIG_HOME/choose-a-local-llm/machine.md)
#   PREFLIGHT_WIRED_LIMIT_MB accepted iogpu.wired_limit_mb values, space
#                            separated (default: the numbers in the
#                            machine file's Thresholds row)
#   PREFLIGHT_BALLOON_FREE_MB free memory above which the balloon is
#                            skipped (default: the machine file's row)
#   PREFLIGHT_PROBE_PORT     loopback port for the network probe
#                            (default 8888, the run port)
#   PREFLIGHT_CLAUDE_CREDENTIALS  credentials file path (default
#                            $CLAUDE_CONFIG_DIR/.credentials.json, else
#                            ~/.claude/.credentials.json)
#   PREFLIGHT_START_WIRED_FILE  file holding the last recorded start
#                            value of wired MB (default
#                            $XDG_CONFIG_HOME/choose-a-local-llm/last-start-wired-mb)
#   PREFLIGHT_PI_NEWEST_VERSION  the newest pi version, skipping the
#                            npm lookup (for tests)
#   PREFLIGHT_EXTRA_EVIDENCE_DIRS  colon-separated extra evidence
#                            directories to check for bloat (default empty)
#   PREFLIGHT_EVIDENCE_DIR_MAX_MB  warn if any single run directory under
#                            an evidence root exceeds this size in MiB
#                            (default 500)

set -u

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/choose-a-local-llm"
MACHINE_FILE="${PREFLIGHT_MACHINE_FILE:-$CONFIG_DIR/machine.md}"
STATE_FILE="$CONFIG_DIR/services-state"
START_WIRED_FILE="${PREFLIGHT_START_WIRED_FILE:-$CONFIG_DIR/last-start-wired-mb}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROBE_PORT="${PREFLIGHT_PROBE_PORT:-8888}"

# App rows of the machine file this script knows how to check. An app
# row it does not know becomes an "ask" line.
KNOWN_APPS="
Little Snitch
LM Studio
Docker
Background login items
"

GPU_PROCESS_PATTERN="llama-server|mlx_lm"
LMSTUDIO_PROCESS_PATTERN="LM Studio.app/Contents/MacOS/LM Studio"
DOCKER_PROCESS_PATTERN="Docker Desktop|com.docker.backend|Docker.app/Contents/MacOS"

exit_code=0
reboot_reasons=""


report() {
    local status="$1"
    local name="$2"
    local text="$3"

    printf '%-4s %-14s %s\n' "$status" "$name" "$text"

    if [ "$status" != "ok" ] && [ "$status" != "warn" ]; then
        exit_code=1
    fi
}


usage() {
    cat <<'EOF'
usage: preflight.sh [--help | --disk-only [path ...]]

Reads the machine and prints one line per check: ok, warn, fix or ask.
Changes nothing. Exit 0 when every line is ok or warn, 1 otherwise.

Checks:
  disk-space     reject filesystems over 95% used; --disk-only also checks supplied paths
  hf-cache       reject HF/llama/Strata cache or storage directory env overrides
  models-volume  warn if non-model entries sit on a dedicated model storage volume
  evidence-bloat warn if any file > 500M or run dir > 500M sits in evidence dirs
  gpu-free       no llama-server, no mlx_lm, no LM Studio app, no Docker
  apps           every app row of the machine file has a check here
  login-items    mac-services.sh status: the listed items are off already
  little-snitch  a fresh binary path can reach the run port
  wired-limit    iogpu.wired_limit_mb matches the machine file
  memory         the starting numbers: wired, free, swap, balloon verdict
  reboot         the checklist's three reboot conditions
  gh-auth        gh auth status passes; a Mendel run reads the issue
                 through gh and loops on a dead token
  claude-auth    warns when the Claude login has under 48 h left; it
                 never blocks a run
  pi-version     the installed pi against the newest release on npm
  llama-benchy   the speed-at-depth method tool is on PATH; prints its
                 version for state.md (common-rules.md, rule 13)

The values come from ~/.config/choose-a-local-llm/machine.md. The
header of this file lists the environment variables that override them.
EOF
}


# Reads one Setting cell of a machine file table. The table shape it
# expects: a "## <section>" heading, then rows "| key | setting | note |".
# Backticks and spaces around the key are ignored.
machine_setting() {
    local section="$1"
    local key="$2"

    if [ ! -f "$MACHINE_FILE" ]; then
        return 0
    fi

    awk -v section="$section" -v key="$key" '
        /^## / {
            wanted = (substr($0, 4) == section)
            next
        }
        wanted != 1 { next }
        /^\|/ {
            split($0, cell, "|")
            gsub(/^[ \t`]+|[ \t`]+$/, "", cell[2])
            gsub(/^[ \t]+|[ \t]+$/, "", cell[3])
            if (cell[2] == key) {
                print cell[3]
                exit
            }
        }
    ' "$MACHINE_FILE"
}


# Prints the App column of the "Apps to handle before a run" table.
machine_apps() {
    if [ ! -f "$MACHINE_FILE" ]; then
        return 0
    fi

    awk '
        /^## / {
            wanted = (substr($0, 4) == "Apps to handle before a run")
            next
        }
        wanted != 1 { next }
        /^\|/ {
            split($0, cell, "|")
            gsub(/^[ \t`]+|[ \t`]+$/, "", cell[2])
            if (cell[2] == "App") { next }
            if (cell[2] ~ /^-+$/) { next }
            if (cell[2] == "") { next }
            print cell[2]
        }
    ' "$MACHINE_FILE"
}


numbers_in() {
    echo "$1" | grep -o '[0-9][0-9]*'
}


add_reboot_reason() {
    reboot_reasons="$reboot_reasons$1
"
}


check_gpu_free() {
    local servers
    servers=$(pgrep -fl "$GPU_PROCESS_PATTERN" 2>/dev/null)

    if [ -n "$servers" ]; then
        report fix gpu-free "a model server runs: $(echo "$servers" | head -1 | cut -c1-60). Stop it."
    else
        report ok gpu-free "no llama-server and no mlx_lm"
    fi

    if pgrep -f "$LMSTUDIO_PROCESS_PATTERN" >/dev/null 2>&1; then
        report fix gpu-free "LM Studio app runs. osascript -e 'quit app \"LM Studio\"'"
    else
        report ok gpu-free "LM Studio app is not running"
    fi

    if pgrep -f "$DOCKER_PROCESS_PATTERN" >/dev/null 2>&1; then
        report fix gpu-free "Docker runs. Quit it; it does not fit beside a model."
    else
        report ok gpu-free "Docker is not running"
    fi
}


check_apps() {
    local app

    if [ ! -f "$MACHINE_FILE" ]; then
        report ask apps "no machine file at $MACHINE_FILE"
        return 0
    fi

    for app in $(machine_apps | tr ' ' '_'); do
        app=$(echo "$app" | tr '_' ' ')

        if echo "$KNOWN_APPS" | grep -qx "$app"; then
            continue
        fi

        report ask apps "the machine file lists \"$app\" and this script has no check for it"
    done

    report ok apps "every app row of the machine file has a check here"
}


check_login_items() {
    local summary

    summary=$("$SCRIPT_DIR/mac-services.sh" status 2>/dev/null | grep '^summary:')

    if [ -z "$summary" ]; then
        report ask login-items "mac-services.sh status printed no summary"
        return 0
    fi

    case "$summary" in
        *"state=done"*)
            report ok login-items "${summary#summary: }"
            ;;
        *)
            report fix login-items "${summary#summary: } — run tools/mac-services.sh turn-off"
            ;;
    esac
}


# No userland read of the Little Snitch mode exists on this machine: the
# configuration under /Library/Application Support is root-only and
# encrypted, the littlesnitch tool refuses to run without root, and the
# user preferences domain holds window state only. So the check probes
# the outcome the mode controls: can an unapproved binary reach the run
# port. A copy of node (or python3) at a fresh path is unapproved.
check_little_snitch() {
    local runner
    local tmp_dir
    local probe
    local out
    local code

    runner=$(command -v node 2>/dev/null)

    if [ -z "$runner" ]; then
        runner=$(command -v python3 2>/dev/null)
    fi

    if [ -z "$runner" ]; then
        report ask little-snitch "no node and no python3 to probe with"
        return 0
    fi

    tmp_dir=$(mktemp -d)
    probe="$tmp_dir/preflight-probe"
    cp "$runner" "$probe"
    chmod +x "$probe"

    case "$runner" in
        *python3)
            out=$("$probe" -c "
import socket, sys
s = socket.socket()
s.settimeout(4)
try:
    s.connect(('127.0.0.1', $PROBE_PORT))
    print('connect')
except ConnectionRefusedError:
    print('ECONNREFUSED')
except Exception as e:
    print(type(e).__name__)
" 2>&1)
            ;;
        *)
            out=$("$probe" -e "
const s = require('net').connect($PROBE_PORT, '127.0.0.1');
s.setTimeout(4000);
s.on('connect', () => { console.log('connect'); s.destroy(); });
s.on('timeout', () => { console.log('timeout'); s.destroy(); });
s.on('error', e => console.log(e.code));
" 2>&1)
            ;;
    esac

    code=$?
    rm -rf "$tmp_dir"

    case "$out" in
        *connect*)
            report ok little-snitch "a fresh binary path reached 127.0.0.1:$PROBE_PORT"
            ;;
        *ECONNREFUSED*)
            report ok little-snitch "port $PROBE_PORT is closed and the refusal came back: no silent deny"
            ;;
        *)
            report ask little-snitch "the probe said \"$out\" (exit $code). Little Snitch may not be in silently allow."
            ;;
    esac
}


check_wired_limit() {
    local setting
    local accepted
    local current
    local first

    setting=$(machine_setting Thresholds 'iogpu.wired_limit_mb')
    accepted="${PREFLIGHT_WIRED_LIMIT_MB:-$(numbers_in "$setting" | tr '\n' ' ')}"
    accepted=$(echo "$accepted" | awk '{ $1 = $1; print }')

    if [ -z "$(echo "$accepted" | tr -d ' ')" ]; then
        report ask wired-limit "the machine file gives no iogpu.wired_limit_mb value"
        return 0
    fi

    current=$(sysctl -n iogpu.wired_limit_mb 2>/dev/null)

    if [ -z "$current" ]; then
        report ask wired-limit "sysctl iogpu.wired_limit_mb is not readable"
        return 0
    fi

    for value in $accepted; do
        if [ "$current" = "$value" ]; then
            report ok wired-limit "$current, a value the machine file accepts"
            return 0
        fi
    done

    first=$(echo "$accepted" | awk '{ print $1 }')
    report fix wired-limit "reads $current, machine file says $accepted. Run: sudo sysctl iogpu.wired_limit_mb=$first"
}


check_memory() {
    local page_size
    local wired_mb
    local free_mb
    local swap_line
    local swap_used_mb
    local balloon_setting
    local balloon_mb

    page_size=$(sysctl -n hw.pagesize 2>/dev/null)
    swap_line=$(sysctl -n vm.swapusage 2>/dev/null)

    if [ -z "$page_size" ] || [ -z "$swap_line" ]; then
        report ask memory "sysctl gave no page size or no swap usage"
        return 0
    fi

    wired_mb=$(vm_stat | awk -v p="$page_size" '/Pages wired down/ { gsub(/\./, "", $NF); print int($NF * p / 1048576) }')
    free_mb=$(vm_stat | awk -v p="$page_size" '
        /Pages free/        { gsub(/\./, "", $NF); f = $NF }
        /Pages inactive/    { gsub(/\./, "", $NF); i = $NF }
        /Pages speculative/ { gsub(/\./, "", $NF); s = $NF }
        END { print int((f + i + s) * p / 1048576) }')
    swap_used_mb=$(echo "$swap_line" | awk '{ for (n = 1; n <= NF; n++) if ($n == "used") { gsub(/M/, "", $(n + 2)); print int($(n + 2)) } }')

    report ok memory "starting numbers: wired ${wired_mb} MB, free ${free_mb} MB, swap used ${swap_used_mb} MB"

    balloon_setting=$(machine_setting Thresholds 'Skip the balloon above')
    balloon_mb="${PREFLIGHT_BALLOON_FREE_MB:-$(numbers_in "$balloon_setting" | head -1)}"

    if echo "$balloon_setting" | grep -qi 'GB'; then
        if [ -z "${PREFLIGHT_BALLOON_FREE_MB:-}" ]; then
            balloon_mb=$((balloon_mb * 1024))
        fi
    fi

    if [ -z "$balloon_mb" ]; then
        report ask memory "the machine file gives no balloon threshold"
        return 0
    fi

    if [ "$free_mb" -ge "$balloon_mb" ]; then
        report ok memory "free is above the ${balloon_mb} MB threshold: no balloon"
    else
        report ok memory "free is below the ${balloon_mb} MB threshold: balloon needed"
    fi

    if [ -f "$START_WIRED_FILE" ]; then
        local start_wired
        start_wired=$(numbers_in "$(cat "$START_WIRED_FILE")" | head -1)

        if [ -n "$start_wired" ] && [ "$wired_mb" -gt "$start_wired" ]; then
            add_reboot_reason "wired is ${wired_mb} MB, above the recorded start value ${start_wired} MB"
        fi
    fi
}


check_reboot() {
    local target
    local still_running

    if [ -s "$STATE_FILE" ]; then
        still_running=""

        while read -r target; do
            if launchctl print "$target" 2>/dev/null | grep -q 'pid = '; then
                still_running="$still_running $target"
            fi
        done < "$STATE_FILE"

        if [ -n "$still_running" ]; then
            add_reboot_reason "a disabled item still runs:$still_running"
        fi
    fi

    if [ -z "$reboot_reasons" ]; then
        report ok reboot "no reboot condition holds"
        return 0
    fi

    echo "$reboot_reasons" | grep -v '^$' | while read -r reason; do
        printf '%-4s %-14s %s\n' fix reboot "$reason"
    done

    exit_code=1
}


resolve_path() {
    readlink -f "$1" 2>/dev/null \
        || python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$1" 2>/dev/null \
        || printf '%s\n' "$1"
}


check_hf_cache() {
    local default_hf default_llama var val real_val
    default_hf=$(resolve_path "${XDG_CACHE_HOME:-$HOME/.cache}/huggingface")
    default_llama=$(resolve_path "${XDG_CACHE_HOME:-$HOME/.cache}/llama.cpp")
    local bad=0

    for var in HF_HOME HF_HUB_CACHE HUGGINGFACE_HUB_CACHE; do
        val="${!var:-}"
        [ -z "$val" ] && continue
        real_val=$(resolve_path "$val")
        case "$real_val" in
            "$default_hf"|"$default_hf"/*) ;;
            *)
                report fix hf-cache "$var overrides the default cache; unset it so hf download uses the machine's default cache"
                bad=1
                ;;
        esac
    done

    if [ -n "${LLAMA_CACHE:-}" ]; then
        real_val=$(resolve_path "$LLAMA_CACHE")
        case "$real_val" in
            "$default_llama"|"$default_llama"/*) ;;
            *)
                report fix hf-cache "LLAMA_CACHE overrides the default cache; unset it so llama-server uses the machine's default cache"
                bad=1
                ;;
        esac
    fi

    for var in STRATA_HOME STRATA_RUNTIME_DIR STRATA_PROFILE_DIR STRATA_INSTALL_DIR STRATA_STATE_DIR; do
        val="${!var:-}"
        [ -z "$val" ] && continue
        report fix hf-cache "$var overrides Strata's default directory; unset it unless the owner explicitly requested that override"
        bad=1
    done

    if [ "$bad" -eq 0 ]; then
        report ok hf-cache "no custom HF, llama, or Strata storage env override"
    fi
}


check_models_volume() {
    local cache_root real_hf hf_parent
    cache_root=$(resolve_path "${XDG_CACHE_HOME:-$HOME/.cache}")
    real_hf=$(resolve_path "${XDG_CACHE_HOME:-$HOME/.cache}/huggingface")
    hf_parent=$(dirname "$real_hf")

    if [ ! -d "$hf_parent" ] || [ "$hf_parent" = "$cache_root" ] || [ "$hf_parent" = "/" ]; then
        report ok models-volume "default cache lives on standard filesystem"
        return 0
    fi

    local entry name stray="" stray_count=0
    for entry in "$hf_parent"/*; do
        [ -e "$entry" ] || [ -L "$entry" ] || continue
        name=$(basename "$entry")
        case "$name" in
            huggingface|llama.cpp|lost+found|.Trash*) continue ;;
        esac
        stray="${stray} ${name}"
        stray_count=$((stray_count + 1))
    done

    if [ "$stray_count" -gt 0 ]; then
        report warn models-volume "${stray_count} non-model entry/entries on model storage volume (${hf_parent}):${stray}; only model caches belong there"
    else
        report ok models-volume "only model caches on ${hf_parent}"
    fi
}


check_evidence_bloat() {
    local max_dir_mb="${PREFLIGHT_EVIDENCE_DIR_MAX_MB:-500}"
    local dirs=("${XDG_DATA_HOME:-$HOME/.local/share}/choose-a-local-llm")
    if [ -n "${PREFLIGHT_EXTRA_EVIDENCE_DIRS:-}" ]; then
        local extra_dirs=()
        IFS=':' read -ra extra_dirs <<< "$PREFLIGHT_EXTRA_EVIDENCE_DIRS"
        local extra
        for extra in ${extra_dirs[@]+"${extra_dirs[@]}"}; do
            [ -n "$extra" ] && dirs+=("$extra")
        done
    fi

    local dir file_count=0 big_dirs=""
    for dir in "${dirs[@]}"; do
        [ -d "$dir" ] || continue
        local found
        found=$(find "$dir" -type f -size +500M 2>/dev/null | wc -l | tr -d ' ')
        file_count=$((file_count + found))

        local sub inner size_kb size_mb
        for sub in "$dir"/*/; do
            [ -d "$sub" ] || continue
            if [ "$(basename "$sub")" = "evidence" ]; then
                for inner in "$sub"*/; do
                    [ -d "$inner" ] || continue
                    size_kb=$(du -sk "$inner" 2>/dev/null | awk '{print $1}')
                    [ -n "$size_kb" ] || continue
                    size_mb=$((size_kb / 1024))
                    if [ "$size_mb" -gt "$max_dir_mb" ]; then
                        big_dirs="${big_dirs} $(basename "$inner")(${size_mb}M)"
                    fi
                done
                continue
            fi
            size_kb=$(du -sk "$sub" 2>/dev/null | awk '{print $1}')
            [ -n "$size_kb" ] || continue
            size_mb=$((size_kb / 1024))
            if [ "$size_mb" -gt "$max_dir_mb" ]; then
                big_dirs="${big_dirs} $(basename "$sub")(${size_mb}M)"
            fi
        done
    done

    if [ "$file_count" -gt 0 ] || [ -n "$big_dirs" ]; then
        report warn evidence-bloat "${file_count} file(s) >500M; oversized run dirs (>${max_dir_mb}M):${big_dirs:- none}. See docs/agents/evidence-retention.md"
    else
        report ok evidence-bloat "no files >500M and no run dirs >${max_dir_mb}M in evidence dirs"
    fi
}


check_disk_space() {
    local target path percent
    for target in "$HOME" "$PWD" "${XDG_CACHE_HOME:-$HOME/.cache}/huggingface/hub" "${XDG_CACHE_HOME:-$HOME/.cache}/llama.cpp" "$@"; do
        path="$target"
        case "$path" in /*) ;; *) path="$PWD/$path" ;; esac
        while [ ! -e "$path" ] && [ "$path" != / ]; do
            path=$(dirname -- "$path")
        done
        percent=$(LC_ALL=C df -P "$path" | awk 'END {sub(/%$/, "", $5); print $5}')
        case "$percent" in
            ''|*[!0-9]*) report ask disk-space "$target: cannot read filesystem usage" ;;
            *)
                if [ "$percent" -gt 95 ]; then
                    report fix disk-space "$target: ${percent}% used; stop downloads and runs"
                else
                    report ok disk-space "$target: ${percent}% used"
                fi
                ;;
        esac
    done
}

case "${1:-}" in
    --disk-only)
        shift
        check_hf_cache
        check_models_volume
        check_disk_space "$@"
        check_evidence_bloat
        exit "$exit_code"
        ;;
    --help|-h)
        usage
        exit 0
        ;;
    "")
        ;;
    *)
        usage
        exit 1
        ;;
esac

check_gh_auth() {
    if ! command -v gh >/dev/null 2>&1; then
        report ask gh-auth "gh is not installed; a Mendel run needs it to read the issue"
        return
    fi
    if gh auth status >/dev/null 2>&1; then
        report ok gh-auth "gh auth status passes"
    else
        report ask gh-auth "gh auth status fails. The owner runs: gh auth login -h github.com. No Mendel run until it passes."
    fi
}

check_claude_auth() {
    local config_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
    local cred_file="${PREFLIGHT_CLAUDE_CREDENTIALS:-$config_dir/.credentials.json}"
    local json=""

    if [ -r "$cred_file" ]; then
        json=$(cat "$cred_file")
    elif command -v security >/dev/null 2>&1; then
        json=$(security find-generic-password -s "Claude Code-credentials" -w 2>/dev/null || true)
    fi

    local verdict
    verdict=$(printf '%s' "$json" | python3 -c '
import json, sys, time

try:
    auth = json.load(sys.stdin)["claudeAiOauth"]
    left = (auth["refreshTokenExpiresAt"] / 1000 - time.time()) / 3600
except Exception:
    print("warn|the Claude login cannot be read. Tell the owner; the run goes on.")
    sys.exit(0)

if left < 48:
    print("warn|the Claude login has %.0f h left, under 48. Tell the owner, who logs in later; the run goes on." % max(left, 0))
else:
    print("ok|the Claude login has %.0f h left" % left)
' 2>/dev/null)

    if [ -z "$verdict" ]; then
        verdict="warn|the Claude login cannot be read. Tell the owner; the run goes on."
    fi

    report "${verdict%%|*}" claude-auth "${verdict#*|}"
}

# Detects which tool installed pi, to give the right upgrade command:
# a mise install path upgrades with "mise upgrade pi" (the command that
# moves a "latest" pin forward); anything else is an npm global install.
check_pi_version() {
    local installed
    local newest
    local resolved
    local upgrade_cmd

    if ! command -v pi >/dev/null 2>&1; then
        report warn pi-version "pi is not on PATH"
        return
    fi

    installed=$(pi --version 2>/dev/null | tr -d '[:space:]')

    if [ -z "$installed" ]; then
        report warn pi-version "pi --version gave no output"
        return
    fi

    newest="${PREFLIGHT_PI_NEWEST_VERSION:-$(npm view @earendil-works/pi-coding-agent version 2>/dev/null)}"

    if [ -z "$newest" ]; then
        report warn pi-version "npm view @earendil-works/pi-coding-agent version gave no result. Offline?"
        return
    fi

    if [ "$installed" = "$newest" ]; then
        report ok pi-version "$installed"
        return
    fi

    resolved=$(resolve_path "$(command -v pi)")

    case "$resolved" in
        *"/mise/"*)
            upgrade_cmd="mise upgrade pi"
            ;;
        *)
            upgrade_cmd="npm install -g @earendil-works/pi-coding-agent@latest"
            ;;
    esac

    report fix pi-version "$installed -> $newest: $upgrade_cmd"
}

check_llama_benchy() {
    local version

    if ! command -v llama-benchy >/dev/null 2>&1; then
        report warn llama-benchy "not on PATH. Speed-at-depth blocks cannot run: report them to the coordinator, never build a substitute probe."
        return
    fi

    version=$(llama-benchy --version 2>/dev/null | tr -s '[:space:]' ' ' | sed 's/ $//')

    if [ -z "$version" ]; then
        report warn llama-benchy "llama-benchy --version gave no output"
        return
    fi

    report ok llama-benchy "$version. Record it in state.md beside every speed result."
}

check_hf_cache
check_models_volume
check_disk_space
check_evidence_bloat
check_gpu_free
check_apps
check_login_items
check_little_snitch
check_wired_limit
check_memory
check_reboot
check_gh_auth
check_claude_auth
check_pi_version
check_llama_benchy

exit "$exit_code"
