#!/bin/bash
# V.E.N.O.M. - Context Management Script
# Usage: ./context-manage.sh [command] [args]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT_DIR="${1:-.}"

show_help() {
    cat << EOF
V.E.N.O.M. - Context Management

Usage: ./context-manage.sh [command] [args]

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
    ./context-manage.sh init example.com
    ./context-manage.sh save
    ./context-manage.sh load findings
    ./context-manage.sh level extended
EOF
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
        sed -i "s/last_update.*/last_update\": \"$TIMESTAMP\"/" "$CONTEXT_DIR/warm-memory.json"
    fi
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        sed -i "s/updated.*/updated\": \"$TIMESTAMP\"/" "$CONTEXT_DIR/session-state.json"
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
    
    if [[ ! "$VALID_LEVELS" =~ "$LEVEL" ]]; then
        echo "Invalid level: $LEVEL"
        echo "Valid levels: $VALID_LEVELS"
        exit 1
    fi
    
    if [ -f "$CONTEXT_DIR/session-state.json" ]; then
        sed -i "s/\"level\": \"[^\"]*\"/\"level\": \"$LEVEL\"/" "$CONTEXT_DIR/session-state.json"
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
        sed -i 's/"findings_buffer": \[[^\]]*\]/"findings_buffer": []/' "$CONTEXT_DIR/warm-memory.json"
        sed -i "s/last_update.*/last_update\": \"$TIMESTAMP\"/" "$CONTEXT_DIR/warm-memory.json"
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

case "$1" in
    init)         init_context "$2" ;;
    save)         save_context ;;
    load)         load_context "$2" ;;
    clear)        clear_warm_memory ;;
    summary)      show_summary ;;
    level)        set_level "$2" ;;
    buffer)       case "$2" in show) show_buffer ;; clear) clear_buffer ;; esac ;;
    reset)        full_reset ;;
    status)       show_status ;;
    *)            show_help ;;
esac
