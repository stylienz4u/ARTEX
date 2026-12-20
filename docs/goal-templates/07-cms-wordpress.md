# Phase 2: WordPress Testing

## Goal Template

```
Target: {{WORDPRESS_URL}}

PREREQUISITE: Discovery identified WordPress installation.

WORDPRESS-SPECIFIC TESTS:

1. Version detection
   - /readme.html
   - Meta generator tag
   - /wp-includes/js/jquery/jquery.js?ver=X
   - RSS feed version

2. User enumeration
   - /wp-json/wp/v2/users
   - /?author=1, /?author=2...
   - /wp-login.php error messages

3. Plugin enumeration
   - /wp-content/plugins/{{plugin}}/readme.txt
   - Common vulnerable plugins:
     - Contact Form 7
     - Elementor
     - WooCommerce
     - Yoast SEO
     - WPForms

4. Theme enumeration
   - /wp-content/themes/{{theme}}/style.css
   - Check for theme vulnerabilities

5. XML-RPC attacks
   - /xmlrpc.php enabled?
   - Brute force via XML-RPC
   - Pingback SSRF

6. REST API
   - /wp-json/ exposed?
   - Unauthenticated post/user access
   - Plugin REST endpoints

7. Known CVEs
   - Check WPScan vulnerability database
   - Test for recent WordPress core CVEs
   - Test plugin-specific CVEs

8. wp-config.php exposure
   - /wp-config.php.bak
   - /wp-config.php~
   - /wp-config.php.old
   - /.git exposure

OUTPUT:
- WordPress version
- List of plugins with versions
- Vulnerable plugins/themes found
- User list
- Working exploits
- Recommendations
```

## Quick Scan

```bash
wpscan --url {{URL}} --enumerate u,vp,vt
```
