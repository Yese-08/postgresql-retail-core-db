INSERT INTO proveedores (nombre, contacto) VALUES
('Distribuidora Cali', 'proveedor@cali.com'),
('TecnoMayor', 'ventas@tecno.com');

INSERT INTO productos (nombre, precio, stock, proveedor_id) VALUES
('Laptop HP', 1800000, 10, 1),
('Mouse Logitech', 80000, 50, 2),
('Teclado Mecánico', 150000, 30, 2);

INSERT INTO clientes (nombre, correo, telefono) VALUES
('Yesenia Castro', 'yesecastro08@gmail.com', '3208696694'),
('Juan Pérez', 'juan@gmail.com', '3001234567');


INSERT INTO ventas (cliente_id, fecha, total)
VALUES (1, CURRENT_DATE, 2),(2, CURRENT_DATE, 1)
RETURNING id;

INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario)
VALUES (8, 1, 2, 1800000);

INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario)
VALUES (1, 1, 999, 1800000);
