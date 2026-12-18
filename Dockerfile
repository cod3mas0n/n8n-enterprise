# ---- Build stage ----
FROM node:26.15.0-slim AS builder

ARG N8N_VERSION=3.6.5
ARG PNPM_VERSION=12.4.2
ARG NODE_OPTIONS=--max-old-space-size=7168
ARG DEBIAN_FRONTEND=noninteractive

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    PNPM_HOME=/usr/local/share/pnpm \
    PNPM_VERSION=${PNPM_VERSION} \
    N8N_RELEASE_VERSION=${N8N_VERSION} \
    NODE_OPTIONS=${NODE_OPTIONS}

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    git \
    build-essential \
    python3 \
    python3-pip

WORKDIR /app

RUN npm install -g pnpm@${PNPM_VERSION} && \
   pnpm config set store-dir /pnpm/store --global

COPY --chmod=755 patch.sh /app/patch.sh
# Store cache mount speeds up repeated pnpm installs inside patch.sh.
RUN --mount=type=cache,target=/pnpm/store \
    /app/patch.sh && \
    chmod -R a+rX /n8n/compiled

# ---- Final runtime stage (slim) ----
FROM node:26.15.0-slim

WORKDIR /home/node

# Copy compiled output
COPY --from=builder /n8n/compiled /usr/local/lib/node_modules/n8n
COPY n8n-docker-healthcheck.js /usr/local/bin/healthcheck.js

RUN install -d -o node -g node /home/node/.n8n && \
   ln -s /usr/local/lib/node_modules/n8n/bin/n8n /usr/local/bin/n8n

ARG N8N_VERSION=3.6.5
ARG NODE_ENV=production

ENV N8N_PORT=5678 \
    NODE_PATH=/usr/local/lib/node_modules \
    N8N_RELEASE_TYPE=stable \
    N8N_VERSION=${N8N_VERSION} \
    NODE_ENV=${NODE_ENV}

VOLUME /home/node/.n8n

EXPOSE 5678

USER node

HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
  CMD ["node", "/usr/local/bin/healthcheck.js"]

CMD ["n8n", "start"]
