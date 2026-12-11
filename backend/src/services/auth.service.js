const crypto = require("crypto");
const argon2 = require("argon2");
const { pool } = require("../config/db");

const INACTIVITY_MS = 30 * 60 * 1000;
const BLOCK_MS = 15 * 60 * 1000;

function md5x3(value) {
  let hash = value;
  for (let i = 0; i < 3; i += 1) {
    hash = crypto.createHash("md5").update(hash, "utf8").digest("hex");
  }
  return hash;
}

async function verificarPassword(password, storedHash) {
  if (storedHash.startsWith("$argon2")) {
    return argon2.verify(storedHash, password);
  }
  return md5x3(password) === storedHash;
}

function sessionHash(cookieId) {
  return crypto.createHash("sha256").update(cookieId).digest("hex");
}

async function registrarBitacora(usuarioId, accion, ip, userAgent, detalle) {
  await pool.query(
    `INSERT INTO bitacora (usuario_id,accion,entidad,detalle,ip,agente_usuario)
     VALUES ($1,$2,'sesion',$3,$4,$5)`,
    [usuarioId, accion, detalle || null, ip, userAgent]
  );
}

async function login({ identificador, password, ip, userAgent }) {
  const normalized = String(identificador || "").trim();
  const userResult = await pool.query(
    `SELECT u.*, r.nombre AS rol_nombre, r.nivel, r.ruta_destino
     FROM usuarios u JOIN roles r ON r.id=u.rol_id
     WHERE lower(u.correo)=lower($1) OR u.documento=$1`,
    [normalized]
  );
  const user = userResult.rows[0];

  if (!user) {
    await pool.query(
      `INSERT INTO intentos_login (identificador,resultado,ip,agente_usuario)
       VALUES ($1,'fallido',$2,$3)`,
      [normalized, ip, userAgent]
    );
    throw Object.assign(new Error("Credenciales inválidas"), { status: 401 });
  }

  if (user.bloqueado_hasta && new Date(user.bloqueado_hasta) > new Date()) {
    throw Object.assign(new Error("Cuenta bloqueada temporalmente"), { status: 423 });
  }

  const valid = await verificarPassword(password, user.password_hash);
  if (!valid) {
    const intentos = user.intentos_fallidos + 1;
    const bloqueadoHasta = intentos >= 5 ? new Date(Date.now() + BLOCK_MS) : null;
    await pool.query(
      `UPDATE usuarios SET intentos_fallidos=$2,bloqueado_hasta=$3 WHERE id=$1`,
      [user.id, intentos, bloqueadoHasta]
    );
    await pool.query(
      `INSERT INTO intentos_login (usuario_id,identificador,resultado,ip,agente_usuario)
       VALUES ($1,$2,'fallido',$3,$4)`,
      [user.id, normalized, ip, userAgent]
    );
    throw Object.assign(new Error(intentos >= 5 ? "Cuenta bloqueada por 15 minutos" : "Credenciales inválidas"), { status: intentos >= 5 ? 423 : 401 });
  }

  if (!user.password_hash.startsWith("$argon2")) {
    const argonHash = await argon2.hash(password);
    await pool.query("UPDATE usuarios SET password_hash=$2 WHERE id=$1", [user.id, argonHash]);
  }

  await pool.query(
    `UPDATE usuarios SET intentos_fallidos=0,bloqueado_hasta=NULL,ultimo_login=now() WHERE id=$1`,
    [user.id]
  );
  await pool.query(
    `INSERT INTO intentos_login (usuario_id,identificador,resultado,ip,agente_usuario)
     VALUES ($1,$2,'exitoso',$3,$4)`,
    [user.id, normalized, ip, userAgent]
  );
  await registrarBitacora(user.id, "LOGIN", ip, userAgent, "Ingreso correcto");

  return { user };
}

async function crearSesion(user, ip, userAgent) {
  const cookieId = crypto.randomBytes(32).toString("base64url");
  const expires = new Date(Date.now() + INACTIVITY_MS);
  await pool.query(
    `INSERT INTO sesiones_usuario
     (usuario_id,cookie_id_hash,ip_creacion,agente_usuario,expira_en)
     VALUES ($1,$2,$3,$4,$5)`,
    [user.id, sessionHash(cookieId), ip, userAgent, expires]
  );
  return { cookieId, expires, user };
}

async function obtenerSesion(cookieId) {
  if (!cookieId) return null;
  const result = await pool.query(
    `SELECT s.*, u.id AS usuario_id,u.nombres,u.apellidos,u.correo,u.estado,
            r.nombre AS rol_nombre,r.nivel,r.ruta_destino
     FROM sesiones_usuario s
     JOIN usuarios u ON u.id=s.usuario_id
     JOIN roles r ON r.id=u.rol_id
     WHERE s.cookie_id_hash=$1 AND s.activa=TRUE AND s.expira_en>now()`,
    [sessionHash(cookieId)]
  );
  const session = result.rows[0];
  if (!session || session.estado !== "activo") return null;
  await pool.query(
    "UPDATE sesiones_usuario SET ultimo_acceso=now(),expira_en=$2 WHERE id=$1",
    [session.id, new Date(Date.now() + INACTIVITY_MS)]
  );
  return session;
}

async function rotarSesion(cookieId, ip, userAgent) {
  const session = await obtenerSesion(cookieId);
  if (!session) return null;
  await pool.query("UPDATE sesiones_usuario SET activa=FALSE,cerrada_en=now() WHERE id=$1", [session.id]);
  const user = {
    id: session.usuario_id,
    nombres: session.nombres,
    apellidos: session.apellidos,
    correo: session.correo,
    rol_nombre: session.rol_nombre,
    nivel: session.nivel,
    ruta_destino: session.ruta_destino
  };
  return crearSesion(user, ip, userAgent);
}

async function logout(cookieId, motivo = "LOGOUT", ip = null, userAgent = null) {
  if (!cookieId) return;
  const session = await pool.query(
    "SELECT usuario_id FROM sesiones_usuario WHERE cookie_id_hash=$1",
    [sessionHash(cookieId)]
  );
  await pool.query(
    `UPDATE sesiones_usuario SET activa=FALSE,cerrada_en=now()
     WHERE cookie_id_hash=$1`,
    [sessionHash(cookieId)]
  );
  if (session.rows[0]) {
    await registrarBitacora(session.rows[0].usuario_id, motivo === "ROTACION" ? "LOGOUT" : motivo, ip, userAgent, motivo);
  }
}

module.exports = { login, crearSesion, obtenerSesion, rotarSesion, logout, sessionHash };
