# ARTEX Claude Code Instructions

## Self-Hosted LLM Setup (Vast.ai + Cloudflare Tunnel)

### Quick Start

```bash
# Start GPU
~/bin/gpu-llm.sh start

# Check status
~/bin/gpu-llm.sh status

# Stop (storage charges only)
~/bin/gpu-llm.sh stop

# Destroy (no charges)
~/bin/gpu-llm.sh destroy
```

### Working Configuration (Cloudflare Tunnel - Permanent)

```env
OPENAI_API_KEY=ollama
ARTEX_LLM_PROVIDER=openai
ARTEX_LLM_MODEL=glm-4.7-flash:q4_K_M
ARTEX_LLM_BASE_URL=https://ollama.tokgetter.com/v1
ARTEX_LLM_PRIVATE_ENDPOINTS=ollama.tokgetter.com:443
```

### Cloudflare Tunnel Setup

| Setting | Value |
|---------|-------|
| **URL** | `https://ollama.tokgetter.com` |
| **Tunnel ID** | `f890f0b5-0c9c-4d77-bde8-999b56404117` |
| **Tunnel Name** | `artex-ollama-gpu` |
| **Domain** | tokgetter.com |
| **Auto-reconnects** | Yes (Cloudflare managed) |

No SSH tunnel needed! Cloudflare handles reconnection automatically.

After GPU restart, if cloudflared not running:
```bash
# SSH to GPU and start tunnel
cloudflared tunnel run --token <token>
```

### Model Compatibility

| Model | Speed | Tool Calls | Recommendation |
|-------|-------|------------|----------------|
| glm-4.7-flash:q4_K_M | 130 tok/s | Works | Best choice |
| qwen2.5-coder:32b | 2.5 tok/s | Works | Too slow |
| qwen2.5-coder:14b | 65 tok/s | Fails | Don't use |
| qwen2.5-coder:7b | 102 tok/s | Fails | Don't use |

### Critical Settings for Local Models (Applied)

| Setting | Value | How to Apply |
|---------|-------|--------------|
| `traffic_capture` | true | DB: `settings` table |
| `agent_traffic_binding` | true | DB: `settings` table |
| `context_window_k` | 30 | DB: `llm_profiles` table |
| Parallel slots | 5 | Ollama default |

**Apply via SQL:**
```sql
INSERT INTO settings (key, value) VALUES ('traffic_capture', 'true') ON CONFLICT (key) DO UPDATE SET value = 'true';
INSERT INTO settings (key, value) VALUES ('agent_traffic_binding', 'true') ON CONFLICT (key) DO UPDATE SET value = 'true';
INSERT INTO llm_profiles (name, format, model, context_window_k, is_default) VALUES ('glm-4.7-flash', 'openai', 'glm-4.7-flash:q4_K_M', 30, true);
```

### Speed Requirements

| Speed | Result |
|-------|--------|
| < 10 tok/s | Workers timeout |
| 10-30 tok/s | Borderline |
| 65+ tok/s | Good |
| 130+ tok/s | Excellent |

### Vast.ai Notes

- Instance ID: 66925048
- GPU: RTX 3090 24GB
- Cost: ~$0.25/hr running, ~$0.01/hr stopped
- SSH endpoints change dynamically (handled by Cloudflare now)

### Cost Comparison

| Method | Cost Model | Best For |
|--------|------------|----------|
| Claude/OpenAI API | Per token | Quality, complex reasoning |
| Self-hosted (Vast.ai) | Per hour | Long scans, budget work |

### Memory Location

Session learnings stored at:
`~/.claude/projects/-Users-MAC-projects-artex/memory/`

### Related Files

- `~/bin/gpu-llm.sh` - GPU management script
- `.env` - ARTEX LLM configuration
- `docs/local-models.md` - Official local model docs
