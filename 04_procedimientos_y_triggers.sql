-- Vista para reportes mensuales
CREATE OR REPLACE VIEW vista_ventas_mensuales AS
SELECT
  TO_CHAR(fecha, 'YYYY-MM') AS mes,
  COUNT(*) AS num_ventas,
  COALESCE(SUM(total), 0) AS total
FROM ventas
GROUP BY mes
ORDER BY mes;

-- Función y trigger: valida stock disponible antes de insertar en detalle_venta
CREATE OR REPLACE FUNCTION validar_stock() RETURNS TRIGGER AS $$
DECLARE
  stock_actual INT;
BEGIN
  SELECT stock INTO stock_actual
  FROM productos
  WHERE id = NEW.producto_id;

  IF stock_actual IS NULL THEN
    RAISE EXCEPTION 'El producto % no existe', NEW.producto_id;
  END IF;

  IF stock_actual < NEW.cantidad THEN
    RAISE EXCEPTION 'No hay suficiente stock para el producto % (disponible: %, solicitado: %)',
      NEW.producto_id, stock_actual, NEW.cantidad;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_stock
BEFORE INSERT ON detalle_venta
FOR EACH ROW EXECUTE FUNCTION validar_stock();

-- Índices para consultas frecuentes
CREATE INDEX idx_ventas_fecha ON ventas(fecha);
CREATE INDEX idx_productos_nombre ON productos(nombre);

-- Rol de solo lectura para reportes (reemplaza '<PASSWORD_SEGURA>' al ejecutar)
CREATE ROLE usuario_reportes LOGIN PASSWORD '<PASSWORD_SEGURA>';
GRANT CONNECT ON DATABASE inventario_ventas TO usuario_reportes;
GRANT USAGE ON SCHEMA public TO usuario_reportes;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO usuario_reportes;
