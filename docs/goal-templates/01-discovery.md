# Phase 1: Discovery & Reconnaissance

## Goal Template

```
Target: https://{{DOMAIN}} and all subdomains (*.{{DOMAIN}})

OBJECTIVE: Map the attack surface before testing.

DISCOVERY TASKS:
1. Subdomain enumeration
   - Certificate Transparency logs (crt.sh)
   - DNS brute-force (common wordlist)
   - Reverse IP lookup
   - DNS zone transfer attempt

2. Per-subdomain fingerprinting
   - HTTP response headers
   - Technology stack (CMS, framework, language)
   - WAF/CDN detection
   - Server software and versions

3. Endpoint mapping
   - robots.txt, sitemap.xml
   - Common paths (/admin, /api, /login, /dashboard)
   - JavaScript analysis for hidden endpoints
   - OpenAPI/Swagger discovery

4. Authentication surface
   - Login pages location
   - Registration flows
   - Password reset mechanisms
   - SSO/OAuth integrations

OUTPUT REQUIRED:
Create a structured inventory:
- List of live subdomains with their purpose
- Technology stack per subdomain
- Authentication endpoints found
- API endpoints found
- File upload points found
- Admin panels found
- Interesting findings for deeper investigation

DO NOT exploit yet - discovery only.
```

## Usage

1. Create task with this goal
2. Add scope: `{{DOMAIN}}` and `*.{{DOMAIN}}`
3. Wait for discovery to complete
4. Review findings
5. Create targeted sub-tasks based on discoveries

## Example

```
Target: https://uaf.edu.pk and all subdomains (*.uaf.edu.pk)

OBJECTIVE: Map the attack surface before testing.
...
```
