USE AppleStoreDB;
-- TRUY VẤN THÔNG TIN MÁY (chỉ dùng SELECT, dựa trên 3 view trong thư mục views/)
--   v_device_staff   : thông tin máy + giá sau giảm, KHÔNG có giá nhập (STAFF và MANAGER)
--   v_stock_summary  : tồn kho theo phiên bản (STAFF và MANAGER)
--   v_device_manager : v_device_staff + giá nhập, nguồn nhập (CHỈ MANAGER)

-- =====================================================================
-- 1. TÌM MÁY THEO MỘT HOẶC NHIỀU TIÊU CHÍ (biến nào để NULL thì bỏ qua tiêu chí đó)
--    Gồm: một đoạn IMEI/Serial, model (một phần hoặc đủ), loại, màu, dung lượng,
--         RAM tối thiểu, khoảng giá SAU GIẢM, tình trạng, pin tối thiểu, trạng thái.
--    Mặc định chỉ hiện máy AVAILABLE; đặt @status = 'ALL' để xem mọi trạng thái.
-- =====================================================================
SET @imei_part = NULL;        -- vd 'PQSC' hoặc '1445'
SET @model = 'iphone 15';     -- vd 'pro max', 'macbook air'
SET @product_type = NULL;     -- iPhone | iPad | MacBook
SET @color = NULL;            -- vd 'titanium'
SET @storage_gb = NULL;       -- 128, 256, 512, 1024
SET @min_ram = NULL;
SET @min_price = NULL;
SET @max_price = NULL;
SET @condition_group = NULL;  -- NEW_SEAL | OPEN_BOX | USED
SET @min_battery = NULL;
SET @status = NULL;           -- NULL = AVAILABLE | 'ALL' | RESERVED | SOLD | ERROR

SELECT device_identifier, product_type, model_name, color, storage_gb, ram_gb, chip,
       condition_group, battery_pct, handover_note, status,
       selling_price, discount_amount, final_price
FROM v_device_staff
WHERE (@imei_part       IS NULL OR device_identifier LIKE CONCAT('%', @imei_part, '%'))
  AND (@model           IS NULL OR model_name        LIKE CONCAT('%', @model, '%'))
  AND (@product_type    IS NULL OR product_type = @product_type)
  AND (@color           IS NULL OR color LIKE CONCAT('%', @color, '%'))
  AND (@storage_gb      IS NULL OR storage_gb = @storage_gb)
  AND (@min_ram         IS NULL OR ram_gb >= @min_ram)
  AND (@min_price       IS NULL OR final_price >= @min_price)
  AND (@max_price       IS NULL OR final_price <= @max_price)
  AND (@condition_group IS NULL OR condition_group = @condition_group)
  AND (@min_battery     IS NULL OR battery_pct >= @min_battery)
  AND (@status = 'ALL'  OR status = COALESCE(@status, 'AVAILABLE'))
ORDER BY final_price ASC          -- đổi thành DESC, hoặc battery_pct DESC để sắp xếp khác
LIMIT 20;                         -- giới hạn số kết quả: đổi con số này

-- =====================================================================
-- 2. GIẢM GIÁ CÒN HIỆU LỰC VÀ GIÁ SAU GIẢM
--    (cột discount_amount, final_price của v_device_staff; chỉ tính cho máy AVAILABLE,
--     lấy mức giảm cao nhất trong các chương trình PRODUCT / VARIANT / DEVICE còn hạn)
-- =====================================================================
SELECT device_identifier, model_name, color, storage_gb,
       selling_price, discount_amount, final_price
FROM v_device_staff
WHERE status = 'AVAILABLE' AND discount_amount > 0
ORDER BY discount_amount DESC;

-- =====================================================================
-- 3. SỐ LƯỢNG MÁY CÒN HÀNG THEO MODEL, MÀU, DUNG LƯỢNG
-- =====================================================================
SELECT product_type, model_name, color, storage_gb,
       available_qty, reserved_qty, min_price, max_price
FROM v_stock_summary
WHERE available_qty > 0
ORDER BY product_type, model_name, storage_gb;

-- Danh sách máy cụ thể còn hàng của một model: dùng truy vấn số 1 với @model

-- =====================================================================
-- 4. ĐỀ XUẤT MÁY THAY THẾ (nhập IMEI của máy khách hỏi, vd máy đã bán / đang giữ)
--    match_level 1 = cùng phiên bản; 2 = cùng model khác màu/dung lượng;
--    3 = cùng loại, giá chênh trong ±15%. Trong mỗi mức, giá gần nhất xếp trước.
-- =====================================================================
SET @imei = '357133031008541';

SELECT CASE WHEN s.variant_id = t.variant_id THEN 1
            WHEN s.product_id = t.product_id THEN 2
            ELSE 3 END AS match_level,
       s.device_identifier, s.model_name, s.color, s.storage_gb,
       s.condition_group, s.battery_pct, s.handover_note,
       s.selling_price, s.final_price,
       ABS(s.selling_price - t.selling_price) AS price_gap
FROM v_device_staff s
JOIN v_device_staff t ON t.device_identifier = @imei
WHERE s.status = 'AVAILABLE'
  AND s.device_id <> t.device_id
  AND s.product_type = t.product_type
  AND (s.product_id = t.product_id
       OR s.selling_price BETWEEN t.selling_price * 0.85 AND t.selling_price * 1.15)
ORDER BY match_level, price_gap
LIMIT 10;

-- =====================================================================
-- 5. MÁY ĐÃ QUA TAY KHÁCH / ĐÃ SỬA (để nhân viên tư vấn đúng)
--    handover_note: 'Máy đã qua tay khách' (khách bán lại hoặc đổi máy)
--                   hoặc 'Máy đã sửa chữa'; NULL nếu máy nhập mới từ nhà cung cấp
-- =====================================================================
SELECT device_identifier, model_name, color, storage_gb,
       handover_note, receipt_count, condition_description, final_price
FROM v_device_staff
WHERE status = 'AVAILABLE' AND handover_note IS NOT NULL
ORDER BY model_name;

-- =====================================================================
-- CÁC TRUY VẤN DƯỚI ĐÂY CHỈ DÀNH CHO MANAGER
-- (chỉ cấp quyền xem v_device_manager và bảng DeviceCost cho tài khoản MANAGER)
-- =====================================================================

-- 6. GIÁ NHẬP VÀ LỊCH SỬ NHẬP KHO CỦA MỘT MÁY (theo IMEI/Serial)
SET @imei = '352591299967408';

SELECT d.device_identifier, dc.receipt_id, dc.received_at, dc.receipt_type,
       dc.purchase_source, dc.inventory_cost
FROM Device d
JOIN DeviceCost dc ON dc.device_id = d.device_id
WHERE d.device_identifier = @imei
ORDER BY dc.receipt_id DESC;           -- dòng đầu tiên là phiếu nhập gần nhất

-- 7. MÁY TỒN KHO LÂU (số ngày kể từ phiếu nhập gần nhất mà máy vẫn AVAILABLE)
SET @min_days = 30;

SELECT device_identifier, model_name, color, storage_gb, handover_note,
       last_received_at, DATEDIFF(CURDATE(), last_received_at) AS days_in_stock,
       last_receipt_type, last_inventory_cost, selling_price
FROM v_device_manager
WHERE status = 'AVAILABLE'
  AND DATEDIFF(CURDATE(), last_received_at) >= @min_days
ORDER BY days_in_stock DESC
LIMIT 20;

-- 8. THỐNG KÊ TỒN KHO THEO TRẠNG THÁI
SELECT status, COUNT(*) AS device_qty, SUM(last_inventory_cost) AS total_inventory_cost
FROM v_device_manager
GROUP BY status;

-- 9. VỐN ĐANG TỒN (máy chưa bán: AVAILABLE + RESERVED + ERROR)
SELECT COUNT(*) AS in_stock_qty, COALESCE(SUM(last_inventory_cost), 0) AS in_stock_capital
FROM v_device_manager
WHERE status <> 'SOLD';
