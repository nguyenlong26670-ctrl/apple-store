SELECT d.device_identifier, id.warranty_months,

    fn_warranty_end_date(i.paid_at, id.warranty_months) AS warranty_end_date,

    fn_warranty_remaining_days(fn_warranty_end_date(i.paid_at, id.warranty_months)) AS remaining_days

FROM Device d
JOIN InvoiceDetail id ON d.device_id = id.device_id
JOIN Invoice i ON id.invoice_id = i.invoice_id

WHERE d.device_identifier = 'IP15PM00001' AND i.status = 'Paid'

ORDER BY i.paid_at DESC, id.invoice_detail_id DESC
LIMIT 1;