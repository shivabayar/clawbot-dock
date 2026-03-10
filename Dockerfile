# ---- Clawbot (OpenClaw) Container ----
# Runs the clawdbot CLI inside a lightweight Node.js container.

# Stage 1: Build/install dependencies
FROM node:22-slim AS builder

# Install system deps needed for native modules (sharp, node-gyp, etc.)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3 make g++ curl git ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Install clawdbot globally
RUN npm install -g clawdbot@latest

# ---- Stage 2: Production image ----
FROM node:22-slim

# Install minimal runtime deps (curl for healthchecks, tini for PID 1)
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl tini && \
    rm -rf /var/lib/apt/lists/*

# Create a non-root user for security
RUN groupadd --gid 1001 clawbot && \
    useradd --uid 1001 --gid clawbot --create-home --shell /bin/bash clawbot

# Copy the globally installed clawdbot from the builder stage
COPY --from=builder /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=builder /usr/local/bin/clawdbot /usr/local/bin/clawdbot

# Ensure the symlink resolves correctly
RUN ln -sf /usr/local/lib/node_modules/clawdbot/bin/clawdbot.js /usr/local/bin/clawdbot 2>/dev/null || true

# Copy the entrypoint script that auto-configures Telegram on first boot
COPY --chown=clawbot:clawbot entrypoint.sh /home/clawbot/entrypoint.sh
RUN chmod +x /home/clawbot/entrypoint.sh

# Set working directory
WORKDIR /home/clawbot

# Persistent data: config, workspaces, and local storage
VOLUME ["/home/clawbot/.config/clawdbot"]

# Gateway/RPC port
EXPOSE 18789

# Switch to non-root user
USER clawbot

# Use tini as init to handle signals properly
ENTRYPOINT ["tini", "--"]

# Run the entrypoint script (auto-setup + start gateway)
CMD ["/home/clawbot/entrypoint.sh"]
