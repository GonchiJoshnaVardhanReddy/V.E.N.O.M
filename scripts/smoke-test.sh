#!/bin/bash
# Minimal smoke test harness

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TMP_ROOT="$ROOT_DIR/.smoke-test-$$"

mkdir -p "$TMP_ROOT"
trap "rm -rf \"$TMP_ROOT\"" EXIT

run_cmd() {
  set +e
  RUN_CMD_OUTPUT="$("$@" 2>&1)"
  RUN_CMD_STATUS=$?
  set -e
}

assert_engagement_target() {
  local file="$1"
  if command -v jq >/dev/null 2>&1; then
    jq -e '.engagement.target == "example.com"' "$file" >/dev/null
    return
  fi

  grep -q '"target": "example.com"' "$file"
}

test_context_init_and_save() {
  local ctx_dir="$TMP_ROOT/.context"
  rm -rf "$ctx_dir"

  bash "$SCRIPT_DIR/context-manage.sh" init example.com --context-dir "$ctx_dir"
  bash "$SCRIPT_DIR/context-manage.sh" save --context-dir "$ctx_dir"

  assert_engagement_target "$ctx_dir/session-state.json"
}

test_exa_help_and_invalid() {
  run_cmd bash "$ROOT_DIR/modules/exa-search.sh"
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: exa help without args should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./exa-search.sh"

  run_cmd bash "$ROOT_DIR/modules/exa-search.sh" help
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: exa help should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./exa-search.sh"

  run_cmd bash "$ROOT_DIR/modules/exa-search.sh" not-a-mode
  if [ "$RUN_CMD_STATUS" -eq 0 ]; then
    echo "FAIL: exa invalid mode should fail"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Unknown mode"

  if command -v mcporter >/dev/null 2>&1; then
    if mcporter list 2>/dev/null | grep -q "exa"; then
      run_cmd bash "$ROOT_DIR/modules/exa-search.sh" web "test query"
      if [ "$RUN_CMD_STATUS" -ne 0 ]; then
        echo "FAIL: exa web should run when Exa MCP is configured"
        return 1
      fi
    else
      run_cmd bash "$ROOT_DIR/modules/exa-search.sh" web "test query"
      if [ "$RUN_CMD_STATUS" -eq 0 ]; then
        echo "FAIL: exa web should fail when Exa MCP is not configured"
        return 1
      fi
      echo "$RUN_CMD_OUTPUT" | grep -q "Exa MCP not configured"
    fi
  else
    run_cmd bash "$ROOT_DIR/modules/exa-search.sh" web "test query"
    if [ "$RUN_CMD_STATUS" -eq 0 ]; then
      echo "FAIL: exa web should fail when mcporter is missing"
      return 1
    fi
    echo "$RUN_CMD_OUTPUT" | grep -q "mcporter not found"
  fi
}

test_scope_validation() {
  local scope_file="$TMP_ROOT/scope.txt"

  cat << EOF > "$scope_file"
example.com
EOF

  run_cmd bash "$ROOT_DIR/modules/scope-validator.sh" check api.example.com "$scope_file"
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: api.example.com should be in scope"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "IN_SCOPE"

  run_cmd bash "$ROOT_DIR/modules/scope-validator.sh" check deep.api.example.com "$scope_file"
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: deep.api.example.com should be in scope"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "IN_SCOPE"

  run_cmd bash "$ROOT_DIR/modules/scope-validator.sh" check badexample.com "$scope_file"
  if [ "$RUN_CMD_STATUS" -eq 0 ]; then
    echo "FAIL: badexample.com should be out of scope"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "OUT_OF_SCOPE"
}

test_router_commands() {
  run_cmd bash "$ROOT_DIR/scripts/venom.sh" help
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: router help should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: venom"

  run_cmd bash "$ROOT_DIR/scripts/venom.sh" start
  if [ "$RUN_CMD_STATUS" -eq 0 ]; then
    echo "FAIL: router start without args should fail"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./start.sh"

  run_cmd bash "$ROOT_DIR/scripts/venom.sh" context
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: router context should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./context-manage.sh"

  run_cmd bash "$ROOT_DIR/scripts/venom.sh" scope
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: router scope should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./scope-validator.sh"

  run_cmd bash "$ROOT_DIR/scripts/venom.sh" search
  if [ "$RUN_CMD_STATUS" -ne 0 ]; then
    echo "FAIL: router search should succeed"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Usage: ./exa-search.sh"

  run_cmd bash "$ROOT_DIR/scripts/venom.sh" not-a-command
  if [ "$RUN_CMD_STATUS" -eq 0 ]; then
    echo "FAIL: router unknown command should fail"
    return 1
  fi
  echo "$RUN_CMD_OUTPUT" | grep -q "Unknown command"
}

test_docs_assets() {
  local readme="$ROOT_DIR/README.md"
  local skill="$ROOT_DIR/SKILL.md"
  local spec="$ROOT_DIR/docs/superpowers/specs/2026-04-16-venom-stability-alignment-design.md"
  local schema="$ROOT_DIR/templates/report.schema.json"

  if [ ! -f "$readme" ]; then
    echo "FAIL: README.md missing"
    return 1
  fi
  if [ ! -f "$skill" ]; then
    echo "FAIL: SKILL.md missing"
    return 1
  fi
  if [ ! -f "$spec" ]; then
    echo "FAIL: design spec missing"
    return 1
  fi
  if [ ! -f "$schema" ]; then
    echo "FAIL: report schema missing"
    return 1
  fi

  if ! grep -q "V.E.N.O.M" "$readme"; then
    echo "FAIL: README missing V.E.N.O.M"
    return 1
  fi
  if ! grep -q "V.E.N.O.M" "$skill"; then
    echo "FAIL: SKILL missing V.E.N.O.M"
    return 1
  fi
}

run_context() {
  test_context_init_and_save
  echo "PASS: context"
}

run_exa() {
  test_exa_help_and_invalid
  echo "PASS: exa"
}

run_scope() {
  test_scope_validation
  echo "PASS: scope"
}

run_router() {
  test_router_commands
  echo "PASS: router"
}

run_docs() {
  test_docs_assets
  echo "PASS: docs"
}

case "${1:-context}" in
  context) run_context ;;
  exa) run_exa ;;
  scope) run_scope ;;
  router) run_router ;;
  docs) run_docs ;;
  all)
    run_context
    run_exa
    run_scope
    run_router
    run_docs
    echo "PASS: smoke all"
    ;;
  *)
    if [ -n "$1" ]; then
      echo "Unknown target: $1"
    fi
    echo "Usage: $0 [context|exa|scope|router|docs|all]"
    exit 1
    ;;
esac
