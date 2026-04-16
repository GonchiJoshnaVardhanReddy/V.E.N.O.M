#!/bin/bash
# V.E.N.O.M. - Kali MCP Detection Script
# Usage: ./mcp-detect.sh

set -e

echo "=== Kali MCP Detection ==="
echo ""

check_kali_mcp() {
    echo "Checking for Kali MCP..."
    
    if command -v mcporter &> /dev/null; then
        echo "[+] mcporter found"
        
        if mcporter list 2>/dev/null | grep -q "kali"; then
            echo "[+] Kali MCP server detected"
            KALI_MCP_AVAILABLE=true
        else
            echo "[-] Kali MCP not in mcporter list"
            KALI_MCP_AVAILABLE=false
        fi
    else
        echo "[-] mcporter not found"
        KALI_MCP_AVAILABLE=false
    fi
    
    if command -v npx &> /dev/null; then
        echo "[+] npx found (for skills)"
    fi
    
    echo ""
}

check_tools() {
    echo "Checking for tools..."
    
    TOOLS=("nmap" "sqlmap" "gobuster" "ffuf" "nuclei" "subfinder" "amass" "nikto" "hydra" "jq")
    
    for tool in "${TOOLS[@]}"; do
        if command -v "$tool" &> /dev/null; then
            VERSION=$("$tool" --version 2>&1 | head -1 || echo "installed")
            echo "[+] $tool: $VERSION"
        else
            echo "[-] $tool: not found"
        fi
    done
    
    echo ""
}

check_exa_mcp() {
    echo "Checking for Exa MCP..."
    
    if command -v mcporter &> /dev/null; then
        if mcporter list 2>/dev/null | grep -q "exa"; then
            echo "[+] Exa MCP detected"
            EXA_MCP_AVAILABLE=true
        else
            echo "[-] Exa MCP not in mcporter list"
            EXA_MCP_AVAILABLE=false
        fi
    else
        echo "[-] mcporter not found (Exa MCP requires it)"
        EXA_MCP_AVAILABLE=false
    fi
    
    echo ""
}

install_kali_mcp() {
    echo "=== Kali MCP Installation Guide ==="
    echo ""
    echo "Option 1: Using npx (Recommended)"
    echo "  npx @modelcontextprotocol/server-kali-tools"
    echo ""
    echo "Option 2: Using Docker"
    echo "  docker pull kalilinux/kali-bleeding-edge"
    echo "  docker run -it kalilinux/kali-bleeding-edge"
    echo ""
    echo "Option 3: Install Kali Linux"
    echo "  https://www.kali.org/docs/installation/"
    echo ""
    echo "After installation, configure in your AI agent's MCP settings:"
    echo ""
    echo "  For Claude Code:"
    echo "  claude mcp add kali \"npx -y @modelcontextprotocol/server-kali-tools\""
    echo ""
    echo "  For OpenCode:"
    echo "  Add to .opencode/mcp.json:"
    echo '  {'
    echo '    "mcpServers": {'
    echo '      "kali": {'
    echo '        "command": "npx",'
    echo '        "args": ["-y", "@modelcontextprotocol/server-kali-tools"]'
    echo '      }'
    echo '    }'
    echo '  }'
    echo ""
}

install_exa_mcp() {
    echo "=== Exa MCP Installation ==="
    echo ""
    echo "1. Install mcporter if not already installed:"
    echo "   npm install -g @exa/mcporter"
    echo ""
    echo "2. Add Exa MCP server:"
    echo "   mcporter config add exa https://mcp.exa.ai/mcp"
    echo ""
    echo "3. Verify installation:"
    echo "   mcporter list"
    echo ""
}

main() {
    check_kali_mcp
    check_tools
    check_exa_mcp
    
    echo "=== Summary ==="
    echo "Kali MCP: $KALI_MCP_AVAILABLE"
    echo "Exa MCP: $EXA_MCP_AVAILABLE"
    echo ""
    
    if [ "$KALI_MCP_AVAILABLE" = "false" ]; then
        echo "Would you like to see installation instructions? (y/n)"
        read -r response
        if [ "$response" = "y" ]; then
            install_kali_mcp
        fi
    fi
    
    if [ "$EXA_MCP_AVAILABLE" = "false" ]; then
        echo "Would you like to see Exa MCP installation instructions? (y/n)"
        read -r response
        if [ "$response" = "y" ]; then
            install_exa_mcp
        fi
    fi
}

main
