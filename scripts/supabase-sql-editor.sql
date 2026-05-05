-- =============================================================================
-- Supabase → SQL Editor → SOLO este archivo .sql (comentarios -- y sentencias SQL).
--
-- NO pegues aquí archivos .sh (p. ej. setup-database-completo.sh). Si pegas una
-- línea como #!/usr/bin/env bash, Supabase responde: syntax error at or near "#!/".
-- Los scripts bash se ejecutan en tu Mac, en la terminal del repo, no en SQL Editor.
--
-- Supabase → SQL Editor → ejecuta por bloques (1, luego 2, luego 2b, etc.).
--
-- Si ves: relation "User" does not exist → AÚN NO aplicaste las migraciones
-- de Prisma en esta base. El SQL Editor NO crea las tablas del proyecto.
--
-- En tu Mac, en la raíz del repo (con DATABASE_URL de Supabase en .env.deploy.local):
--   npm run db:setup-completo   ← conexión + TODAS las tablas + seed (recomendado)
--   npm run db:init-remote              ← solo migraciones (tablas)
--   npm run db:init-remote -- --seed    ← migraciones + seed (igual que arriba en dos pasos)
--
-- Luego vuelve aquí y ejecuta los bloques 3 y 4 si quieres el admin de emergencia.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1) Comprobación rápida
-- -----------------------------------------------------------------------------
SELECT current_database() AS base, current_user AS usuario_servicio, now() AS hora;

-- -----------------------------------------------------------------------------
-- 2) Tablas en esquema public
-- -----------------------------------------------------------------------------
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- -----------------------------------------------------------------------------
-- 2b) ¿Existe ya la app (tabla User)?
-- -----------------------------------------------------------------------------
SELECT CASE
  WHEN EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'User'
  )
  THEN 'OK: existe "User". Puedes ejecutar el bloque 3 (admin opcional).'
  ELSE 'FALTA: ejecuta en tu repo `npm run db:init-remote` con DATABASE_URL de ESTE proyecto, luego recarga el SQL Editor.'
END AS estado_migraciones;

-- -----------------------------------------------------------------------------
-- 3) OPCIONAL: admin de emergencia (solo si la tabla "User" ya existe)
--     Email: admin@lula.dev  |  Contraseña en claro: admin123
--     Mejor después cámbiala: npm run db:create-user -- --email ... --password ...
-- -----------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'User'
  ) THEN
    RAISE EXCEPTION
      'No existe la tabla "User". Aplica primero las migraciones Prisma en esta base (desde tu repo: npm run db:init-remote).';
  END IF;

  INSERT INTO "User" ("email", "password", "name", "role", "createdAt", "updatedAt")
  VALUES (
    'admin@lula.dev',
    '$2a$10$tdhvZe2euFp.BR8P8/8Z4eCVuaNGrBot2lpvOhM.yHbxCvcFlIjNq',
    'Administrador',
    'ADMIN'::"Role",
    NOW(),
    NOW()
  )
  ON CONFLICT ("email") DO UPDATE SET
    "password"  = EXCLUDED."password",
    "name"      = EXCLUDED."name",
    "role"      = EXCLUDED."role",
    "updatedAt" = NOW();
END $$;

-- -----------------------------------------------------------------------------
-- 4) Ver el usuario admin (ejecutar solo si el bloque 3 terminó bien)
-- -----------------------------------------------------------------------------
SELECT "id", "email", "name", "role", left("password", 7) AS "password_prefix", "createdAt"
FROM "User"
WHERE "email" = 'admin@lula.dev';
