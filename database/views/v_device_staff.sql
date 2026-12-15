USE AppleStoreDB;

-- View tra cứu máy dành cho STAFF và MANAGER: KHÔNG chứa giá nhập / nguồn nhập.
-- Mỗi dòng = 1 máy (IMEI/Serial) kèm thông số phiên bản, tình trạng, pin,
-- giảm giá đang áp dụng và giá sau giảm.
--
-- Quy tắc giảm giá (giống sp_add_device_to_invoice):
--   chỉ tính cho máy AVAILABLE; lấy mức giảm CAO NHẤT trong các chương trình
--   PRODUCT / VARIANT / DEVICE đang is_active và còn hạn.
--   Máy không AVAILABLE: discount_amount = 0, final_price = selling_price.
CREATE OR REPLACE VIEW v_device_staff AS
SELECT
    x.*,
    x.selling_price - x.discount_amount AS final_price
FROM (
    SELECT
        d.device_id,
        d.device_identifier,
        p.product_id,
        p.product_type,
        p.model_name,
        pv.variant_id,
        pv.sku,
        pv.color,
        pv.storage_gb,
        pv.ram_gb,
        pv.chip,
        pv.screen_size,
        d.condition_description,
        CASE
            WHEN d.condition_description LIKE 'New seal%'  THEN 'NEW_SEAL'
            WHEN d.condition_description LIKE 'Open box%'  THEN 'OPEN_BOX'
            WHEN d.condition_description LIKE '%Battery%'  THEN 'USED'
            ELSE 'OTHER'
        END AS condition_group,
        -- % pin: lấy đoạn số đứng trước dấu % trong mô tả (vd 'Battery 95%, ...' -> 95); không có thì NULL
        CAST(REPLACE(NULLIF(REGEXP_SUBSTR(d.condition_description, '[0-9]{1,3}%'), ''), '%', '') AS UNSIGNED) AS battery_pct,
        d.status,
        d.selling_price,
        CASE
            WHEN d.status = 'AVAILABLE' THEN (
                SELECT LEAST(
                           d.selling_price,
                           COALESCE(MAX(
                               CASE
                                   WHEN ds.discount_type = 'Percent'
                                       THEN ROUND(d.selling_price * ds.discount_value / 100, 2)
                                   ELSE ds.discount_value
                               END), 0))
                FROM Discount ds
                WHERE ds.is_active = TRUE
                  AND CURRENT_TIMESTAMP BETWEEN ds.valid_from AND ds.valid_to
                  AND (   (ds.discount_scope = 'PRODUCT' AND ds.product_id = p.product_id)
                       OR (ds.discount_scope = 'VARIANT' AND ds.variant_id = pv.variant_id)
                       OR (ds.discount_scope = 'DEVICE'  AND ds.device_id  = d.device_id))
            )
            ELSE 0
        END AS discount_amount,
        -- Số phiếu nhập và ghi chú nguồn gốc (không lộ giá nhập, nhân viên dùng để tư vấn)
        (SELECT COUNT(*) FROM DeviceCost r WHERE r.device_id = d.device_id) AS receipt_count,
        (SELECT CASE
                    WHEN SUM(r.receipt_type IN ('CUSTOMER_BUYBACK', 'CUSTOMER_TRADE_IN')) > 0
                        THEN 'Máy đã qua tay khách'
                    WHEN SUM(r.receipt_type = 'REPAIR_RESTOCK') > 0
                        THEN 'Máy đã sửa chữa'
                END
           FROM DeviceCost r WHERE r.device_id = d.device_id) AS handover_note,
        -- Chuỗi gộp để tìm kiếm theo từ khóa (loại, model, màu, dung lượng, SKU).
        -- Chip cũng không gộp vì 'A15' làm từ khóa '15' khớp nhầm iPhone 13/14.
        -- KHÔNG gộp IMEI vào đây: từ khóa số ngắn như '15' sẽ khớp nhầm vào IMEI.
        -- IMEI được so khớp riêng trong sp_search_devices.
        CONCAT_WS(' ',
            p.product_type, p.model_name, pv.color,
            CONCAT(pv.storage_gb, 'GB'),
            IF(pv.storage_gb >= 1024, CONCAT(pv.storage_gb DIV 1024, 'TB'), NULL),
            pv.sku
        ) AS search_text
    FROM Device d
    JOIN Product_Variant pv ON pv.variant_id = d.variant_id
    JOIN Product p          ON p.product_id  = pv.product_id
) AS x;
