# .devcontainer/Dockerfile
ARG RUBY_VERSION=3.4.7
FROM ghcr.io/rails/devcontainer/images/ruby:${RUBY_VERSION}

USER root

# Instala solo lo que la imagen base NO trae
# (Node 22 + habilitar Corepack para Yarn/PNPM + libvips para image_processing)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
  && apt-get install -y --no-install-recommends nodejs libvips \
  && rm -rf /var/lib/apt/lists/* \
  && corepack enable \
  && corepack prepare yarn@4.5.1 --activate

# ⬇️ Cliente PostgreSQL 17 (pg_restore 17)
RUN bash -lc 'source /etc/os-release \
  && echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] http://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
  && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg \
  && apt-get update \
  && apt-get install -y --no-install-recommends postgresql-client-18 \
  && rm -rf /var/lib/apt/lists/*'

USER vscode

RUN curl -fsSL https://claude.ai/install.sh | bash
