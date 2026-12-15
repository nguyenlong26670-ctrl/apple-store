
USE AppleStoreDB;

-- ==========================================
-- QUERY 1: TRA CUU TOAN BO HOA DON
-- ==========================================

SELECT
    i.invoice_id,
    i.invoice_number,
    c.full_name AS customer_name,
    e.full_name AS employee_name,
    i.status,
    i.subtotal,
    i.invoice_discount_amount,
    i.total_pay,
    i.created_at,
    i.paid_at
FROM Invoice AS i
LEFT JOIN Customer AS c
    ON i.customer_id = c.customer_id
LEFT JOIN StoreEmployee AS e
    ON i.employee_id = e.employee_id
ORDER BY i.created_at DESC;


-- ==========================================
-- QUERY 2: XEM CHI TIET SAN PHAM TRONG HOA DON
-- ==========================================

SELECT
    i.invoice_number,
    i.status,
    d.device_id,
    p.model_name,
    pv.sku,
    pv.color,
    idt.original_selling_price,
    idt.device_discount_amount,
    idt.final_amount,
    idt.receipt_id
FROM Invoice AS i
JOIN InvoiceDetail AS idt
    ON i.invoice_id = idt.invoice_id
JOIN Device AS d
    ON idt.device_id = d.device_id
JOIN Product_Variant AS pv
    ON d.variant_id = pv.variant_id
JOIN Product AS p
    ON pv.product_id = p.product_id
ORDER BY i.invoice_id, idt.invoice_detail_id;


-- ==========================================
-- QUERY 3: THONG KE HOA DON THEO TRANG THAI
-- ==========================================

SELECT
    status,
    COUNT(*) AS total_invoices,
    COALESCE(SUM(total_pay), 0) AS total_amount
FROM Invoice
GROUP BY status
ORDER BY status;


-- ==========================================
-- QUERY 4: THONG KE DOANH THU THEO NHAN VIEN
-- ==========================================

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    COUNT(i.invoice_id) AS total_invoices,
    COALESCE(SUM(i.total_pay), 0) AS total_revenue,
    COALESCE(ROUND(AVG(i.total_pay), 2), 0) AS average_invoice_value
FROM StoreEmployee AS e
LEFT JOIN Invoice AS i
    ON e.employee_id = i.employee_id
    AND i.status = 'Paid'
GROUP BY
    e.employee_id,
    e.full_name
ORDER BY total_revenue DESC;


-- ==========================================
-- QUERY 5: DANH SACH THIET BI DANG DUOC DAT TRUOC
-- ==========================================

SELECT
    d.device_id,
    p.model_name,
    pv.sku,
    pv.color,
    d.selling_price,
    i.invoice_number,
    i.created_at
FROM Device AS d
JOIN InvoiceDetail AS idt
    ON d.device_id = idt.device_id
JOIN Invoice AS i
    ON idt.invoice_id = i.invoice_id
JOIN Product_Variant AS pv
    ON d.variant_id = pv.variant_id
JOIN Product AS p
    ON pv.product_id = p.product_id
WHERE d.status = 'RESERVED'
  AND i.status = 'Unpaid'
ORDER BY i.created_at;


-- ==========================================
-- QUERY 6: KIEM TRA HOA DON CHUA THANH TOAN
-- ==========================================

SELECT
    i.invoice_id,
    i.invoice_number,
    c.full_name AS customer_name,
    i.created_at,
    COUNT(idt.device_id) AS total_devices,
    COALESCE(SUM(idt.final_amount), 0) AS amount_due
FROM Invoice AS i
LEFT JOIN Customer AS c
    ON i.customer_id = c.customer_id
LEFT JOIN InvoiceDetail AS idt
    ON i.invoice_id = idt.invoice_id
WHERE i.status = 'Unpaid'
GROUP BY
    i.invoice_id,
    i.invoice_number,
    c.full_name,
    i.created_at
ORDER BY i.created_at;


-- ==========================================
-- QUERY 7: KIEM TRA TONG TIEN HOA DON
-- ==========================================

SELECT
    i.invoice_id,
    i.invoice_number,
    i.subtotal,
    i.invoice_discount_amount,
    i.total_pay,
    COALESCE(SUM(idt.final_amount), 0) AS detail_total,
    i.total_pay - COALESCE(SUM(idt.final_amount), 0)
        AS difference
FROM Invoice AS i
LEFT JOIN InvoiceDetail AS idt
    ON i.invoice_id = idt.invoice_id
GROUP BY
    i.invoice_id,
    i.invoice_number,
    i.subtotal,
    i.invoice_discount_amount,
    i.total_pay
ORDER BY i.invoice_id;
