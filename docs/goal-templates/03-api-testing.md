# Phase 2: API Security Testing

## Goal Template

```
Target: {{API_BASE_URL}}

PREREQUISITE: Discovery found API endpoints at this base URL.

API SECURITY TESTS:

1. Endpoint enumeration
   - Fuzz common API paths (/users, /admin, /config, /debug)
   - Version enumeration (/v1/, /v2/, /api/v1/)
   - Documentation endpoints (/swagger, /openapi.json, /docs)

2. Authentication & Authorization
   - Test endpoints without auth token
   - Test with expired/invalid tokens
   - IDOR on resource IDs (change user_id, order_id)
   - Horizontal privilege escalation (access other users' data)
   - Vertical privilege escalation (user → admin)

3. Input validation
   - SQL injection in query parameters
   - NoSQL injection (MongoDB operators)
   - Command injection in parameters
   - XXE in XML endpoints
   - JSON injection

4. Rate limiting & DoS
   - Identify rate limits
   - Test bypass via headers (X-Forwarded-For)
   - Resource-intensive queries

5. Data exposure
   - Excessive data in responses
   - Debug information leakage
   - Stack traces on errors
   - Sensitive data in URLs

6. Mass assignment
   - Add extra fields to POST/PUT requests
   - Try to modify role, isAdmin, balance fields

OUTPUT:
- List of vulnerable endpoints with PoC
- IDOR findings with impact
- Authentication bypass methods
- Recommendations
```

## When to Use

Use this template when discovery found:
- REST API at `/api/`
- GraphQL endpoint
- JSON responses from endpoints
- OpenAPI/Swagger documentation
