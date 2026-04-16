#!/bin/bash
# V.E.N.O.M. - Command Router

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
COMMAND="${1:-}"
if [ "$#" -gt 0 ]; then
  shift
fi

show_help() {
  cat << EOF
V.E.N.O.M. Command Router

Usage: venom <command> [args]

Commands:
    help                    Show this help
    start [target]          Start new engagement
    context [args]          Context management
    scope [args]            Scope validation
    search [args]           Exa search utilities

Examples:
    venom start example.com
    venom context summary
    venom scope list
    venom search web "SQL injection"
EOF
}

run_script() {
  local script="$1"
  shift
  bash "$script" "$@"
}

case "$COMMAND" in
  ""|help|-h|--help)
    show_help
    exit 0
    ;;
  start)
    run_script "$SCRIPT_DIR/start.sh" "$@"
    ;;
  context)
    run_script "$SCRIPT_DIR/context-manage.sh" "$@"
    ;;
  scope)
    run_script "$ROOT_DIR/modules/scope-validator.sh" "$@"
    ;;
  search)
    run_script "$ROOT_DIR/modules/exa-search.sh" "$@"
    ;;
  *)
    echo "Unknown command: $COMMAND"
    show_help
    exit 1
    ;;
esac
