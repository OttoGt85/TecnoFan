#!/usr/bin/env bash
# Copia datos de Postgres local → remoto (p. ej. Supabase) con el mismo esquema del repo.
#
# Requisitos: herramientas cliente Postgres (pg_dump, psql). En macOS:
#   brew install libpq && brew link --force libpq
#
# Uso (desde la raíz del repo):
#   export LOCAL_DATABASE_URL="postgresql://usuario:pass@localhost:5432/lula"
#   export REMOTE_DATABASE_URL="postgresql://postgres....@...supabase.co:5432/postgres?sslmode=require"
#   ./scripts/copy-local-db-to-supabase.sh
#
# El remoto debe ser una base vacía de esquema (solo migraciones) o compatible; este script:
#   1) Ejecuta prisma migrate deploy contra REMOTE (crea tablas según el repo).
#   2) pg_dump --data-only desde LOCAL (excluye _prisma_migrations para no chocar con el historial del remoto).
#   3) psql importa ese SQL en REMOTE.
#
# Si REMOTE ya tiene datos que quieres reemplazar, vacía tablas o crea un proyecto Supabase nuevo.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -z "${LOCAL_DATABASE_URL:-}" ]] || [[ -z "${REMOTE_DATABASE_URL:-}" ]]; then
  echo "Define ambas variables:" >&2
  echo "  export LOCAL_DATABASE_URL=..." >&2
  echo "  export REMOTE_DATABASE_URL=..." >&2
  exit 1
fi

for cmd in pg_dump psql; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Falta el comando: $cmd (instala libpq: brew install libpq)" >&2
    exit 1
  fi
done

echo "==> 1/3 Migraciones en remoto (prisma migrate deploy)"
(cd "$ROOT" && DATABASE_URL="$REMOTE_DATABASE_URL" npm run db:deploy -w @lula/api)

TMP="$(mktemp -t lula-pgdump-XXXXXX.sql)"
cleanup() { rm -f "$TMP"; }
trap cleanup EXIT

echo "==> 2/3 Volcado solo datos desde local (sin historial Prisma)"
pg_dump "$LOCAL_DATABASE_URL" \
  --data-only \
  --no-owner \
  --no-acl \
  --exclude-table-data=public._prisma_migrations \
  -f "$TMP"

echo "==> 3/3 Restaurando datos en remoto"
psql "$REMOTE_DATABASE_URL" -v ON_ERROR_STOP=1 -f "$TMP"

echo "Listo. Revisa tablas en Supabase (Table Editor)."
