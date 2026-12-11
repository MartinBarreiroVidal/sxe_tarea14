SELECT
    p.name AS cliente,
    COUNT(m.id) AS num_facturas,
    SUM(m.amount_untaxed) AS total_sin_iva,
    SUM(m.amount_total) AS total_con_iva,
    CURRENT_DATE - MAX(m.invoice_date) AS dias_desde_ultima
FROM account_move m
JOIN res_partner p ON m.partner_id = p.id
WHERE m.move_type = 'out_invoice'
  AND m.state = 'posted'
  AND m.company_id = 1
GROUP BY p.id, p.name
HAVING COUNT(m.id) > 2
ORDER BY total_con_iva DESC;