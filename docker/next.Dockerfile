# Image commune aux apps Next.js (admin, web). Le contexte de build est le dossier de l'app.
FROM node:22-alpine AS base
RUN corepack enable
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml* ./
# Caches pnpm (métadonnées du registre + store) gardés entre les builds :
# la vérification supply-chain de pnpm 11 interroge le registre pour chaque paquet.
# Réseau lent : délais et tentatives plus généreux que les défauts de pnpm.
ENV pnpm_config_fetch_timeout=1800000 \
    pnpm_config_fetch_retries=5
RUN --mount=type=cache,id=pnpm-cache,target=/root/.cache/pnpm \
    --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile

# --- Dev : code monté en volume, hot reload ---
FROM base AS dev
ENV WATCHPACK_POLLING=true \
    NEXT_TELEMETRY_DISABLED=1
CMD ["sh", "-c", "pnpm next dev --hostname 0.0.0.0 --port 3000"]

# --- Prod ---
FROM base AS build
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
# Valeurs factices pour le build, site et admin (comme la CI) : la config est validée au build, mais aucun appel
# à l'API n'a lieu. Les vraies valeurs sont lues au démarrage (env_file / environment de compose).
RUN DATA_SOURCE=api API_URL_INTERNAL=http://api:8000 SITE_URL=http://localhost ADMIN_URL=http://admin.localhost \
    REVALIDATE_SECRET=build-placeholder-0123456789abcdef SESSION_SECRET=build-placeholder-0123456789abcdef \
    TURNSTILE_SITE_KEY=1x00000000000000000000AA \
    pnpm build

FROM node:22-alpine AS prod
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 HOSTNAME=0.0.0.0 PORT=3000
COPY --from=build /app/.next/standalone ./
COPY --from=build /app/.next/static ./.next/static
COPY --from=build /app/public ./public
USER node
CMD ["node", "server.js"]
