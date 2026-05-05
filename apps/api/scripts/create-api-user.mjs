/**
 * Crea o actualiza un usuario del panel (tabla User: staff/admin).
 *
 * Uso (desde apps/api, con DATABASE_URL apuntando a la base):
 *   DATABASE_URL="postgresql://..." node scripts/create-api-user.mjs \
 *     --email admin@tienda.com --password "TuClaveSegura" --name "Admin" --role ADMIN
 *
 * Roles: ADMIN | STAFF
 */
import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

function arg(name, def = null) {
  const i = process.argv.indexOf(name);
  if (i === -1 || !process.argv[i + 1]) return def;
  return process.argv[i + 1];
}

const email = arg('--email');
const password = arg('--password');
const name = arg('--name', 'Usuario');
const role = (arg('--role', 'STAFF') || 'STAFF').toUpperCase();

if (!email || !password) {
  console.error(
    'Uso: node scripts/create-api-user.mjs --email CORREO --password CLAVE [--name Nombre] [--role ADMIN|STAFF]'
  );
  process.exit(1);
}

if (role !== 'ADMIN' && role !== 'STAFF') {
  console.error('role debe ser ADMIN o STAFF');
  process.exit(1);
}

if (!process.env.DATABASE_URL) {
  console.error('Falta DATABASE_URL en el entorno.');
  process.exit(1);
}

const hash = await bcrypt.hash(password, 10);

await prisma.user.upsert({
  where: { email },
  update: { password: hash, name, role },
  create: { email, password: hash, name, role },
});

console.log(`Usuario listo: ${email} (${role})`);
await prisma.$disconnect();
