# __APP_NAME__

## Getting Started

1. Click **"Use this template"** on GitHub to create a new repository
2. Clone your new repository
3. Run the bootstrap script:

```bash
./bootstrap.sh
```

The script will auto-detect your repo name and prompt for your ingress hostname and app description, then configure all deployment files accordingly.

## Project Structure

- `src/` — Static site content served by nginx
- `helm/` — Helm values for deployment configuration
- `.argocd/` — ArgoCD Application manifest
- `.github/` — CI/CD workflows and reusable actions
- `Dockerfile` — Multi-stage build using nginx-unprivileged
- `run-local.sh` — Run the site locally with Podman

## Local Development

```bash
./run-local.sh
```

Opens the site at http://localhost:8080.
