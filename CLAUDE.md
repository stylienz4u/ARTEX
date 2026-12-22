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
| `web_search_enabled` | `true` | ⚠️ **global flag only — web search is OFF in practice**, see below |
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

**The prefix is `ARTEX_LLM_`** — an unprefixed `LLM_MODEL=` is read by nothing (verified
2026-12-22: `grep -oE '^[A-Z_]*LLM[A-Z_]*' .env`). And **`.env` does not pick the model**: a
saved `llm_profiles` row wins over env (see the next section), so changing these alone has no
effect while a profile exists.

```bash
# LLM Configuration (self-hosted) - overridden by llm_profiles row if one exists
ARTEX_LLM_PROVIDER=openai
ARTEX_LLM_MODEL=glm-4.7-flash:q4_K_M
ARTEX_LLM_BASE_URL=https://ollama.tokgetter.com/v1
ARTEX_LLM_API_KEY=ollama
# Allowlist for non-public LLM hosts; a host missing here fails with
# "endpoint URL host is not allowed" before any request is sent.
ARTEX_LLM_PRIVATE_ENDPOINTS=host.docker.internal:11434,localhost:11434,ollama.tokgetter.com:443

# Sandbox (disabled for local dev)
ARTEX_SANDBOX=off
ARTEX_ALLOW_UNISOLATED=1
```

`.env` edits need `docker compose up -d artex` (recreate). `restart` does **not** reload them —
and a recreate kills any scan in flight, so do it between tasks, not during one.

### Database Settings (Already Applied)
```sql
-- Web search with Brave (Google-quality)
UPDATE settings SET value = 'brave-free' WHERE key = 'web_search_backend';

-- Turbo mode (auto-approve scope)
INSERT INTO settings (key, value) VALUES ('turbo_mode', 'true') ON CONFLICT DO NOTHING;
```

### LLM Profile — `max_tokens` MUST be set (2026-12-22)

The live config is the `llm_profiles` row, **not** `.env`: `server.go` prefers a saved profile, and `agent/provider.go` cannot set a context window from env (it assumes 200K).

```sql
-- id=1 is the default profile. max_tokens=0 is a TRAP on small-context models.
UPDATE llm_profiles SET format='ollama', base_url='http://host.docker.internal:11434',
  model='qwen3.8:27b', context_window_k=72, max_tokens=4096 WHERE id=1;
```

**`max_tokens=0` makes workers unusable below ~110K context.** `agent/noa_budget.go:31` computes
`EstimateInputTokens + max(MaxTokens,0) + 512` and refuses the request *before transport* when it
exceeds `context_window_k * 1000`. With `max_tokens=0` the worker sends **32768**, so a worker's
measured floor was ~72,200 est tokens before touching any target data:

| Component | Est. tokens | Measured from |
|---|---|---|
| `max_tokens` reservation | 32,768 | captured request |
| Tool schemas (63 tools) | 29,870 | 89,612 bytes |
| System prompt | 8,191 | 24,503 bytes |
| Messages | 2,287 | 6,863 bytes |

Workers' real replies are 294–1,085 tokens, so 4096 is ~4x headroom. Setting it cut the floor to
~45,600 est and workers ran on a 65,536-token model for the first time.

`context_window_k` is a *pre-transport gate*, not the model's window — raise it, don't lower it.
Max safe value = `(server_ctx - reply_reserve) * 1.10`; the estimator is only ~10% high (measured:
77,400 chars of JSON = 23,409 real tokens vs chars/3 = 25,800), so there is no slack to reclaim by
over-sizing it. Lowering it makes things worse: the protected part (system + tools + newest tool
results) is a fixed floor compaction may not evict — that is what "protected context cannot fit" means.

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

### "noa request budget exceeded ... protected context cannot fit"
Set `llm_profiles.max_tokens` (see LLM Profile above) — it is added to the input estimate, and `0`
sends 32768. Do **not** lower `context_window_k`; that makes it worse. Compare the reported
`estimate` against the components table above to see which part is oversized.

### Workers not claiming intents
1. **`tasks.paused` is a BOOLEAN COLUMN SEPARATE FROM `tasks.status`** — and it is the flag workers
   honour. A task can read `status='running'` while `paused=t` and silently do nothing:
   `UPDATE tasks SET paused=false, paused_at=NULL WHERE id=<id>;`
2. **The manager reads task state only at startup — it does not poll Postgres.** Any direct DB edit
   to a task needs `docker compose restart artex` to take effect. UI actions go through the API and
   apply immediately; SQL edits do not.
3. Stale claims survive a crash: clear with
   `UPDATE exploration_nodes SET owner=NULL, last_heartbeat_at=NULL, unclaim_token=NULL WHERE ...`
4. Check task is "running" not "created" (start it in UI)
5. Check LLM: `curl https://ollama.tokgetter.com/v1/models`
6. Check GPU: SSH and run `nvidia-smi`

### Capturing the exact LLM request (how the floor above was measured)
Point the profile at a local HTTP server that dumps the body, raise `context_window_k` high enough
that the gate does not refuse it, add the host to `ARTEX_LLM_PRIVATE_ENDPOINTS` in `.env`
(**`.env` changes need `docker compose up -d artex`, not `restart`**), then restart and revert after.
Transcripts under `data/transcripts/` record only messages — never the system prompt or tool schemas.

### 🔴 `[isolation] !! Self-test failure: the file tools opened /app/keys/...`
Logged on every boot, and it is accurate, not noise. With `ARTEX_SANDBOX=off` +
`ARTEX_ALLOW_UNISOLATED=1` the agent runs as root in the app container, so its own file tools can
read ARTEX's `/app/keys/jwt.key` (32 B) and `/app/keys/secret.key` (45 B) — the JWT signing key and
app secret, both dated 2026-12-19. An agent that reads them can also reach the network through
Bash/WebFetch. **Accepted deliberately for local dev** (2026-12-22): this is the configuration that
makes scans run at all here, and the recording proxy is bound to `127.0.0.1` only.

What that acceptance depends on — re-check before changing any of it:
- `docker compose ps` must keep showing `127.0.0.1:8788->8788`. Binding 8788 to `0.0.0.0` puts an
  unauthenticated recording proxy on the LAN; it was briefly set that way and reverted 2026-12-22.
- 8787 (the UI) **is** on `0.0.0.0` on purpose, so the UI is reachable from a phone on the same
  Wi-Fi. That is a deliberate owner choice, not a mistake.
- Rotating the two keys invalidates existing sessions and tokens; nothing else depends on them.
- Turning isolation back on also enables `network_access` (below), but expect the sandbox to need
  real configuration before scans run again.
Note `docker-compose.yml` defaults to `ARTEX_SANDBOX: ${ARTEX_SANDBOX:-required}` — i.e. isolation
is ARTEX's own default and `.env` is what turns it off here. The
`ARTEX_ALLOW_UNISOLATED: ${ARTEX_ALLOW_UNISOLATED:-}` passthrough is a local addition (`aeab57f7`)
and is not upstream; keep it when merging upstream or `.env` stops reaching the container.

### `NETWORK_POLICY_UNAVAILABLE: network_access requires mandatory Docker task egress`
Expected with `ARTEX_SANDBOX=off` / `ARTEX_ALLOW_UNISOLATED=1`: the `network_access` tool needs
egress enforcement, which is off. **Not a scope or connectivity problem** — verified 2026-12-22
that the target answered from inside the container both ways (`direct: 200`, `via proxy: 200`).
Workers fall back to Bash/WebFetch on their own; it costs one wasted turn each, nothing more.
Enabling it means `docker-compose.egress.yml` with `EGRESS_MODE=enforce`.

### `tasks.status` is stale — don't trust it to tell you a task is dead
The manager holds task state in memory, so a task actively being worked can read
`status='created'` in Postgres for its whole life (verified 2026-12-22: task 17 read `created`
while the planner was finishing rounds and three workers held claimed intents). Judge liveness
from the log, not the column:
```bash
docker logs artex-artex-1 --tail 20 2>&1 | grep -E '\[planner\]|\[worker|\[task\]'
```
Container logs are **UTC**; this Mac is PKT (+05:00), so `12:31` in a log line is `17:31` local.
`docker compose up -d artex` **recreates** the container and throws away its log history — take
the evidence you need before recreating, or you lose the record of what the scan did.

### Endpoint choice: use the SSH tunnel, not `ollama.tokgetter.com` (settled 2026-12-22)
The hostname's origin limit is **125 s** (`proxy_read_timeout`, not editable on the Free plan) and
**`stream: true` does not get round it**: measured with the slot held 32.3 s, a streamed 8-token call
got its first byte after **30.9 s** (3.2 s on an idle box), so under contention time-to-first-byte
tracks queue wait. ~30 of 112 successful calls would have crossed 125 s before first byte. The
tunnel is also ~3x faster round-trip (0.46 s vs 1.56 s to `/api/version`).

**The old "Cloudflare 524 timeout" advice here was wrong** — Cloudflare logged no 524 for this
hostname in 23 h and no incident was ever recorded; that entry was written from a different cause.

Tunnel symptom when down: `dial tcp 192.168.65.254:11434: connect: connection refused` (that is
`host.docker.internal` seen from inside the container) and intents ending `blocked (facts=0 ...)`.
A bare `ssh -N -f` dies silently and this host's SSH config waits 60 s × 1200 before giving up, so
run it with keepalives in a restart loop (the box IP changes on every stop/start):
```bash
while true; do
  ssh -N -o BatchMode=yes -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=15 -o ServerAliveCountMax=3 \
      -i ~/.ssh/artex-key.pem -L 11434:localhost:11434 ubuntu@<IP>
  sleep 5
done
```

### 🔴 The circuit breaker is persisted — restarting does not clear it
`llm_profile_health` stores it and `[llmpool] restored circuit-breaker state` reloads it at boot.
Cooldown ladder 1 min → 5 min → **30 min** (last rung repeats), tripping after 3 consecutive
transient failures (`llmpool/health.go:22,39`). A dead tunnel produced 16 trips on 2026-12-22 and
the breaker then held a task across **two restarts** while the endpoint was already healthy.
**Editing the row while the container runs does NOT work** (measured 2026-12-22): the row was
cleared and the container restarted twice, and the task still did not move until **14:01:04**, one
second after the original `cooling_until=14:01:03Z`. The registry persists its in-memory state back
to the row, so a live edit gets overwritten on shutdown. **Stop the container first:**
```bash
docker compose stop artex
docker exec artex-postgres-1 psql -U artex -d artex -c \
  "UPDATE llm_profile_health SET fails=0, trips=0, open_until=NULL, last_error='' WHERE profile_id=1;"
docker compose start artex
```
`last_error` is **NOT NULL** — passing NULL rolls the whole UPDATE back silently. Confirm the clear
took by the *absence* of `[llmpool] restored circuit-breaker state` in the new boot, and check the
worker count from `ARTEX backend listening version=dev addr=:8787 data=/app/data workers=2`.

**Consequence worth remembering:** after fixing a dead endpoint, ARTEX can sit idle for up to 30
minutes with *no log output at all* — `snapshotFor()` returns nil and the worker loop sleeps 1.5 s
and continues silently forever. Do not mistake that silence for a broken model or config.

### 🔴 Web search is OFF for the agents that do the work (verified 2026-12-22)
`settings.web_search_enabled = true` is **not sufficient**. `server/server.go:611-614`: the backend
and key come from global config but **each agent decides on/off**, via `agents.web_search`. That
column is `false` for `worker`, `planner` and `goals`, so no agent that investigates a target can
search. The README claim that ARTEX will "use web search for exploitation research" is therefore
not true as configured. To actually enable it:
```sql
UPDATE agents SET web_search = true WHERE key IN ('worker','planner');
```
Check it with `SELECT key, web_search, run_seconds, max_turns FROM agents;` — don't infer it from
the `settings` row.

### Why workers end `exhausted` with `facts=1 assets=0 findings=0` — it is arithmetic
`agents.run_seconds = 1200` (20 min) is the per-intent wall-clock budget, applied at
`server/task_llm.go:870`. Turns available = 1200 ÷ per-call latency:

| Model | Call latency | Turns in 1200 s |
|---|---|---|
| DeepSeek-V4.1-Flash (API) | 4.0 s | ~300 |
| glm-4.7-flash (3090, solo) | 29.0 s | ~41 |
| qwen3.8:27b (contended) | 125.7 s | **~9** |

Nine turns is not enough for an intent that must probe, read results, adapt and write a finding —
so it writes one fact and dies. Raising `run_seconds` buys turns at the cost of longer tasks;
cutting per-call latency buys them for free. `max_turns = 0` means unlimited turns, so time is the
only binding limit.

### Worker concurrency — the main latency lever
`settings.workers` (default **3**, `server/manager.go:403`) sets work-agents per task, read at
`engine.Run` so it **applies to tasks started afterwards**. `task_concurrency_enabled` /
`task_concurrency_limit` cap simultaneous *tasks* (default off / 5) — with it off, two tasks stack
2×(workers+planner) callers onto Ollama's single slot.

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
| `llm_usage` | **Per-call LLM telemetry — the only populated one** |
| `exploration_nodes` | Intents; joined to a task via `exploration_id`, not `task_id` |

### 🔴 LLM telemetry lives in `llm_usage`; `llm_records` is an empty decoy

`llm_records` exists with an almost identical schema and has **0 rows** (verified 2026-12-22) — a
query against it returns nothing and looks like "no activity", not like a wrong table. Column names
differ from the obvious guesses, so spell them out:

```sql
-- llm_usage: id, ts, task_id, exploration_id, worker, model, profile_name,
--            latency_ms, input_tokens, output_tokens, cache_read, cache_write, status
-- NOT created_at / agent / duration_ms / cache_read_tokens.
-- `worker` is the AGENT NAME ('worker','planner','goals','compactor'), not a slot id.
-- `status` is 'ok' or 'error'; exploration_id is TEXT (cast before comparing to an int).
SELECT worker, count(*), count(*) FILTER (WHERE status='ok') AS ok,
       round(avg(latency_ms) FILTER (WHERE status='ok')/1000.0,1) AS avg_s,
       round(avg(input_tokens) FILTER (WHERE status='ok')) AS avg_in,
       round(100.0*count(*) FILTER (WHERE cache_read>0)/count(*),1) AS cache_pct
FROM llm_usage WHERE model='<model>' AND worker<>'' GROUP BY worker ORDER BY avg_in DESC;
```

`exploration_nodes` has **no `task_id` and no `status`** — the columns are `exploration_id` and
`state`. The troubleshooting snippets above that clear stale claims use `exploration_nodes`
correctly; a `WHERE task_id=` against it just errors.

### 🔴 Near-zero prefix caching was OLLAMA'S doing, not the model's (settled 2026-12-22)

Measured over every call of each model under **Ollama**. Same ARTEX, same prompt shapes, same agents.
`hit %` here = **share of calls with any cache hit at all**, which is not the same as share of
tokens reused — see the two-metrics note below:

| agent | **glm-4.7-flash** (n=2,344) |  | **qwen3.8:27b** (n=232) |  |
|---|---|---|---|---|
|  | avg input | calls w/ a hit % | avg input | calls w/ a hit % |
| worker | 29,672 | **90.2** | 32,292 | **1.4** |
| planner | 27,548 | 92.4 | 21,725 | 40.3 |
| goals | 3,281 | 85.7 | 2,958 | 72.7 |
| compactor | 1,215 | 90.8 | 1,167 | 75.0 |

Under Ollama, GLM is flat at ~90% regardless of prompt size while qwen3.8 collapses as prompts grow.
**Two explanations were proposed for that and BOTH were tested and refuted. Do not revive either.**

1. ~~Server-window capacity~~ — GLM served a ~32K window (max input 32,767) with worker prompts
   averaging 29,672, i.e. **91% of the window for a single caller**, and still hit on 90.2% of
   1,863 calls; qwen's far-less-pressured planner (21,725 of 65,536, 33%) managed only 40.3%.
   Capacity predicts the opposite ordering.
2. ~~qwen3.8's hybrid recurrent state can only continue from where the last prompt ended~~ — my own
   guess, and wrong. **The same model on SGLang reused 28,224 of ~30,180 prompt tokens (93.5%) for
   every caller at both 4 and 6 concurrency**, after missing only its first two calls.

So the cause is the **serving stack's prefix-cache implementation for this model**, not the model
family and not the window. Practical consequence: a model that caches badly on one server may cache
fine on another — **re-measure on the stack you will actually run, and never carry a cache figure
across servers.** Under SGLang on the g6e, qwen3.8-FP8 ran 26.6 s at 4 callers vs GLM's 12.1 s, so
GLM still won, but on raw speed rather than on caching.

**Two different cache metrics, both valid, easy to confuse:**
- *Share of calls with any hit* — what the `llm_usage` query above computes (GLM 90.2%). Good for
  "is caching working at all".
- *Share of prompt tokens reused* — GLM 65.9% on the same data. **Use this one for reasoning about
  speed**, since prefill cost scales with tokens actually re-read, not with how many calls hit.

**Judge a candidate model on token-reuse rate as well as tok/s.** At 30K inputs, re-prefilling the
whole prompt every call dominates, so a fast model that cannot reuse a prefix loses to a slower one
that can. Always record `cache_read` next to latency when comparing boxes or models.

### Judging a run's health: bucket errors by time before believing a failure rate

Error rows cluster. A flat `count(*) FILTER (WHERE status<>'ok')` over an hour that spans an
endpoint outage reports a two-thirds failure rate that is really one dead-tunnel window:

```sql
SELECT to_char(date_trunc('hour',ts) + interval '10 min' * floor(extract(minute from ts)/10),'HH24:MI') AS t,
       count(*) FILTER (WHERE status='ok') AS ok, count(*) FILTER (WHERE status<>'ok') AS err,
       round(avg(latency_ms) FILTER (WHERE status='ok')/1000.0) AS ok_avg_s
FROM llm_usage WHERE ts > now() - interval '90 minutes' GROUP BY 1 ORDER BY 1;
```
On 2026-12-22, 45 of 48 errors sat in one 10-minute bucket matching the tunnel death, and the
window after recovery was 19 calls / 0 errors. **Every error row ever recorded has
`input_tokens=0 AND output_tokens=0`** (365 of 365 across all models) — they are aborts and
cancellations, never a bad model response, so an error row never indicts the model.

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
