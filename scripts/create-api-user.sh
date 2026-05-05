#!/usr/bin/env bash
# Crea o actualiza un usuario del API (tabla User). Lee DATABASE_URL de .env.deploy.local
# o de la variable de entorno DATABASE_URL.
#
# Uso (raíz del repo):
#   ./scripts/create-api-user.sh --email admin@tienda.com --password "TuClave" --name "Admin" --role ADMIN
#
# Los argumentos --email, --password, etc. se reenvían al script Node.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -z "${DATABASE_URL:-}" ]] && [[ -f "$ROOT/.env.deploy.local" ]]; then
  from_key="$(grep -E '^DATABASE_URL=' "$ROOT/.env.deploy.local" | head -1 | sed -E 's/^DATABASE_URL=//; s/^"//; s/"$//')"
  if [[ -n "$from_key" ]] && { [[ "$from_key" == postgresql://* ]] || [[ "$from_key" == postgres://* ]]; }; then
    export DATABASE_URL="$from_key"
  else
    export DATABASE_URL="$(grep -E '^(postgresql|postgres)://' "$ROOT/.env.deploy.local" 2>/dev/null | head -1 | tr -d '\r')"
  fi
fi

if [[ -z "${DATABASE_URL:-}" ]]; then
  echo "Define DATABASE_URL o .env.deploy.local con DATABASE_URL=postgresql://..." >&2
  exit 1
fi

cd "$ROOT/apps/api"
exec env DATABASE_URL="$DATABASE_URL" node scripts/create-api-user.mjs "$@"
