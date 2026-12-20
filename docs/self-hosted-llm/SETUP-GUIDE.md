---
name: vastai-self-hosted-llm
description: "Self-hosted LLM setup on Vast.ai GPU for ARTEX - model recommendations, tool calling compatibility, and cost analysis"
metadata:
  node_type: memory
  type: reference
  originSessionId: e6055c57-a3f8-4a11-b1d1-f3fe592b2f9c
  modified: 2026-12-20T11:56:46.320Z
---

# Self-Hosted LLM for ARTEX on Vast.ai

**Setup Date:** 2026-12-20
**GPU:** RTX 3090 24GB on Vast.ai ($0.25/hr)
**Instance ID:** 66925048

## Cloudflare Tunnel (Permanent Solution)

No SSH tunnel needed! Cloudflare handles reconnection automatically.

| Setting | Value |
|---------|-------|
| **URL** | `https://ollama.tokgetter.com` |
| **Tunnel ID** | `f890f0b5-0c9c-4d77-bde8-999b56404117` |
| **Tunnel Name** | `artex-ollama-gpu` |
| **Domain** | tokgetter.com |
| **Auto-reconnects** | Yes (Cloudflare managed) |

## Working Configuration

```bash
# .env settings for ARTEX (Cloudflare Tunnel)
OPENAI_API_KEY=ollama
ARTEX_LLM_PROVIDER=openai
ARTEX_LLM_MODEL=glm-4.7-flash:q4_K_M
ARTEX_LLM_BASE_URL=https://ollama.tokgetter.com/v1
ARTEX_LLM_PRIVATE_ENDPOINTS=ollama.tokgetter.com:443
```

## Model Compatibility with ARTEX Tool Calling

| Model | Size | Speed | VRAM | Tool Calls | Notes |
|-------|------|-------|------|------------|-------|
| **glm-4.7-flash:q4_K_M** | 19GB | 130 tok/s | 20GB | **Works** | MoE architecture, best choice |
| qwen2.5-coder:32b | 19GB | 2.5 tok/s | 23GB | Works | Too slow |
| qwen2.5-coder:14b | 9GB | 65 tok/s | 15GB | **Fails** | Returns plain text instead of tool calls |
| qwen2.5-coder:7b | 4.7GB | 102 tok/s | 6.6GB | **Fails** | Returns plain text instead of tool calls |

**Why:** ARTEX requires structured tool calls via `/v1/chat/completions`. Smaller Qwen models don't follow the tool format reliably. GLM-4.7-Flash has native tool-calling support.

## Other Recommended Models (not yet tested)

From research on 2026-12-20:
- **GPT-OSS 20B** (14GB) - Native function calling, adjustable reasoning
- **Devstral Small 2 24B** (15GB) - Designed for tools and codebase analysis
- **Gemma 4 12B Q4** (8GB) - Google's structured tool use, smaller footprint

## Management Script

Location: `~/bin/gpu-llm.sh`

Commands:
- `gpu-llm.sh status` - Check instance and credit
- `gpu-llm.sh start` - Start stopped instance
- `gpu-llm.sh stop` - Stop (storage charges only)
- `gpu-llm.sh destroy` - Destroy (no charges)
- `gpu-llm.sh tunnel` - Start SSH tunnel for local access
- `gpu-llm.sh ssh` - SSH into instance
- `gpu-llm.sh test` - Test LLM endpoint

## SSH Tunnel (Backup - Not needed with Cloudflare)

With Cloudflare Tunnel, SSH tunnel is not needed. For backup only:

```bash
# Use gpu-llm.sh which auto-detects current SSH endpoint
~/bin/gpu-llm.sh tunnel
```

## Cost Analysis

| State | Cost | Notes |
|-------|------|-------|
| Running | $0.25/hr | GPU + storage |
| Stopped | ~$0.01/hr | Storage only |
| Destroyed | $0 | Must re-setup |

**Budget:** ~$4-5 credit lasts ~17-20 hours of GPU time

## vs API Services

| Aspect | Claude/OpenAI API | Self-Hosted |
|--------|-------------------|-------------|
| Cost | Per token | Per hour (flat) |
| Quality | Best | Good |
| Rate Limits | Yes | No |
| Privacy | External | Local |
| Setup | API key only | GPU + tunnel |

**Use self-hosted for:** Long autonomous scans, budget-limited work, no rate limits needed
**Use API for:** Best quality, complex reasoning, quick tasks

---

## Learnings from ARTEX GitHub Issues (2026-12-20)

### Critical Settings for Local Models (from docs/local-models.md)

| Setting | Required | Why |
|---------|----------|-----|
| `traffic_capture` | ON | prove_goal needs captured traffic for HTTP findings |
| `agent_traffic_binding` | ON | Agent needs to bind traffic to findings |
| `context_window_k` | Set correctly | 0 = assumes 200K, overflows smaller models |
| Parallel slots | Workers + 3 | Too few = timeouts |

### Known Issues with Local Models (from GitHub issues)

1. **Issue #1334:** User with 2x P100 (32GB) + Qwen 27B @ 10 tok/s
   - Only 1/8 objectives completed in 3 hours
   - Workers timing out after ~1 hour each
   - Context overflow with NOA enabled
   - **Question:** Is 10 tok/s too slow for ARTEX?

2. **Issue #1523:** Context requirements
   - Claims ARTEX needs 5-100M tokens for simple pentesting
   - Most models have 1M context max
   - High-end models have 10M context

3. **Issue #1731:** Using Claude Code as LLM backend
   - Current ARTEX only supports API keys or Ollama
   - MCP server exists but only 10 REST wrappers
   - Full tool set has 55+ tools (27 worker, 28 planner)
   - Safety gates run as PreToolUse hooks

### Model Speed Requirements (observed)

| Speed | Usability |
|-------|-----------|
| 2.5 tok/s | Too slow - workers timeout |
| 10 tok/s | Borderline - some timeouts |
| 65+ tok/s | Good |
| 130+ tok/s | Excellent |

### GLM-4.7-Flash Performance

- MoE architecture (30B params, 3B active)
- 130 tok/s on RTX 3090
- Tool calling works
- τ²-Bench agent score: 79.5 (vs GPT-OSS 20B: 47.7)
