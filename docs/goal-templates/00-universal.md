# Universal Deep Scan Template

**Use this for any target. Auto-detects technology stack and adapts.**

## Goal (copy & paste, replace {{DOMAIN}})

```
Target: {{DOMAIN}} and all subdomains (*.{{DOMAIN}})

UNIVERSAL SECURITY ASSESSMENT - ALL STACKS, ALL VECTORS

Auto-detects technology and adapts testing accordingly.

═══════════════════════════════════════════════════════════════════════════════
PHASE 1: RECONNAISSANCE (use bbot-recon skill)
═══════════════════════════════════════════════════════════════════════════════

SUBDOMAIN DISCOVERY:
- Certificate Transparency (crt.sh)
- DNS brute-force with wordlist
- Reverse IP lookup
- ASN enumeration
- Wayback Machine
- DNS zone transfer

TECHNOLOGY DETECTION (per subdomain):
- HTTP headers, server fingerprinting
- CMS identification (WordPress, Drupal, Joomla, Magento)
- Framework detection (Laravel, Django, Rails, Spring, Express)
- Programming language (PHP, Python, Ruby, Java, Node.js, .NET, Go)
- Database fingerprinting
- WAF/CDN detection
- API technology (REST, GraphQL, gRPC, SOAP)

═══════════════════════════════════════════════════════════════════════════════
PHASE 2: STACK-SPECIFIC TESTING (auto-detect and adapt)
═══════════════════════════════════════════════════════════════════════════════

▶ WORDPRESS:
  - Version, user enumeration
  - Plugin/theme enumeration + CVEs
  - xmlrpc.php attacks
  - wp-config.php exposure

▶ LARAVEL/PHP:
  - .env exposure, APP_DEBUG=true
  - Telescope/Horizon exposure
  - Deserialization attacks

▶ DJANGO/PYTHON:
  - /admin/ panel, DEBUG=True
  - SSTI in Jinja2 templates
  - Pickle deserialization

▶ NODE.JS/EXPRESS:
  - package.json exposure
  - Prototype pollution
  - NoSQL injection (MongoDB)

▶ .NET/ASP.NET:
  - ViewState deserialization
  - web.config, trace.axd
  - Machine key attacks

▶ JAVA/SPRING:
  - Actuator endpoints
  - Log4Shell, Spring4Shell
  - Java deserialization

▶ RUBY/RAILS:
  - secrets.yml exposure
  - Mass assignment
  - YAML deserialization

▶ GO:
  - pprof endpoints
  - Exposed metrics

▶ API (use api-recon skill):
  - OpenAPI/Swagger exposure
  - GraphQL introspection
  - Broken authentication, BOLA/IDOR
  - JWT vulnerabilities

═══════════════════════════════════════════════════════════════════════════════
PHASE 3: UNIVERSAL VULNERABILITY TESTING
═══════════════════════════════════════════════════════════════════════════════

INJECTION:
- SQL injection (error, blind, time-based, second-order)
- NoSQL injection (MongoDB, Redis)
- Command injection
- LDAP/XPath injection
- Template injection (SSTI)
- XML injection (XXE)
- GraphQL injection

AUTHENTICATION & SESSION:
- Authentication bypass
- Brute force protection
- Password reset vulnerabilities
- Session fixation/hijacking
- JWT attacks (none algorithm, weak secret)
- OAuth misconfiguration
- MFA bypass
- Account takeover chains

XSS & CLIENT-SIDE:
- Reflected XSS (all parameters)
- Stored XSS (all user inputs)
- DOM XSS (source/sink analysis)
- CSP bypass
- Prototype pollution
- Clickjacking
- CORS misconfiguration

ACCESS CONTROL:
- IDOR (horizontal/vertical)
- Privilege escalation
- Forced browsing
- API authorization bypass
- Mass assignment
- Race conditions (TOCTOU)

FILE OPERATIONS:
- Unrestricted file upload
- Path traversal
- Local/Remote file inclusion
- Arbitrary file read/write

SSRF:
- SSRF to internal services
- Cloud metadata (169.254.169.254)
- Protocol smuggling

═══════════════════════════════════════════════════════════════════════════════
PHASE 4: INFRASTRUCTURE (use nuclei-scan skill)
═══════════════════════════════════════════════════════════════════════════════

- Subdomain takeover
- TLS/SSL issues
- Security headers audit
- Cloud storage exposure (S3, Azure, GCS)
- Git/SVN exposure
- Backup files (.bak, .old)
- Default credentials
- Known CVEs

═══════════════════════════════════════════════════════════════════════════════
PHASE 5: EXPLOITATION & CHAINING
═══════════════════════════════════════════════════════════════════════════════

- Chain low-severity into high-impact
- Escalate from info disclosure to RCE
- Combine IDOR + XSS for account takeover
- Leverage SSRF for internal exploitation

═══════════════════════════════════════════════════════════════════════════════
OUTPUT
═══════════════════════════════════════════════════════════════════════════════

For each finding:
1. Vulnerability type and severity
2. Affected endpoint/parameter
3. Working PoC (curl or script)
4. Reproduction steps
5. Impact assessment
6. Remediation

RULES:
- Never stop at first finding
- Go deep on critical findings
- Chain vulnerabilities
- Test authenticated AND unauthenticated
- Use skills: bbot-recon, api-recon, nuclei-scan
```

## Scope Setup

1. Add root domain: `example.com`
2. Add wildcard: `*.example.com`
3. Disable `.edu` / `.gov` blocklist if needed
4. Enable Turbo mode
