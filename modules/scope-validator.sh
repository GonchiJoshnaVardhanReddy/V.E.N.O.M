#!/bin/bash
# Bug Bounty Hunter - Scope Validator
# Usage: ./scope-validator.sh [target] [scope-file]

set -e

TARGET="$1"
SCOPE_FILE="${2:-scope.txt}"

show_help() {
    cat << EOF
Bug Bounty Hunter - Scope Validator

Usage: ./scope-validator.sh [target] [scope-file]

Validates if a target is within the defined scope.
Exit codes:
    0 = In scope
    1 = Out of scope
    2 = Ambiguous / needs confirmation

Examples:
    ./scope-validator.sh api.example.com scope.txt
    echo \$?  # Check result
EOF
}

check_scope() {
    local TARGET="$1"
    local SCOPE_FILE="$2"
    
    if [ ! -f "$SCOPE_FILE" ]; then
        echo "Warning: Scope file not found: $SCOPE_FILE"
        return 2
    fi
    
    if [ -z "$TARGET" ]; then
        echo "Error: Target required"
        return 2
    fi
    
    while IFS= read -r line; do
        # Skip comments and empty lines
        [[ "$line" =~ ^# ]] && continue
        [[ -z "$line" ]] && continue
        
        # Remove trailing comments
        SCOPE_ENTRY=$(echo "$line" | cut -d'#' -f1 | tr -d '[:space:]')
        
        # Exact match
        if [ "$TARGET" = "$SCOPE_ENTRY" ]; then
            echo "IN_SCOPE: Exact match"
            return 0
        fi
        
        # Wildcard match (*.example.com)
        if [[ "$SCOPE_ENTRY" == \*"."* ]]; then
            WILDCARD_DOMAIN="${SCOPE_ENTRY#\*}"
            if [[ "$TARGET" == *"$WILDCARD_DOMAIN" ]]; then
                echo "IN_SCOPE: Wildcard match ($SCOPE_ENTRY)"
                return 0
            fi
        fi
        
        # Domain suffix match (example.com matches sub.example.com)
        DOMAIN=$(echo "$SCOPE_ENTRY" | sed 's/^\*\.//')
        if [[ "$TARGET" == *"$DOMAIN" ]]; then
            # Check it's actually a subdomain, not just contains
            DOMAIN_TRIMMED="${TARGET%.$DOMAIN}"
            if [ "$DOMAIN_TRIMMED" = "${DOMAIN_TRIMMED%.*}" ] || [ -z "$DOMAIN_TRIMMED" ]; then
                echo "IN_SCOPE: Domain suffix match ($SCOPE_ENTRY)"
                return 0
            fi
        fi
        
    done < "$SCOPE_FILE"
    
    echo "OUT_OF_SCOPE: $TARGET not in scope"
    return 1
}

add_to_scope() {
    local TARGET="$1"
    local SCOPE_FILE="$2"
    
    if [ -z "$TARGET" ]; then
        echo "Error: Target required"
        return 1
    fi
    
    echo "$TARGET" >> "$SCOPE_FILE"
    echo "Added $TARGET to scope file: $SCOPE_FILE"
}

list_scope() {
    local SCOPE_FILE="$1"
    
    if [ ! -f "$SCOPE_FILE" ]; then
        echo "No scope file found: $SCOPE_FILE"
        return 1
    fi
    
    echo "=== Current Scope ==="
    while IFS= read -r line; do
        [[ "$line" =~ ^# ]] && continue
        [[ -z "$line" ]] && continue
        echo "  $line"
    done < "$SCOPE_FILE"
}

validate_batch() {
    local SCOPE_FILE="$1"
    shift
    local TARGETS=("$@")
    
    echo "=== Batch Scope Validation ==="
    
    for TARGET in "${TARGETS[@]}"; do
        if check_scope "$TARGET" "$SCOPE_FILE" 2>/dev/null; then
            echo "[IN] $TARGET"
        else
            echo "[OUT] $TARGET"
        fi
    done
}

if [ "$1" = "help" ] || [ "$1" = "-h" ]; then
    show_help
    exit 0
fi

if [ -z "$1" ]; then
    show_help
    exit 0
fi

COMMAND="$1"
shift

case "$COMMAND" in
    check|validate)
        check_scope "$1" "${2:-$SCOPE_FILE}"
        ;;
    add)
        add_to_scope "$1" "${2:-$SCOPE_FILE}"
        ;;
    list)
        list_scope "$1"
        ;;
    batch)
        validate_batch "$@"
        ;;
    *)
        check_scope "$COMMAND" "${1:-$SCOPE_FILE}"
        ;;
esac
