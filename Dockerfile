# Build stage
FROM node:22-alpine AS builder

# Enable corepack to use pnpm
RUN corepack enable

WORKDIR /app

# Copy package files
COPY package.json pnpm-lock.yaml ./

# Install all dependencies
RUN pnpm install --frozen-lockfile

# Copy source
COPY . .

# Build Next.js app (without turbopack for Alpine compatibility)
RUN pnpm run build

# Production stage
FROM node:22-alpine

RUN corepack enable

WORKDIR /app

# Copy package.json for production dependencies
COPY package.json pnpm-lock.yaml ./

# Install only production dependencies
RUN pnpm install --frozen-lockfile --prod

# Copy built app from builder
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

# Expose port
EXPOSE 3000

# Start app
ENTRYPOINT ["pnpm", "run", "start"]
