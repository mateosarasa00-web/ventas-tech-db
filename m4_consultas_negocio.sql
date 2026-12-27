-- SELECCIONAR BASE DE DATOS
USE Ventas_Tech_DB;
GO

-- VERIFICAR BASE ACTUAL
SELECT DB_NAME() AS BaseActual;

SELECT *
FROM ventas;

-- Consulta 1: Resumen ejecutivo mensual

SELECT 
MONTH(fecha_venta) as mes,
SUM(cantidad * precio_unitario) as facturacion_total,
AVG(cantidad * precio_unitario) as ticket_promedio,
COUNT(id_venta) as cantidad_pedidos
FROM Ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes
;

-- Consulta 2: Ranking de productos

SELECT
TOP 5 id_producto,
SUM(cantidad * precio_unitario) as total_facturado,
SUM(cantidad) as unidades_vendidas
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC
;

-- Consulta 3: Clientes recurrentes

SELECT
id_cliente,
COUNT(id_venta) as cantidad_pedidos,
SUM(cantidad * precio_unitario) as total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC
;

-- Consulta 4: Productos por encima / debajo del promedio

WITH facturacion_por_producto as (
SELECT
id_producto,
SUM(cantidad * precio_unitario) as total_facturado
FROM ventas
GROUP BY id_producto)

SELECT
id_producto,
total_facturado,
CASE
WHEN total_facturado > (
SELECT AVG(total_facturado)
FROM facturacion_por_producto
) THEN 'Por encima del promedio'

WHEN total_facturado < (
SELECT AVG(total_facturado)
FROM facturacion_por_producto
) THEN 'Por debajo del promedio'

END as comparacion_con_prom
FROM facturacion_por_producto
ORDER BY total_facturado DESC;

-- Bloque de cierre: Conclusiones

-- 1. Los clientes 1 y 5 concentran el 40% de las ventas totales y el 73,5% de la facturacion total del mes. Esto hace que
-- la facturacion total dependa de solo 2 de los 5 clientes unicos en el mes. Si por algun motivo alguno de esos dos clientes
-- no vuelven a comprar el mes proximo, la facturacion total puede sufrir una caida considerable.

-- 2. El 76,8% de la facturacion es generada por los productos 1 y 3, mientras que el producto 2 fue el mas vendido, con 13
-- unidades, pero ocupa el quinto lugar en facturacion. Esto demuestra que mayor unidades vendidas no implica mayor facturacion.

-- 3. Solamente 2 de 6 productos superan el promedio, esto implica que la facturacion no solo esta concentrada en una minoria
-- de clientes (como mencionamos antes), sino tambien en una minoria de productos.
