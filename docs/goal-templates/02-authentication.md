# Phase 2: Authentication Testing

## Goal Template

```
Target: {{LOGIN_URL}}

PREREQUISITE: Discovery found authentication at this endpoint.

AUTHENTICATION TESTS:

1. Login form analysis
   - Identify all parameters (username, password, hidden fields)
   - Check for CSRF tokens
   - Test error messages for user enumeration

2. SQL Injection on login
   - Username field: ' OR '1'='1, admin'--, ' UNION SELECT
   - Password field: same payloads
   - Time-based blind: ' OR SLEEP(5)--
   - Error-based: ' AND 1=CONVERT(int,@@version)--

3. Authentication bypass
   - Default credentials (admin:admin, admin:password)
   - Empty password
   - Null byte injection
   - Case sensitivity tricks

4. Session management
   - Cookie analysis (HttpOnly, Secure, SameSite)
   - Session token entropy
   - Session fixation test
   - Concurrent session handling

5. Password reset flow
   - Token predictability
   - Token reuse
   - Host header injection
   - Rate limiting on reset requests

6. Brute force protection
   - Account lockout threshold
   - Rate limiting
   - CAPTCHA bypass attempts

OUTPUT:
- Working exploit PoC if vulnerable
- Session token analysis
- Recommendations for fixes
```

## When to Use

Use this template when discovery found:
- Login page at `/login`, `/signin`, `/admin`
- Authentication API endpoint
- Session cookies being set
