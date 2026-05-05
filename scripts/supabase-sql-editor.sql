-- =============================================================================
-- Supabase → SQL Editor → pega y ejecuta por bloques (o todo el archivo).
--
-- IMPORTANTE: el esquema de tablas (User, Product, etc.) debe existir ya.
-- Créalo con Prisma desde tu máquina o CI, NO dupliques aquí todas las tablas:
--   npm run db:init-remote -- --seed
--   (o solo migraciones: npm run db:init-remote)
--
-- Este archivo sirve para: comprobar conexión, ver tablas, y opcionalmente
-- insertar un admin de emergencia (contraseña en comentario abajo).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1) Comprobación rápida (siempre puedes ejecutar esto)
-- -----------------------------------------------------------------------------
SELECT current_database() AS base, current_user AS usuario_servicio, now() AS hora;

-- -----------------------------------------------------------------------------
-- 2) Tablas en esquema public (después de migrar con Prisma)
-- -----------------------------------------------------------------------------
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- -----------------------------------------------------------------------------
-- 3) OPCIONAL: admin de emergencia (solo si ya existe la tabla "User")
--     Email: admin@lula.dev
--     Contraseña en texto plano: admin123   ← cámbiala desde el panel del API
--     o ejecuta: npm run db:create-user -- --email ... --password ...
--
--     Hash bcrypt(10) de "admin123" (generado con bcryptjs del repo).
-- -----------------------------------------------------------------------------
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
  "password" = EXCLUDED."password",
  "name"     = EXCLUDED."name",
  "role"     = EXCLUDED."role",
  "updatedAt" = NOW();

-- -----------------------------------------------------------------------------
-- 4) Ver que el usuario quedó (sin mostrar hash completo en uso diario)
-- -----------------------------------------------------------------------------
SELECT "id", "email", "name", "role", left("password", 7) AS "password_prefix", "createdAt"
FROM "User"
WHERE "email" = 'admin@lula.dev';
