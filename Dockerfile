# ── Build stage ────────────────────────────────────────────────────────────────
FROM node:20-slim AS builder

WORKDIR /app

# Install ALL build deps needed for canvas + voice native modules
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 make g++ \
    libcairo2-dev libpango1.0-dev libjpeg-dev libgif-dev librsvg2-dev \
    pkg-config \
  && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm install --omit=dev

# ── Production stage ───────────────────────────────────────────────────────────
FROM node:20-slim

WORKDIR /app

# Runtime libs for canvas
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcairo2 libpango1.0-0 libjpeg62-turbo libgif7 librsvg2-2 \
    ffmpeg \
  && rm -rf /var/lib/apt/lists/*

# Copy built node_modules and source
COPY --from=builder /app/node_modules ./node_modules
COPY . .

# Create log directory
RUN mkdir -p logs

# Non-root user for security
RUN groupadd -r botgroup && useradd -r -g botgroup botuser
RUN chown -R botuser:botgroup /app
USER botuser

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s \
  CMD node -e "process.exit(0)"

CMD ["node", "src/index.js"]
