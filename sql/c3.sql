SELECT
    p.id,
    p.name AS empresa,
    p.email
FROM res_partner p
WHERE p.is_company = true
  AND NOT EXISTS (
      SELECT 1
      FROM account_move m
      WHERE m.partner_id = p.id
        AND m.move_type IN ('out_invoice', 'out_refund', 'in_invoice', 'in_refund')
  )
ORDER BY p.name;
