-- Datos de catálogo demostrativos alineados con el catálogo 2026 de Bodyloveu
INSERT INTO colores (nombre,codigo_hex) VALUES
('Negro','#000000'),('Vinotinto','#650404'),('Rojo','#B90F0F'),
('Blanco','#FFFFFF'),('Verde militar','#03341C'),('Azul rey','#1700AC'),
('Marrón','#371515'),('Beige','#B5826A')
ON CONFLICT (nombre) DO UPDATE SET codigo_hex=EXCLUDED.codigo_hex;

INSERT INTO prendas
(codigo_sku,nombre,descripcion,precio_unitario_usd,precio_mayor_usd,minimo_mayor_n,activo,estado)
VALUES
('BLV-001','Vestido 001','Maxi sin mangas con nudo frontal',15.00,11.50,6,TRUE,'publicado'),
('BLV-002','Vestido 002','Asimétrico de un hombro con lazo',15.00,11.50,6,TRUE,'publicado'),
('BLV-003','Vestido 003','Maxi escote en V con abertura',15.00,11.50,6,TRUE,'publicado'),
('BLV-004','Vestido 004','Midi manga larga con escote cuadrado',15.00,11.50,6,TRUE,'publicado'),
('BLV-005','Vestido 005','Sirena largo con tirantes finos',15.00,11.50,6,TRUE,'publicado'),
('BLV-006','Vestido 006','Maxi cuello alto con nudo',15.00,11.50,6,TRUE,'publicado'),
('BLV-007','Vestido 007','Sirena con hombros descubiertos',15.00,11.50,6,TRUE,'publicado'),
('BLV-008','Vestido 008','Midi sin mangas con cuello redondo',15.00,11.50,6,TRUE,'publicado')
ON CONFLICT (codigo_sku) DO UPDATE SET
nombre=EXCLUDED.nombre,
descripcion=EXCLUDED.descripcion,
precio_unitario_usd=EXCLUDED.precio_unitario_usd,
precio_mayor_usd=EXCLUDED.precio_mayor_usd,
minimo_mayor_n=EXCLUDED.minimo_mayor_n,
activo=TRUE,
estado='publicado';

INSERT INTO prenda_colores (id_prenda,id_color,stock_disponible)
SELECT p.id_prenda,c.id_color,v.stock
FROM (VALUES
('BLV-001','Negro',8),('BLV-001','Vinotinto',5),('BLV-001','Rojo',0),
('BLV-001','Blanco',6),('BLV-001','Verde militar',3),('BLV-001','Azul rey',4),
('BLV-001','Marrón',0),('BLV-001','Beige',7),
('BLV-002','Negro',12),('BLV-002','Vinotinto',6),('BLV-002','Azul rey',5),
('BLV-003','Negro',10),('BLV-003','Vinotinto',4),('BLV-003','Azul rey',0),
('BLV-004','Negro',6),('BLV-004','Blanco',9),('BLV-004','Beige',5),
('BLV-005','Blanco',8),('BLV-005','Negro',7),('BLV-005','Beige',0),
('BLV-006','Vinotinto',11),('BLV-006','Negro',6),('BLV-006','Verde militar',2),
('BLV-007','Azul rey',9),('BLV-007','Negro',5),('BLV-007','Marrón',0),
('BLV-008','Beige',10),('BLV-008','Blanco',8),('BLV-008','Negro',4)
) AS v(codigo,nombre_color,stock)
JOIN prendas p ON p.codigo_sku=v.codigo
JOIN colores c ON c.nombre=v.nombre_color
ON CONFLICT (id_prenda,id_color) DO UPDATE SET stock_disponible=EXCLUDED.stock_disponible;

INSERT INTO tasas_bcv (tasa,fuente_url,activa)
VALUES (36.500000,'https://www.bcv.org.ve/',TRUE)
ON CONFLICT DO NOTHING;
