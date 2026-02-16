# --- Stage 0: backend (Plone)
FROM plone/plone-backend:6.1.4 AS backend

# --- Stage 1: frontend (Volto SSR)
FROM plone/plone-frontend:18.32.1 AS frontend

USER root
WORKDIR /app

# Monorepo frontend addons live in ./frontend/addons and are copied into the
# Volto app source tree before building.
COPY frontend/addons /app/src/addons
COPY frontend/scripts/configure-volto-addons.mjs /tmp/configure-volto-addons.mjs

# Comma-separated list of additional addon packages to install and activate.
# Example:
#   --build-arg VOLTO_EXTRA_ADDONS='@kitconcept/volto-light-theme'
ARG VOLTO_EXTRA_ADDONS=""

RUN node /tmp/configure-volto-addons.mjs /app/package.json "$VOLTO_EXTRA_ADDONS" && \
    apt-get update && \
    apt-get install -y --no-install-recommends make && \
    corepack enable && \
    corepack prepare pnpm@9.1.1 --activate && \
    CYPRESS_INSTALL_BINARY=0 pnpm install --force --prod=false --no-frozen-lockfile --reporter=append-only && \
    pnpm build && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    rm -f /tmp/configure-volto-addons.mjs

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
COPY --from=frontend --chown=plone:plone /app /frontend

RUN mkdir -p /var/log/supervisor

# Frontend should proxy API calls to the local backend process.
ENV RAZZLE_API_PATH=http://localhost:8080/Plone

# Example for future backend add-ons in this monorepo:
# COPY backend/addons/my.backend.addon /app/src/my.backend.addon
# ENV ADDONS="my.backend.addon ${ADDONS}"

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 8080 3000

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
