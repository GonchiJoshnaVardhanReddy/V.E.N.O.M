# V.E.N.O.M - Vulnerability Enumeration & Network Offensive Module

A comprehensive, agent-agnostic offensive security skill for full-spectrum vulnerability testing.

## Features

- **Full-Spectrum Testing**: Web applications, APIs, and infrastructure
- **5-Phase Methodology**: Recon → Scan → Attack → Document → Report
- **Real-Time Research**: Exa MCP integration for vulnerability research
- **Auto-Tool Execution**: Kali MCP for autonomous tool execution
- **Adaptive Context**: Configurable memory management
- **Multi-Format Reports**: Markdown, HTML, and JSON output
- **Strict Scope Validation**: Prevents out-of-scope testing

## Agent Compatibility

| Agent | Status |
|-------|--------|
| OpenCode | ✅ Full Support |
| Claude Code | ✅ Full Support |
| GitHub Copilot | ✅ Compatible |
| Codex CLI | ✅ Compatible |
| Antigravity | ✅ Compatible |
| Any MCP Agent | ✅ Compatible |

## Quick Start

### 1. Setup

```bash
# Clone or copy this skill to your skills directory
# For OpenCode: ~/.opencode/skills/
# For Claude Code: ~/.claude/skills/
# For Others: Check their documentation
```

### 2. Configure

```bash
# Kali MCP (for auto-execution)
npx -y @modelcontextprotocol/server-kali-tools

# Exa MCP (for vulnerability research)
npm install -g @exa/mcporter
mcporter config add exa https://mcp.exa.ai/mcp
```

### 3. Use

```
/bugbounty start example.com
/scope add *.example.com
/recon passive example.com
/scan web example.com
/attack sql https://api.example.com/endpoint
/report generate all
```

### 4. Smoke Test

```bash
bash scripts/smoke-test.sh all
```

## Directory Structure

```
V.E.N.O.M/
├── SKILL.md                    # Main skill documentation
├── README.md                   # This file
├── scripts/
│   ├── start.sh               # Engagement initialization
│   ├── context-manage.sh      # Context management
│   └── mcp-detect.sh          # MCP detection
├── modules/
│   ├── exa-search.sh          # Exa integration
│   ├── scope-validator.sh     # Scope checking
│   └── tech-fingerprint.sh    # Tech detection
├── templates/
│   ├── finding.md             # Finding template
│   ├── report.md              # Markdown report
│   ├── report.html            # HTML report
│   └── report.schema.json     # JSON schema
├── .context/
│   ├── config.yaml            # Default context config
│   ├── hot-memory.json        # Always loaded
│   ├── warm-memory.json       # Current phase
│   └── session-state.json     # Session data
├── references/
│   ├── commands.md            # Quick commands
│   ├── ports.md                # Common ports
│   └── cve-lookup.md          # CVE search patterns
└── phases/                    # Phase-specific guidance
```

## Context Management

| Level | Finding Buffer | Tool Output | Use Case |
|-------|---------------|-------------|----------|
| Compact | 3 | Summaries | Long sessions |
| Standard | 5 | Key results | Default |
| Extended | 10 | Detailed | Deep dive |
| Full | Unlimited | Everything | Critical |

Change context level:
```
/context level standard
/context level extended
```

## Commands

| Command | Description |
|---------|-------------|
| `/bugbounty start [target]` | Start new engagement |
| `/scope add [domain]` | Add to scope |
| `/recon passive [target]` | Passive recon |
| `/recon active [target]` | Active recon |
| `/scan ports [target]` | Port scan |
| `/scan web [target]` | Web scan |
| `/attack [type]` | Attack testing |
| `/doc add [finding]` | Document finding |
| `/report generate` | Generate report |
| `/search [query]` | Exa web search |
| `/context level [level]` | Change context |
| `/help` | Show help |

## Ethical Guidelines

⚠️ **IMPORTANT**: Only test targets you have explicit written authorization for.

- Always verify scope before testing
- Document all testing activities
- Report findings responsibly
- Never use findings for personal gain

## Contributing

This skill is designed to be extensible. To add:
- New attack vectors → Add to `phases/attack.md`
- New tools → Update `SKILL.md` commands
- New templates → Add to `templates/`

## License

MIT - Use responsibly and ethically.
