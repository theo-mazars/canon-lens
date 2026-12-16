# syntax=docker/dockerfile:1

# ---- Build stage: install deps and prerender the static site ----
FROM node:24-alpine@sha256:0b019592717d952c939500c73f855a8441f7b6d0b9ad4b4cdcaf086c7de477c4 AS build

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    YARN_ENABLE_SCRIPTS=false \
    YARN_ENABLE_TELEMETRY=0

WORKDIR /app
RUN corepack enable

# Dependencies first so this layer stays cached until the lockfile changes
COPY package.json yarn.lock .yarnrc.yml ./
RUN --mount=type=cache,target=/root/.yarn/berry/cache \
    yarn install --immutable

COPY index.html vite.config.ts tsconfig.json ./
COPY public ./public
COPY src ./src
RUN yarn build \
 && find dist -type f \( -name '*.js' -o -name '*.css' -o -name '*.html' -o -name '*.svg' \) \
      -exec gzip -9 -k {} +

# ---- Runtime stage: static files served by unprivileged nginx ----
FROM nginx/nginx-unprivileged:alpine3.24@sha256:49e1d0154e09907c0042c8ac6c48b760c3f1a36d0859bbe29be7738134d794b8

COPY --link nginx.conf /etc/nginx/conf.d/default.conf
COPY --link --from=build /app/dist /usr/share/nginx/html

USER 101
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
