# --- Stage 0: backend (Plone)
FROM plone/plone-backend:6.1.4 AS backend

# --- Stage 1: frontend (Volto SSR)
FROM plone/plone-frontend:18.32.1 AS frontend

# --- Final stage: demo image combining both
FROM plone/plone-backend:6.1.4

# Install only the extra runtime dependencies needed for a combined container.
RUN apt-get update && apt-get install -y --no-install-recommends \
    supervisor \
    curl \
    gnupg \
    ca-certificates && \
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y --no-install-recommends nodejs && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Keep backend assets at /app and place frontend in a separate root to
# avoid overwriting backend Python environment files.
COPY --from=frontend /app /frontend

RUN mkdir -p /var/log/supervisor && \
    chown -R plone:plone /frontend

# Frontend should proxy API calls to the local backend process.
ENV RAZZLE_API_PATH=http://localhost:8080/Plone

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 8080 3000

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
