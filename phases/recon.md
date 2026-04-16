# Phase 1: Reconnaissance

## Objectives
- Gather target information without direct interaction
- Identify attack surface
- Discover technologies and versions
- Find exposed assets and data

## Passive Reconnaissance

### DNS Enumeration
```bash
# Basic DNS lookup
dig target.com A +short
dig target.com MX +short
dig target.com NS +short
dig target.com TXT +short

# Zone transfer attempt
dig axfr target.com @ns1.target.com

# Reverse DNS
dig -x 192.0.2.1

# DNSdumpster
curl -s "https://dnsdumpster.com/static/map/[domain].png" -o map.png
```

### Subdomain Discovery
```bash
# Passive tools
subfinder -d target.com -o passive_subs.txt
amass enum -passive -d target.com
assetfinder target.com

# Certificate transparency
curl -s "https://crt.sh/?q=%.target.com&output=json" | jq -r '.[].name_value' | sort -u

# Search engines
# Google: site:*.target.com -www
# Bing: domain:target.com
```

### Email Harvesting
```bash
theHarvester -d target.com -b all
hunter.io (manual)
# LinkedIn for employee names
```

### GitHub Recon
```bash
# Search for sensitive files
site:github.com target.com filename:.env
site:github.com target.com password=
site:github.com target.com api_key=

# Organization recon
github-search --org target-com
```

### Leaked Credentials
```bash
# HaveIBeenPwned (manual)
# DeHashed (manual)
# LeakLookup (manual)
```

## Active Reconnaissance

### Port Scanning
```bash
# Quick port scan
nmap -sV --top-ports 100 target.com

# Full port scan
nmap -sV -p- target.com

# UDP scan
nmap -sU --top-ports 50 target.com
```

### Technology Fingerprinting
```bash
whatweb target.com
wappalyzer https://target.com
curl -sI target.com | grep -i server
```

### Wayback Data
```bash
waybackurls target.com
gau target.com
```

## Exa Auto-Research Triggers

When these are detected, automatically search:

| Detection | Exa Search |
|-----------|------------|
| Apache | CVE lookup for version |
| nginx | Latest CVEs |
| WordPress | Version exploits |
| AWS S3 | S3 bucket takeover |
| GitHub | Secret scanning |

## Output Files

Save all recon data to:
```
recon/
├── subdomains.txt
├── emails.txt
├── tech-fingerprint.json
├── port-scan.txt
├── wayback-urls.txt
└── screenshots/
```

## Next Phase
Proceed to: `/scan` - Scanning & Enumeration
