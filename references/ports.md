# Common Ports Reference

## Web Services

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 80 | HTTP | Web server | nikto, nuclei |
| 443 | HTTPS | SSL/TLS | sslscan, testssl |
| 8080 | HTTP Alt | Alternative HTTP | dir enum |
| 8443 | HTTPS Alt | Alternative HTTPS | cert inspection |
| 8000 | HTTP Dev | Development | source exposure |
| 8888 | HTTP Alt | Often debug | check for info |
| 3000 | Node.js | Dev server | check for access |
| 5000 | Flask/Dev | Dev server | often insecure |

## Database

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 3306 | MySQL | MySQL | sqlmap, brute force |
| 5432 | PostgreSQL | PostgreSQL | default creds |
| 1433 | MSSQL | SQL Server | xp_cmdshell |
| 1521 | Oracle | Oracle DB | tnscmd |
| 27017 | MongoDB | NoSQL | default no auth |
| 6379 | Redis | Cache/DB | no auth common |
| 9200 | Elasticsearch | Search | api access |

## Remote Access

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 22 | SSH | Secure shell | brute force, keys |
| 23 | Telnet | Unencrypted | sniff creds |
| 21 | FTP | File transfer | anon access |
| 3389 | RDP | Windows remote | BlueKeep |
| 5900 | VNC | Remote desktop | brute force |

## Mail

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 25 | SMTP | Mail relay | open relay |
| 465 | SMTPS | SMTP SSL | cert issues |
| 587 | SMTP | Submission | user enum |
| 110 | POP3 | Mail retrieval | brute force |
| 143 | IMAP | Mail access | brute force |
| 993 | IMAPS | IMAP SSL | - |
| 995 | POP3S | POP3 SSL | - |

## Directory & Auth

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 389 | LDAP | Directory | enum users |
| 636 | LDAPS | LDAP SSL | cert issues |
| 88 | Kerberos | Auth | ASREPRoast |
| 445 | SMB | Windows shares | enum, exploits |
| 389 | GC | Global Catalog | AD enum |

## DNS

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 53 | DNS | Name resolution | zone transfer |
| 853 | DNS over TLS | Secure DNS | - |
| 953 | BIND RNDC | DNS control | misconfig |

## Message Queues

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 5672 | AMQP | RabbitMQ | default creds |
| 61613 | STOMP | ActiveMQ | - |
| 61616 | JMX | Java management | RMI exploits |

## Containers & Cloud

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 2375 | Docker | Unencrypted API | container escape |
| 2376 | Docker | TLS API | cert issues |
| 10250 | K8s API | Kubernetes | RBAC bypass |
| 9090 | Prometheus | Metrics | auth bypass |

## Other Services

| Port | Service | Notes | Security Testing |
|------|---------|-------|-----------------|
| 111 | RPCbind | NFS | NFS exploits |
| 2049 | NFS | File sharing | share exposure |
| 50000 | SAP | SAP systems | various exploits |
| 27018 | MongoDB | NoSQL | no auth check |
| 11211 | Memcached | Cache | amplification |
| 161 | SNMP | Monitoring | default community |

## Quick Scan Commands

```bash
# Top 20 ports
nmap --top-ports 20 target.com

# Top 100 ports
nmap --top-ports 100 target.com

# All ports
nmap -p- target.com

# UDP top ports
nmap -sU --top-ports 20 target.com

# Quick discovery
nmap -sn target.com/24
```
