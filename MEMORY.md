# MEMORY.md — Bodyloveu (Tienda Virtual y Fábrica de Vestidos)

Memoria operativa del proyecto entre sesiones. Mantener concisa y actualizar al cerrar cada módulo.

## Estado actual
- Repositorio activo sobre `Rama-de-kora`; `main` permanece intacta.
- `AGENTS.md` exige leer esta memoria al inicio y actualizarla al cerrar cada tarea.
- Frontend, maquetado móvil y estructura Express/PostgreSQL creados.
- Catálogo con talla única, colores por prenda, stock e incidencias de confección.
- Seguridad basada en roles 10/50/80/100, Argon2id, MD5x3, bloqueos y sesiones.
- Pendiente configurar el `DATABASE_URL` local y ejecutar los scripts completos.

## Decisiones
- Inventario exclusivo por `Prenda + Color`.
- Mayor $N$ editable por prenda, combinando colores del mismo modelo.
- Precios definitivos y autorización solo en el servidor.
- Conversión USD/Bs con tasa oficial BCV.
- Pago Móvil y Binance Pay con sus datos específicos.
- Nota de Entrega sin IVA y correlativo único.
- Cookie segura `__Host-SID`; migración heredada desde MD5x3.

## Aprendizajes
- No modificar ni forzar `main`.
- No subir `.env` ni `node_modules/`.
- Mantener rutas relativas válidas para evitar `404`.
- No guardar roles ni precios finales manipulables en `localStorage`.
- Registrar LOGIN, LOGOUT, EXPIRACIÓN y cambios con IP y fecha.
- Ejecutar optimizaciones sin cambiar diseño, textos ni comportamiento.
- Preparar despliegue web con variables de entorno, rutas relativas y `process.env.PORT`; documentar cambios estructurales para la defensa.

## Próximos pasos
1. Configurar PostgreSQL local y ejecutar los scripts `01` a `08`.
2. Completar endpoints reales de catálogo, pedidos, notas y bitácora.
3. Validar flujos completos en móvil de 360–430 px y escritorio de 1280 px.
4. Extraer fotografías reales a `frontend/img/vestidos/` y actualizar rutas.
