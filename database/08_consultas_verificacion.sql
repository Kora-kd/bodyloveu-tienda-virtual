-- Verificaciones rápidas del Módulo 1
SELECT nombre,nivel,ruta_destino FROM roles ORDER BY nivel;

SELECT e.nombre AS estado,m.nombre AS municipio
FROM venezuela_municipios m JOIN venezuela_estados e ON e.id=m.estado_id
ORDER BY e.nombre,m.nombre;

SELECT u.documento,u.correo,u.intentos_fallidos,u.bloqueado_hasta,r.nombre AS rol
FROM usuarios u JOIN roles r ON r.id=u.rol_id;

SELECT COUNT(*) AS estados_registrados FROM venezuela_estados;
SELECT COUNT(*) AS municipios_registrados FROM venezuela_municipios;
