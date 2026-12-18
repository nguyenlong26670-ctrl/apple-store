USE AppleStoreDB;

-- Tồn kho theo từng phiên bản (variant): số máy theo trạng thái và khoảng giá bán
-- của các máy đang AVAILABLE. Không chứa giá nhập nên STAFF xem được.
CREATE OR REPLACE VIEW v_stock_summary AS
SELECT
    p.product_type,
    p.model_name,
    pv.variant_id,
    pv.sku,
    pv.color,
    pv.storage_gb,
    pv.ram_gb,
    pv.chip,
    COALESCE(SUM(d.status = 'AVAILABLE'), 0) AS available_qty,
    COALESCE(SUM(d.status = 'RESERVED'),  0) AS reserved_qty,
    COALESCE(SUM(d.status = 'SOLD'),      0) AS sold_qty,
    COALESCE(SUM(d.status = 'ERROR'),     0) AS error_qty,
    MIN(CASE WHEN d.status = 'AVAILABLE' THEN d.selling_price END) AS min_price,
    MAX(CASE WHEN d.status = 'AVAILABLE' THEN d.selling_price END) AS max_price
FROM Product_Variant pv
JOIN Product p          ON p.product_id = pv.product_id
LEFT JOIN Device d      ON d.variant_id = pv.variant_id
GROUP BY p.product_type, p.model_name, pv.variant_id, pv.sku,
         pv.color, pv.storage_gb, pv.ram_gb, pv.chip;
