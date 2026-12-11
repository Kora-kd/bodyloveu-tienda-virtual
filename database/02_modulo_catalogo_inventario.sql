CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
    CREATE TYPE estado_catalogo AS ENUM ('borrador','publicado','agotado','inactivo');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS prendas (
    id_prenda UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_sku VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    precio_unitario_usd NUMERIC(12,2) NOT NULL CHECK (precio_unitario_usd >= 0),
    precio_mayor_usd NUMERIC(12,2) NOT NULL CHECK (precio_mayor_usd >= 0),
    minimo_mayor_n INTEGER NOT NULL DEFAULT 6 CHECK (minimo_mayor_n >= 2),
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    estado estado_catalogo NOT NULL DEFAULT 'publicado',
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
);

CREATE TABLE IF NOT EXISTS colores (
    id_color UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre VARCHAR(60) NOT NULL UNIQUE,
    codigo_hex VARCHAR(7) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_codigo_hex CHECK (codigo_hex ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE TABLE IF NOT EXISTS prenda_colores (
    id_prenda_color UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_prenda UUID NOT NULL REFERENCES prendas(id_prenda) ON DELETE CASCADE,
    id_color UUID NOT NULL REFERENCES colores(id_color),
    stock_disponible INTEGER NOT NULL DEFAULT 0 CHECK (stock_disponible >= 0),
    imagen_url VARCHAR(255),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (id_prenda,id_color)
);

CREATE TABLE IF NOT EXISTS incidencias_confeccion (
    id_incidencia UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_prenda_color UUID NOT NULL REFERENCES prenda_colores(id_prenda_color),
    usuario_id UUID REFERENCES usuarios(id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    observacion TEXT,
    estado VARCHAR(20) NOT NULL DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente','en_proceso','completada','cancelada')),
    creada_en TIMESTAMPTZ NOT NULL DEFAULT now()
);
