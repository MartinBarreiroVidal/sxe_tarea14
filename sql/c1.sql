SELECT
    p.name AS contacto,
    p.email,
    e.name AS empresa,
    COALESCE(c.name->>'es_ES', c.name->>'en_US') AS pais
FROM res_partner p
JOIN res_partner e ON p.parent_id = e.id
LEFT JOIN res_country c ON e.country_id = c.id
WHERE p.is_company = false
ORDER BY e.name, p.name;
