#!/bin/bash
# Bug Bounty Hunter - Technology Fingerprinting
# Usage: ./tech-fingerprint.sh [url]

set -e

URL="$1"

show_help() {
    cat << EOF
Bug Bounty Hunter - Technology Fingerprinting

Usage: ./tech-fingerprint.sh [url]

Detects technologies used by a web application.

Examples:
    ./tech-fingerprint.sh https://example.com
    echo \$?  # Check result
EOF
}

if [ -z "$URL" ]; then
    show_help
    exit 1
fi

echo "=== Technology Fingerprint: $URL ==="
echo ""

# Common headers to check
echo "[1/5] Analyzing HTTP Headers..."
HEADERS=$(curl -sI "$URL" 2>/dev/null)
echo "$HEADERS" | grep -iE "(server|x-powered-by|x-aspnet-version|x-generator|via|strict-transport-security|content-security-policy)" || echo "  No interesting headers found"

echo ""
echo "[2/5] Analyzing HTML for tech indicators..."
HTML=$(curl -sL "$URL" 2>/dev/null)

# Framework indicators
FRAMEWORKS=(
    "WordPress"
    "Drupal"
    "Joomla"
    "React"
    "Vue"
    "Angular"
    "jQuery"
    "Bootstrap"
    "Tailwind"
    "Laravel"
    "Django"
    "Flask"
    "Rails"
    "Express"
    "Spring"
    "Next.js"
    "Nuxt"
    "Gatsby"
    "PHP"
    "ASP.NET"
    "Node.js"
)

echo "  Detected frameworks/libraries:"
for FRAMEWORK in "${FRAMEWORKS[@]}"; do
    if echo "$HTML" | grep -qi "$FRAMEWORK"; then
        echo "    - $FRAMEWORK"
    fi
done

echo ""
echo "[3/5] Checking meta tags..."
META=$(echo "$HTML" | grep -iE '<meta name="[^"]*" content="[^"]*"' | head -10)
if [ -n "$META" ]; then
    echo "  $META"
else
    echo "  No specific meta tags found"
fi

echo ""
echo "[4/5] Checking JavaScript files..."
JS_FILES=$(echo "$HTML" | grep -oE 'src="[^"]*\.js[^"]*"' | sed 's/src="//g; s/"//g' | head -10)
if [ -n "$JS_FILES" ]; then
    echo "  JavaScript files found:"
    echo "$JS_FILES" | while read -r js; do
        echo "    - $js"
    done
else
    echo "  No external JS files detected"
fi

echo ""
echo "[5/5] Version detection..."
# Check for version numbers in common locations
VERSIONS=$(echo "$HTML" | grep -oE '(version[:\s="\-]+[0-9]+\.[0-9]+[^"<\s]*)' | head -5)
if [ -n "$VERSIONS" ]; then
    echo "  Possible versions found:"
    echo "$VERSIONS" | while read -r v; do
        echo "    - $v"
    done
else
    echo "  No explicit versions found in HTML"
fi

echo ""
echo "=== Fingerprint Complete ==="
echo ""
echo "Manual checks:"
echo "  - whatweb $URL"
echo "  - wappalyzer $URL"
echo "  - BuiltWith: https://builtwith.com/?$URL"
echo "  - Wappalyzer: https://www.wappalyzer.com/lookup/$URL"
