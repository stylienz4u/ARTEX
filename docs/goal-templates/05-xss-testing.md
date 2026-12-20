# Phase 2: XSS Testing

## Goal Template

```
Target: {{PAGE_URL}}

PREREQUISITE: Discovery found user input reflected on pages.

XSS TESTS:

1. Reflected XSS
   - Test all URL parameters
   - Test search functionality
   - Test error messages
   - Test 404 page path reflection

2. Stored XSS
   - Profile fields (name, bio, website)
   - Comments/reviews
   - Messages/chat
   - File metadata (filename, description)

3. DOM XSS
   - Analyze JavaScript for sinks:
     - innerHTML, outerHTML
     - document.write
     - eval, setTimeout, setInterval
     - location.href, location.hash
   - Test sources:
     - URL parameters
     - location.hash
     - postMessage handlers
     - localStorage/sessionStorage

4. Filter bypass techniques
   - Case variation: <ScRiPt>
   - Encoding: &#x3c;script&#x3e;
   - Event handlers: <img onerror=alert(1)>
   - SVG/Math tags: <svg onload=alert(1)>
   - Protocol handlers: javascript:alert(1)

5. CSP bypass
   - Identify CSP headers
   - Test for JSONP endpoints
   - Test for unsafe-inline
   - Angular/Vue template injection

OUTPUT:
- Working XSS PoC with payload
- Impact assessment (session hijack possible?)
- CSP analysis
- Recommendations
```

## Common Payloads

```html
<script>alert(1)</script>
<img src=x onerror=alert(1)>
<svg onload=alert(1)>
"><script>alert(1)</script>
'-alert(1)-'
{{constructor.constructor('alert(1)')()}}
```
