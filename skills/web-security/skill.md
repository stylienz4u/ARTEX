---
name: web-security
description: "Invoke this skill for general web application security testing: XSS (reflected, stored, DOM), CSRF, clickjacking, CORS misconfiguration, open redirects, HTTP response splitting, cache poisoning, and client-side vulnerabilities beyond API-specific testing."
---

# Web Application Security Testing

Comprehensive web vulnerability testing for client-side and server-side web security issues. This skill complements api-security (which focuses on API-specific attacks) by covering traditional web application vulnerabilities.

## Boundaries

- Test only within the engagement's authorized scope.
- Never exfiltrate real user data; use test accounts and synthetic payloads.
- Stored XSS tests use payloads that identify the tester, not generic alert boxes.
- CSRF PoCs demonstrate the vulnerability without executing harmful actions.

## Phase 1: Reconnaissance

### 1.1 Input Discovery
- [ ] Map all user input points: forms, URL parameters, headers, cookies
- [ ] Identify reflection points (where input appears in response)
- [ ] Find hidden inputs and JavaScript-generated parameters
- [ ] Enumerate all endpoints accepting user data

### 1.2 Technology Fingerprinting
- [ ] Identify frontend frameworks (React, Vue, Angular, jQuery)
- [ ] Check for CSP headers and their directives
- [ ] Identify templating engines (server-side and client-side)
- [ ] Note any WAF or input filtering

## Phase 2: Cross-Site Scripting (XSS)

### 2.1 Reflected XSS
For each input reflection point:

| Context | Test Payloads | Bypass Techniques |
|---------|---------------|-------------------|
| HTML body | `<script>alert(1)</script>` | Case variation, encoding |
| HTML attribute | `" onmouseover="alert(1)` | Event handlers, quotes |
| JavaScript string | `'-alert(1)-'` | String breaking, template literals |
| URL/href | `javascript:alert(1)` | Protocol handlers |
| CSS | `expression(alert(1))` | IE-specific, url() |

Checklist:
- [ ] Test every URL parameter
- [ ] Test every form field
- [ ] Test HTTP headers (User-Agent, Referer, X-Forwarded-For)
- [ ] Test file upload filenames
- [ ] Test error messages and 404 pages

### 2.2 Stored XSS
High-value targets:
- [ ] User profiles (name, bio, website, avatar URL)
- [ ] Comments and reviews
- [ ] Messages and chat
- [ ] Forum posts and threads
- [ ] File metadata (filename, description)
- [ ] Email templates and notifications
- [ ] Admin panels displaying user data

### 2.3 DOM XSS

Sources to check:
```javascript
document.URL, document.documentURI, document.URLUnencoded
document.baseURI, location.*, document.cookie
document.referrer, window.name, history.pushState/replaceState
localStorage, sessionStorage, IndexedDB
postMessage handlers, WebSocket messages
```

Sinks to trace:
```javascript
innerHTML, outerHTML, insertAdjacentHTML
document.write, document.writeln
eval, setTimeout, setInterval, Function
location.href, location.assign, location.replace
element.src, element.href, element.action
$.html(), $.append(), v-html, dangerouslySetInnerHTML
```

Checklist:
- [ ] Analyze all JavaScript for source-to-sink flows
- [ ] Test URL hash/fragment handling (#payload)
- [ ] Test postMessage handlers for origin validation
- [ ] Check for prototype pollution leading to XSS

### 2.4 XSS Filter Bypass

| Technique | Example |
|-----------|---------|
| Case variation | `<ScRiPt>`, `<IMG SRC=x>` |
| HTML encoding | `&#x3c;script&#x3e;` |
| URL encoding | `%3Cscript%3E` |
| Double encoding | `%253Cscript%253E` |
| Unicode | `\u003cscript\u003e` |
| Null bytes | `<scri%00pt>` |
| Tag mutation | `<svg/onload=alert(1)>` |
| Event handlers | `<img src=x onerror=alert(1)>` |
| SVG/MathML | `<svg><script>alert(1)</script>` |
| Template injection | `{{constructor.constructor('alert(1)')()}}` |

### 2.5 CSP Bypass

- [ ] Check for `unsafe-inline` or `unsafe-eval`
- [ ] Look for JSONP endpoints on whitelisted domains
- [ ] Find script gadgets in whitelisted libraries
- [ ] Test base-uri for script src manipulation
- [ ] Check for CSP report-only mode
- [ ] Identify nonce/hash bypass via DOM clobbering

## Phase 3: Cross-Site Request Forgery (CSRF)

### 3.1 Token Analysis
- [ ] Check if CSRF tokens exist on state-changing forms
- [ ] Test token predictability (entropy analysis)
- [ ] Test token reuse across sessions
- [ ] Test if token is tied to session
- [ ] Check for token leakage in Referer/URL

### 3.2 Bypass Techniques
- [ ] Remove CSRF token entirely
- [ ] Use empty token value
- [ ] Use another user's token
- [ ] Change HTTP method (POST to GET)
- [ ] Change Content-Type (application/json to form-urlencoded)
- [ ] Test with XHR vs form submission
- [ ] Check SameSite cookie attribute

### 3.3 High-Impact CSRF Targets
- [ ] Password change
- [ ] Email change
- [ ] Account settings
- [ ] Payment/billing actions
- [ ] Admin functions
- [ ] API key generation
- [ ] Privilege changes

## Phase 4: Clickjacking

### 4.1 Frame Detection
- [ ] Check X-Frame-Options header
- [ ] Check CSP frame-ancestors directive
- [ ] Test frame-busting JavaScript bypass
- [ ] Check for double-framing bypass

### 4.2 High-Impact Actions
- [ ] One-click purchases
- [ ] Account deletion
- [ ] Permission grants (OAuth)
- [ ] Settings changes
- [ ] Like/follow/share buttons

### 4.3 PoC Creation
```html
<iframe src="https://target.com/sensitive-action" 
        style="opacity:0.1;position:absolute;top:0;left:0;width:100%;height:100%;">
</iframe>
<button style="position:relative;z-index:-1;">Click me for prize!</button>
```

## Phase 5: CORS Misconfiguration

### 5.1 Origin Testing
- [ ] `Origin: null` (sandboxed iframe, data: URL)
- [ ] `Origin: https://attacker.com` (arbitrary origin)
- [ ] `Origin: https://target.com.attacker.com` (subdomain)
- [ ] `Origin: https://attackertarget.com` (suffix match)
- [ ] `Origin: https://target.com:evil.com` (parser confusion)

### 5.2 Credential Exposure
Check if `Access-Control-Allow-Credentials: true` with:
- [ ] Reflected origin
- [ ] Null origin
- [ ] Wildcard with credentials (invalid but sometimes misconfigured)

### 5.3 Impact Assessment
- [ ] Can read sensitive user data?
- [ ] Can perform state-changing actions?
- [ ] Can access API endpoints?

## Phase 6: Open Redirect

### 6.1 Parameter Discovery
Common parameter names:
```
url, redirect, return, next, target, rurl, dest, destination,
redir, redirect_uri, redirect_url, return_url, goto, link, 
returnTo, return_to, checkout_url, continue, view, image_url
```

### 6.2 Bypass Techniques
| Technique | Example |
|-----------|---------|
| Protocol-relative | `//evil.com` |
| Backslash | `https://target.com\@evil.com` |
| Encoded | `https://target.com%40evil.com` |
| Unicode | `https://target.com%E3%80%82evil.com` |
| Tab/newline | `https://target.com%09@evil.com` |
| Authority | `https://evil.com#@target.com` |
| Subdomain | `https://evil.target.com` |
| Path confusion | `https://target.com/redirect?url=/\evil.com` |

### 6.3 Impact Chains
- [ ] Open redirect to XSS
- [ ] Open redirect to OAuth token theft
- [ ] Open redirect to phishing
- [ ] Open redirect to SSRF

## Phase 7: HTTP Response Splitting/Injection

### 7.1 Header Injection
- [ ] Test CRLF in redirect URLs
- [ ] Test CRLF in Set-Cookie values
- [ ] Test CRLF in custom headers
- [ ] Payloads: `%0d%0a`, `%0d`, `%0a`, `\r\n`

### 7.2 Cache Poisoning
- [ ] Identify cacheable responses
- [ ] Test unkeyed header injection (X-Forwarded-Host, X-Original-URL)
- [ ] Check for reflected unkeyed parameters
- [ ] Test cache key normalization differences

## Phase 8: Additional Client-Side

### 8.1 WebSocket Security
- [ ] Check origin validation on upgrade
- [ ] Test message injection
- [ ] Check for sensitive data exposure
- [ ] Cross-site WebSocket hijacking (CSWH)

### 8.2 PostMessage Vulnerabilities
- [ ] Missing origin validation
- [ ] Wildcard origin (`*`)
- [ ] Trusting parsed message data
- [ ] DOM manipulation via messages

### 8.3 Service Worker Attacks
- [ ] Script injection in SW scope
- [ ] Cache poisoning via SW
- [ ] Network interception abuse

### 8.4 Browser Storage
- [ ] Sensitive data in localStorage (accessible to XSS)
- [ ] Session tokens in client storage
- [ ] Cross-origin storage access

## Tools

| Tool | Purpose |
|------|---------|
| curl | Manual request crafting |
| Browser DevTools | DOM inspection, network analysis |
| Burp Suite | Proxy, scanner, repeater |
| XSStrike | XSS detection and bypass |
| Dalfox | XSS scanner |

## Completion Checklist

- [ ] Every input point tested for XSS
- [ ] All state-changing actions tested for CSRF
- [ ] Clickjacking tested on sensitive pages
- [ ] CORS configuration analyzed
- [ ] Open redirect parameters tested
- [ ] Each finding has working PoC
- [ ] Impact assessed and documented
