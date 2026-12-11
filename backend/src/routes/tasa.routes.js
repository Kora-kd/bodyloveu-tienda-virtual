const express = require("express");
const { obtenerTasaBcvVigente } = require("../services/bcvService");

const router = express.Router();

router.get("/bcv", async (_req, res, next) => {
  try {
    res.set("Cache-Control", "no-store");
    res.json(await obtenerTasaBcvVigente());
  } catch (error) {
    next(error);
  }
});

module.exports = router;
