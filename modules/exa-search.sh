#!/bin/bash
# Bug Bounty Hunter - Exa Search Integration
# Usage: ./exa-search.sh [mode] [query]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
    cat << EOF
Bug Bounty Hunter - Exa Search Integration

Usage: ./exa-search.sh [mode] [query]

Modes:
    web [query]              Web search for vulnerability info
    code [query]             Search for exploit code examples
    cve [product] [version]  Lookup CVEs for specific product/version
    vuln [vulnerability]     Get vulnerability details and exploits
    auto [tech]               Auto-research detected technology

Examples:
    ./exa-search.sh web "SQL injection bypass techniques 2026"
    ./exa-search.sh code "XSS payload obfuscation"
    ./exa-search.sh cve "Apache" "2.4.49"
    ./exa-search.sh vuln "Log4j RCE"
    ./exa-search.sh auto "nginx 1.18.0"
EOF
}

check_exa() {
    if ! command -v mcporter &> /dev/null; then
        echo "Error: mcporter not found. Exa MCP not installed."
        echo ""
        echo "To install Exa MCP:"
        echo "  npm install -g @exa/mcporter"
        echo "  mcporter config add exa https://mcp.exa.ai/mcp"
        return 1
    fi
    
    if ! mcporter list 2>/dev/null | grep -q "exa"; then
        echo "Warning: Exa MCP not configured."
        echo "Run: mcporter config add exa https://mcp.exa.ai/mcp"
        return 1
    fi
    
    return 0
}

web_search() {
    QUERY="$1"
    if [ -z "$QUERY" ]; then
        echo "Error: Query required"
        echo "Usage: ./exa-search.sh web [query]"
        return 1
    fi
    
    echo "Searching web for: $QUERY"
    echo "---"
    
    mcporter call "exa.web_search_exa(query: \"$QUERY\", numResults: 8)" 2>/dev/null || \
    mcporter call "exa.web_search_exa --query '$QUERY' --numResults 8" 2>/dev/null || \
    echo "Fallback: Manual search required"
    echo ""
    echo "Manual search URL:"
    echo "https://www.google.com/search?q=$(echo "$QUERY" | sed 's/ /+/g')"
}

code_search() {
    QUERY="$1"
    if [ -z "$QUERY" ]; then
        echo "Error: Query required"
        echo "Usage: ./exa-search.sh code [query]"
        return 1
    fi
    
    echo "Searching code for: $QUERY"
    echo "---"
    
    mcporter call "exa.get_code_context_exa(query: \"$QUERY\", tokensNum: 5000)" 2>/dev/null || \
    mcporter call "exa.get_code_context_exa --query '$QUERY' --tokensNum 5000" 2>/dev/null || \
    echo "Fallback: Manual search required"
    echo ""
    echo "Manual code search URL:"
    echo "https://github.com/search?q=$(echo "$QUERY" | sed 's/ /+/g')"
}

cve_lookup() {
    PRODUCT="$1"
    VERSION="$2"
    
    if [ -z "$PRODUCT" ]; then
        echo "Error: Product required"
        echo "Usage: ./exa-search.sh cve [product] [version]"
        return 1
    fi
    
    QUERY="$PRODUCT"
    if [ -n "$VERSION" ]; then
        QUERY="$PRODUCT $VERSION CVE"
    else
        QUERY="$PRODUCT CVE vulnerabilities"
    fi
    
    echo "Looking up CVEs for: $PRODUCT $VERSION"
    echo "---"
    
    web_search "$QUERY"
    
    echo ""
    echo "Additional resources:"
    echo "- NVD: https://nvd.nist.gov/vuln/search/results?query=$PRODUCT"
    echo "- CVE: https://cve.mitre.org/cgi-bin/cvekey.cgi?keyword=$PRODUCT"
    echo "- Exploit-DB: https://www.exploit-db.com/search?cve=&description=$PRODUCT"
}

vuln_search() {
    VULN="$1"
    if [ -z "$VULN" ]; then
        echo "Error: Vulnerability name required"
        echo "Usage: ./exa-search.sh vuln [vulnerability]"
        return 1
    fi
    
    echo "Researching vulnerability: $VULN"
    echo "---"
    
    echo "=== Description & Details ==="
    web_search "$VULN vulnerability details"
    
    echo ""
    echo "=== Exploits & POCs ==="
    code_search "$VULN exploit POC"
    
    echo ""
    echo "=== Testing Techniques ==="
    web_search "$VULN testing methodology detection"
    
    echo ""
    echo "Reference URLs:"
    echo "- https://owasp.org/www-project-web-security-testing-guide/"
    echo "- https://portswigger.net/web-security/"
    echo "- https://www.exploit-db.com/"
}

auto_research() {
    TECH="$1"
    if [ -z "$TECH" ]; then
        echo "Error: Technology required"
        echo "Usage: ./exa-search.sh auto [technology]"
        return 1
    fi
    
    echo "=== Auto-Research for: $TECH ==="
    echo ""
    
    echo "[1/4] CVE Lookup..."
    cve_lookup "$TECH"
    
    echo ""
    echo "[2/4] Known Vulnerabilities..."
    web_search "$TECH security vulnerabilities"
    
    echo ""
    echo "[3/4] Exploit Code..."
    code_search "$TECH exploit"
    
    echo ""
    echo "[4/4] Security Hardening..."
    web_search "$TECH security hardening best practices"
}

main() {
    MODE="${1:-}"
    if [ "$#" -gt 0 ]; then
        shift
    fi

    case "$MODE" in
        web|code|cve|vuln|auto)
            if ! check_exa; then
                return 1
            fi
            ;;
        help|-h|--help|"")
            show_help
            return 0
            ;;
        *)
            echo "Unknown mode: $MODE"
            show_help
            return 1
            ;;
    esac

    case "$MODE" in
        web)    web_search "$@" ;;
        code)   code_search "$@" ;;
        cve)    cve_lookup "$@" ;;
        vuln)   vuln_search "$@" ;;
        auto)   auto_research "$@" ;;
    esac
}

main "$@"
