# Stage 1: Build the NestJS Backend
FROM node:20-alpine AS builder

# Install build dependencies
RUN apk add --no-cache openssl

WORKDIR /app

# Copy root package.json (Backend dependencies are here)
COPY package.json ./

# Install dependencies (no lockfile available, so using npm install)
RUN npm install --legacy-peer-deps

# Copy Backend Source Code
# We flatten the structure: src/src/ (local) -> src/ (container)
COPY src/src/ ./src/

# Copy Configuration Files from src/ (local) -> root (container)
COPY src/tsconfig.json ./
# We don't copy nest-cli.json because we need to patch the sourceRoot anyway
# or we just use the default one if it matches.
# src/nest-cli.json has "sourceRoot": "src".
# If we copy it to root, and we have ./src folder, it matches!
COPY src/nest-cli.json ./

# Copy Prisma Schema
COPY src/prisma/ ./prisma/

# Generate Prisma Client
RUN npx prisma generate --schema ./prisma/schema.prisma

# Build the application
# nest-cli.json at root says sourceRoot: "src". ./src exists.
# This should build ./src/main.ts to ./dist/main.js
RUN npx nest build

# Stage 2: Production Runtime
FROM node:20-alpine AS runner

WORKDIR /app

# Install runtime dependencies
RUN apk add --no-cache openssl

# Set environment to production
ENV NODE_ENV=production

# Copy package.json for runtime dependencies
COPY package.json ./

# Install ONLY production dependencies to keep image small
RUN npm install --omit=dev --legacy-peer-deps

# Copy built artifacts from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules/.prisma ./node_modules/.prisma
COPY --from=builder /app/node_modules/@prisma ./node_modules/@prisma

# Copy Prisma schema for migrations
COPY --from=builder /app/prisma/schema.prisma ./prisma/schema.prisma

# Create a non-root user for security
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nestjs -u 1001 && \
    chown -R nestjs:nodejs /app

USER nestjs

# Expose port
EXPOSE 3000

# Start command
CMD ["node", "dist/main"]
