const express = require("express");
const { login, logout, crearSesion } = require("../services/auth.service");
const { requireAuth } = require("../middlewares/auth.middleware");

const router = express.Router();
const COOKIE = "__Host-SID";

function cookieOptions(req) {
  return {
    httpOnly: true,
    secure: process.env.COOKIE_SECURE === "true" || req.secure,
    sameSite: "lax",
    path: "/",
    maxAge: 30 * 60 * 1000
  };
}

router.post("/login", async (req, res, next) => {
  try {
    const result = await login({
      identificador: req.body.identificador,
      password: req.body.password,
      ip: req.ip,
      userAgent: req.get("user-agent")
    });
    await logout(req.cookies[COOKIE], "ROTACION");
    const session = await crearSesion(result.user, req.ip, req.get("user-agent"));
    res.cookie(COOKIE, session.cookieId, cookieOptions(req));
    res.json({
      usuario: {
        nombres: result.user.nombres,
        apellidos: result.user.apellidos,
        correo: result.user.correo,
        rol: result.user.rol_nombre,
        ruta: result.user.ruta_destino
      }
    });
  } catch (error) {
    next(error);
  }
});

router.post("/logout", requireAuth, async (req, res) => {
  await logout(req.cookies[COOKIE], "LOGOUT", req.ip, req.get("user-agent"));
  res.clearCookie(COOKIE, cookieOptions(req));
  res.json({ message: "Sesión cerrada correctamente" });
});

router.get("/sesion", requireAuth, async (req, res) => {
  res.json({ usuario: req.user });
});

module.exports = router;
