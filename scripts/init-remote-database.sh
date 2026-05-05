#!/usr/bin/env bash
# Inicializa la base remota desde cero (proyecto Supabase vacío o sin tablas de la app):
#   1) prisma migrate deploy  → crea tablas según apps/api/prisma/migrations
#   2) opcional: prisma db seed → datos demo (admin, categorías, productos, etc.)
#
# Antes: crea el proyecto en Supabase, copia la URI (Session pooler) y ponla en
# .env.deploy.local como DATABASE_URL=postgresql://...
#
# Uso (raíz del repo):
#   ./scripts/setup-database-completo.sh        # conexión + migraciones + seed (todo en uno)
#   ./scripts/init-remote-database.sh           # solo migraciones
#   ./scripts/init-remote-database.sh --seed    # migraciones + seed
#   DATABASE_URL="postgresql://..." ./scripts/init-remote-database.sh --seed
#
# Requiere: Node/npm del monorepo (ya tienes Prisma en apps/api).
set -euo pipefail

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
  echo "Define DATABASE_URL o crea .env.deploy.local con DATABASE_URL=postgresql://..." >&2
  exit 1
fi

if [[ -z "${URI:-}" ]]; then
  echo "No hay URI postgresql:// válida." >&2
  exit 1
fi

RUN_SEED=0
for a in "$@"; do
  if [[ "$a" == "--seed" ]]; then RUN_SEED=1; fi
done

echo "==> 1/2 prisma migrate deploy (esquema)"
(cd "$ROOT" && NODE_OPTIONS="${NODE_OPTIONS:-} --dns-result-order=ipv4first" DATABASE_URL="$URI" npm run db:deploy -w @lula/api)

if [[ "$RUN_SEED" -eq 1 ]]; then
  echo "==> 2/2 prisma db seed (datos demo)"
  (cd "$ROOT" && DATABASE_URL="$URI" npm run db:seed -w @lula/api)
else
  echo "==> Seed omitido. Para cargar datos demo: $0 --seed"
fi

echo "Listo. Comprueba tablas en Supabase (Table Editor) o: npm run db:test-remote"
