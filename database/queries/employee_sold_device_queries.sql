
USE AppleStoreDB;

-- =====================================================
-- TRA CUU THIET BI DA BAN THEO NHAN VIEN
-- =====================================================


-- =====================================================
-- QUERY 1: TRA CUU TOAN BO THIET BI DA BAN
-- =====================================================

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    i.invoice_number,
    i.created_at AS invoice_created_at,
    i.paid_at,
    c.full_name AS customer_name,
    c.phone_number,
    d.device_id,
    p.product_type,
    p.model_name,
    pv.color,
    pv.storage_gb,
    pv.ram_gb,
    d.condition_description,
    id.original_selling_price,
    id.device_discount_amount,
    id.final_amount AS selling_price
FROM StoreEmployee e
JOIN invoice i
    ON e.employee_id = i.employee_id
JOIN InvoiceDetail id
    ON i.invoice_id = id.invoice_id
JOIN Device d
    ON id.device_id = d.device_id
JOIN Product_Variant pv
    ON d.variant_id = pv.variant_id
JOIN Product p
    ON pv.product_id = p.product_id
LEFT JOIN customer c
    ON i.customer_id = c.customer_id
WHERE i.status = 'Paid'
ORDER BY i.paid_at DESC, e.employee_id;


-- =====================================================
-- QUERY 2: TRA CUU THIET BI DA BAN THEO MA NHAN VIEN
-- Thay 1 bang ma nhan vien can tra cuu.
-- =====================================================

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    i.invoice_number,
    i.paid_at,
    d.device_id,
    p.product_type,
    p.model_name,
    pv.color,
    pv.storage_gb,
    id.final_amount AS selling_price
FROM StoreEmployee e
JOIN invoice i
    ON e.employee_id = i.employee_id
JOIN InvoiceDetail id
    ON i.invoice_id = id.invoice_id
JOIN Device d
    ON id.device_id = d.device_id
JOIN Product_Variant pv
    ON d.variant_id = pv.variant_id
JOIN Product p
    ON pv.product_id = p.product_id
WHERE i.status = 'Paid'
  AND e.employee_id = 2
ORDER BY i.paid_at DESC;


-- =====================================================
-- QUERY 3: TRA CUU THIET BI DA BAN THEO MA THIET BI
-- Thay DEVICE_ID bang ma thiet bi can tim.
-- =====================================================

SELECT
    d.device_id,
    p.product_type,
    p.model_name,
    pv.color,
    pv.storage_gb,
    e.employee_id,
    e.full_name AS employee_name,
    i.invoice_number,
    i.paid_at,
    c.full_name AS customer_name,
    id.final_amount AS selling_price
FROM Device d
JOIN InvoiceDetail id
    ON d.device_id = id.device_id
JOIN invoice i
    ON id.invoice_id = i.invoice_id
JOIN StoreEmployee e
    ON i.employee_id = e.employee_id
JOIN Product_Variant pv
    ON d.variant_id = pv.variant_id
JOIN Product p
    ON pv.product_id = p.product_id
LEFT JOIN customer c
    ON i.customer_id = c.customer_id
WHERE i.status = 'Paid'
  AND d.device_id = 'DEVICE_ID';


-- =====================================================
-- QUERY 4: TRA CUU THIET BI DA BAN THEO KHOANG THOI GIAN
-- Thay ngay bat dau va ngay ket thuc.
-- =====================================================

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    i.invoice_number,
    i.paid_at,
    d.device_id,
    p.model_name,
    pv.color,
    id.final_amount AS selling_price
FROM StoreEmployee e
JOIN invoice i
    ON e.employee_id = i.employee_id
JOIN InvoiceDetail id
    ON i.invoice_id = id.invoice_id
JOIN Device d
    ON id.device_id = d.device_id
JOIN Product_Variant pv
    ON d.variant_id = pv.variant_id
JOIN Product p
    ON pv.product_id = p.product_id
WHERE i.status = 'Paid'
  AND i.paid_at >= '2026-01-01'
  AND i.paid_at < '2027-01-01'
ORDER BY i.paid_at DESC;


-- =====================================================
-- QUERY 5: THONG KE KET QUA BAN HANG THEO NHAN VIEN
-- =====================================================

SELECT
    e.employee_id,
    e.full_name AS employee_name,
    COUNT(DISTINCT i.invoice_id) AS total_invoices,
    COUNT(id.device_id) AS total_devices_sold,
    COALESCE(SUM(id.final_amount), 0) AS total_revenue
FROM StoreEmployee e
LEFT JOIN invoice i
    ON e.employee_id = i.employee_id
   AND i.status = 'Paid'
LEFT JOIN InvoiceDetail id
    ON i.invoice_id = id.invoice_id
GROUP BY
    e.employee_id,
    e.full_name
ORDER BY total_revenue DESC;
