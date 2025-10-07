# Multi-stage build for Plane Production
FROM artifacts.plane.so/makeplane/plane-proxy:v1.0.0 AS proxy
FROM artifacts.plane.so/makeplane/plane-frontend:v1.0.0 AS frontend
FROM artifacts.plane.so/makeplane/plane-backend:v1.0.0 AS backend
FROM artifacts.plane.so/makeplane/plane-space:v1.0.0 AS space
FROM artifacts.plane.so/makeplane/plane-live:v1.0.0 AS live
FROM artifacts.plane.so/makeplane/plane-admin:v1.0.0 AS admin

# Final production image
FROM alpine:3.18

# Install required packages
RUN apk add --no-cache \
    curl \
    bash \
    postgresql-client \
    redis \
    docker-cli

# Create directories
RUN mkdir -p /app/plane-app

# Copy all Plane services
COPY --from=proxy / /app/plane-app/proxy/
COPY --from=frontend / /app/plane-app/web/
COPY --from=backend / /app/plane-app/api/
COPY --from=space / /app/plane-app/space/
COPY --from=live / /app/plane-app/live/
COPY --from=admin / /app/plane-app/admin/

# Copy configuration files
COPY docker-compose.production.yml /app/plane-app/
COPY production.env /app/plane-app/plane.env
COPY start-plane.sh /app/plane-app/

# Set working directory
WORKDIR /app/plane-app

# Make scripts executable
RUN chmod +x /app/plane-app/start-plane.sh

# Expose ports
EXPOSE 8082 4430

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8082/health || exit 1

# Start command
CMD ["/app/plane-app/start-plane.sh"]
