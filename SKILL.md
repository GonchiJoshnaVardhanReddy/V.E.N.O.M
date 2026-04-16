---
name: V.E.N.O.M
description: "Vulnerability Enumeration & Network Offensive Module - A comprehensive offensive security skill for full-spectrum testing (Web, API, Infrastructure), real-time vulnerability research via Exa MCP, autonomous tool execution via Kali MCP, adaptive context management, and multi-format reporting. Agent-agnostic: works with OpenCode, Claude Code, Copilot, Codex, Antigravity, and any MCP-compatible agent."
risk: high
source: custom
author: user-built
date_added: "2026-04-14"
---

# V.E.N.O.M - Vulnerability Enumeration & Network Offensive Module

## Purpose

Full-spectrum offensive security tool covering reconnaissance, scanning, exploitation, and reporting for web applications, APIs, and infrastructure. Integrates real-time vulnerability research and autonomous tool execution.

## Agent Compatibility

```
✓ OpenCode      ✓ Claude Code      ✓ GitHub Copilot
✓ Codex CLI     ✓ Antigravity      ✓ Any MCP-compatible AI agent
```

This skill uses standard Markdown documentation that any AI agent can read and follow. All tool commands are documented for manual execution or MCP integration.

---

## Prerequisites

### Required
- Written authorization for target(s)
- Network access to targets
- Basic networking knowledge

### Optional (for auto-execution)
- Kali Linux with tools installed
- Kali MCP server configured
- Exa MCP for vulnerability research

---

## Quick Start

```
1. /bugbounty start [target]     # Start new engagement
2. /bugbounty scope [domains]     # Define scope
3. /bugbounty config              # Configure preferences
4. /bugbounty recon               # Begin reconnaissance
5. /bugbounty scan                # Scan discovered assets
6. /bugbounty attack             # Test vulnerabilities
7. /bugbounty report             # Generate report
```

---

## Configuration

### Default Settings

```yaml
# Saved to ~/.bugbounty/config.yaml or engagement folder
context:
  level: "standard"               # compact|standard|extended|full
  finding_buffer_size: 5           # Max findings in context
  tool_output_retention: "key"    # summary|key|detailed|all
  phase_history_count: 2          # Phases to remember
  auto_save: true
  auto_summary: true
  summary_threshold: 50            # Lines before auto-summary

scope:
  strict_validation: true          # Always validate targets
  warn_out_of_scope: true

execution:
  mode: "hybrid"                  # auto|commands|hybrid|guide
  kali_mcp_auto: true             # Use Kali MCP when available

research:
  exa_auto_search: true           # Auto-research vulnerabilities
  exa_search_depth: "deep"        # fast|auto|deep
  cve_lookup: true                # Look up CVEs for found tech

reporting:
  format: "ask"                   # ask|markdown|html|json|all
  verbosity: "adaptive"            # minimal|standard|detailed|verbose|adaptive
  save_location: "ask"            # ask|local|git|both

hunting:
  phases: ["recon", "scan", "attack", "document", "report"]
  timezone: "ask"
```

### Change Context Level

```
/context level compact    # 3 findings, summaries only
/context level standard  # 5 findings, key results (default)
/context level extended  # 10 findings, detailed results
/context level full     # Unlimited everything
```

---

## Directory Structure

```
~/.bugbounty/[target]/
├── .context/
│   ├── config.yaml              # Per-engagement config
│   ├── hot-memory.json          # Always in context
│   ├── warm-memory.json         # Current phase data
│   └── session-state.json       # Resume info
├── .memory/
│   ├── recon-summary.md
│   ├── scan-summary.md
│   ├── attack-summary.md
│   └── finding-index.json
├── recon/
│   ├── subdomains.txt
│   ├── tech-fingerprint.json
│   ├── emails.txt
│   ├── github-repos.txt
│   └── screenshots/
├── scans/
│   ├── nmap-results.xml
│   ├── nuclei-findings.json
│   ├── dir-enum/
│   └── screenshots/
├── findings/
│   ├── VENOM-[NNN]-[severity]-[type].md
│   └── pocs/
│       ├── VENOM-[NNN]-[severity]-[type]-poc.py
│       ├── VENOM-[NNN]-[severity]-[type]-request.txt
│       └── VENOM-[NNN]-[severity]-[type]-response.txt
├── screenshots/
│   └── VENOM-[NNN]-[severity]-[type]-[description].png
└── reports/
    ├── report.md
    ├── report.html
    └── report.json
```
Format: VENOM-[NNN]-[severity]-[type] (NNN is zero-padded 3-digit, severity lowercase, type lowercase slug).

---

## Core Workflow

### Phase 1: Reconnaissance

```bash
# Passive Recon (No direct interaction)
bugbounty> /recon passive [target]

# Passive OSINT
- WHOIS lookups
- DNS enumeration (A, AAAA, MX, NS, TXT, CNAME)
- Subdomain discovery (crt.sh, VirusTotal, DNSdumpster)
- Email harvesting (theHarvester, Hunter.io)
- GitHub reconnaissance (search for secrets, configs)

# Active Recon (Direct interaction - in scope only)
bugbounty> /recon active [target]

- Subdomain enumeration (subfinder, amass, ffuf)
- Port scanning (nmap - top ports)
- Technology fingerprinting (whatweb, wappalyzer)
- Wayback data (gau, waybackurls)
- S3 bucket discovery
```

### Phase 2: Scanning & Enumeration

```bash
bugbounty> /scan [target]

# Port Scanning
- Full port scan (nmap -p-)
- Service enumeration
- OS detection

# Web Scanning
- Directory enumeration (gobuster, ffuf)
- Vulnerability scan (nuclei, nikto)
- JS analysis (LinkFinder, SecretFinder)

# API Scanning
- Endpoint discovery
- Parameter enumeration
- Method testing
```

### Phase 3: Attack & Exploitation

```bash
bugbounty> /attack [finding-id]

# Based on detected vulnerabilities:
# - SQL Injection (sqlmap)
# - XSS (manual + XSStrike)
# - SSRF (custom payloads)
# - IDOR (parameter manipulation)
# - Auth bypass (JWT, session)
# - API vulnerabilities
# - Cloud misconfigs
```

### Phase 4: Documentation

```bash
bugbounty> /doc add [finding-id]

# Document in real-time:
# - Finding details
# - Steps to reproduce
# - Impact assessment
# - POC generation
# - Screenshot evidence
```

### Phase 5: Reporting

```bash
bugbounty> /report generate

# Generates:
# - Markdown report (default)
# - HTML report (styled)
# - JSON report (for integrations)

# /report save [format] [location]
```

---

## Kali MCP Integration

### Auto-Detection Flow

```
1. Load skill
2. Check for Kali MCP
   ├── Found: Use auto-execution
   ├── Not found:
   │   ├── Ask to continue without MCP
   │   ├── Ask to install MCP
   │   └── Exit option
```

### Available Tools (Kali MCP)

| Tool | Purpose |
|------|---------|
| `nmap` | Port scanning, service detection |
| `sqlmap` | SQL injection testing |
| `gobuster` | Directory/file enumeration |
| `ffuf` | Fuzzing, subdomain brute force |
| `nuclei` | Vulnerability scanning |
| `subfinder` | Subdomain enumeration |
| `amass` | Asset discovery |
| `nikto` | Web server scanning |
| `hydra` | Password brute forcing |
| `jq` | JSON processing |

### Manual Mode (No MCP)

When Kali MCP is unavailable, commands are exported for manual execution:

```
bugbounty> /commands export nmap

# Output:
# nmap -p- -sV -oA ~/bugbounty/target/scans/nmap-full target.com
#
# Run this command and share the output.
```

---

## Exa MCP Integration

### Auto-Research Triggers

| Trigger | Exa Search |
|---------|------------|
| Tech detected | CVE lookup for version |
| Port 22 open | SSH exploit patterns |
| Port 3306 open | MySQL vulnerabilities |
| Port 443 | SSL/TLS misconfigs |
| `/admin` found | Common admin bypasses |
| `/api/` found | API vulnerability patterns |
| Version detected | Latest CVEs, exploits |
| Error found | Error-based injection |

### Manual Research

```bash
bugbounty> /search "CVE for Apache Struts 2.5"
bugbounty> /search "OAuth 2.0 vulnerability 2026"
bugbounty> /search "AWS S3 bucket privilege escalation"
bugbounty> /searchcode "SQL injection bypass techniques"
```

---

## Scope Validator

### Validation Rules

```
1. Before ANY testing:
   - Check if target in scope
   - Block out-of-scope targets
   - Confirm with user if ambiguous

2. Scope formats supported:
   - Domain: example.com
   - Wildcard: *.example.com
   - URL: https://api.example.com
   - CIDR: 192.168.1.0/24 (if allowed)
```

### Commands

```
/scope add example.com
/scope add *.example.com
/scope list
/scope validate [target]
/scope check [target]
```

---

## Context Management

### Context Levels

| Level | Finding Buffer | Tool Output | Phase History |
|-------|--------------|-------------|---------------|
| Compact | 3 | Summaries | 1 phase |
| Standard | 5 | Key results | 2 phases |
| Extended | 10 | Detailed | 3 phases |
| Full | Unlimited | Everything | All |

### Context Commands

```
/context level [level]     # Change context level
/context summary           # Show current context
/context clear             # Clear to hot memory
/context save              # Force save to disk
/context load findings      # Load findings from disk
/context buffer show       # Show finding buffer
/context buffer clear      # Clear finding buffer
/context reset             # Full reset
```

### Memory Layers

```
Layer 0: HOT (Always in context)
├── Current task
├── Active target + scope
├── Current finding
└── Next action

Layer 1: WARM (Adjustable)
├── Finding buffer
├── Recent commands
├── Phase progress
└── Tech summary

Layer 2: COLD (On disk)
├── Phase summaries
├── All findings
├── Raw tool output
└── Screenshots

Layer 3: ARCHIVE (External)
├── Previous reports
├── Vulnerability patterns
└── Exploit library
```

---

## Finding Documentation

### Finding Template

```markdown
# Finding: VENOM-[NNN]-[severity]-[type]
Format: VENOM-001-critical-sqli (NNN zero-padded 3-digit, severity lowercase, type lowercase slug).

## Summary
[One sentence description]

## Severity
Critical | High | Medium | Low | Informational

## Affected Target
[URL/Host]

## Description
[Detailed explanation]

## Steps to Reproduce
1. [Step 1]
2. [Step 2]
3. [Step 3]

## Impact
[Business/technical impact]

## Proof of Concept
```[request]
[HTTP request]
```

```[response]
[HTTP response]
```

## Remediation
[How to fix]

## References
- [Link 1]
- [Link 2]

## Screenshots
![Target URL](../screenshots/VENOM-001-critical-sqli-target-url.png)
![Vulnerability Demonstration](../screenshots/VENOM-001-critical-sqli-vuln-demo.png)
![Impact](../screenshots/VENOM-001-critical-sqli-impact.png)
```

### Severity Ratings

| Rating | Description | Response Time |
|--------|-------------|---------------|
| Critical | RCE, data breach, auth bypass | Immediate |
| High | SQLi, XSS, SSRF, IDOR | 24-48 hours |
| Medium | Auth flaws, information disclosure | 1 week |
| Low | Minor XSS, CSRF | 1 month |
| Informational | Best practices | 3 months |

---

## Reporting

### Report Structure

```bash
# Generate all formats
/report generate all

# Generate specific format
/report generate markdown
/report generate html
/report generate json

# Save with options
/report save ask              # Ask location each time
/report save local ~/reports  # Local folder
/report save git              # Git repository
/report save both             # Both options
```

### JSON Schema

```json
{
  "engagement": {
    "target": "example.com",
    "start_date": "2026-04-14T09:00:00Z",
    "end_date": "2026-04-16T09:00:00Z",
    "duration": "48 hours",
    "tester": "Security Researcher",
    "scope": ["*.example.com", "api.example.com"],
    "program_type": "public"
  },
  "findings": [
    {
      "id": "VENOM-001-critical-sqli",
      "title": "SQL Injection in /api/users",
      "severity": "critical",
      "target": {
        "url": "https://api.example.com/users",
        "parameter": "id"
      },
      "description": "...",
      "steps_to_reproduce": ["..."],
      "impact": "...",
      "remediation": "...",
      "poc": {
        "request": "...",
        "response": "..."
      },
      "references": ["..."]
    }
  ],
  "statistics": {
    "total": 5,
    "by_severity": {
      "critical": 1,
      "high": 2,
      "medium": 1,
      "low": 1,
      "informational": 0
    },
    "by_type": {
      "sqli": 1,
      "xss": 2,
      "idor": 1,
      "misconfig": 1
    }
  }
}
```

---

## OWASP Top 10 (2021) Coverage

| Vulnerability | Testing Methods |
|--------------|-----------------|
| A01: Broken Access Control | IDOR, privilege escalation, mass assignment |
| A02: Cryptographic Failures | Data exposure, weak encryption detection |
| A03: Injection | SQLi, XSS, Command Injection, XXE |
| A04: Insecure Design | Business logic flaws, rate limiting |
| A05: Security Misconfiguration | Headers, defaults, error handling |
| A06: Vulnerable Components | Version detection, CVE lookup |
| A07: Auth Failures | Brute force, session fixation, JWT flaws |
| A08: Data Integrity Failures | Deserialization, CI/CD injection |
| A09: Logging Failures | SSRF, injection detection |
| A10: SSRF | URL validation bypass, cloud metadata |

---

## Common Attack Vectors

### Web Application

| Vector | Tools | Commands |
|--------|-------|----------|
| SQL Injection | sqlmap, manual | `sqlmap -u URL --batch` |
| XSS | XSStrike, manual | Reflected, Stored, DOM |
| LFI/RFI | ffuf, manual | `../../etc/passwd` |
| RCE | nc, bash | Reverse shell payloads |
| SSRF | manual | `http://169.254.169.254/` |
| XXE | Burp, manual | XXE payload testing |
| IDOR | manual | ID enumeration |
| CSRF | manual | CSRF token bypass |

### API Testing

| Endpoint | Methods | Tests |
|----------|---------|-------|
| `/api/v*/users` | GET, POST | Auth, IDOR, mass assignment |
| `/api/v*/auth` | POST | Brute force, OTP bypass |
| `/api/v*/admin` | GET, POST, DELETE | Access control |
| GraphQL | Query, Mutation | Introspection, depth limiting |

### Infrastructure

| Service | Ports | Tests |
|---------|-------|-------|
| SSH | 22 | Brute force, key auth |
| SMTP | 25, 587 | User enum, relay |
| DNS | 53 | Zone transfer, subdomain takeover |
| SMB | 445 | Null sessions, enum |
| Redis | 6379 | Auth bypass, RCE |
| AWS | 443 | IAM misconfigs, S3 access |

---

## Ethical Guidelines

### Legal Requirements
- Verify written authorization
- Stay within defined scope
- Document all testing activities
- Report all findings to owner

### Professional Conduct
- Work ethically with integrity
- Respect privacy
- Avoid unnecessary system damage
- Execute only planned tests
- Never use findings for personal gain

### Scope Violation Handling
```
If target NOT in scope:
1. STOP immediately
2. Log attempted target
3. Inform user
4. Continue with in-scope targets only
```

---

## Troubleshooting

### Scans Blocked
```
1. Use slower scan rates
2. Try different scanning techniques
3. Use proxy or VPN
4. Fragment packets
5. Spread scans over time
```

### Exploits Failing
```
1. Verify target vulnerability exists
2. Check payload compatibility
3. Adjust exploit parameters
4. Try alternative exploits
5. Research latest bypass techniques via Exa
```

### MCP Unavailable
```
1. Check MCP server status
2. Verify configuration
3. Use command export mode
4. Follow manual setup guide
```

---

## Context Management Reference

### Auto-Save Triggers
- After each tool execution
- After each finding documented
- At phase completion
- On context warning (>80% full)

### Auto-Summarize Triggers
- Tool output > 50 lines
- Finding details > 20 lines
- Phase summary > 30 lines

### Context Reset Points
- New engagement start
- Phase transition
- Major finding discovery
- User request

---

## File Reference

| File | Purpose |
|------|---------|
| `SKILL.md` | Main skill documentation |
| `scripts/start.sh` | Engagement initialization |
| `scripts/mcp-detect.sh` | Kali MCP detection |
| `scripts/context-manage.sh` | Context operations |
| `templates/finding.md` | Finding template |
| `templates/report.md` | Markdown report |
| `templates/report.html` | HTML report |
| `templates/report.schema.json` | JSON report schema |
| `modules/scope-validator.sh` | Scope checking |
| `modules/exa-search.sh` | Exa integration |
| `modules/tech-fingerprint.sh` | Tech detection |
| `references/commands.md` | Quick command reference |
| `references/ports.md` | Common ports reference |
| `references/cve-lookup.md` | CVE search patterns |

---

## Quick Command Reference

```
/bugbounty start [target]      # Start engagement
/bugbounty scope [domains]     # Set scope
/bugbounty config             # View/configure settings
/bugbounty status             # Current state

/recon passive [target]       # Passive reconnaissance
/recon active [target]        # Active reconnaissance
/recon github [org]           # GitHub recon

/scan ports [target]          # Port scan
/scan web [target]            # Web scan
/scan nuclei [target]         # Nuclei scan
/scan dir [target]            # Directory enumeration

/attack sql [url]             # SQL injection test
/attack xss [url]             # XSS test
/attack ssrf [url]            # SSRF test
/attack idor [url]            # IDOR test
/attack auth [target]         # Auth testing

/doc add [finding]            # Document finding
/doc poc [finding]            # Generate POC
/doc screenshot              # Capture screenshot

/report generate [format]     # Generate report
/report save [location]       # Save report
/report preview              # Preview report

/search [query]               # Exa web search
/searchcode [query]           # Exa code search

/context level [level]        # Change context
/context summary              # Show context
/context save                 # Save to disk
/context load [type]          # Load from disk
/context clear                # Clear warm memory

/scope add [domain]          # Add to scope
/scope list                   # List scope
/scope validate [target]      # Check scope

/help                        # Show all commands
/help [command]              # Help for specific command
```

---

## Session State

### Resume Command
```
/bugbounty resume [target]
# Loads:
# - Session state from .context/session-state.json
# - Phase summaries from .memory/
# - Finding index
# - User confirmation before resuming
```

### Session End
```
/bugbounty end
# Saves:
# - All findings to disk
# - Phase summaries
# - Final report
# - Clears session state
```

---

## Using This Skill

This skill works with any AI agent that can:
1. Read and follow Markdown instructions
2. Execute shell commands
3. Read/write files
4. Use MCP tools (if available)

For agents with Kali MCP integration:
- Tools are executed automatically when detected
- Commands are still logged for reference

For agents without MCP:
- Commands are exported for manual execution
- Results can be pasted back for analysis

---

*Built for ethical security researchers with proper authorization.*
