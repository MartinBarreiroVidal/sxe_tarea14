-- 1. Si índice
EXPLAIN ANALYZE
SELECT * FROM prueba_ventas WHERE cliente = 1234 AND fecha >= now() - interval '90 days';

-- 2. Índice compuesto
CREATE INDEX idx_prueba_ventas_cliente_fecha ON prueba_ventas (cliente, fecha);

-- 3. Con índice
EXPLAIN ANALYZE
SELECT * FROM prueba_ventas WHERE cliente = 1234 AND fecha >= now() - interval '90 days';
