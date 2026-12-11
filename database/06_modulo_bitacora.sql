CREATE EXTENSION IF NOT EXISTS pgcrypto;
DO $$ BEGIN CREATE TYPE accion_bitacora AS ENUM ('LOGIN','LOGOUT','EXPIRACION','CREAR','ACTUALIZAR','ELIMINAR','CAMBIAR_ESTADO','EMITIR_NOTA');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS bitacora (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 usuario_id UUID REFERENCES usuarios(id) ON DELETE SET NULL,
 accion accion_bitacora NOT NULL,
 entidad VARCHAR(80),
 entidad_id UUID,
 detalle TEXT,
 ip VARCHAR(45),
 agente_usuario VARCHAR(500),
 creado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_bitacora_fecha_accion ON bitacora(creado_en DESC,accion);
