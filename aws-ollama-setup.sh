#!/bin/bash
set -e

# =============================================================================
# AWS Ollama Setup Script for ARTEX
# GPU: g6e.xlarge (L4 24GB) or similar
# Model: qwen3.8:27b with 64K context
# Features: Auto-shutdown, Mattermost alerts, hourly status
# =============================================================================

# Configuration
MATTERMOST_WEBHOOK="${MATTERMOST_WEBHOOK:-}"  # Set this or pass as env var
INSTANCE_NAME="ollama-artex"
MODEL="qwen3.8:27b"
CONTEXT_LENGTH=64000
AUTO_SHUTDOWN_HOURS=3
OLLAMA_PORT=11434

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $1"; }
warn() { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $1"; }
error() { echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $1"; }

# Send Mattermost notification
notify() {
    local message="$1"
    local icon="${2:-:robot:}"

    if [ -n "$MATTERMOST_WEBHOOK" ]; then
        curl -s -X POST "$MATTERMOST_WEBHOOK" \
            -H 'Content-Type: application/json' \
            -d "{\"text\": \"$icon **$INSTANCE_NAME**: $message\"}" \
            > /dev/null 2>&1 || true
    fi
    log "$message"
}

# Get instance metadata
get_instance_info() {
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "N/A")
    INSTANCE_TYPE=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-type)
}

# =============================================================================
# STEP 1: System Setup
# =============================================================================
setup_system() {
    log "Starting system setup..."
    notify "Starting setup on $INSTANCE_TYPE" ":rocket:"

    # Update system
    apt-get update -qq
    apt-get upgrade -y -qq

    # Install dependencies
    apt-get install -y -qq curl jq htop nvtop

    log "System updated"
}

# =============================================================================
# STEP 2: Verify GPU
# =============================================================================
verify_gpu() {
    log "Verifying GPU..."

    if ! command -v nvidia-smi &> /dev/null; then
        error "nvidia-smi not found. GPU drivers may not be installed."
        notify "GPU driver issue - nvidia-smi not found" ":warning:"
        exit 1
    fi

    GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -1)
    GPU_MEM=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader | head -1)

    log "GPU: $GPU_NAME ($GPU_MEM)"
    notify "GPU detected: $GPU_NAME ($GPU_MEM)" ":white_check_mark:"
}

# =============================================================================
# STEP 3: Install Ollama
# =============================================================================
install_ollama() {
    log "Installing Ollama..."

    if command -v ollama &> /dev/null; then
        log "Ollama already installed: $(ollama --version)"
    else
        curl -fsSL https://ollama.com/install.sh | sh
        log "Ollama installed: $(ollama --version)"
    fi

    # Create systemd service with custom environment
    cat > /etc/systemd/system/ollama.service << EOF
[Unit]
Description=Ollama LLM Server
After=network-online.target

[Service]
Environment="OLLAMA_HOST=127.0.0.1"
Environment="OLLAMA_CONTEXT_LENGTH=$CONTEXT_LENGTH"
Environment="OLLAMA_KEEP_ALIVE=24h"
ExecStart=/usr/local/bin/ollama serve
Restart=always
RestartSec=3
User=root

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable ollama
    systemctl restart ollama

    # Wait for Ollama to start
    sleep 5

    # Verify Ollama is running
    if curl -s http://127.0.0.1:$OLLAMA_PORT/api/tags > /dev/null; then
        log "Ollama running on port $OLLAMA_PORT"
    else
        error "Ollama failed to start"
        notify "Ollama failed to start" ":x:"
        exit 1
    fi
}

# =============================================================================
# STEP 4: Pull Model
# =============================================================================
pull_model() {
    log "Pulling model: $MODEL (this may take 10-20 minutes)..."
    notify "Downloading $MODEL (~18GB)..." ":hourglass:"

    START_TIME=$(date +%s)

    ollama pull $MODEL

    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))

    log "Model pulled in ${DURATION}s"
    notify "Model $MODEL ready (downloaded in ${DURATION}s)" ":white_check_mark:"
}

# =============================================================================
# STEP 5: Verify Setup
# =============================================================================
verify_setup() {
    log "Verifying setup..."

    # Check model is loaded with 100% GPU
    ollama run $MODEL "Say OK" --verbose 2>&1 | head -5

    # Check ollama ps
    log "Checking GPU allocation..."
    ollama ps

    GPU_PERCENT=$(ollama ps 2>/dev/null | grep -oP '\d+(?=%)' | head -1 || echo "0")

    if [ "$GPU_PERCENT" -ge 90 ]; then
        log "Model loaded with ${GPU_PERCENT}% GPU"
        notify "Model loaded: ${GPU_PERCENT}% GPU" ":white_check_mark:"
    else
        warn "GPU allocation may be suboptimal: ${GPU_PERCENT}%"
        notify "Warning: Only ${GPU_PERCENT}% GPU allocation" ":warning:"
    fi
}

# =============================================================================
# STEP 6: Setup Auto-Shutdown
# =============================================================================
setup_auto_shutdown() {
    log "Setting up auto-shutdown in $AUTO_SHUTDOWN_HOURS hours..."

    SHUTDOWN_TIME=$(date -d "+$AUTO_SHUTDOWN_HOURS hours" '+%H:%M')

    # Create shutdown script
    cat > /usr/local/bin/auto-shutdown.sh << 'SHUTDOWN'
#!/bin/bash
WEBHOOK="$MATTERMOST_WEBHOOK"
INSTANCE_ID=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60" | xargs -I {} curl -s -H "X-aws-ec2-metadata-token: {}" http://169.254.169.254/latest/meta-data/instance-id)

if [ -n "$WEBHOOK" ]; then
    curl -s -X POST "$WEBHOOK" \
        -H 'Content-Type: application/json' \
        -d "{\"text\": \":zzz: **ollama-artex**: Auto-shutdown triggered. Instance $INSTANCE_ID stopping.\"}"
fi

# Stop instance (not terminate)
aws ec2 stop-instances --instance-ids $INSTANCE_ID --region us-east-1 || shutdown -h now
SHUTDOWN
    chmod +x /usr/local/bin/auto-shutdown.sh

    # Schedule shutdown
    echo "/usr/local/bin/auto-shutdown.sh" | at "now + $AUTO_SHUTDOWN_HOURS hours" 2>/dev/null || \
        (sleep ${AUTO_SHUTDOWN_HOURS}h && /usr/local/bin/auto-shutdown.sh) &

    log "Auto-shutdown scheduled for $SHUTDOWN_TIME"
    notify "Auto-shutdown set for $SHUTDOWN_TIME (in ${AUTO_SHUTDOWN_HOURS}h)" ":timer_clock:"
}

# =============================================================================
# STEP 7: Setup Hourly Status Alerts
# =============================================================================
setup_hourly_alerts() {
    log "Setting up hourly status alerts..."

    # Create status script
    cat > /usr/local/bin/ollama-status.sh << 'STATUS'
#!/bin/bash
WEBHOOK="$MATTERMOST_WEBHOOK"

# Get stats
GPU_UTIL=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader | tr -d ' ')
GPU_MEM=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader | tr -d ' ')
UPTIME=$(uptime -p)
MODEL_STATUS=$(ollama ps 2>/dev/null | tail -1 || echo "No model loaded")

MESSAGE=":bar_chart: **Hourly Status**
- GPU: $GPU_UTIL utilization, $GPU_MEM memory
- Uptime: $UPTIME
- Model: $MODEL_STATUS"

if [ -n "$WEBHOOK" ]; then
    curl -s -X POST "$WEBHOOK" \
        -H 'Content-Type: application/json' \
        -d "{\"text\": \"$MESSAGE\"}"
fi
STATUS
    chmod +x /usr/local/bin/ollama-status.sh

    # Add to cron (every hour)
    (crontab -l 2>/dev/null | grep -v ollama-status; echo "0 * * * * MATTERMOST_WEBHOOK='$MATTERMOST_WEBHOOK' /usr/local/bin/ollama-status.sh") | crontab -

    log "Hourly status alerts configured"
}

# =============================================================================
# STEP 8: Run Tests
# =============================================================================
run_tests() {
    log "Running tests..."
    notify "Running performance tests..." ":test_tube:"

    # Test 1: Simple response
    log "Test 1: Simple response..."
    RESPONSE=$(curl -s http://127.0.0.1:$OLLAMA_PORT/api/generate \
        -d "{\"model\": \"$MODEL\", \"prompt\": \"Say hello\", \"stream\": false}" | jq -r '.response')
    log "Response: $RESPONSE"

    # Test 2: Tool calling
    log "Test 2: Tool calling..."
    TOOL_RESPONSE=$(curl -s http://127.0.0.1:$OLLAMA_PORT/api/chat \
        -d '{
            "model": "'"$MODEL"'",
            "messages": [{"role": "user", "content": "What is 2+2? Use the calculator tool."}],
            "tools": [{"type": "function", "function": {"name": "calculator", "description": "Calculate math", "parameters": {"type": "object", "properties": {"expression": {"type": "string"}}}}}],
            "stream": false
        }' | jq -r '.message.tool_calls // "No tool calls"')
    log "Tool response: $TOOL_RESPONSE"

    # Test 3: Tokens per second
    log "Test 3: Measuring tokens/second..."
    START=$(date +%s.%N)
    TOKENS=$(curl -s http://127.0.0.1:$OLLAMA_PORT/api/generate \
        -d "{\"model\": \"$MODEL\", \"prompt\": \"Write a short poem about AI\", \"stream\": false}" | jq -r '.eval_count // 0')
    END=$(date +%s.%N)
    DURATION=$(echo "$END - $START" | bc)
    TPS=$(echo "scale=1; $TOKENS / $DURATION" | bc 2>/dev/null || echo "N/A")
    log "Generated $TOKENS tokens in ${DURATION}s = $TPS tokens/sec"

    # Test 4: Time to first token on large prompt
    log "Test 4: Time to first token (60K context)..."
    # Generate ~60K tokens of context
    LARGE_PROMPT=$(python3 -c "print('The quick brown fox jumps over the lazy dog. ' * 4000)")
    START=$(date +%s.%N)
    curl -s http://127.0.0.1:$OLLAMA_PORT/api/generate \
        -d "{\"model\": \"$MODEL\", \"prompt\": \"$LARGE_PROMPT\\n\\nSummarize in one word:\", \"stream\": true}" | head -1 > /dev/null
    END=$(date +%s.%N)
    TTFT=$(echo "$END - $START" | bc)
    log "Time to first token (60K context): ${TTFT}s"

    # Summary
    notify "Tests complete! TPS: $TPS, TTFT(60K): ${TTFT}s" ":white_check_mark:"
}

# =============================================================================
# STEP 9: Print Summary
# =============================================================================
print_summary() {
    get_instance_info

    echo ""
    echo "============================================================================="
    echo "SETUP COMPLETE"
    echo "============================================================================="
    echo ""
    echo "Instance: $INSTANCE_ID ($INSTANCE_TYPE)"
    echo "Public IP: $PUBLIC_IP"
    echo "Model: $MODEL"
    echo "Context: $CONTEXT_LENGTH tokens"
    echo "Auto-shutdown: in $AUTO_SHUTDOWN_HOURS hours"
    echo ""
    echo "SSH Command:"
    echo "  ssh -i ~/.ssh/artex-key.pem ubuntu@$PUBLIC_IP"
    echo ""
    echo "SSH Tunnel (for Ollama API):"
    echo "  ssh -i ~/.ssh/artex-key.pem -L 11434:127.0.0.1:11434 ubuntu@$PUBLIC_IP"
    echo ""
    echo "Test locally after tunnel:"
    echo "  curl http://127.0.0.1:11434/api/tags"
    echo ""
    echo "Stop instance:"
    echo "  aws ec2 stop-instances --instance-ids $INSTANCE_ID --region us-east-1"
    echo ""
    echo "Start instance:"
    echo "  aws ec2 start-instances --instance-ids $INSTANCE_ID --region us-east-1"
    echo ""
    echo "Delete everything:"
    echo "  aws ec2 terminate-instances --instance-ids $INSTANCE_ID --region us-east-1"
    echo "  aws ec2 delete-key-pair --key-name artex-key --region us-east-1"
    echo "  aws ec2 delete-security-group --group-name ollama-artex --region us-east-1"
    echo ""
    echo "============================================================================="

    notify "Setup complete! SSH: ubuntu@$PUBLIC_IP" ":tada:"
}

# =============================================================================
# MAIN
# =============================================================================
main() {
    log "Starting Ollama setup for ARTEX..."

    setup_system
    verify_gpu
    install_ollama
    pull_model
    verify_setup
    setup_auto_shutdown
    setup_hourly_alerts
    run_tests
    print_summary
}

# Run if executed directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
