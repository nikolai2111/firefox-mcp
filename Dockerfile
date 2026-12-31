# Build stage
FROM node:22-bookworm AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 make g++ && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Production stage
FROM node:22-bookworm

# Firefox MCP requires Firefox 153 or newer.
RUN apt-get update && \
    apt-get install -y --no-install-recommends firefox-esr && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=builder /app/dist ./dist

RUN groupadd -g 1001 -r nodejs && \
    useradd -r -g nodejs -u 1001 -m -d /home/nodejs nodejs && \
    chown -R nodejs:nodejs /app && \
    npm install --global supergateway@4.5.0

LABEL org.opencontainers.image.source="https://github.com/nikolai2111/firefox-mcp" \
      org.opencontainers.image.title="Firefox MCP Gateway" \
      org.opencontainers.image.description="Mozilla Firefox MCP served over stateful Streamable HTTP"

USER nodejs

ENV NODE_ENV=production \
    FIREFOX_HEADLESS=true \
    VIEWPORT=1280x720

EXPOSE 5000/tcp

CMD ["supergateway", "--stdio", "node /app/dist/index.js", "--outputTransport", "streamableHttp", "--stateful", "--sessionTimeout", "3600000", "--host", "0.0.0.0", "--port", "5000"]
