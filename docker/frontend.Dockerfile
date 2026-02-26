# ============================================
# Frontend Dockerfile — Next.js 14 (Multi-stage)
# ============================================
# Stage 1: Build the Next.js app
# Stage 2: Run with minimal image

# --- Stage 1: Builder ---
FROM node:18-alpine AS builder
WORKDIR /app

# Install dependencies first (cached layer)
COPY frontend/package*.json ./
RUN npm ci --only=production=false

# Copy source code
COPY frontend/ .

# Accept the backend URL as a build argument
# This gets baked into the Next.js static build
ARG NEXT_PUBLIC_API_URL=http://localhost:8000
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL

# Build the Next.js app
RUN npm run build

# --- Stage 2: Runner ---
FROM node:18-alpine AS runner
WORKDIR /app

# Set to production
ENV NODE_ENV=production

# Copy only what's needed to run
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./
COPY --from=builder /app/public ./public

# Expose the port Next.js listens on
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/ || exit 1

# Run the application
CMD ["npm", "start"]
