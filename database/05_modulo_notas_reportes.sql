CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS notas_entrega (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 correlativo BIGINT GENERATED ALWAYS AS IDENTITY UNIQUE,
 pedido_id UUID NOT NULL REFERENCES pedidos(id),
 cliente_id UUID REFERENCES usuarios(id),
 direccion_id UUID REFERENCES direcciones_envio(id),
 total_usd NUMERIC(12,2) NOT NULL,
 tasa_bcv NUMERIC(14,6) NOT NULL,
 total_bs NUMERIC(14,2) NOT NULL,
 sin_iva BOOLEAN NOT NULL DEFAULT TRUE,
 emitida_en TIMESTAMPTZ NOT NULL DEFAULT now(),
 emitida_por UUID REFERENCES usuarios(id),
 CONSTRAINT ck_nota_sin_iva CHECK (sin_iva=TRUE)
);
