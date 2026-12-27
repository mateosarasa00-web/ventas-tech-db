-- CREAR BASE DE DATOS SI NO EXISTE
IF DB_ID('Ventas_Tech_DB') IS NULL
BEGIN
    CREATE DATABASE Ventas_Tech_DB;
END;
GO

-- SELECCIONAR BASE DE DATOS
USE Ventas_Tech_DB;
GO

-- VERIFICAR BASE ACTUAL
SELECT DB_NAME() AS BaseActual;


-- === SECCIÓN 1: DROP TABLES ===

DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS categorias;

-- === SECCIÓN 2: CREACION DE TABLAS ===
-- TABLA CATEGORIAS

CREATE TABLE Categorias (
id_categoria INT PRIMARY KEY,
nombre_categoria VARCHAR(50) NOT NULL,
descripcion VARCHAR(200)
);

-- TABLA CLIENTES

CREATE TABLE Clientes (
id_cliente INT PRIMARY KEY,
nombre VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE,
ciudad VARCHAR(50),
fecha_registro DATE NOT NULL
);

-- TABLA PRODUCTOS

CREATE TABLE Productos (
id_producto	INT	PRIMARY KEY,
nombre_producto	VARCHAR(100) NOT NULL,
id_categoria INT FOREIGN KEY REFERENCES categorias(id_categoria),
precio DECIMAL(10,2) NOT NULL,
stock INT DEFAULT 0,
activo BIT DEFAULT 1
);

-- TABLA VENTAS

CREATE TABLE Ventas (
id_venta INT PRIMARY KEY,
id_cliente INT FOREIGN KEY REFERENCES clientes(id_cliente),
id_producto	INT	FOREIGN KEY REFERENCES productos(id_producto),
cantidad INT NOT NULL,
precio_unitario	DECIMAL(10,2) NOT NULL,
fecha_venta	DATE NOT NULL
);

-- VERIFICAR TABLAS CREADAS

SELECT name
FROM sys.tables
ORDER BY name;

-- === SECCIÓN 3: INSERT DATA ===
-- INSERTAR CATEGORIAS

INSERT INTO Categorias(id_categoria, nombre_categoria, descripcion) VALUES
(1, 'Computación', 'Laptops, PCs y monitores'),
(2, 'Accesorios', 'Periféricos y complementos'),
(3, 'Audio', 'Auriculares y parlantes'),
(4, 'Almacenamiento', 'Discos y memorias');

-- INSERTAR CLIENTES

INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
(1, 'María López', 'maria@mail.com', 'Buenos Aires', '2024-01-05'),
(2, 'Carlos Ruiz', 'carlos@mail.com', 'Córdoba', '2024-01-10'),
(3, 'Ana Gómez', 'ana@mail.com', 'Rosario', '2024-02-01'),
(4, 'Pedro Sanz', 'pedro@mail.com', 'Mendoza', '2024-02-15'),
(5, 'Laura Torres', 'laura@mail.com', 'Tucumán', '2024-03-01');

-- INSERTAR PRODUCTOS

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
(1, 'Laptop Pro 15', 1, 1200.00, 15, 1),
(2, 'Mouse Inalámbrico', 2, 28.00, 80, 1),
(3, 'Monitor 4K 27', 1, 450.00, 12, 1),
(4, 'Auriculares BT Pro', 3, 120.00, 35, 1),
(5, 'SSD Externo 1TB', 4, 130.00, 18, 1),
(6, 'Teclado Mecánico', 2, 95.00, 40, 1);

-- INSERTAR VENTAS

INSERT INTO ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta) VALUES
(1, 1, 1, 2, 1200.00, '2024-03-05'),
(2, 2, 2, 5, 28.00, '2024-03-06'),
(3, 3, 3, 1, 450.00, '2024-03-07'),
(4, 1, 4, 2, 120.00, '2024-03-08'),
(5, 4, 5, 3, 130.00, '2024-03-10'),
(6, 2, 6, 4, 95.00, '2024-03-11'),
(7, 5, 1, 1, 1200.00, '2024-03-12'),
(8, 3, 2, 8, 28.00, '2024-03-13'),
(9, 4, 4, 1, 120.00, '2024-03-14'),
(10, 5, 3, 2, 450.00, '2024-03-15');

-- === SECCIÓN 4: VALIDACION ===


SELECT * FROM categorias;  -- Esperado: 4 filas

SELECT * FROM clientes;    -- Esperado: 5 filas

SELECT * FROM productos;   -- Esperado: 6 filas

SELECT * FROM ventas;      -- Esperado: 10 filas

-- A partir de acá, Pre-entrega 4

-- Validacion de datos existentes

USE Ventas_Tech_DB;
GO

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