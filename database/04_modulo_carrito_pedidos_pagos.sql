CREATE EXTENSION IF NOT EXISTS pgcrypto;
DO $$ BEGIN CREATE TYPE estado_pedido AS ENUM ('borrador','pendiente_pago','pagado','confeccion','enviado','entregado','cancelado');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE metodo_pago AS ENUM ('pago_movil','binance_pay');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE estado_pago AS ENUM ('pendiente','verificado','rechazado');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS pedidos (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 usuario_id UUID REFERENCES usuarios(id),
 estado estado_pedido NOT NULL DEFAULT 'borrador',
 tasa_bcv_usada NUMERIC(14,6) NOT NULL,
 subtotal_usd NUMERIC(12,2) NOT NULL,
 total_usd NUMERIC(12,2) NOT NULL,
 direccion_id UUID REFERENCES direcciones_envio(id),
 creado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pedido_detalles (
 pedido_id UUID NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
 prenda_id UUID NOT NULL REFERENCES prendas(id_prenda),
 color_id UUID NOT NULL REFERENCES colores(id_color),
 cantidad INTEGER NOT NULL CHECK (cantidad>0),
 precio_unitario_usd NUMERIC(12,2) NOT NULL,
 es_precio_mayor BOOLEAN NOT NULL DEFAULT FALSE,
 PRIMARY KEY (pedido_id,prenda_id,color_id)
);

CREATE TABLE IF NOT EXISTS pagos (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 pedido_id UUID NOT NULL REFERENCES pedidos(id),
 metodo metodo_pago NOT NULL,
 estado estado_pago NOT NULL DEFAULT 'pendiente',
 monto_usd NUMERIC(12,2),
 monto_bs NUMERIC(14,2),
 referencia VARCHAR(100),
 creado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pagos_movil (
 pago_id UUID PRIMARY KEY REFERENCES pagos(id) ON DELETE CASCADE,
 banco VARCHAR(100) NOT NULL,
 telefono VARCHAR(30) NOT NULL,
 fecha_pago DATE NOT NULL,
 monto_bs NUMERIC(14,2) NOT NULL,
 ultimos_4_referencia VARCHAR(4) NOT NULL
);

CREATE TABLE IF NOT EXISTS pagos_binance (
 pago_id UUID PRIMARY KEY REFERENCES pagos(id) ON DELETE CASCADE,
 binance_id VARCHAR(100) NOT NULL,
 correo VARCHAR(190) NOT NULL,
 referencia VARCHAR(100) NOT NULL
);
