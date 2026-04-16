#!/bin/bash
# V.E.N.O.M. - Context Management Script
# Usage: ./context-manage.sh [command] [args] [--context-dir path]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMAND="${1:-}"
shift || true
CONTEXT_DIR="."
CONTEXT_DIR_SET=0
ARGS=()

while [ $# -gt 0 ]; do
    case "$1" in
        --context-dir)
            if [ -z "${2:-}" ] || [[ "$2" == --* ]]; then
                echo "Error: --context-dir requires a path"
                exit 1
            fi
            CONTEXT_DIR="$2"
            CONTEXT_DIR_SET=1
            shift 2
            ;;
        *)
            ARGS+=("$1")
            shift
            ;;
    esac
done

show_help() {
    cat << EOF
V.E.N.O.M. - Context Management

Usage: ./context-manage.sh [command] [args] [--context-dir path]

Options:
    --context-dir path     Override context directory (default: current directory)

Commands:
    init [target]           Initialize new engagement context
    save                    Save current context to disk
    load [type]             Load context from disk (findings|all)
    clear                   Clear warm memory, keep hot only
    summary                 Show current context summary
    level [level]           Change context level (compact|standard|extended|full)
    buffer show             Show finding buffer
    buffer clear            Clear finding buffer
    reset                   Full context reset
    status                  Show context status

Examples:
    ./context-manage.sh init example.com --context-dir .context
    ./context-manage.sh save --context-dir .context
    ./context-manage.sh load findings
    ./context-manage.sh level extended
EOF
}

make_tmp_file() {
    local dir="$1"
    echo "$dir/.tmp.$(date +%s).$$.$RANDOM"
}

to_windows_path() {
    local path="$1"
    if [[ "$path" == /mnt/*/* ]]; then
        local drive="${path#/mnt/}"
        drive="${drive%%/*}"
        local rest="${path#/mnt/$drive/}"
        echo "${drive^^}:/${rest}"
        return
    fi
    echo "$path"
}

apply_jq_update() {
    local file="$1"
    shift
    local tmp_file
    tmp_file="$(make_tmp_file "$(dirname "$file")")"
    if command -v jq >/dev/null 2>&1; then
        jq "$@" "$file" > "$tmp_file" && mv "$tmp_file" "$file"
        return
    fi

    local python_cmd=""
    if command -v python3 >/dev/null 2>&1; then
        python_cmd="python3"
    elif command -v python >/dev/null 2>&1; then
        python_cmd="python"
    elif command -v python.exe >/dev/null 2>&1; then
        python_cmd="python.exe"
    else
        echo "Error: jq is not installed and no Python interpreter was found (python3, python, python.exe)." >&2
        return 1
    fi

    local file_path
    local tmp_path
    file_path="$file"
    tmp_path="$tmp_file"
    if [ "$python_cmd" = "python.exe" ]; then
        file_path="$(to_windows_path "$file")"
        tmp_path="$(to_windows_path "$tmp_file")"
    fi

    "$python_cmd" - "$file_path" "$tmp_path" "$@" <<'PY'
import json
import sys

file_path = sys.argv[1]
tmp_path = sys.argv[2]
args = sys.argv[3:]
vars_map = {}
filter_expr = None
index = 0

while index < len(args):
    if args[index] == "--arg":
        vars_map[args[index + 1]] = args[index + 2]
        index += 3
        continue
    filter_expr = args[index]
    index += 1

with open(file_path, "r", encoding="utf-8") as fh:
    data = json.load(fh)

if filter_expr == ".last_update = $ts":
    data["last_update"] = vars_map.get("ts")
elif filter_expr == ".updated = $ts":
    data["updated"] = vars_map.get("ts")
elif filter_expr == ".context.level = $level":
    data.setdefault("context", {})["level"] = vars_map.get("level")
elif filter_expr == ".findings_buffer = [] | .last_update = $ts":
    data["findings_buffer"] = []
    data["last_update"] = vars_map.get("ts")
else:
    raise SystemExit(f"Unsupported jq filter: {filter_expr}")

with open(tmp_path, "w", encoding="utf-8") as fh:
    json.dump(data, fh, indent=2)
PY
    mv "$tmp_file" "$file"
}

validate_args() {
    local expected_min="$1"
    local expected_max="$2"
    local usage="$3"

    if [ "$CONTEXT_DIR_SET" -eq 0 ] && [ "${#ARGS[@]}" -eq $((expected_max + 1)) ]; then
        CONTEXT_DIR="${ARGS[${#ARGS[@]}-1]}"
        ARGS=("${ARGS[@]:0:${#ARGS[@]}-1}")
    fi

    if [ "${#ARGS[@]}" -lt "$expected_min" ] || [ "${#ARGS[@]}" -gt "$expected_max" ]; then
        echo "Error: Unexpected arguments for command '$COMMAND'."
        if [ -n "$usage" ]; then
            echo "Usage: $usage"
        fi
        exit 1
    fi
}

init_context() {
    TARGET="$1"
    if [ -z "$TARGET" ]; then
        echo "Error: Target required"
        echo "Usage: ./context-manage.sh init [target]"
        exit 1
    fi
    
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    mkdir -p "$CONTEXT_DIR"
    
    cat > "$CONTEXT_DIR/hot-memory.json" << EOF
{
  "current_task": "Starting engagement for $TARGET",
  "active_target": "$TARGET",
  "active_scope": [],
  "current_finding": null,
  "next_action": "Define scope",
  "last_update": "$TIMESTAMP"
}
EOF
    
    cat > "$CONTEXT_DIR/warm-memory.json" << EOF
{
  "phase": "init",
  "phase_start": "$TIMESTAMP",
  "findings_buffer": [],
  "recent_commands": [],
  "tech_summary": {},
  "phase_progress": {},
  "last_update": "$TIMESTAMP"
}
EOF
    
    cat > "$CONTEXT_DIR/session-state.json" << EOF
{
  "version": "1.0",
  "created": "$TIMESTAMP",
  "updated": "$TIMESTAMP",
  "engagement": {
    "target": "$TARGET",
    "scope": [],
    "start_time": "$TIMESTAMP",
    "timezone": ""
  },
  "current_phase": "",
  "phase_status": {
    "recon": "not_started",
    "scan": "not_started",
    "attack": "not_started",
    "document": "not_started",
    "report": "not_started"
  },
  "context": {
    "level": "standard",
    "finding_buffer_size": 5,
    "current_findings": [],
    "recent_commands": [],
    "tech_stack": []
  },
  "stats": {
    "findings_total": 0,
    "findings_by_severity": {
      "critical": 0,
      "high": 0,
      "medium": 0,
      "low": 0,
      "informational": 0
    }
  }
}
EOF
    
    echo "Context initialized for target: $TARGET"
    echo "Location: $CONTEXT_DIR"
}

save_context() {
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    if [ -f "$CONTEXT_DIR/warm-memory.json" ]; then
        apply_jq_update "$CONTEXT_DIR/warm-memory.json" --arg ts "$TIMESTAMP" '.last_update = $ts'
    fi
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        apply_jq_update "$CONTEXT_DIR/session-state.json" --arg ts "$TIMESTAMP" '.updated = $ts'
    fi
    
    echo "Context saved at $TIMESTAMP"
}

load_context() {
    TYPE="${1:-all}"
    
    case "$TYPE" in
        findings)
            if [ -f "$CONTEXT_DIR/.memory/finding-index.json" ]; then
                cat "$CONTEXT_DIR/.memory/finding-index.json"
            else
                echo "No findings index found"
            fi
            ;;
        all|*)
            if [ -f "$CONTEXT_DIR/session-state.json" ]; then
                cat "$CONTEXT_DIR/session-state.json"
            else
                echo "No session state found"
            fi
            ;;
    esac
}

clear_warm_memory() {
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    cat > "$CONTEXT_DIR/warm-memory.json" << EOF
{
  "phase": "",
  "phase_start": "$TIMESTAMP",
  "findings_buffer": [],
  "recent_commands": [],
  "tech_summary": {},
  "phase_progress": {},
  "last_update": "$TIMESTAMP"
}
EOF
    
    echo "Warm memory cleared. Hot memory preserved."
}

show_summary() {
    echo "=== Context Summary ==="
    echo ""
    
    if [ -f "$CONTEXT_DIR/hot-memory.json" ]; then
        echo "Hot Memory:"
        cat "$CONTEXT_DIR/hot-memory.json" | jq '.' 2>/dev/null || cat "$CONTEXT_DIR/hot-memory.json"
        echo ""
    fi
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        echo "Session State:"
        cat "$CONTEXT_DIR/session-state.json" | jq '.engagement, .current_phase, .stats' 2>/dev/null || cat "$CONTEXT_DIR/session-state.json"
        echo ""
    fi
    
    if [ -f "$CONTEXT_DIR/warm-memory.json" ]; then
        echo "Warm Memory:"
        cat "$CONTEXT_DIR/warm-memory.json" | jq '.' 2>/dev/null || cat "$CONTEXT_DIR/warm-memory.json"
        echo ""
    fi
}

set_level() {
    LEVEL="$1"
    VALID_LEVELS="compact standard extended full"

    case "$LEVEL" in
        compact|standard|extended|full)
            ;;
        *)
            echo "Invalid level: $LEVEL"
            echo "Valid levels: $VALID_LEVELS"
            exit 1
            ;;
    esac
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        apply_jq_update "$CONTEXT_DIR/session-state.json" --arg level "$LEVEL" '.context.level = $level'
        echo "Context level set to: $LEVEL"
    else
        echo "Error: No session state found"
        exit 1
    fi
}

show_buffer() {
    if [ -f "$CONTEXT_DIR/warm-memory.json" ]; then
        BUFFER=$(cat "$CONTEXT_DIR/warm-memory.json" | jq -r '.findings_buffer // []')
        if [ "$BUFFER" = "[]" ] || [ -z "$BUFFER" ]; then
            echo "Finding buffer is empty"
        else
            echo "=== Finding Buffer ==="
            echo "$BUFFER" | jq '.'
        fi
    else
        echo "No warm memory found"
    fi
}

clear_buffer() {
    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    if [ -f "$CONTEXT_DIR/warm-memory.json" ]; then
        apply_jq_update "$CONTEXT_DIR/warm-memory.json" --arg ts "$TIMESTAMP" '.findings_buffer = [] | .last_update = $ts'
        echo "Finding buffer cleared"
    else
        echo "No warm memory found"
    fi
}

full_reset() {
    echo "WARNING: This will reset all context data for this engagement."
    read -p "Are you sure? (yes/no): " CONFIRM
    
    if [ "$CONFIRM" = "yes" ]; then
        rm -rf "$CONTEXT_DIR"
        echo "Context fully reset"
    else
        echo "Reset cancelled"
    fi
}

show_status() {
    echo "=== Context Status ==="
    echo ""
    
    echo "Files:"
    ls -la "$CONTEXT_DIR"/*.json "$CONTEXT_DIR"/*.yaml 2>/dev/null || echo "  No context files found"
    echo ""
    
    echo "Directories:"
    ls -d "$CONTEXT_DIR"/*/ 2>/dev/null || echo "  No directories found"
    echo ""
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        echo "Stats:"
        cat "$CONTEXT_DIR/session-state.json" | jq -r '.stats'
    fi
}

case "$COMMAND" in
    init)         validate_args 1 1 "./context-manage.sh init <target> [--context-dir path]"; init_context "${ARGS[0]}" ;;
    save)         validate_args 0 0 "./context-manage.sh save [--context-dir path]"; save_context ;;
    load)         validate_args 0 1 "./context-manage.sh load [type] [--context-dir path]"; load_context "${ARGS[0]}" ;;
    clear)        validate_args 0 0 "./context-manage.sh clear [--context-dir path]"; clear_warm_memory ;;
    summary)      validate_args 0 0 "./context-manage.sh summary [--context-dir path]"; show_summary ;;
    level)        validate_args 1 1 "./context-manage.sh level <level> [--context-dir path]"; set_level "${ARGS[0]}" ;;
    buffer)       validate_args 1 1 "./context-manage.sh buffer <show|clear> [--context-dir path]"; case "${ARGS[0]}" in show) show_buffer ;; clear) clear_buffer ;; *) echo "Error: Invalid buffer command '${ARGS[0]}'"; echo "Usage: ./context-manage.sh buffer <show|clear> [--context-dir path]"; exit 1 ;; esac ;;
    reset)        validate_args 0 0 "./context-manage.sh reset [--context-dir path]"; full_reset ;;
    status)       validate_args 0 0 "./context-manage.sh status [--context-dir path]"; show_status ;;
    *)            show_help ;;
esac
