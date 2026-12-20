# Phase 2: File Upload Testing

## Goal Template

```
Target: {{UPLOAD_URL}}

PREREQUISITE: Discovery found file upload functionality.

FILE UPLOAD TESTS:

1. Extension bypass
   - Double extension: shell.php.jpg
   - Null byte: shell.php%00.jpg
   - Case variation: shell.pHp
   - Alternative extensions: .php5, .phtml, .php7

2. Content-Type bypass
   - Upload PHP with image/jpeg Content-Type
   - Upload with application/octet-stream
   - Remove Content-Type header

3. Magic bytes bypass
   - Prepend GIF89a to PHP file
   - Prepend PNG header to malicious file
   - Polyglot files (valid image + valid PHP)

4. Path traversal
   - Filename: ../../../var/www/shell.php
   - Filename: ..%2f..%2f..%2fshell.php
   - Encoded traversal sequences

5. SVG/XML attacks
   - SVG with embedded JavaScript (XSS)
   - SVG with XXE payload
   - XML file with external entities

6. Size limits
   - Test maximum file size
   - Zip bomb / decompression attacks
   - Large filename DoS

7. Stored XSS via filename
   - Filename: <script>alert(1)</script>.jpg
   - Check if filename is reflected unsanitized

OUTPUT:
- Working webshell upload PoC if vulnerable
- XSS via upload findings
- Path traversal findings
- Recommendations for secure upload
```

## When to Use

Use this template when discovery found:
- File upload forms
- Profile picture upload
- Document upload functionality
- Import/export features
