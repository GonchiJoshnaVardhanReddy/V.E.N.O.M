#!/bin/bash
# Bug Bounty Hunter - Scope Validator
# Usage: ./scope-validator.sh [target] [scope-file]

set -e

DEFAULT_SCOPE_FILE="scope.txt"

show_help() {
    cat << EOF
Bug Bounty Hunter - Scope Validator

Usage: ./scope-validator.sh [target] [scope-file]

Batch Usage: ./scope-validator.sh batch [--scope <scope-file>] <targets...>

Validates if a target is within the defined scope.
Exit codes:
    0 = In scope
    1 = Out of scope
    2 = Ambiguous / needs confirmation

Examples:
    ./scope-validator.sh api.example.com scope.txt
    echo $?  # Check result
EOF
}

is_subdomain_of() {
    local TARGET="$1"
    local DOMAIN="$2"

    case "$TARGET" in
        *."$DOMAIN") return 0 ;;
        *) return 1 ;;
    esac
}

is_domain_or_subdomain() {
    local TARGET="$1"
    local DOMAIN="$2"

    if [ "$TARGET" = "$DOMAIN" ]; then
        return 0
    fi

    is_subdomain_of "$TARGET" "$DOMAIN"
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
        if [[ "$SCOPE_ENTRY" == \*\.* ]]; then
            WILDCARD_DOMAIN="${SCOPE_ENTRY#*.}"
            if is_subdomain_of "$TARGET" "$WILDCARD_DOMAIN"; then
                echo "IN_SCOPE: Wildcard match ($SCOPE_ENTRY)"
                return 0
            fi
        else
            # Domain or subdomain match (example.com matches api.example.com)
            if is_domain_or_subdomain "$TARGET" "$SCOPE_ENTRY"; then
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
    
    if [ "${#TARGETS[@]}" -eq 0 ]; then
        echo "Error: No batch targets provided"
        return 2
    fi

    if [ ! -f "$SCOPE_FILE" ]; then
        echo "Error: Scope file not found: $SCOPE_FILE"
        return 2
    fi
    
    echo "=== Batch Scope Validation ==="
    local OVERALL_STATUS=0
    
    for TARGET in "${TARGETS[@]}"; do
        local CHECK_STATUS=0
        if check_scope "$TARGET" "$SCOPE_FILE" 2>/dev/null; then
            echo "[IN] $TARGET"
        else
            CHECK_STATUS=$?
            echo "[OUT] $TARGET"
        fi
        if [ "$CHECK_STATUS" -gt "$OVERALL_STATUS" ]; then
            OVERALL_STATUS="$CHECK_STATUS"
        fi
    done
    
    return "$OVERALL_STATUS"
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
        TARGET="$1"
        SCOPE_FILE="${2:-$DEFAULT_SCOPE_FILE}"
        check_scope "$TARGET" "$SCOPE_FILE"
        ;;
    add)
        TARGET="$1"
        SCOPE_FILE="${2:-$DEFAULT_SCOPE_FILE}"
        add_to_scope "$TARGET" "$SCOPE_FILE"
        ;;
    list)
        SCOPE_FILE="${1:-$DEFAULT_SCOPE_FILE}"
        list_scope "$SCOPE_FILE"
        ;;
    batch)
        SCOPE_FILE="$DEFAULT_SCOPE_FILE"
        if [ "$1" = "--scope" ]; then
            if [ -z "$2" ]; then
                echo "Error: --scope requires a scope file"
                exit 2
            fi
            SCOPE_FILE="$2"
            shift 2
        elif [ -n "$1" ] && [ -f "$1" ]; then
            SCOPE_FILE="$1"
            shift
        fi
        validate_batch "$SCOPE_FILE" "$@"
        ;;
    *)
        TARGET="$COMMAND"
        SCOPE_FILE="${1:-$DEFAULT_SCOPE_FILE}"
        check_scope "$TARGET" "$SCOPE_FILE"
        ;;
esac
