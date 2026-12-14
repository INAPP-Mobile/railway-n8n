# n8n version: 3.6.0 — bump when updating
# Official n8n Docker image already has:
#   - docker-entrypoint.sh (via tini) for graceful shutdown/restart
#   - Port 5678 exposed
#   - Node.js + YAML support built in
# This template only adds configurable environment defaults and a health check.
FROM n8nio/n8n:3.6.1@sha256:5f144f6b0c9c2f3ca5e6b1cd181992d6de6271f03781be7a5e48c638cf6e3aef

# Entrypoint wrapper: forwards Railway's PORT to n8n's N8N_PORT
USER root
COPY docker-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
RUN chmod +x /usr/local/bin/railway-entrypoint.sh

# Keep USER root so the entrypoint can fix volume permissions
# The original n8n docker-entrypoint.sh handles dropping to the node user

ENV GENERIC_TIMEZONE=UTC
# Pin the data dir to the volume mount: the wrapper runs as root, so
# n8n would otherwise write to /root/.n8n and lose all data on redeploy
ENV N8N_USER_FOLDER=/home/node/.n8n
ENV HOME=/home/node
ENV NODE_ENV=production
ENV N8N_BASIC_AUTH_ACTIVE=false

HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=5 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:${PORT:-5678}/ || exit 1

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]