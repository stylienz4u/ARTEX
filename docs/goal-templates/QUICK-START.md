# Quick Start Goals - Copy & Paste

## Discovery Goal (Always Use First)

Replace `{{DOMAIN}}` with your target.

```
Target: https://{{DOMAIN}} and all subdomains (*.{{DOMAIN}})

PHASE 1 - DISCOVERY ONLY

1. SUBDOMAIN ENUMERATION
   - Certificate Transparency (crt.sh)
   - DNS brute-force
   - Reverse IP lookup

2. TECHNOLOGY FINGERPRINTING
   - For each subdomain: HTTP headers, server, framework
   - WAF/CDN detection
   - CMS identification (WordPress, Drupal, Joomla)

3. ENDPOINT MAPPING
   - robots.txt, sitemap.xml
   - Common paths: /admin, /api, /login, /dashboard, /upload
   - JavaScript analysis for hidden endpoints

4. AUTHENTICATION SURFACE
   - Login pages
   - Registration forms
   - Password reset flows
   - API authentication

5. FILE HANDLING
   - Upload functionality
   - Download endpoints
   - File inclusion points

OUTPUT REQUIRED:
Create structured inventory listing:
- All live subdomains with purpose
- Tech stack per subdomain
- Authentication endpoints
- API endpoints
- Upload points
- Admin panels

DO NOT EXPLOIT - discovery phase only.
Based on findings, targeted sub-tasks will be created.
```

---

## After Discovery - Targeted Goals

### Authentication Testing
```
Target: {{LOGIN_URL}}

Test authentication security:
1. SQL injection on login form
2. Brute force protection
3. Session management (cookies, tokens)
4. Password reset vulnerabilities
5. User enumeration

Output: Working PoC if vulnerable, session analysis, recommendations.
```

### API Testing
```
Target: {{API_URL}}

Test API security:
1. Authentication bypass (missing auth, expired tokens)
2. IDOR (change IDs to access other users' data)
3. SQL/NoSQL injection in parameters
4. Rate limiting bypass
5. Mass assignment (add admin fields)

Output: Vulnerable endpoints with PoC, IDOR findings, recommendations.
```

### File Upload Testing
```
Target: {{UPLOAD_URL}}

Test file upload security:
1. Extension bypass (shell.php.jpg, shell.pHp)
2. Content-Type bypass
3. Magic bytes bypass
4. Path traversal in filename
5. XSS via filename/metadata

Output: Working webshell upload if vulnerable, XSS findings, recommendations.
```

### XSS Testing
```
Target: {{PAGE_URL}}

Test for XSS:
1. Reflected XSS in URL parameters
2. Stored XSS in user input fields
3. DOM XSS via JavaScript analysis
4. Filter bypass techniques
5. CSP bypass if present

Output: Working XSS payload, impact assessment, recommendations.
```

### SQL Injection Testing
```
Target: {{ENDPOINT_URL}}
Parameter: {{PARAM}}

Test for SQL injection:
1. Error-based SQLi
2. Union-based SQLi
3. Blind boolean SQLi
4. Time-based blind SQLi
5. Database extraction

Output: Database type/version, extracted data, sqlmap command, recommendations.
```

### WordPress Testing
```
Target: {{WP_URL}}

Test WordPress security:
1. Version detection
2. User enumeration (/wp-json/wp/v2/users)
3. Plugin/theme enumeration
4. XML-RPC attacks
5. Known CVEs for detected versions

Output: Version info, vulnerable plugins, user list, exploits, recommendations.
```

---

## Scope Setup Checklist

Before creating task:

1. Add root domain scope
2. Add wildcard subdomain scope: `*.domain.com`
3. Disable `.edu` blocklist if educational target
4. Disable `.gov` blocklist if government target
5. Enable Turbo mode for auto-approvals
