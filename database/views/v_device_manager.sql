USE AppleStoreDB;

-- View CHỈ DÀNH CHO MANAGER: v_device_staff + thông tin phiếu nhập gần nhất.
-- Phiếu nhập gần nhất = receipt_id lớn nhất của máy (quy ước trong schema).
-- Không tính lợi nhuận, chỉ hiển thị giá nhập và nguồn nhập.
CREATE OR REPLACE VIEW v_device_manager AS
SELECT
    s.*,
    dc.receipt_id        AS last_receipt_id,
    dc.received_at       AS last_received_at,
    dc.inventory_cost    AS last_inventory_cost,
    dc.purchase_source   AS last_purchase_source,
    dc.receipt_type      AS last_receipt_type
FROM v_device_staff s
JOIN DeviceCost dc
  ON dc.receipt_id = (SELECT MAX(r.receipt_id)
                        FROM DeviceCost r
                       WHERE r.device_id = s.device_id);
