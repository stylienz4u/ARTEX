# ARTEX - Claude Code Instructions

## Overview

ARTEX is an autonomous security testing platform that uses AI agents to find vulnerabilities.

## Quick Start

### Start ARTEX
```bash
docker compose up -d
```
Access UI at: http://localhost:8787

### Create a Task
1. Go to UI → New Task
2. Select template (see Goal Templates below)
3. Replace `{{DOMAIN}}` with target
4. Add scope: `domain.com` and `*.domain.com`
5. Start task

## Goal Templates

Templates are stored in database (`task_templates` table) and in `docs/goal-templates/`.

### Available Templates

| Template | Key | Use For |
|----------|-----|---------|
| **Universal Deep Scan** | `universal-deep` | Any target - auto-detects tech stack |
| Quick Scan | `quick` | Fast scan, ~30 min |
| Deep Scan | `deep` | Comprehensive assessment |
| Bug Bounty Hunt | `bounty` | P1/P2 findings only |
| API Security | `api-scan` | REST/GraphQL APIs |
| WordPress Scan | `wordpress` | WordPress sites |

### Recommended: Universal Deep Scan

Auto-detects and tests:
- WordPress, Laravel, Django, Node.js, .NET, Java, Ruby, Go
- SQL/NoSQL/Command injection
- XSS, CSRF, Clickjacking
- IDOR, Auth bypass, JWT attacks
- File upload, SSRF, XXE
- Infrastructure (subdomain takeover, TLS, headers)

## Built-in Skills

Located in `skills/` directory:

| Skill | Purpose |
|-------|---------|
| `bbot-recon` | Subdomain enumeration, breadth-first recon |
| `api-recon` | API endpoint discovery |
| `nuclei-scan` | CVE and misconfiguration scanning |
| `ai-app-security` | AI application testing |
| `codeaudit` | Source code review |

## Configuration

### Environment Variables (.env)
```
ARTEX_SANDBOX=off          # Disable sandbox for local dev
ARTEX_ALLOW_UNISOLATED=1   # Allow unisolated mode
LLM_PROVIDER=openai
LLM_MODEL=glm-4.7-flash:q4_K_M
LLM_BASE_URL=https://ollama.tokgetter.com/v1
```

### Asset Blocklist

Disable `.edu` / `.gov` blocklist in UI for educational/government targets:
- System → Asset Interception → Disable rules

### Scope Setup

For each task, add:
1. Root domain: `example.com`
2. Wildcard subdomain: `*.example.com`

Enable Turbo mode for auto-approvals.

## Database

PostgreSQL tables:
- `tasks` - Active tasks
- `task_templates` - Goal templates
- `task_scope` - Domain scope per task
- `findings` - Discovered vulnerabilities
- `asset_intercept_rules` - Blocklist rules

### Add Template via SQL
```sql
INSERT INTO task_templates (name, nkey, description, goal, category_id)
VALUES ('My Template', 'my-template', 'Description', 'Goal text', 1);
```

## GPU Backend (Vast.ai)

Self-hosted LLM via Cloudflare Tunnel:
- Endpoint: `https://ollama.tokgetter.com`
- Model: `glm-4.7-flash:q4_K_M` (tool calling capable)
- GPU: RTX 3090 @ $0.254/hr

SSH: `ssh -i ~/.ssh/keys/servers/id_ed25519_servers root@ssh9.vast.ai -p 13060`

## Troubleshooting

### Task stuck on "network_access failed"
- Check task scope includes target domain + wildcard
- Check Asset Blocklist (disable .edu/.gov if needed)
- Restart ARTEX: `docker compose restart artex`

### Workers not claiming intents
- Check task status is "running" not "created"
- Check LLM connection: `curl https://ollama.tokgetter.com/v1/models`
- Check GPU is running

### View logs
```bash
docker logs artex-artex-1 --follow
```
