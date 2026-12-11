-- Bodyloveu - Modulo 1: Seguridad, territorios, roles y sesiones
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
    CREATE TYPE tipo_documento AS ENUM ('V','E','J','G','P');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE estado_usuario AS ENUM ('activo','inactivo','bloqueado');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE resultado_intento AS ENUM ('exitoso','fallido');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE tipo_telefono AS ENUM ('movil','fijo','whatsapp');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
    CREATE TYPE tipo_direccion AS ENUM ('residencia','envio','facturacion');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre VARCHAR(30) NOT NULL UNIQUE,
    nivel INTEGER NOT NULL UNIQUE CHECK (nivel BETWEEN 10 AND 100),
    ruta_destino VARCHAR(80) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

INSERT INTO roles (nombre,nivel,ruta_destino) VALUES
('cliente',10,'/inicio'),
('asesora',50,'/panel/ventas'),
('administradora',80,'/admin/gestion'),
('superadministrador',100,'/admin/dashboard')
ON CONFLICT (nombre) DO UPDATE SET nivel=EXCLUDED.nivel,ruta_destino=EXCLUDED.ruta_destino;

CREATE TABLE IF NOT EXISTS venezuela_estados (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo_iso VARCHAR(3) NOT NULL UNIQUE,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    activo BOOLEAN NOT NULL DEFAULT TRUE
);

INSERT INTO venezuela_estados (codigo_iso,nombre) VALUES
('DC','Distrito Capital'),('AMA','Amazonas'),('ANZ','Anzoategui'),('APU','Apure'),
('ARA','Aragua'),('BAR','Barinas'),('BOL','Bolivar'),('CAR','Carabobo'),
('COJ','Cojedes'),('DEL','Delta Amacuro'),('FAL','Falcon'),('GUA','Guarico'),
('LAR','Lara'),('MER','Merida'),('MIR','Miranda'),('MON','Monagas'),
('NVA','Nueva Esparta'),('POR','Portuguesa'),('SUC','Sucre'),('TAC','Tachira'),
('TRU','Trujillo'),('VAR','La Guaira'),('YAR','Yaracuy'),('ZUL','Zulia')
ON CONFLICT (nombre) DO NOTHING;

CREATE TABLE IF NOT EXISTS venezuela_municipios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    estado_id UUID NOT NULL REFERENCES venezuela_estados(id),
    nombre VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (estado_id,nombre)
);

CREATE TABLE IF NOT EXISTS venezuela_ciudades (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    municipio_id UUID NOT NULL REFERENCES venezuela_municipios(id),
    nombre VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (municipio_id,nombre)
);

CREATE TABLE IF NOT EXISTS venezuela_parroquias (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    municipio_id UUID NOT NULL REFERENCES venezuela_municipios(id),
    nombre VARCHAR(100) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (municipio_id,nombre)
);

-- Municipios oficiales de Lara como carga territorial inicial verificable.
WITH lar AS (SELECT id FROM venezuela_estados WHERE nombre='Lara')
INSERT INTO venezuela_municipios (estado_id,nombre)
SELECT id,nombre FROM lar CROSS JOIN (VALUES
('Andres Eloy Blanco'),('Crespo'),('Iribarren'),('Jimenez'),('Morán'),
('Palavecino'),('Simon Planas'),('Torres'),('Urdaneta')
) AS m(nombre)
ON CONFLICT (estado_id,nombre) DO NOTHING;

WITH irib AS (
    SELECT m.id FROM venezuela_municipios m
    JOIN venezuela_estados e ON e.id=m.estado_id
    WHERE e.nombre='Lara' AND m.nombre='Iribarren'
)
INSERT INTO venezuela_ciudades (municipio_id,nombre)
SELECT id,nombre FROM irib CROSS JOIN (VALUES ('Barquisimeto'),('Cabudare')) AS c(nombre)
ON CONFLICT (municipio_id,nombre) DO NOTHING;

WITH irib AS (
    SELECT m.id FROM venezuela_municipios m
    JOIN venezuela_estados e ON e.id=m.estado_id
    WHERE e.nombre='Lara' AND m.nombre='Iribarren'
)
INSERT INTO venezuela_parroquias (municipio_id,nombre)
SELECT id,nombre FROM irib CROSS JOIN (VALUES
('Catedral'),('Concepcion'),('El Cují'),('Juan de Villegas'),('Santa Rosa'),
('Tamaca'),('Union'),('Buena Vista'),('Juarez')
) AS p(nombre)
ON CONFLICT (municipio_id,nombre) DO NOTHING;

CREATE TABLE IF NOT EXISTS usuarios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rol_id UUID NOT NULL REFERENCES roles(id),
    tipo_documento tipo_documento NOT NULL DEFAULT 'V',
    documento VARCHAR(20) NOT NULL UNIQUE,
    nombres VARCHAR(120) NOT NULL,
    apellidos VARCHAR(120) NOT NULL,
    correo VARCHAR(190) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    estado estado_usuario NOT NULL DEFAULT 'activo',
    intentos_fallidos INTEGER NOT NULL DEFAULT 0 CHECK (intentos_fallidos >= 0),
    bloqueado_hasta TIMESTAMPTZ,
    ultimo_login TIMESTAMPTZ,
    ultimo_cambio_password TIMESTAMPTZ NOT NULL DEFAULT now(),
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS usuario_telefonos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tipo tipo_telefono NOT NULL,
    numero VARCHAR(30) NOT NULL,
    es_principal BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (usuario_id,tipo,numero)
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_usuario_un_telefono_principal
ON usuario_telefonos(usuario_id) WHERE es_principal;

CREATE TABLE IF NOT EXISTS usuario_correos_adicionales (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    correo VARCHAR(190) NOT NULL,
    es_principal BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (usuario_id,correo)
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_usuario_un_correo_adicional_principal
ON usuario_correos_adicionales(usuario_id) WHERE es_principal;

CREATE TABLE IF NOT EXISTS direcciones_envio (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tipo tipo_direccion NOT NULL DEFAULT 'envio',
    estado_id UUID NOT NULL REFERENCES venezuela_estados(id),
    municipio_id UUID NOT NULL REFERENCES venezuela_municipios(id),
    ciudad_id UUID REFERENCES venezuela_ciudades(id),
    parroquia_id UUID REFERENCES venezuela_parroquias(id),
    direccion VARCHAR(255) NOT NULL,
    punto_referencia VARCHAR(255),
    codigo_postal VARCHAR(10),
    es_principal BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_direccion_principal_por_tipo
ON direcciones_envio(usuario_id,tipo) WHERE es_principal;

CREATE TABLE IF NOT EXISTS intentos_login (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    identificador VARCHAR(190) NOT NULL,
    resultado resultado_intento NOT NULL,
    ip VARCHAR(45) NOT NULL,
    agente_usuario VARCHAR(500),
    fecha TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_intentos_login_usuario_fecha
ON intentos_login(usuario_id,fecha DESC);

CREATE INDEX IF NOT EXISTS ix_intentos_login_identificador_fecha
ON intentos_login(identificador,fecha DESC);

CREATE TABLE IF NOT EXISTS sesiones_usuario (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    cookie_id_hash VARCHAR(64) NOT NULL UNIQUE,
    ip_creacion VARCHAR(45),
    agente_usuario VARCHAR(500),
    creada_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    ultimo_acceso TIMESTAMPTZ NOT NULL DEFAULT now(),
    expira_en TIMESTAMPTZ NOT NULL,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    cerrada_en TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS ix_sesiones_usuario_activa
ON sesiones_usuario(usuario_id,activa,expira_en);

CREATE OR REPLACE FUNCTION validar_direccion_territorial()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    municipio_estado UUID;
    ciudad_municipio UUID;
    parroquia_municipio UUID;
BEGIN
    SELECT estado_id INTO municipio_estado
    FROM venezuela_municipios WHERE id=NEW.municipio_id;
    IF municipio_estado IS NULL OR municipio_estado <> NEW.estado_id THEN
        RAISE EXCEPTION 'El municipio no pertenece al estado seleccionado';
    END IF;

    IF NEW.ciudad_id IS NOT NULL THEN
        SELECT municipio_id INTO ciudad_municipio
        FROM venezuela_ciudades WHERE id=NEW.ciudad_id;
        IF ciudad_municipio IS NULL OR ciudad_municipio <> NEW.municipio_id THEN
            RAISE EXCEPTION 'La ciudad no pertenece al municipio seleccionado';
        END IF;
    END IF;

    IF NEW.parroquia_id IS NOT NULL THEN
        SELECT municipio_id INTO parroquia_municipio
        FROM venezuela_parroquias WHERE id=NEW.parroquia_id;
        IF parroquia_municipio IS NULL OR parroquia_municipio <> NEW.municipio_id THEN
            RAISE EXCEPTION 'La parroquia no pertenece al municipio seleccionado';
        END IF;
    END IF;
    RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_direcciones_validar_territorio ON direcciones_envio;
CREATE TRIGGER trg_direcciones_validar_territorio
BEFORE INSERT OR UPDATE ON direcciones_envio
FOR EACH ROW EXECUTE FUNCTION validar_direccion_territorial();

CREATE OR REPLACE FUNCTION actualizar_sello_tiempo()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.actualizado_en=now();
    RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_usuarios_actualizado_en ON usuarios;
CREATE TRIGGER trg_usuarios_actualizado_en
BEFORE UPDATE ON usuarios
FOR EACH ROW EXECUTE FUNCTION actualizar_sello_tiempo();
