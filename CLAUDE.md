# ARTEX - Claude Code Instructions

## Overview

ARTEX is an autonomous security testing platform that uses AI agents to find vulnerabilities. This fork (`stylienz4u/ARTEX`) includes custom enhancements.

---

## CUSTOM ENHANCEMENTS (What We Built)

### Custom Skills (7 new, research-backed)

Located in `skills/` - these are **custom additions** to the base ARTEX:

| Skill | Lines | What It Does |
|-------|-------|--------------|
| **injection-testing** | ~600 | SQL, NoSQL, Command, SSTI, XXE, GraphQL, LDAP injection with WAF bypass |
| **waf-bypass** | ~500 | Cloudflare, AWS WAF, Akamai, ModSecurity bypass techniques |
| **auth-testing** | ~500 | JWT attacks, OAuth, MFA bypass, session hijacking, password reset flaws |
| **cms-testing** | ~400 | WordPress, Drupal, Joomla, Magento, Shopify specific testing |
| **infra-security** | ~400 | Subdomain takeover, DNS misconfig, TLS issues, cloud storage exposure |
| **file-upload** | ~400 | Extension bypass, magic bytes, web shells, polyglot files |
| **web-security** | ~350 | XSS (reflected/stored/DOM), CSRF, clickjacking, CORS |

### Custom Goal Templates (7 templates)

Stored in `task_templates` table AND `docs/goal-templates/`:

| Template | Key | Use For |
|----------|-----|---------|
| **Universal Deep Scan** | `universal-deep` | **RECOMMENDED** - Any target, auto-detects stack |
| Quick Scan | `quick` | Fast ~30 min scan |
| Deep Scan | `deep` | Comprehensive all-phase |
| Bug Bounty Hunt | `bounty` | P1/P2 findings only |
| API Security | `api-scan` | REST/GraphQL APIs |
| WordPress Scan | `wordpress` | WordPress sites |
| Full Security Assessment | `full-auto` | Everything |

### Custom Settings Applied

| Setting | Value | Why |
|---------|-------|-----|
| `web_search_backend` | `brave-free` | Better than DuckDuckGo, uses Google index |
| `web_search_enabled` | `true` | Live research when finding vulns |
| `turbo_mode` | `true` | Auto-approves scope requests |
| `.edu` blocklist | Disabled | Allow educational targets |
| `.gov` blocklist | Disabled | Allow government targets |

### Self-Hosted LLM (Vast.ai + Cloudflare Tunnel)

| Component | Details |
|-----------|---------|
| GPU | RTX 3090 @ $0.254/hr |
| Model | `glm-4.7-flash:q4_K_M` (tool calling capable) |
| Endpoint | `https://ollama.tokgetter.com/v1` |
| Provider | `openai` (OpenAI-compatible API) |
| Instance ID | 66925048 |
| SSH | `ssh -i ~/.ssh/keys/servers/id_ed25519_servers root@ssh9.vast.ai -p 13060` |

---

## Quick Start

### Start ARTEX
```bash
cd /Users/MAC/projects/artex
docker compose up -d
```
Access UI: http://localhost:8787

### Create a Task (Easy Way)
1. Go to UI → **New Task**
2. Select **Universal Deep Scan** template
3. Replace `{{DOMAIN}}` with target (e.g., `example.com`)
4. Add scope: `example.com` AND `*.example.com`
5. Click **Start**

That's it! ARTEX will:
- Discover all subdomains
- Detect technology stack (WordPress/Laravel/Django/etc.)
- Run appropriate tests automatically
- Use web search for exploitation research
- Report findings with PoC

---

## All Skills (25 Total)

### Original ARTEX Skills (18)
| Skill | Purpose |
|-------|---------|
| `api-recon` | API endpoint discovery |
| `api-security` | REST/GraphQL/WebSocket security |
| `bbot-recon` | Subdomain enumeration |
| `nuclei-scan` | CVE scanning |
| `ai-app-security` | LLM/RAG/MCP security |
| `codeaudit` | Source code review |
| `android-device` | Android device testing |
| `android-surface` | Android attack surface |
| `playwright-cli` | Browser automation |
| `scopesentry` | External scanner integration |
| `finding-evidence` | Evidence collection |
| `ghidra` | Binary analysis |
| `greybox-source` | Grey-box testing |
| `gsc-sast` | Static analysis |
| `patch-diff` | Patch analysis |
| `rea` | Reverse engineering |
| `edr-bypass-re` | EDR bypass research |
| `third-party-code-review` | Dependency review |

### Custom Skills (7) - **WE ADDED THESE**
| Skill | Purpose |
|-------|---------|
| `web-security` | XSS, CSRF, clickjacking, CORS |
| `injection-testing` | All injection types with bypasses |
| `waf-bypass` | Cloudflare, AWS, Akamai bypass |
| `auth-testing` | JWT, OAuth, MFA, sessions |
| `cms-testing` | WordPress, Drupal, Joomla |
| `infra-security` | Subdomain takeover, DNS, TLS |
| `file-upload` | Upload bypass, web shells |

---

## Configuration

### Environment Variables (.env)
```bash
# LLM Configuration (self-hosted)
LLM_PROVIDER=openai
LLM_MODEL=glm-4.7-flash:q4_K_M
LLM_BASE_URL=https://ollama.tokgetter.com/v1

# Sandbox (disabled for local dev)
ARTEX_SANDBOX=off
ARTEX_ALLOW_UNISOLATED=1
```

### Database Settings (Already Applied)
```sql
-- Web search with Brave (Google-quality)
UPDATE settings SET value = 'brave-free' WHERE key = 'web_search_backend';

-- Turbo mode (auto-approve scope)
INSERT INTO settings (key, value) VALUES ('turbo_mode', 'true') ON CONFLICT DO NOTHING;
```

### Asset Blocklist (Already Disabled)
```sql
-- Disable .edu and .gov blocklists
UPDATE asset_intercept_rules SET enabled = false WHERE pattern IN ('.edu', '.gov', '.edu.cn', '.gov.cn');
```

---

## Scope Setup for New Tasks

**IMPORTANT:** Every task needs proper scope or workers get blocked.

1. Add root domain: `example.com`
2. Add wildcard: `*.example.com`
3. If `.edu` or `.gov` target, verify blocklist is disabled

### Via SQL
```sql
INSERT INTO task_scope (task_id, kind, domain, source, approved_by_operator)
VALUES 
  (TASK_ID, 'root_domain', 'example.com', 'manual', true),
  (TASK_ID, 'subdomain', '*.example.com', 'manual', true);
```

---

## GPU Management (Vast.ai)

### Check Status
```bash
ssh -i ~/.ssh/keys/servers/id_ed25519_servers root@ssh9.vast.ai -p 13060 "nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader"
```

### Cost
- Running: $0.254/hr
- Stopped: ~$0.01/hr (storage only)
- Monthly (10 hrs/day): ~$91

### Stop to Save Money
```bash
# Via Vast.ai CLI or web console
vastai stop instance 66925048
```

### Restart
```bash
vastai start instance 66925048
# Then verify Ollama is running:
curl https://ollama.tokgetter.com/v1/models
```

---

## Troubleshooting

### "network_access failed" / "domain not in scope"
```bash
# Add wildcard scope
docker exec artex-postgres-1 psql -U artex -d artex -c "
INSERT INTO task_scope (task_id, kind, domain, source, approved_by_operator)
VALUES (TASK_ID, 'subdomain', '*.domain.com', 'manual', true);
"
docker compose restart artex
```

### Workers not claiming intents
1. Check task is "running" not "created" (start it in UI)
2. Check LLM: `curl https://ollama.tokgetter.com/v1/models`
3. Check GPU: SSH and run `nvidia-smi`

### Cloudflare 524 timeout
- Model request took too long
- Check GPU utilization
- Restart ARTEX: `docker compose restart artex`

### View logs
```bash
docker logs artex-artex-1 --follow
docker logs artex-artex-1 --since 5m 2>&1 | grep -iE "error|task|claimed"
```

---

## Database Quick Reference

### Key Tables
| Table | Purpose |
|-------|---------|
| `tasks` | Active security tasks |
| `task_templates` | Goal templates |
| `task_scope` | Domain scope per task |
| `findings` | Discovered vulnerabilities |
| `settings` | System configuration |
| `asset_intercept_rules` | Blocklist rules |

### Common Queries
```sql
-- List templates
SELECT name, nkey FROM task_templates;

-- Check task status
SELECT id, status FROM tasks;

-- Check scope for task
SELECT * FROM task_scope WHERE task_id = X;

-- Check settings
SELECT key, value FROM settings WHERE key LIKE '%search%';

-- Check blocklist
SELECT pattern, enabled FROM asset_intercept_rules;
```

---

## Git Repository

- **Fork:** `github.com/stylienz4u/ARTEX`
- **Upstream:** `github.com/BaaRai/ARTEX`
- **Branch:** `main`

### Sync with upstream
```bash
git fetch upstream
git merge upstream/main
git push origin main
```

---

## File Locations

| What | Where |
|------|-------|
| Skills | `skills/*/skill.md` |
| Goal templates (docs) | `docs/goal-templates/*.md` |
| Docker config | `docker-compose.yml` |
| Environment | `.env` |
| This file | `CLAUDE.md` |

---

## Session Handoff Notes

When continuing work in a new session:

1. **GPU Status:** Check if Vast.ai instance is running
2. **ARTEX Status:** `docker compose ps`
3. **Active Tasks:** Check UI at http://localhost:8787
4. **Findings:** Review any new findings in UI

### Cost Tracking
- GPU hours used this month: Check Vast.ai console
- Estimated monthly: ~$91 (10 hrs/day)
