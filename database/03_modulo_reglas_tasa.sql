CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS tasas_bcv (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 tasa NUMERIC(14,6) NOT NULL CHECK (tasa>0),
 fuente_url TEXT NOT NULL DEFAULT 'https://www.bcv.org.ve/',
 vigente_desde TIMESTAMPTZ NOT NULL DEFAULT now(),
 activa BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_una_tasa_bcv_activa ON tasas_bcv(activa) WHERE activa;
