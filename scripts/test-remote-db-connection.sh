#!/usr/bin/env bash
# Prueba la conexión a la base remota (p. ej. Supabase) usando la misma DATABASE_URL
# que usas en .env.deploy.local — sin pasar por Prisma migrate.
#
# Uso (desde la raíz del repo):
#   ./scripts/test-remote-db-connection.sh
#   DATABASE_URL="postgresql://..." ./scripts/test-remote-db-connection.sh
#
# Requiere: psql (brew install libpq && brew link --force libpq)
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -n "${DATABASE_URL:-}" ]]; then
  URI="$DATABASE_URL"
elif [[ -f "$ROOT/.env.deploy.local" ]]; then
  from_key="$(grep -E '^DATABASE_URL=' "$ROOT/.env.deploy.local" | head -1 | sed -E 's/^DATABASE_URL=//; s/^"//; s/"$//')"
  if [[ -n "$from_key" ]] && { [[ "$from_key" == postgresql://* ]] || [[ "$from_key" == postgres://* ]]; }; then
    URI="$from_key"
  else
    URI="$(grep -E '^(postgresql|postgres)://' "$ROOT/.env.deploy.local" 2>/dev/null | head -1 | tr -d '\r')"
  fi
else
  echo "No hay DATABASE_URL en el entorno ni archivo .env.deploy.local." >&2
  exit 1
fi

if [[ -z "${URI:-}" ]]; then
  echo "No se encontró una URI postgresql:// en .env.deploy.local (variable DATABASE_URL)." >&2
  exit 1
fi

if [[ "${URI}" != postgresql://* ]] && [[ "${URI}" != postgres://* ]]; then
  echo "DATABASE_URL debe empezar por postgresql:// o postgres://." >&2
  exit 1
fi

# SSL explícito suele ayudar con Supabase si la URI no trae query.
if [[ "$URI" != *\?* ]]; then
  URI="${URI}?sslmode=require"
elif [[ "$URI" != *sslmode=* ]]; then
  URI="${URI}&sslmode=require"
fi

if ! command -v psql >/dev/null 2>&1; then
  echo "Instala el cliente: brew install libpq && brew link --force libpq" >&2
  exit 1
fi

echo "==> Conectando (solo se muestra host/puerto/base, nunca la contraseña)..."
URI="$URI" python3 -c "
from urllib.parse import urlparse
import os
u = urlparse(os.environ['URI'].split('?')[0])
db = (u.path or '/postgres').strip('/') or 'postgres'
print('    host:', u.hostname, 'port:', u.port or 5432, 'db:', db)
"

echo ""
echo "==> Consultas de prueba:"
SQL=$(cat <<'EOSQL'
SELECT 1 AS ok;
SELECT current_user AS db_user, current_database() AS db_name, version() AS pg_version;
SELECT COUNT(*)::int AS public_tables
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';
EOSQL
)

if psql "$URI" -v ON_ERROR_STOP=1 -c "$SQL" 2>&1; then
  echo ""
  echo "==> OK: la conexión y las consultas funcionaron."
  exit 0
fi

echo ""
echo "==> Falló la conexión o las consultas." >&2
echo "    Revisa: URI copiada de Supabase → Connect (Session pooler), contraseña de Database," >&2
echo "    usuario postgres.TUREF, y que tu IP no esté en Network bans." >&2
exit 1
