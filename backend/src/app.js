require("dotenv").config();
const express = require("express");
const path = require("path");
const cors = require("cors");
const cookieParser = require("cookie-parser");
const authRoutes = require("./routes/auth.routes");
const territorioRoutes = require("./routes/territorio.routes");
const tasaRoutes = require("./routes/tasa.routes");

const app = express();
app.disable("x-powered-by");
app.set("trust proxy", 1);

app.use(cors({
  origin: process.env.FRONTEND_URL || "http://localhost:5500",
  credentials: true
}));
app.use(express.json({ limit: "1mb" }));
app.use(cookieParser());

app.use(express.static(path.join(__dirname, "../../frontend")));

app.use("/api/auth", authRoutes);
app.use("/api/territorio", territorioRoutes);
app.use("/api/tasa", tasaRoutes);

app.get("/api/salud", (_req, res) => {
  res.json({ estado: "activo", servicio: "Bodyloveu API" });
});

app.use((error, _req, res, _next) => {
  const status = error.status || 500;
  if (status >= 500) console.error(error);
  res.status(status).json({
    message: status >= 500 ? "Ocurrió un error interno del servidor" : error.message
  });
});

const port = Number(process.env.PORT) || 3000;
app.listen(port, () => {
  console.log(`API Bodyloveu escuchando en http://localhost:${port}`);
});
