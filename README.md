# `create-preact`

<h2 align="center">
  <img height="256" width="256" src="./src/assets/preact.svg">
</h2>

<h3 align="center">Get started using Preact and Vite!</h3>

## Getting Started

-   `yarn dev` - Starts a dev server at http://localhost:5173/

-   `yarn build` - Builds for production, emitting to `dist/`. Prerenders app to static HTML

-   `yarn preview` - Starts a server at http://localhost:4173/ to test production build locally

## Deploy on Dokploy

The app is fully prerendered, so the Docker image only contains the static files served by an unprivileged nginx (port `8080`, non-root, healthcheck on `/healthz`).

1. Create an **Application** → Provider: **Git** (this repo, branch `main`).
2. Build Type: **Dockerfile**, Docker File: `./Dockerfile`.
3. Domains → add your domain with container port **8080** and enable HTTPS (Let's Encrypt).
4. Deploy.

Optional local test:

```sh
docker build -t canon-lens . && docker run --rm -p 8080:8080 --read-only --tmpfs /tmp canon-lens
```
