# Phase 2: Infrastructure Testing

## Goal Template

```
Target: {{DOMAIN}} infrastructure

PREREQUISITE: Discovery completed subdomain enumeration.

INFRASTRUCTURE TESTS:

1. Subdomain takeover
   - Check for dangling DNS (CNAME to unclaimed services)
   - Common targets:
     - GitHub Pages (404)
     - Heroku (No such app)
     - AWS S3 (NoSuchBucket)
     - Azure (404)
     - Shopify
     - Fastly

2. DNS misconfiguration
   - Zone transfer attempt (AXFR)
   - SPF/DKIM/DMARC analysis
   - Dangling MX records
   - Internal IP disclosure

3. TLS/SSL issues
   - Weak ciphers
   - Expired certificates
   - Self-signed certificates
   - Mixed content
   - HSTS missing

4. Security headers
   - X-Frame-Options
   - X-Content-Type-Options
   - X-XSS-Protection
   - Content-Security-Policy
   - Strict-Transport-Security

5. CORS misconfiguration
   - Origin: null accepted?
   - Origin: attacker.com reflected?
   - Credentials exposed?

6. Cloud misconfigurations
   - Public S3 buckets
   - Azure blob storage
   - GCP storage
   - Exposed .git/.svn

7. Service enumeration
   - Open ports on subdomains
   - Default credentials on services
   - Version-specific CVEs

OUTPUT:
- Subdomain takeover PoCs
- TLS report
- Security headers analysis
- Cloud misconfiguration findings
- Recommendations
```

## Quick Checks

```bash
# Subdomain takeover
dig CNAME {{subdomain}}

# TLS check
testssl.sh {{domain}}

# Security headers
curl -I {{url}} | grep -iE "x-frame|x-content|csp|hsts"
```
