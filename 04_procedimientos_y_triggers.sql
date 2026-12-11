-- Vista para reportes mensuales
CREATE OR REPLACE VIEW vista_ventas_mensuales AS
SELECT
  TO_CHAR(fecha, 'YYYY-MM') AS mes,
  COUNT(*) AS num_ventas,
  COALESCE(SUM(total), 0) AS total
FROM ventas
GROUP BY mes
ORDER BY mes;


-- 2. Crear función que valida, descuenta stock y actualiza ventas.total
CREATE OR REPLACE FUNCTION public.procesar_detalle_venta()
    RETURNS trigger
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE NOT LEAKPROOF
AS $BODY$
DECLARE
  stock_actual INT;
  precio_ref NUMERIC(10,2);
BEGIN
  IF TG_OP = 'INSERT' THEN
    SELECT stock, precio INTO stock_actual, precio_ref
    FROM public.productos
    WHERE id = NEW.producto_id
    FOR UPDATE;

    IF stock_actual IS NULL THEN
      RAISE EXCEPTION 'El producto % no existe', NEW.producto_id;
    END IF;

    IF stock_actual < NEW.cantidad THEN
      RAISE EXCEPTION 'No hay suficiente stock para el producto % (disponible: %, solicitado: %)',
        NEW.producto_id, stock_actual, NEW.cantidad;
    END IF;

    IF NEW.precio_unitario IS NULL OR NEW.precio_unitario <= 0 THEN
      NEW.precio_unitario := precio_ref;
    END IF;

    UPDATE public.productos
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.producto_id;

    UPDATE public.ventas
    SET total = COALESCE(total, 0) + (NEW.cantidad * NEW.precio_unitario)
    WHERE id = NEW.venta_id;

    RETURN NEW;

  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.productos
    SET stock = stock + OLD.cantidad
    WHERE id = OLD.producto_id;

    UPDATE public.ventas
    SET total = GREATEST(COALESCE(total, 0) - (OLD.cantidad * OLD.precio_unitario), 0)
    WHERE id = OLD.venta_id;

    RETURN OLD;
  END IF;

  RETURN NULL;
END;
$BODY$;

ALTER FUNCTION public.procesar_detalle_venta()
    OWNER TO postgres;

-- 3. Activar el trigger en detalle_venta
CREATE TRIGGER trg_procesar_detalle_venta
BEFORE INSERT OR DELETE ON public.detalle_venta
FOR EACH ROW
EXECUTE FUNCTION public.procesar_detalle_venta();
