-- Top 5 productos más vendidos
SELECT p.nombre, SUM(d.cantidad) AS total_vendido
FROM detalle_venta d
JOIN productos p ON p.id = d.producto_id
GROUP BY p.nombre
ORDER BY total_vendido DESC
LIMIT 5;

-- Ventas por mes
SELECT TO_CHAR(fecha, 'YYYY-MM') AS mes, SUM(total) AS total_mes
FROM ventas
GROUP BY mes
ORDER BY mes;

-- Productos con stock bajo
SELECT nombre, stock
FROM productos
WHERE stock < 10
ORDER BY stock ASC;
