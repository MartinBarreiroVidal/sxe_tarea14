SELECT e.id, e.name, e.email, COUNT(p.id) AS num_contactos
FROM res_partner e
LEFT JOIN res_partner p ON p.parent_id = e.id AND p.is_company = false
WHERE e.is_company = true
GROUP BY e.id, e.name, e.email
ORDER BY num_contactos DESC, e.id
LIMIT 10;

-- 1. Crear la tabla visitas_comerciales
CREATE TABLE visitas_comerciales (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES res_partner(id),
    fecha DATE NOT NULL,
    resumen VARCHAR(200) NOT NULL,
    pedido_conseguido BOOLEAN NOT NULL DEFAULT FALSE
);

-- 2. Insertar tres visitas a empresas de la demo
INSERT INTO visitas_comerciales (cliente_id, fecha, resumen, pedido_conseguido) VALUES
(11, '2026-12-01', 'Presentación de catálogo de equipos informáticos', FALSE),
(10, '2026-12-03', 'Reunión de seguimiento y demostración de software', FALSE),
(15, '2026-12-05', 'Revisión de propuesta anual de mantenimiento', FALSE);

-- Marcar una visita como pedido conseguido con UPDATE
UPDATE visitas_comerciales
SET pedido_conseguido = TRUE
WHERE id = 1;

-- 3. Borrar una de las visitas con DELETE y comprobar tabla
DELETE FROM visitas_comerciales
WHERE id = 3;

SELECT * FROM visitas_comerciales ORDER BY id;
