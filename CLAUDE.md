# Clawbot Dock

## Overview
Dockerized setup for running [Clawbot (OpenClaw)](https://github.com/openclaw/openclaw) — a self-hosted AI assistant that connects to Telegram.

## Architecture
- **Base**: Node.js 22 slim (multi-stage build)
- **Channel**: Telegram (auto-configured on first boot via `entrypoint.sh`)
- **AI Provider**: Anthropic (Claude)
- **Port**: 18789 (gateway/RPC)
- **Container runtime**: Podman (installed at `/opt/podman/bin/podman`)

## Key Files
- `Dockerfile` — Multi-stage build: installs `clawdbot` via npm, runs as non-root user `clawbot` (UID 1001), uses `tini` for PID 1
- `docker-compose.yml` — Service definition with port mapping, volumes, and env_file
- `entrypoint.sh` — Auto-configures Telegram channel on first boot, then starts the gateway via `clawdbot start`
- `.env` — Secrets file (API keys, bot tokens). **Never commit this.**
- `.dockerignore` / `.gitignore` — Excludes `.env`, `node_modules`, logs

## Secrets (in `.env`)
- `ANTHROPIC_API_KEY` — Anthropic API key for Claude
- `TELEGRAM_BOT_TOKEN` — Telegram bot token from @BotFather

## Running
```bash
# On the DigitalOcean droplet (139.59.105.46):
docker compose up -d

# Or with Podman:
/opt/podman/bin/podman compose up -d
```

## SSH Access
The droplet at `139.59.105.46` has a dedicated SSH config entry (`~/.ssh/config`) with `ProxyJump none` to bypass the corporate proxy.

```bash
ssh root@139.59.105.46
```

## Volumes
- `clawbot-config` — Persists `~/.config/clawdbot` across container restarts (config, channels, workspaces)
- `./workspace` — Bind-mounted shared workspace folder
