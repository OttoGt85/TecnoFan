-- ===================================================================
-- Supabase SQL Editor — COPY TODO ESTE ARCHIVO Y PÉGALO COMPLETO
-- ===================================================================
-- Esta consulta crea TODAS las tablas + inserta datos de demo.
-- Ejecuta en: Supabase → SQL Editor → New query → pega esto → Run
--
-- ⚠️  Si falla en la mitad: reinicia en la línea de error (ej. "Role" ya existe).
--     En caso de conflicto, puedes comentar líneas de CREATE con -- antes.
-- ===================================================================

-- ========== 1. ENUMS Y TABLAS BASE ==========

-- Role enum (ADMIN / STAFF)
CREATE TYPE "Role" AS ENUM ('ADMIN', 'STAFF');

-- User (panel de administración)
CREATE TABLE IF NOT EXISTS "User" (
    "id" SERIAL NOT NULL,
    "email" TEXT NOT NULL UNIQUE,
    "password" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "role" "Role" NOT NULL DEFAULT 'STAFF',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- Category (categorías de productos)
CREATE TABLE IF NOT EXISTS "Category" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL UNIQUE,
    "description" TEXT NOT NULL DEFAULT '',
    "imageUrl" TEXT,
    "icon" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

-- Product (productos del catálogo)
CREATE TABLE IF NOT EXISTS "Product" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL UNIQUE,
    "description" TEXT NOT NULL,
    "price" DECIMAL(12,2) NOT NULL,
    "stock" INTEGER NOT NULL DEFAULT 0,
    "imageUrl" TEXT,
    "badge" TEXT,
    "attributes" JSONB,
    "categoryId" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Product_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "Product_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- Customer (clientes que compran)
CREATE TABLE IF NOT EXISTS "Customer" (
    "id" SERIAL NOT NULL,
    "email" TEXT NOT NULL UNIQUE,
    "password" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "phone" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Customer_pkey" PRIMARY KEY ("id")
);

-- Order (órdenes de compra)
CREATE TABLE IF NOT EXISTS "Order" (
    "id" SERIAL NOT NULL,
    "customerId" INTEGER NOT NULL,
    "total" DECIMAL(12,2) NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "deliveryName" TEXT NOT NULL,
    "deliveryPhone" TEXT NOT NULL,
    "deliveryAddress" TEXT NOT NULL,
    "deliveryCity" TEXT NOT NULL,
    "deliveryNit" TEXT,
    "paymentMethod" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Order_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "Order_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES "Customer"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- OrderItem (productos en orden)
CREATE TABLE IF NOT EXISTS "OrderItem" (
    "id" SERIAL NOT NULL,
    "orderId" INTEGER NOT NULL,
    "productId" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    CONSTRAINT "OrderItem_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "OrderItem_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "OrderItem_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Ticket (soporte)
CREATE TABLE IF NOT EXISTS "Ticket" (
    "id" SERIAL NOT NULL,
    "subject" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT,
    "status" TEXT NOT NULL DEFAULT 'OPEN',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Ticket_pkey" PRIMARY KEY ("id")
);

-- SiteSetting (configuración del sitio)
CREATE TABLE IF NOT EXISTS "SiteSetting" (
    "id" INTEGER NOT NULL DEFAULT 1,
    "brandName" TEXT NOT NULL DEFAULT 'Tecnofan',
    "logoUrl" TEXT,
    "footerLogoUrl" TEXT,
    "colorPrimary" TEXT NOT NULL DEFAULT '#0F2A47',
    "colorAccent" TEXT NOT NULL DEFAULT '#1E5BA8',
    "colorBg" TEXT NOT NULL DEFAULT '#F2F4F7',
    "colorSurface" TEXT NOT NULL DEFAULT '#FFFFFF',
    "colorText" TEXT NOT NULL DEFAULT '#0F2A47',
    "menuItems" JSONB NOT NULL DEFAULT '[]',
    "productTemplate" TEXT NOT NULL DEFAULT 'standard',
    "companyAddress" TEXT DEFAULT 'Zona 10, Ciudad de Guatemala',
    "companyEmail" TEXT DEFAULT 'ventas@tecnofan.demo',
    "companyLegalName" TEXT DEFAULT 'Tecnofan Guatemala S.A.',
    "companyPhone" TEXT DEFAULT '+502 3000-0000',
    "companyTaxId" TEXT DEFAULT 'NIT 1234567-8',
    "heroBadge" TEXT NOT NULL DEFAULT 'Nueva colección 2024',
    "heroTitle" TEXT NOT NULL DEFAULT 'Equilibrio ideal: entre aire y diseño',
    "heroSubtitle" TEXT NOT NULL DEFAULT 'Tonos claros, velocidades suaves y silencio de ingeniería para tu espacio.',
    "heroSlides" JSONB NOT NULL DEFAULT '[]',
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "SiteSetting_pkey" PRIMARY KEY ("id")
);

-- ========== 2. INSERTAR DATOS DE DEMO ==========

-- Admin
INSERT INTO "User" ("email", "password", "name", "role", "createdAt", "updatedAt")
VALUES (
    'admin@lula.dev',
    '$2a$10$tdhvZe2euFp.BR8P8/8Z4eCVuaNGrBot2lpvOhM.yHbxCvcFlIjNq',
    'Administrador',
    'ADMIN',
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
)
ON CONFLICT ("email") DO NOTHING;

-- Cliente demo
INSERT INTO "Customer" ("email", "password", "name", "createdAt", "updatedAt")
VALUES (
    'cliente@lula.dev',
    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P2TUlO',
    'Cliente Demo',
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
)
ON CONFLICT ("email") DO NOTHING;

-- Categorías
INSERT INTO "Category" ("name", "slug", "description", "icon", "createdAt", "updatedAt")
VALUES
    ('Smart Fans', 'smart-fans', 'Ventilación inteligente con app y automatización.', 'fan', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Ceiling Fans', 'ceiling-fans', 'Techo, diseño limpio y confort térmico.', 'wind', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Industrial', 'industrial', 'Alto caudal para bodegas, talleres y comercio.', 'building', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Accesorios', 'accesorios', 'Complementos, controles y piezas.', 'package', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
    ('Extractores', 'extractores', 'Extracción para baños y espacios húmedos.', 'droplet', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
ON CONFLICT ("slug") DO NOTHING;

-- Productos (ejemplo: Smart Fans)
INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'Aurora Smart 56',
    'aurora-smart-56',
    'Matte Black • Wi-Fi + CCT LED',
    459,
    12,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    'BESTSELLER',
    jsonb_build_object('airflow', '7,100 CFM', 'noise', '30 dB', 'warranty', '3 Years', 'colorHex', '#1e293b'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'smart-fans'
ON CONFLICT ("slug") DO NOTHING;

-- Más productos (Ceiling Fans)
INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'AeroFlow Prime 52',
    'aeroflow-prime-52',
    'Matte White • Sustainable Ash Wood',
    349,
    24,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    'NEW ARRIVAL',
    jsonb_build_object('airflow', '6,800 CFM', 'noise', '32 dB', 'warranty', '3 Years', 'colorHex', '#f8fafc'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'ceiling-fans'
ON CONFLICT ("slug") DO NOTHING;

INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'Stealth Pro 42',
    'stealth-pro-42',
    'Brushed Nickel • Whisper-Quiet DC',
    289,
    18,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    'PREMIUM',
    jsonb_build_object('airflow', '5,200 CFM', 'noise', '28 dB', 'warranty', '5 Years', 'colorHex', '#94a3b8'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'ceiling-fans'
ON CONFLICT ("slug") DO NOTHING;

-- Industrial
INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'Titan X Industrial',
    'titan-x-industrial',
    'Alto caudal para bodegas y talleres',
    899,
    6,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    'PREMIUM',
    jsonb_build_object('airflow', '12,000 CFM', 'noise', '48 dB', 'warranty', '5 Years', 'colorHex', '#334155'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'industrial'
ON CONFLICT ("slug") DO NOTHING;

-- Accesorios
INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'DeskStream Mini',
    'deskstream-mini',
    'Ventilador de escritorio compacto',
    189,
    40,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    NULL,
    jsonb_build_object('airflow', '850 CFM', 'noise', '38 dB', 'warranty', '1 Year', 'colorHex', '#fef3c7'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'accesorios'
ON CONFLICT ("slug") DO NOTHING;

-- Extractores
INSERT INTO "Product" ("name", "slug", "description", "price", "stock", "imageUrl", "badge", "attributes", "categoryId", "createdAt", "updatedAt")
SELECT
    'Extractor Linea Pro',
    'extractor-linea-pro',
    'Ideal para baños y espacios húmedos',
    349,
    22,
    'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=600&h=600&fit=crop',
    NULL,
    jsonb_build_object('airflow', '600 CFM', 'noise', '35 dB', 'warranty', '2 Years', 'colorHex', '#e5e7eb'),
    c."id",
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
FROM "Category" c WHERE c."slug" = 'extractores'
ON CONFLICT ("slug") DO NOTHING;

-- SiteSetting (configuración única)
INSERT INTO "SiteSetting" ("id", "brandName", "updatedAt")
VALUES (1, 'Tecnofan', CURRENT_TIMESTAMP)
ON CONFLICT ("id") DO NOTHING;

-- ========== 3. VERIFICACIÓN (opcional) ==========
SELECT 'Usuarios:' as tipo, COUNT(*) as cantidad FROM "User"
UNION ALL
SELECT 'Clientes:' as tipo, COUNT(*) as cantidad FROM "Customer"
UNION ALL
SELECT 'Categorías:' as tipo, COUNT(*) as cantidad FROM "Category"
UNION ALL
SELECT 'Productos:' as tipo, COUNT(*) as cantidad FROM "Product"
UNION ALL
SELECT 'Órdenes:' as tipo, COUNT(*) as cantidad FROM "Order"
UNION ALL
SELECT 'Tickets:' as tipo, COUNT(*) as cantidad FROM "Ticket";
