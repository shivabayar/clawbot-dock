#!/bin/bash
set -e

CONFIG_DIR="$HOME/.config/clawdbot"
CONFIG_FILE="$CONFIG_DIR/config.json"

# ── First-run: auto-configure Telegram channel ──
if [ ! -f "$CONFIG_FILE" ]; then
    echo "==> First run detected. Setting up Clawbot with Telegram..."

    # Validate required env vars
    if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
        echo "ERROR: TELEGRAM_BOT_TOKEN is not set. Add it to your .env file."
        exit 1
    fi

    if [ -z "$ANTHROPIC_API_KEY" ]; then
        echo "ERROR: ANTHROPIC_API_KEY is not set. Add it to your .env file."
        exit 1
    fi

    # Create config directory
    mkdir -p "$CONFIG_DIR"

    # Generate config with Telegram channel and Anthropic provider
    cat > "$CONFIG_FILE" <<EOF
{
  "version": 1,
  "gateway": {
    "port": 18789
  },
  "provider": {
    "type": "anthropic",
    "apiKey": "${ANTHROPIC_API_KEY}",
    "model": "claude-sonnet-4-20250514"
  },
  "channels": [
    {
      "type": "telegram",
      "botToken": "${TELEGRAM_BOT_TOKEN}"
    }
  ]
}
EOF

    echo "==> Config written to $CONFIG_FILE"
    echo "==> Telegram channel configured."
else
    echo "==> Existing config found. Skipping setup."
fi

# ── Start the gateway ──
echo "==> Starting Clawbot gateway..."
exec clawdbot start
