# ARTEX Claude Code Instructions

## Self-Hosted LLM Setup (Vast.ai)

### Quick Start

```bash
# Start GPU and connect
~/bin/gpu-llm.sh start

# Check status
~/bin/gpu-llm.sh status

# Reconnect tunnel (if dropped)
~/bin/gpu-llm.sh tunnel
docker compose restart artex

# Stop (storage charges only)
~/bin/gpu-llm.sh stop

# Destroy (no charges)
~/bin/gpu-llm.sh destroy
```

### Working Configuration

```env
OPENAI_API_KEY=ollama
ARTEX_LLM_PROVIDER=openai
ARTEX_LLM_MODEL=glm-4.7-flash:q4_K_M
ARTEX_LLM_BASE_URL=http://host.docker.internal:11434/v1
ARTEX_LLM_PRIVATE_ENDPOINTS=host.docker.internal:11434
```

### Model Compatibility

| Model | Speed | Tool Calls | Recommendation |
|-------|-------|------------|----------------|
| glm-4.7-flash:q4_K_M | 130 tok/s | Works | Best choice |
| qwen2.5-coder:32b | 2.5 tok/s | Works | Too slow |
| qwen2.5-coder:14b | 65 tok/s | Fails | Don't use |
| qwen2.5-coder:7b | 102 tok/s | Fails | Don't use |

### Critical Settings for Local Models

| Setting | Required Value | Why |
|---------|----------------|-----|
| `traffic_capture` | ON | prove_goal needs captured traffic |
| `agent_traffic_binding` | ON | Agent binds traffic to findings |
| `context_window_k` | Set correctly | 0 = 200K default, overflows smaller models |
| Parallel slots | Workers + 3 | Too few = timeouts |

### Speed Requirements

| Speed | Result |
|-------|--------|
| < 10 tok/s | Workers timeout |
| 10-30 tok/s | Borderline |
| 65+ tok/s | Good |
| 130+ tok/s | Excellent |

### Vast.ai Notes

- SSH endpoints change dynamically (use `gpu-llm.sh` which auto-detects)
- Instance ID: 66925048
- GPU: RTX 3090 24GB
- Cost: ~$0.25/hr running, ~$0.01/hr stopped

### Tunnel Troubleshooting

If scan stops with `connection refused`:
1. Run `~/bin/gpu-llm.sh tunnel`
2. Run `docker compose restart artex`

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
