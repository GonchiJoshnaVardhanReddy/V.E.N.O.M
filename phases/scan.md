# Phase 2: Scanning & Enumeration

## Objectives
- Detailed vulnerability identification
- Service enumeration
- Web path discovery
- Parameter enumeration

## Port Scanning

```bash
# Full TCP scan
nmap -sV -p- -oA scans/nmap-full target.com

# Aggressive scan with scripts
nmap -A -p- target.com -oA scans/nmap-aggressive

# Service specific
nmap -sV -p 22,80,443,3306,5432 target.com
```

## Web Scanning

### Nuclei (Vulnerability Templates)
```bash
nuclei -u https://target.com -severity critical,high,medium
nuclei -l urls.txt -t cves/
nuclei -u https://target.com -t vulnerabilities/
nuclei -u https://target.com -t exposures/
```

### Nikto
```bash
nikto -h https://target.com
nikto -h https://target.com -ssl
```

### Directory Enumeration
```bash
# Gobuster
gobuster dir -u https://target.com -w /usr/share/wordlists/dirb/common.txt
gobuster dir -u https://target.com -w /usr/share/wordlists/dirb/big.txt

# FFUF
ffuf -u https://target.com/FUZZ -w wordlist.txt
ffuf -u https://target.com/path/FUZZ -w subdomains.txt

#dirsearch
python3 dirsearch.py -u https://target.com -e php,html,js
```

### Parameter Discovery
```bash
ffuf -u https://target.com/path?FUZZ=test -w params.txt
arjun -u https://target.com/api/endpoint
```

## API Scanning

### GraphQL
```bash
# Introspection query
curl -X POST https://api.target.com/graphql \
  -H "Content-Type: application/json" \
  -d '{"query":"{ __schema { types { name fields { name type { name kind } } } } }"}'

# Voyager or GraphiQL
https://api.target.com/voyager
https://api.target.com/graphiql
```

### REST
```bash
# Swagger/OpenAPI
https://api.target.com/swagger.json
https://api.target.com/api-docs

# Fuzzing
ffuf -u https://api.target.com/FUZZ -w methods.txt -X FUZZ
```

## JavaScript Analysis

```bash
# Extract endpoints from JS
python3 LinkFinder.py -i https://target.com/app.js -o results.txt
python3 SecretFinder.py -i https://target.com/app.js

# RetireJS
retire.js --path https://target.com/

# Find sensitive data
grep -r "api" --include="*.js" target.com/
```

## Cloud Scanning

### AWS
```bash
# S3 Buckets
aws s3 ls s3://target.com/ --no-sign-request
aws s3 ls s3://target-backend-123/ 

# Find buckets
curl -s "https://target.com/robots.txt" | grep s3
```

### Azure
```bash
# Blob storage
az storage account list
az storage container list --account-name name
```

## Exa Auto-Research

When these are detected:

| Detection | Exa Search |
|-----------|------------|
| Apache Struts | RCE exploits |
| jQuery < 3.x | XSS vulnerabilities |
| Laravel | Known Laravel CVEs |
| WordPress Plugin | Plugin vulnerabilities |
| Swagger UI | API documentation exposure |

## Output Files

```
scans/
├── nmap-full.xml
├── nmap-aggressive.xml
├── nuclei-findings.json
├── dir-enum/
│   ├── common.txt
│   └── big.txt
├── js-analysis/
└── screenshots/
```

## Next Phase
Proceed to: `/attack` - Attack & Exploitation
