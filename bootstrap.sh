#!/usr/bin/env bash
set -euo pipefail

# Bootstrap script for argo-template
# Replaces placeholder values with project-specific configuration.
# Run once after cloning from the template, then this script self-deletes.

FILES=(
  ".argocd/application.yaml"
  ".github/workflows/deploy.yaml"
  "helm/values-defaults.yaml"
  "helm/values-production.yaml"
  "README.md"
)

# --- Detect repo name from git remote ---
detect_repo_name() {
  local remote_url
  if remote_url=$(git remote get-url origin 2>/dev/null); then
    # Strip .git suffix if present, then extract the repo name (last path segment)
    basename "${remote_url%.git}"
  fi
}

# --- Prompt helpers ---
prompt() {
  local var_name="$1" prompt_text="$2" default="$3"
  local input
  if [[ -n "$default" ]]; then
    read -rp "${prompt_text} [${default}]: " input
    eval "$var_name=\"${input:-$default}\""
  else
    while true; do
      read -rp "${prompt_text}: " input
      if [[ -n "$input" ]]; then
        eval "$var_name=\"$input\""
        return
      fi
      echo "  Value cannot be empty."
    done
  fi
}

# --- Main ---
echo "=== argo-template bootstrap ==="
echo ""

detected_name=$(detect_repo_name)
prompt APP_NAME "App/repo name" "${detected_name:-}"
prompt INGRESS_HOST "Ingress hostname (e.g., myapp.example.com)" ""
prompt APP_DESCRIPTION "App description (short, for OCI labels)" ""

echo ""
echo "Applying configuration:"
echo "  APP_NAME:        ${APP_NAME}"
echo "  INGRESS_HOST:    ${INGRESS_HOST}"
echo "  APP_DESCRIPTION: ${APP_DESCRIPTION}"
echo ""

for file in "${FILES[@]}"; do
  if [[ -f "$file" ]]; then
    sed -i "s|__APP_NAME__|${APP_NAME}|g" "$file"
    sed -i "s|__INGRESS_HOST__|${INGRESS_HOST}|g" "$file"
    sed -i "s|__APP_DESCRIPTION__|${APP_DESCRIPTION}|g" "$file"
    echo "  Updated: ${file}"
  else
    echo "  Skipped (not found): ${file}"
  fi
done

echo ""
echo "Bootstrap complete. Removing bootstrap.sh..."
rm -- "$0"
echo "Done! Your project is ready."
