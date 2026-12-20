# ARTEX Goal Templates

## The Problem with Generic Goals

A single massive goal that lists every possible attack type:
- Wastes time testing things that don't exist
- No prioritization based on actual target
- Workers don't know what's actually there
- Findings lack context

## The Solution: Adaptive Multi-Phase Approach

```
┌─────────────────┐
│  Phase 1        │
│  DISCOVERY      │──────────────────────────────────────┐
│  (always first) │                                      │
└────────┬────────┘                                      │
         │                                               │
         │ Creates sub-goals based on findings           │
         ▼                                               │
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│  Found Login?   │  │  Found API?     │  │  Found Upload?  │
│  ───────────    │  │  ───────────    │  │  ───────────    │
│  Use Template   │  │  Use Template   │  │  Use Template   │
│  02-auth        │  │  03-api         │  │  04-upload      │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

## Templates

| # | Template | Use When |
|---|----------|----------|
| 00 | [Universal Deep Scan](00-universal.md) | **RECOMMENDED** - Any target, auto-detects stack |
| 01 | [Discovery](01-discovery.md) | Discovery only - map attack surface |
| 02 | [Authentication](02-authentication.md) | Login pages, session management |
| 03 | [API Testing](03-api-testing.md) | REST/GraphQL APIs found |
| 04 | [File Upload](04-file-upload.md) | Upload functionality found |
| 05 | [XSS Testing](05-xss-testing.md) | User input reflected on pages |
| 06 | [SQL Injection](06-sqli-testing.md) | Database-backed endpoints |
| 07 | [WordPress](07-cms-wordpress.md) | WordPress detected |
| 08 | [Infrastructure](08-infrastructure.md) | Multiple subdomains found |

## Workflow

### Step 1: Discovery Task

```
Create Task:
- Goal: Use 01-discovery.md template
- Scope: target.com and *.target.com
- Run until complete
```

### Step 2: Review Discoveries

ARTEX will output:
- 5 subdomains found
- WordPress on blog.target.com
- API at api.target.com/v1/
- Login at target.com/admin/
- File upload on apply.target.com

### Step 3: Create Targeted Tasks

Based on discoveries, create specific tasks:

| Task | Target | Template |
|------|--------|----------|
| 2 | blog.target.com | 07-cms-wordpress.md |
| 3 | api.target.com/v1/ | 03-api-testing.md |
| 4 | target.com/admin/ | 02-authentication.md |
| 5 | apply.target.com | 04-file-upload.md |

### Step 4: Deep Testing

Each targeted task goes deep on its specific area.

## Quick Start Example

### New Target: example.edu.pk

**Task 1 - Discovery:**
```
Target: https://example.edu.pk and all subdomains (*.example.edu.pk)

OBJECTIVE: Map the attack surface before testing.

DISCOVERY TASKS:
1. Subdomain enumeration (CT logs, DNS brute, reverse IP)
2. Per-subdomain fingerprinting (tech stack, WAF)
3. Endpoint mapping (robots.txt, common paths, JS analysis)
4. Authentication surface (login pages, password reset)

OUTPUT: Structured inventory of attack surface.
DO NOT exploit yet - discovery only.
```

**Wait for results, then create Task 2, 3, etc. based on findings.**

## Tips

1. **Always start with discovery** - never skip Phase 1
2. **One template per task** - focused testing is better
3. **Add scope properly** - `*.domain.com` for subdomains
4. **Review before creating sub-tasks** - prioritize high-value targets
5. **Disable .edu/.gov blocklist** if testing education/government sites

## Scope Checklist

Before starting any task:

- [ ] Root domain added: `target.com`
- [ ] Wildcard added: `*.target.com`
- [ ] Asset blocklist checked (`.edu`, `.gov` disabled if needed)
- [ ] Turbo mode enabled for auto-approvals
