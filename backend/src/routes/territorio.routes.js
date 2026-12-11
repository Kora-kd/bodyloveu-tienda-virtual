const express = require("express");
const { pool } = require("../config/db");
const router = express.Router();

router.get("/estados", async (_req, res, next) => {
  try {
    const result = await pool.query(
      "SELECT id,nombre FROM venezuela_estados WHERE activo=TRUE ORDER BY nombre"
    );
    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

router.get("/municipios/:estadoId", async (req, res, next) => {
  try {
    const result = await pool.query(
      "SELECT id,nombre FROM venezuela_municipios WHERE estado_id=$1 AND activo=TRUE ORDER BY nombre",
      [req.params.estadoId]
    );
    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

router.get("/ciudades/:municipioId", async (req, res, next) => {
  try {
    const result = await pool.query(
      "SELECT id,nombre FROM venezuela_ciudades WHERE municipio_id=$1 AND activo=TRUE ORDER BY nombre",
      [req.params.municipioId]
    );
    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

router.get("/parroquias/:municipioId", async (req, res, next) => {
  try {
    const result = await pool.query(
      "SELECT id,nombre FROM venezuela_parroquias WHERE municipio_id=$1 AND activo=TRUE ORDER BY nombre",
      [req.params.municipioId]
    );
    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

module.exports = router;
