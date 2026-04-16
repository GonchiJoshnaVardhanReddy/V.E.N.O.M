# Phase 4: Documentation

## Objectives
- Document all findings in detail
- Generate proof of concepts
- Capture evidence
- Assess impact and severity

## Finding Documentation

### Template
Use the finding template:
```
findings/
└── VENOM-[NNN]-[severity]-[type].md
```

### Required Fields

1. **Summary** (1 sentence)
2. **Severity** (Critical/High/Medium/Low/Informational)
3. **Affected Target** (URL, Host, Path, Parameter)
4. **Description** (Detailed explanation)
5. **Steps to Reproduce** (Numbered list)
6. **Impact** (Business/technical)
7. **Proof of Concept** (Request/Response)
8. **Remediation** (How to fix)
9. **References** (Links)
10. **Screenshots** (Evidence)

## Severity Classification

### Critical (CVSS 9.0-10.0)
- Remote Code Execution
- SQL Injection with data extraction
- Authentication bypass
- Sensitive data exposure
- Server-side request forgery (SSRF)

### High (CVSS 7.0-8.9)
- Stored XSS with impact
- IDOR leading to data access
- Auth bypass (partial)
- Command injection
- File inclusion

### Medium (CVSS 4.0-6.9)
- Reflected XSS
- CSRF
- Open redirect
- Weak cryptography
- Information disclosure

### Low (CVSS 0.1-3.9)
- Self-XSS
- TRACE method enabled
- Missing security headers
- Informational findings

### Informational
- Best practice recommendations
- Configuration issues
- No immediate risk

## Proof of Concept Format

### HTTP Request
```http
GET /endpoint?param=value HTTP/1.1
Host: target.com
Cookie: session=xxx
X-Requested-With: XMLHttpRequest

{payload}
```

### HTTP Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{relevant response showing vulnerability}
```

## CVSS Calculation

Use: https://nvd.nist.gov/vuln-metrics/cvss/v3-calculator

Consider:
- Attack Vector (Network/Adjacent/Local/Physical)
- Attack Complexity (Low/High)
- Privileges Required (None/Low/High)
- User Interaction (None/Required)
- Scope (Unchanged/Changed)
- Confidentiality Impact (None/Low/High)
- Integrity Impact (None/Low/High)
- Availability Impact (None/Low/High)

## Evidence Collection

### Screenshots Required
- [ ] Target URL visible
- [ ] Vulnerability demonstrated
- [ ] Impact shown

### Tools
```bash
# Take screenshot via CLI
import -window root screenshot.png
gnome-screenshot -a

# Record response via Burp
# Export to POC format
```

## Finding ID Format
```
VENOM-[NNN]-[severity]-[type]
```
NNN is a zero-padded 3-digit number, severity is lowercase (critical|high|medium|low|informational), and type is a lowercase slug.

Examples:
```
VENOM-001-critical-sqli
VENOM-002-high-xss-stored
VENOM-003-medium-idor
```

## Output Files

```
findings/
├── VENOM-001-critical-sqli.md
├── VENOM-002-high-xss-stored.md
├── VENOM-003-medium-idor.md
└── pocs/
    ├── VENOM-001-critical-sqli-poc.py
    ├── VENOM-001-critical-sqli-request.txt
    └── VENOM-001-critical-sqli-response.txt

screenshots/
├── VENOM-001-critical-sqli-target-url.png
├── VENOM-001-critical-sqli-vuln-demo.png
└── VENOM-001-critical-sqli-impact.png
```

## Next Phase
Proceed to: `/report` - Reporting
