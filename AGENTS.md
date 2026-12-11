# AGENTS.md — Bodyloveu (E-Commerce & Fábrica de Vestidos)

Sistema web de ventas al detal/mayor y gestión operativa para **Bodyloveu** (Barquisimeto, Lara). Integra catálogo de talla única por `Prenda + Color`, regla mayorista editable $N$, tasa oficial BCV, pagos por Pago Móvil y Binance, Nota de Entrega sin IVA, control de acceso por jerarquía y bitácora completa.

---

## 1. Stack tecnológico
* **Frontend:** HTML5, CSS3 (*mobile-first* `360px`–`1280px+`), JavaScript (ES2022+), TypeScript.
* **Backend:** Node.js v20+ LTS, Express.js, `pg`, `argon2`, `helmet`, `cors`, `dotenv`.
* **Base de Datos:** PostgreSQL 16+ (pgAdmin 4 / `psql` / Supabase), normalizada en **3FN / FNBC / 4FN**.
* **Seguridad:** `Argon2id` (`VARCHAR(255)`) con migración transparente de `MD5x3`, bloqueo 15 min tras 5 fallos, cookies `__Host-SID` (`HttpOnly`, `Secure`, `SameSite=Lax`, expira 30m) + `X-CSRF-Token`.

## 2. Estructuras de proyecto
```text
tienda-virtual/
├── maquetado/        # movil/ (360-430px todos los roles), escritorio/ (1280px+), sistema-visual.md
├── frontend/         # index, login, registro, carrito, nota-entrega, cliente, asesora, administradora, super-administrador | css/ | js/ | ts/ | img/vestidos/ | mascaras/
├── backend/          # src/app.js, config/db.js, services/bcvService.js, middlewares/(authRol, bitacora), routes/, controllers/(auth, pedido)
├── database/         # 01_modulo_seguridad.sql .. 06_modulo_bitacora.sql, 07_datos_ejemplo.sql, 08_consultas_verificacion.sql
├── AGENTS.md         # Reglas maestras de arquitectura, seguridad y despliegue
└── MEMORY.md         # Memoria viva entre sesiones (estado, decisiones y próximos pasos)
```

## 3. Convenciones de código
* **Idioma:** 100 % en **español** (código, comentarios, UI, errores, tablas y commits).
* **Nomenclatura:**
  * SQL: `snake_case` plural en tablas (`usuarios`, `prenda_colores`, `intentos_login`) y singular en columnas (`id_usuario`, `password_hash`, `minimo_mayor_n`).
  * JS/TS: `camelCase` en funciones/variables (`calcularMayorN`), `PascalCase` en clases/tipos, `UPPER_SNAKE_CASE` en constantes (`CATALOGO_VESTIDOS`).
  * Archivos: `kebab-case` en vistas (`nota-entrega.html`, `super-administrador.html`) y prefijo numérico en SQL (`01_modulo_seguridad.sql`).
* **Rutas relativas:** En `frontend/css/*.css`, toda imagen o máscara usa `../img/...` o `../mascaras/...`.

## 4. Patrones
* **Arquitectura en capas (SRP):** `frontend/` renderiza y captura; `backend/` autentica, autoriza y calcula finanzas; `database/` garantiza integridad ACID (`UUID` PK, `ENUM` cerrados, `CHECK`, triggers).
* **RBAC por nivel numérico:** `Cliente = 10` (`/inicio`), `Asesora = 50` (`/panel/ventas`), `Administradora = 80` (`/admin/gestion`), `Superadministrador = 100` (`/admin/dashboard`). El servidor responde `302` sin sesión y `403` si el nivel es insuficiente.
* **Reglas de negocio críticas:**
  * **Talla Única:** Sin tabla ni selector de tallas (`S/M/L`); stock solo por `Prenda + Color` (con derivación a `incidencias_confeccion` si falta existencia).
  * **Mayor $N$ editable:** Aplica precio mayorista en USD cuando $\text{cantidad} \ge N$ de la **misma prenda** (combinando colores).
  * **Tasa BCV & Pagos:** Conversión USD $\rightarrow$ Bs con tasa de `bcv.org.ve`. Pago Móvil (banco, teléfono, fecha, monto Bs, últimos 4 dígitos) y Binance (ID `cralo`, correo `crealos`, referencia).
  * **Facturación:** Emisión exclusiva de **Nota de Entrega sin IVA** con correlativo único y ubicación Venezuela (`Estado -> Municipio -> Parroquia / Ciudad`).

## 5. Flujo de trabajo
1. **Lectura obligatoria inicial:** Antes de planificar o tocar archivos, leer `AGENTS.md` (reglas fijas) y `MEMORY.md` (estado actual, decisiones y errores a evitar). Nunca asumir el estado del proyecto sin revisar `MEMORY.md`.
2. **Verificación de rama:** Confirmar con `git status` y `git branch` que se trabaja en `Rama-de-kora`; nunca trabajar sobre `main`.
3. **Planificación:** Definir el impacto entre `maquetado/`, `frontend/`, `backend/` y `database/` y revisar dependencias y estado actual.
4. **Ejecución orientada a despliegue y defensa:** Hacer cambios atómicos listos para producción web: variables en `.env`, rutas relativas compatibles con servidor web/HTTPS, validaciones en backend y transacciones ACID en PostgreSQL. Mantener una implementación clara y defendible ante un evaluador de sistemas.
5. **Actualización obligatoria de `MEMORY.md`:** Al terminar cada tarea o módulo, actualizarlo manteniendo un máximo aproximado de 50 líneas; actualizar el estado, registrar decisiones o errores nuevos y marcar los próximos pasos restantes.
6. **Entrega:** Responder con resumen (3-5 líneas), pasos de prueba y decisiones técnicas tomadas.

## 6. Testing, CI/CD
* **Base de datos:** Ejecutar scripts dentro de `BEGIN; ... COMMIT;` en pgAdmin 4 / `psql` y validar integridad con `08_consultas_verificacion.sql`.
* **Backend & API:** Probar arranque (`cd backend && npm install && npm start`), conexión `pg`, endpoints `/api/auth/login`, `/api/tasa/bcv` y rechazo `401/403` sin cookie de sesión.
* **Frontend & Maquetado:** Verificar consola (`F12`) con **0 errores `404`** en CSS/JS/imágenes/máscaras y responsividad en `360px` (móvil) y `1280px` (escritorio).
* **Despliegue:** PostgreSQL 16+ (local o Supabase SSL) + Node.js v20 detrás de Nginx con HTTPS (obligatorio para cookie `__Host-SID`).
* **Listo para despliegue web:** No dejar rutas absolutas locales (`D:\...` o `C:\...`), puertos fijos sin `process.env.PORT` ni dependencias rotas entre `frontend/`, `backend/` y `database/`. El sistema debe funcionar localmente y desplegado en `Node.js + Express + Nginx HTTPS + PostgreSQL/Supabase`.
* **Trazabilidad para defensa:** Documentar en `MEMORY.md` cada cambio estructural o de base de datos. Los mensajes de commit deben explicar claramente qué cambió y por qué.

## 7. Prohibiciones
* ✅ **Siempre:** Leer `MEMORY.md` al iniciar cada sesión/tarea y actualizarlo al finalizar, manteniéndolo en aproximadamente 50 líneas como máximo. Preservar el diseño visual existente; registrar entradas (`LOGIN`), salidas (`LOGOUT`/expiración), IP, fecha/hora y cambios en bitácora filtrable del Superadministrador; validar permisos y precios en servidor.
* ⚠️ **Preguntar antes:** Agregar dependencias en `package.json`, renombrar archivos HTML/endpoints principales o alterar esquemas SQL ya aprobados.
* 🚫 **Nunca:** Hacer commits/push directos a `main`; subir `.env` o `node_modules/`; crear tallas (`S/M/L`); sumar IVA (16 %); guardar roles o precios definitivos en `localStorage`; romper rutas de `frontend/`.

## 9. Optimización de código y prevención de código obsoleto

* **Prioridad de objetivos:** Optimizar rendimiento, legibilidad, mantenimiento y reducción de código duplicado sin cambiar el diseño visual, las rutas públicas, los textos visibles ni el comportamiento funcional aprobado.
* **Eliminar antes de duplicar:** Antes de crear una función, componente, archivo o consulta, buscar una implementación reutilizable. Extraer lógica compartida solo cuando reduzca duplicación real y mantenga responsabilidad única.
* **Código innecesario:** Eliminar imports, variables, parámetros, estilos, selectores, clases, consultas, rutas y archivos temporales que ya no se utilicen. No conservar versiones antiguas dentro del mismo archivo como comentarios de respaldo.
* **Compatibilidad sin acumulación:** Realizar migraciones pequeñas y reversibles; mantener compatibilidad técnica durante una transición únicamente cuando sea necesaria y documentarla claramente en el alcance del cambio.
* **Código legado controlado:** Marcar temporalmente un reemplazo obsoleto solo si otros módulos siguen utilizándolo. Una vez finalizada la migración, eliminar la implementación antigua y sus referencias en el mismo lote.
* **Frontend:** Usar una sola fuente de verdad para catálogo, carrito, tasa y datos por `Prenda + Color`. Reutilizar CSS mediante clases y variables existentes; no duplicar hojas ni reglas sin necesidad. Conservar HTML semántico, selección táctil móvil y enlaces relativos.
* **Backend:** Mantener controladores, servicios, rutas y middleware con responsabilidades separadas. Evitar lógica duplicada de autenticación, autorización, cálculo financiero, validación territorial y bitácora. Aplicar consultas parametrizadas y reutilizar funciones existentes.
* **Base de datos:** Evitar tablas, columnas, índices, enums o tipos ya reemplazados. Revisar relaciones y llaves foráneas antes de agregar estructuras nuevas. Ejecutar modificaciones SQL dentro de `BEGIN; ... COMMIT;`.
* **Rendimiento:** Optimizar recursos visibles, reducir operaciones repetidas y reutilizar datos; no introducir cachés, listeners globales innecesarios ni paquetes pesados sin medir su necesidad.
* **Accesibilidad y estabilidad:** Optimizar sin degradar etiquetas, contraste, navegación por teclado, estados activos, mensajes españoles ni adaptabilidad a 360–430 px y 1280 px.
* **Verificación obligatoria:** Después de una optimización, ejecutar las pruebas existentes y comprobar manualmente que no cambió el diseño ni el flujo. Confirmar cero referencias rotas, cero rutas `404`, cero advertencias nuevas y cero archivos temporales o obsoletos pendientes.

## 8. Estilo de commits y PRs
* **Formato Conventional Commits (en español):** `<tipo>(<alcance>): <descripción breve en imperativo>`
  * Tipos: `feat` (nueva función), `fix` (corrección), `refactor` (estructura/rutas), `db` (scripts SQL), `docs` (maquetado/MD), `chore` (config/git).
  * Ejemplos: `feat(maquetado): crea vistas moviles para los 4 roles`, `db(seguridad): agrega intentos_login y soporte argon2id`.
* **Pull Requests (PR):** Toda fusión de `Rama-de-kora` hacia `dev`/`main` requiere: `0` rutas rotas en frontend, scripts `.sql` ejecutados sin errores y revisión cruzada del equipo.
