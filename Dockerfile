# Stage 1: Install dependencies
FROM oven/bun:1-alpine AS deps

# Crea un usuario de sistema 'bunuser' y lo añade al grupo 'bunuser'
RUN addgroup -S bunuser && adduser -S -D -H -h /dev/null -s /sbin/nologin -G bunuser bunuser 


WORKDIR /app
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

# Cambia al usuario 'bunuser' después de instalar dependencias
USER bunuser

# Stage 2: Build application
FROM oven/bun:1-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN bun build ./src/index.ts --outdir ./dist --target bun

# Stage 3: Production image
FROM oven/bun:1-alpine AS production
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=deps /app/node_modules ./node_modules
EXPOSE 3000
CMD ["bun", "run", "./dist/index.js"]   
