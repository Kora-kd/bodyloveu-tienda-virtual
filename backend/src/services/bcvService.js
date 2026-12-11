const { pool } = require("../config/db");

async function obtenerTasaBcvVigente() {
  const result = await pool.query(
    `SELECT tasa,vigente_desde
     FROM tasas_bcv
     WHERE activa=TRUE
     ORDER BY vigente_desde DESC
     LIMIT 1`
  );
  if (!result.rows[0]) {
    return { tasa: 36.5, fuente: "tasa predeterminada local", vigenteDesde: null };
  }
  return {
    tasa: Number(result.rows[0].tasa),
    fuente: "https://www.bcv.org.ve/",
    vigenteDesde: result.rows[0].vigente_desde
  };
}

module.exports = { obtenerTasaBcvVigente };
