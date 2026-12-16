-- Motor: SQL Server (SSMS)
-- Pre-entrega 5 - RetailPro: consultas con JOIN y UNION ALL
-- Requiere Ventas_Tech_DB del Modulo 3. No borra ni recrea tablas.
USE Ventas_Tech_DB;
GO

-- ============================================================
-- DATOS COMPLEMENTARIOS PARA PROBAR CLIENTES Y PRODUCTOS SIN VENTAS
-- Se insertan solo cuando no existen; el archivo es repetible.
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = 6)
    INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20');

IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = 7)
    INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '2024-03-22');

IF NOT EXISTS (SELECT 1 FROM productos WHERE id_producto = 7)
    INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
    VALUES (7, 'Webcam HD', 2, 65.00, 25, 1);

-- ============================================================
-- CONSULTA 1: Vista enriquecida de ventas (INNER JOIN)
-- Proposito: reunir ventas, clientes, productos y categorias para BI.
-- La ciudad cumple la funcion de dimension geografica disponible.
-- ============================================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad AS ciudad_cliente,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria_producto,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas originales se pueden analizar por cliente,
-- ciudad y categoria sin perder el detalle ni el importe de cada venta.

-- ============================================================
-- CONSULTA 2: Clientes sin ventas (LEFT JOIN)
-- Proposito: detectar cuentas registradas que aun no compraron para CRM.
-- ============================================================
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.id_cliente;
-- Hallazgo: aparecen 2 clientes sin compras (Julian Ortiz y Sofia Paz).
-- CRM puede incluirlos en una campana de primera compra.

-- ============================================================
-- CONSULTA 3: Productos sin ventas (LEFT JOIN)
-- Proposito: identificar articulos del catalogo sin movimiento.
-- ============================================================
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;
-- Hallazgo: aparece 1 articulo sin ventas: Webcam HD (Accesorios).
-- Producto puede revisar su promocion y visibilidad en el catalogo.

-- ============================================================
-- CONSULTA 4: Consolidado por origen temporal (UNION ALL)
-- Proposito: comparar el primer tramo del mes con el resto del mes.
-- 'canal' es una etiqueta creada para este ejercicio: NO es un
-- canal online/presencial real, que no existe en la tabla ventas.
-- Los conjuntos son excluyentes y abarcan todas las ventas.
-- ============================================================
SELECT
    consolidado.canal,
    SUM(consolidado.total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Dias 1 al 10' AS canal
    FROM ventas
    WHERE DAY(fecha_venta) <= 10

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Dias 11 al fin de mes' AS canal
    FROM ventas
    WHERE DAY(fecha_venta) > 10
) AS consolidado
GROUP BY consolidado.canal
ORDER BY total_canal DESC;
-- Hallazgo: en los datos de marzo de 2024, los dias 1 al 10
-- totalizan 3620.00 y los dias 11 al 31 totalizan 2824.00.
-- El primer tramo concentra mas facturacion (total 6444.00).
