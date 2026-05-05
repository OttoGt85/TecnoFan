#!/usr/bin/env bash
# ⚠️  NO pegues este archivo en "SQL Editor" de Supabase. Eso solo acepta SQL (.sql).
#     Ejecútalo en la terminal de tu Mac, en la raíz del repo:
#       ./scripts/setup-database-completo.sh
#       npm run db:setup-completo
# =============================================================================
# Orquesta TODO el ciclo contra tu base remota (Supabase), en orden:
#
#   PASO 1 — Base de datos lógica
#     En Supabase el proyecto YA incluye la base "postgres". No hace falta
#     CREATE DATABASE desde aquí (en planes compartidos no lo permites).
#     Este paso solo comprueba que DATABASE_URL conecta.
#
#   PASO 2 — Todas las tablas (esquema)
#     prisma migrate deploy  → aplica apps/api/prisma/migrations
#
#   PASO 3 — Datos iniciales (seed)
#     prisma db seed  → admin demo, cliente, categorías, productos, etc.
#
# Requisitos previos:
#   - Proyecto creado en supabase.com y URI en .env.deploy.local:
#       DATABASE_URL="postgresql://postgres.TUREF:...@....pooler...:5432/postgres?sslmode=require"
#   - Node/npm del monorepo; opcional: psql (brew install libpq) para la prueba del paso 1.
#
# Uso (desde la raíz del repo):
#   ./scripts/setup-database-completo.sh
#   DATABASE_URL="postgresql://..." ./scripts/setup-database-completo.sh
#
# También:  npm run db:setup-completo
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

resolve_uri() {
  if [[ -n "${DATABASE_URL:-}" ]]; then
    echo "$DATABASE_URL"
    return
  fi
  if [[ ! -f "$ROOT/.env.deploy.local" ]]; then
    echo "" >&2
    return
  fi
  local from_key
  from_key="$(grep -E '^DATABASE_URL=' "$ROOT/.env.deploy.local" | head -1 | sed -E 's/^DATABASE_URL=//; s/^"//; s/"$//')"
  if [[ -n "$from_key" ]] && { [[ "$from_key" == postgresql://* ]] || [[ "$from_key" == postgres://* ]]; }; then
    echo "$from_key"
    return
  fi
  grep -E '^(postgresql|postgres)://' "$ROOT/.env.deploy.local" 2>/dev/null | head -1 | tr -d '\r'
}

URI="$(resolve_uri)"
if [[ -z "${URI:-}" ]]; then
  echo "Falta DATABASE_URL (variable de entorno o línea en .env.deploy.local)." >&2
  exit 1
fi

if [[ "${URI}" != postgresql://* ]] && [[ "${URI}" != postgres://* ]]; then
  echo "DATABASE_URL debe ser postgresql:// o postgres:// (no https://)." >&2
  exit 1
fi

# SSL por defecto si la URI no trae query (Supabase)
if [[ "$URI" != *\?* ]]; then
  URI="${URI}?sslmode=require"
elif [[ "$URI" != *sslmode=* ]]; then
  URI="${URI}&sslmode=require"
fi

echo ""
echo "========== PASO 1/3: Base de datos (Supabase ya creó 'postgres') =========="
echo "Comprobando conexión con la URI configurada (sin mostrar contraseña)..."
if command -v psql >/dev/null 2>&1; then
  psql "$URI" -v ON_ERROR_STOP=1 -c "SELECT current_database() AS base_de_datos, current_user AS usuario;" \
    || { echo "Falló la conexión. Revisa DATABASE_URL, contraseña, pooler y Network bans en Supabase." >&2; exit 1; }
else
  echo "(Opcional) Instala psql para esta prueba: brew install libpq && brew link --force libpq"
  echo "Continuando sin psql; si falla el siguiente paso, revisa la URI."
fi

echo ""
echo "========== PASO 2/3: Crear todas las tablas (Prisma migrate deploy) =========="
(cd "$ROOT" && NODE_OPTIONS="${NODE_OPTIONS:-} --dns-result-order=ipv4first" DATABASE_URL="$URI" npm run db:deploy -w @lula/api)

echo ""
echo "========== PASO 3/3: Insertar datos iniciales (Prisma db seed) =========="
(cd "$ROOT" && DATABASE_URL="$URI" npm run db:seed -w @lula/api)

echo ""
echo "========== Listo =========="
echo "Puedes verificar en Supabase → Table Editor, o ejecutar: npm run db:test-remote"
