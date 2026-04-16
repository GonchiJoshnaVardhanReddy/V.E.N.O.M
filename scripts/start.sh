#!/bin/bash
# V.E.N.O.M. - Engagement Start Script
# Usage: ./start.sh [target] [scope-file]

set -e

TARGET="${1:-}"
SCOPE_FILE="${2:-}"

if [ -z "$TARGET" ]; then
    echo "Usage: ./start.sh [target] [scope-file]"
    echo ""
    echo "Example:"
    echo "  ./start.sh example.com scope.txt"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
ENGAGEMENT_DIR="$HOME/.venom/$TARGET"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

echo "=== V.E.N.O.M. - Starting Engagement ==="
echo "Target: $TARGET"
echo "Time: $TIMESTAMP"
echo ""

echo "[1/7] Creating directory structure..."
mkdir -p "$ENGAGEMENT_DIR"/{.context,.memory,recon,scans,findings,pocs,screenshots,reports}

echo "[2/7] Initializing context..."
"$SCRIPT_DIR/context-manage.sh" init "$TARGET" --context-dir "$ENGAGEMENT_DIR/.context"

echo "[3/7] Detecting MCP servers..."
MCP_OUTPUT=""
if MCP_OUTPUT="$(bash "$SCRIPT_DIR/mcp-detect.sh" </dev/null 2>&1)"; then
    MCP_STATUS=0
else
    MCP_STATUS=$?
fi
head -20 <<< "$MCP_OUTPUT"
if [ "$MCP_STATUS" -ne 0 ]; then
    echo "Warning: MCP detection failed (status $MCP_STATUS). Continuing..."
fi

echo "[4/7] Copying templates..."
cp -n "$SKILL_DIR/templates/"* "$ENGAGEMENT_DIR/" 2>/dev/null || true

echo "[5/7] Loading scope..."
if [ -f "$SCOPE_FILE" ]; then
    cp "$SCOPE_FILE" "$ENGAGEMENT_DIR/scope.txt"
    echo "Scope loaded from: $SCOPE_FILE"
else
    echo "# Enter scope domains (one per line)" > "$ENGAGEMENT_DIR/scope.txt"
    echo "# Example:" >> "$ENGAGEMENT_DIR/scope.txt"
    echo "# example.com" >> "$ENGAGEMENT_DIR/scope.txt"
    echo "# *.example.com" >> "$ENGAGEMENT_DIR/scope.txt"
    echo "Created empty scope.txt - please add targets"
fi

echo "[6/7] Creating engagement config..."
cat > "$ENGAGEMENT_DIR/engagement.yaml" << EOF
engagement:
  target: "$TARGET"
  start_time: "$TIMESTAMP"
  timezone: ""
  
scope:
  domains: []
  
hunting:
  phases:
    - recon
    - scan
    - attack
    - document
    - report
    
context:
  level: "standard"
  finding_buffer_size: 5
EOF

echo "[7/7] Creating memory files..."
cat > "$ENGAGEMENT_DIR/.memory/recon-summary.md" << EOF
# Reconnaissance Summary - $TARGET

## Start Time
$TIMESTAMP

## Discovered Assets
-

## Technology Stack
-

## Notes
-
EOF

cat > "$ENGAGEMENT_DIR/.memory/scan-summary.md" << EOF
# Scan Summary - $TARGET

## Start Time
$TIMESTAMP

## Open Ports
-

## Services
-

## Vulnerabilities
-

## Notes
-
EOF

cat > "$ENGAGEMENT_DIR/.memory/attack-summary.md" << EOF
# Attack Summary - $TARGET

## Start Time
$TIMESTAMP

## Findings
-

## Exploited
-

## Notes
-
EOF

cat > "$ENGAGEMENT_DIR/.memory/finding-index.json" << EOF
{
  "version": "1.0",
  "engagement": "$TARGET",
  "created": "$TIMESTAMP",
  "findings": []
}
EOF

echo ""
echo "=== Engagement Ready ==="
echo "Location: $ENGAGEMENT_DIR"
echo ""
echo "Next steps:"
echo "  1. Add scope: /scope add example.com"
echo "  2. Start recon: /recon passive $TARGET"
echo ""
echo "To resume later:"
echo "  /bugbounty resume $TARGET"
