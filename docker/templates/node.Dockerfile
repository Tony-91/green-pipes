# Base image can be overridden via --build-arg
ARG BASE_IMAGE=node:16-alpine
FROM ${BASE_IMAGE}

# Metadata as defined in OCI image spec
LABEL org.opencontainers.image.title="${APP_NAME:-Node.js Application}" \
      org.opencontainers.image.description="${APP_DESCRIPTION:-A Node.js application}" \
      org.opencontainers.image.vendor="${VENDOR:-Your Company}" \
      org.opencontainers.image.version="${VERSION:-1.0.0}"

# Set working directory
WORKDIR /app

# Install dependencies first for better layer caching
COPY package*.json ./
RUN npm install --production

# Copy application files
COPY . .

# Build the application (if needed)
RUN if [ -f package.json ] && grep -q "build" package.json; then npm run build; fi

# Set runtime configuration
ENV NODE_ENV=production
ENV PORT=${APP_PORT:-3000}

# Expose the application port
EXPOSE ${APP_PORT:-3000}

# Configure health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:${APP_PORT:-3000}/health || exit 1

# Run the application
CMD ["node", "server.js"]
