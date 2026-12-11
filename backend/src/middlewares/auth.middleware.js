const { obtenerSesion } = require("../services/auth.service");

async function requireAuth(req, res, next) {
  try {
    const session = await obtenerSesion(req.cookies["__Host-SID"]);
    if (!session) return res.status(401).json({ message: "Sesión expirada o no válida" });
    req.user = {
      id: session.usuario_id,
      nombres: session.nombres,
      apellidos: session.apellidos,
      correo: session.correo,
      rol: session.rol_nombre,
      nivel: session.nivel
    };
    next();
  } catch (error) {
    next(error);
  }
}

function requireRole(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user || !allowedRoles.includes(req.user.rol)) {
      return res.status(403).json({ message: "No tiene permiso para esta acción" });
    }
    next();
  };
}

module.exports = { requireAuth, requireRole };
