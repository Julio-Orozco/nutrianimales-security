#!/usr/bin/env bash
# Calcula el SHA-256 de sshd_config y lo envía a N8N (webhook).
# Uso: bash scripts/hash_sshd.sh            # envía el hash actual
#      bash scripts/hash_sshd.sh --dry-run  # solo muestra el JSON
# Variables (de .env o del entorno): SSHD_CONFIG_PATH, N8N_WEBHOOK_URL, HOST_NAME
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && while IFS='=' read -r k v; do
  case "$k" in SSHD_CONFIG_PATH|N8N_WEBHOOK_URL|HOST_NAME) [ -n "${!k:-}" ] || export "$k=$v";; esac
done < <(grep -E '^(SSHD_CONFIG_PATH|N8N_WEBHOOK_URL|HOST_NAME)=' .env)

CONF=${SSHD_CONFIG_PATH:-./lab/sshd_config}
URL=${N8N_WEBHOOK_URL:-https://localhost:8443/webhook/hash-sshd}
HOST=${HOST_NAME:-nutrianimales-srv01}
[ -r "$CONF" ] || { echo "No se puede leer $CONF" >&2; exit 1; }

HASH=$(sha256sum "$CONF" | awk '{print $1}')
TS=$(date -u +%Y-%m-%dT%H:%M:%SZ)
JSON=$(printf '{"hash_sshd":"%s","timestamp":"%s","host":"%s"}' "$HASH" "$TS" "$HOST")
echo "$JSON"
[ "${1:-}" = "--dry-run" ] && exit 0
curl -sS --fail --cacert infra/certs/server.crt -H 'Content-Type: application/json' -d "$JSON" "$URL"; echo
