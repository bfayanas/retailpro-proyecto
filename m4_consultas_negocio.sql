-- Motor: SQL Server (SSMS)
-- Pre-entrega 4: Consultas SQL de negocio - RetailPro
-- Base de referencia preparada en el Modulo 3
USE Ventas_Tech_DB;
GO

-- ============================================================
-- CONSULTA 1: Resumen ejecutivo mensual
-- Total facturado = SUM(cantidad * precio_unitario)
-- Ticket promedio = total facturado / cantidad de pedidos
-- ============================================================
SELECT
    YEAR(fecha_venta) AS anio,
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(SUM(cantidad * precio_unitario) / NULLIF(COUNT(*), 0)
         AS DECIMAL(12,2)) AS ticket_promedio
FROM ventas
GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
ORDER BY anio, mes;

-- ============================================================
-- CONSULTA 2: Ranking de productos (Top 5 por facturacion)
-- ============================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- ============================================================
-- CONSULTA 3: Clientes recurrentes (mas de un pedido)
-- ============================================================
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, id_cliente ASC;

-- ============================================================
-- CONSULTA 4: Facturacion por producto vs promedio entre productos
-- El promedio se calcula sobre los totales por cada producto,
-- no directamente sobre todas las filas de ventas.
-- ============================================================
;WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM facturacion_por_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS posicion_respecto_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- ============================================================
-- HALLAZGOS DE NEGOCIO (con los 10 registros del Modulo 3)
-- 1. Marzo de 2024 registra 10 pedidos y facturacion total de 6444.00;
--    el ticket promedio por pedido es 644.40.
-- 2. El producto 1 genero 3600.00 en 3 unidades, es decir,
--    aproximadamente el 55.87% de la facturacion total.
-- 3. Los 5 clientes son recurrentes (2 pedidos cada uno).
--    Solo los productos 1 y 3 superan el promedio de
--    facturacion por producto, que es 1074.00.
-- ============================================================
