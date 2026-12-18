-- TEST: v_device_staff, v_device_manager, v_stock_summary, device_search_queries.sql
-- Chạy sau schema + views. Dữ liệu test (tiền tố ZZ) được ROLLBACK, không để lại trong DB.
USE AppleStoreDB;
SET NAMES utf8mb4;
ROLLBACK;   -- hủy giao dịch còn treo nếu lần chạy trước dừng giữa chừng

DROP TEMPORARY TABLE IF EXISTS tc_kq;
CREATE TEMPORARY TABLE tc_kq (id VARCHAR(5), ten VARCHAR(100), ket_qua CHAR(4), thuc_te VARCHAR(255), mong_doi VARCHAR(255)) ENGINE=MEMORY;  -- MEMORY: không bị ROLLBACK
DROP PROCEDURE IF EXISTS tc_check;
DROP PROCEDURE IF EXISTS tc_search;
DELIMITER $$
CREATE PROCEDURE tc_check(p_id VARCHAR(5), p_ten VARCHAR(100), p_tt TEXT, p_md TEXT)
BEGIN
    INSERT INTO tc_kq VALUES (p_id, p_ten, IF(p_tt <=> p_md, 'PASS', 'FAIL'), p_tt, p_md);
END$$
-- Bản sao điều kiện WHERE của truy vấn số 1 (sửa truy vấn gốc thì sửa cả ở đây)
CREATE PROCEDURE tc_search(p_id VARCHAR(5), p_ten VARCHAR(100), p_md TEXT)
BEGIN
    CALL tc_check(p_id, p_ten, (
        SELECT GROUP_CONCAT(device_identifier ORDER BY device_identifier)
        FROM v_device_staff
        WHERE device_identifier LIKE 'ZZ-%'
          AND (@imei_part       IS NULL OR device_identifier LIKE CONCAT('%', @imei_part, '%'))
          AND (@model           IS NULL OR model_name LIKE CONCAT('%', @model, '%'))
          AND (@product_type    IS NULL OR product_type = @product_type)
          AND (@color           IS NULL OR color LIKE CONCAT('%', @color, '%'))
          AND (@storage_gb      IS NULL OR storage_gb = @storage_gb)
          AND (@min_ram         IS NULL OR ram_gb >= @min_ram)
          AND (@min_price       IS NULL OR final_price >= @min_price)
          AND (@max_price       IS NULL OR final_price <= @max_price)
          AND (@condition_group IS NULL OR condition_group = @condition_group)
          AND (@min_battery     IS NULL OR battery_pct >= @min_battery)
          AND (@status = 'ALL'  OR status = COALESCE(@status, 'AVAILABLE'))
    ), p_md);
END$$
DELIMITER ;

START TRANSACTION;
SET timestamp = UNIX_TIMESTAMP();   -- đóng băng NOW() để test được biên thời gian

-- ===== DỮ LIỆU TEST =====
INSERT INTO Product (product_type, model_name) VALUES ('ZZTest','ZZ Alpha');     SET @p1 = LAST_INSERT_ID();
INSERT INTO Product (product_type, model_name) VALUES ('ZZTest','ZZ Alpha Pro'); SET @p2 = LAST_INSERT_ID();
INSERT INTO Product (product_type, model_name) VALUES ('ZZTest','ZZ Beta');      SET @p3 = LAST_INSERT_ID();
INSERT INTO Product_Variant (product_id,sku,color,storage_gb,ram_gb) VALUES (@p1,'ZZ-V1','Black',128,6);  SET @v1 = LAST_INSERT_ID();
INSERT INTO Product_Variant (product_id,sku,color,storage_gb,ram_gb) VALUES (@p1,'ZZ-V2','Blue',256,8);   SET @v2 = LAST_INSERT_ID();
INSERT INTO Product_Variant (product_id,sku,color,storage_gb,ram_gb) VALUES (@p2,'ZZ-V3','Black',128,8);  SET @v3 = LAST_INSERT_ID();
INSERT INTO Product_Variant (product_id,sku,color,storage_gb,ram_gb) VALUES (@p3,'ZZ-V4','White',1024,4); SET @v4 = LAST_INSERT_ID();
INSERT INTO Product_Variant (product_id,sku,color,storage_gb,ram_gb) VALUES (@p3,'ZZ-V5','Red',512,4);    SET @v5 = LAST_INSERT_ID(); -- không có máy

INSERT INTO Device (device_identifier,variant_id,condition_description,selling_price,status) VALUES
('ZZ-01',@v1,'New seal, Full box',10000000,'AVAILABLE'),
('ZZ-02',@v1,'Open box',           9000000,'AVAILABLE'),
('ZZ-03',@v1,'Battery 95%, good', 10000000,'SOLD'),
('ZZ-04',@v2,'Battery 80%, good', 12000000,'AVAILABLE'),
('ZZ-05',@v3,'Battery 100%, good',11000000,'AVAILABLE'),
('ZZ-06',@v4,'Scratched',         20000000,'AVAILABLE'),
('ZZ-07',@v1,'New seal',          13000000,'RESERVED'),
('ZZ-08',@v1,'Battery 70%',        8000000,'ERROR'),
('ZZ-09',@v4,'Battery 88%, good', 11500000,'AVAILABLE'),
('ZZ-10',@v4,NULL,                10000000,'ERROR');      -- không có phiếu nhập

-- Phiếu nhập: (máy, số ngày trước, giá nhập, loại). Thứ tự chèn quyết định phiếu mới nhất.
INSERT INTO DeviceCost (device_id,received_at,inventory_cost,purchase_source,receipt_type)
SELECT d.device_id, CURDATE() - INTERVAL t.n DAY, t.cost, 'ZZ NCC', t.typ
FROM (
    SELECT 1 o,'ZZ-01' i,30 n,8000000 cost,'INITIAL_PURCHASE' typ
    UNION ALL SELECT 2,'ZZ-02',100,7200000,'INITIAL_PURCHASE'
    UNION ALL SELECT 3,'ZZ-02',5,6000000,'CUSTOMER_BUYBACK'
    UNION ALL SELECT 4,'ZZ-03',10,8000000,'INITIAL_PURCHASE'
    UNION ALL SELECT 5,'ZZ-04',100,9600000,'INITIAL_PURCHASE'
    UNION ALL SELECT 6,'ZZ-04',40,7000000,'REPAIR_RESTOCK'
    UNION ALL SELECT 7,'ZZ-05',90,8800000,'INITIAL_PURCHASE'
    UNION ALL SELECT 8,'ZZ-05',50,6000000,'CUSTOMER_TRADE_IN'
    UNION ALL SELECT 9,'ZZ-05',10,5000000,'REPAIR_RESTOCK'
    UNION ALL SELECT 10,'ZZ-06',10,16000000,'INITIAL_PURCHASE'
    UNION ALL SELECT 11,'ZZ-07',10,8000000,'INITIAL_PURCHASE'
    UNION ALL SELECT 12,'ZZ-08',10,8000000,'INITIAL_PURCHASE'
    UNION ALL SELECT 13,'ZZ-09',10,9200000,'INITIAL_PURCHASE'
) t JOIN Device d ON d.device_identifier = t.i
ORDER BY t.o;

SELECT device_id INTO @d1 FROM Device WHERE device_identifier='ZZ-01';
SELECT device_id INTO @d2 FROM Device WHERE device_identifier='ZZ-02';
SELECT device_id INTO @d4 FROM Device WHERE device_identifier='ZZ-04';
SELECT device_id INTO @d6 FROM Device WHERE device_identifier='ZZ-06';
SELECT device_id INTO @d9 FROM Device WHERE device_identifier='ZZ-09';
SET @qk = NOW() - INTERVAL 1 DAY, @tl = NOW() + INTERVAL 1 DAY;

INSERT INTO Discount (discount_scope,product_id,variant_id,device_id,discount_type,discount_value,valid_from,valid_to,is_active) VALUES
('PRODUCT',@p1,NULL,NULL,'Percent',10,@qk,@tl,TRUE),
('VARIANT',NULL,@v1,NULL,'Fixed_amount',1500000,@qk,@tl,TRUE),
('DEVICE',NULL,NULL,@d1,'Fixed_amount',2000000,@qk,@tl,TRUE),
('DEVICE',NULL,NULL,@d2,'Percent',50,@qk,@tl,FALSE),                                        -- tắt
('DEVICE',NULL,NULL,@d4,'Fixed_amount',5000000,NOW()-INTERVAL 9 DAY,NOW()-INTERVAL 1 SECOND,TRUE), -- hết hạn
('DEVICE',NULL,NULL,@d4,'Fixed_amount',5000000,NOW()+INTERVAL 1 SECOND,@tl+INTERVAL 1 DAY,TRUE),   -- chưa tới hạn
('DEVICE',NULL,NULL,@d6,'Fixed_amount',99000000,@qk,@tl,TRUE),                              -- vượt giá bán
('DEVICE',NULL,NULL,@d9,'Fixed_amount',500000,@qk,NOW(),TRUE),                              -- đúng biên valid_to
('INVOICE',NULL,NULL,NULL,'Percent',90,@qk,@tl,TRUE);

-- ===== A. GIẢM GIÁ (v_device_staff) =====
CALL tc_check('A01','Nhiều mức giảm: lấy mức cao nhất',        (SELECT final_price FROM v_device_staff WHERE device_identifier='ZZ-01'),'8000000.00');
CALL tc_check('A02','Bỏ qua giảm giá đã tắt',                  (SELECT final_price FROM v_device_staff WHERE device_identifier='ZZ-02'),'7500000.00');
CALL tc_check('A03','Bỏ qua hết hạn/chưa tới hạn, còn 10%',    (SELECT discount_amount FROM v_device_staff WHERE device_identifier='ZZ-04'),'1200000.00');
CALL tc_check('A04','Không có chương trình: giảm 0',           (SELECT discount_amount = 0 FROM v_device_staff WHERE device_identifier='ZZ-05'),'1');
CALL tc_check('A05','Giảm vượt giá: final_price = 0',          (SELECT final_price = 0 FROM v_device_staff WHERE device_identifier='ZZ-06'),'1');
CALL tc_check('A06','Đúng thời điểm valid_to vẫn được giảm',   (SELECT discount_amount FROM v_device_staff WHERE device_identifier='ZZ-09'),'500000.00');
CALL tc_check('A07','Máy SOLD/RESERVED/ERROR không được giảm', (SELECT SUM(discount_amount) = 0 FROM v_device_staff WHERE device_identifier IN ('ZZ-03','ZZ-07','ZZ-08')),'1');

-- ===== B. CÁC CỘT SUY RA (v_device_staff) =====
CALL tc_check('B01','condition_group đủ 4 nhóm', (SELECT GROUP_CONCAT(condition_group ORDER BY device_identifier) FROM v_device_staff WHERE device_identifier IN ('ZZ-01','ZZ-02','ZZ-03','ZZ-06')),'NEW_SEAL,OPEN_BOX,USED,OTHER');
CALL tc_check('B02','Mô tả NULL -> OTHER',       (SELECT condition_group FROM v_device_staff WHERE device_identifier='ZZ-10'),'OTHER');
CALL tc_check('B03','battery_pct 3 chữ số',      (SELECT battery_pct FROM v_device_staff WHERE device_identifier='ZZ-05'),'100');
CALL tc_check('B04','Không ghi pin -> NULL',     (SELECT battery_pct FROM v_device_staff WHERE device_identifier='ZZ-01'),NULL);
CALL tc_check('B05','Máy mới nhập: note NULL',   (SELECT handover_note FROM v_device_staff WHERE device_identifier='ZZ-01'),NULL);
CALL tc_check('B06','Khách bán lại',             (SELECT handover_note FROM v_device_staff WHERE device_identifier='ZZ-02'),'Máy đã qua tay khách');
CALL tc_check('B07','Máy đã sửa',                (SELECT handover_note FROM v_device_staff WHERE device_identifier='ZZ-04'),'Máy đã sửa chữa');
CALL tc_check('B08','Vừa qua tay khách vừa sửa: ưu tiên khách', (SELECT handover_note FROM v_device_staff WHERE device_identifier='ZZ-05'),'Máy đã qua tay khách');
CALL tc_check('B09','receipt_count',             (SELECT receipt_count FROM v_device_staff WHERE device_identifier='ZZ-05'),'3');
CALL tc_check('B10','search_text có 1TB',        (SELECT search_text FROM v_device_staff WHERE device_identifier='ZZ-06'),'ZZTest ZZ Beta White 1024GB 1TB ZZ-V4');
CALL tc_check('B11','View STAFF không lộ giá/nguồn nhập', (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name IN ('v_device_staff','v_stock_summary') AND (column_name LIKE '%cost%' OR column_name LIKE '%source%')),'0');

-- ===== C. TÌM KIẾM (truy vấn 1) =====
-- Phải khai báo kiểu CHAR: nếu gán NULL trơn, procedure coi biến là binary -> LIKE phân biệt hoa thường
SET @imei_part=CAST(NULL AS CHAR),@model=CAST(NULL AS CHAR),@color=CAST(NULL AS CHAR),
    @product_type=CAST(NULL AS CHAR),@condition_group=CAST(NULL AS CHAR),@status=CAST(NULL AS CHAR),
    @storage_gb=NULL,@min_ram=NULL,@min_price=NULL,@max_price=NULL,@min_battery=NULL;
CALL tc_search('C01','Không lọc: chỉ AVAILABLE','ZZ-01,ZZ-02,ZZ-04,ZZ-05,ZZ-06,ZZ-09');
SET @imei_part='z-04';  CALL tc_search('C02','Một đoạn IMEI, không phân biệt hoa thường','ZZ-04'); SET @imei_part=NULL;
SET @model='alpha';     CALL tc_search('C03','Model một phần','ZZ-01,ZZ-02,ZZ-04,ZZ-05');
SET @model='alpha pro'; CALL tc_search('C04','Model cụ thể hơn','ZZ-05'); SET @model=NULL;
SET @product_type='iPhone'; CALL tc_search('C05','Sai loại: không có kết quả',NULL); SET @product_type=NULL;
SET @color='blu';       CALL tc_search('C06','Màu một phần','ZZ-04'); SET @color=NULL;
SET @storage_gb=128;    CALL tc_search('C07','Dung lượng','ZZ-01,ZZ-02,ZZ-05'); SET @storage_gb=NULL;
SET @min_ram=8;         CALL tc_search('C08','RAM tối thiểu (tính cả biên)','ZZ-04,ZZ-05'); SET @min_ram=NULL;
SET @min_price=7500000,@max_price=8000000; CALL tc_search('C09','Khoảng giá SAU GIẢM, tính cả 2 biên','ZZ-01,ZZ-02');
SET @min_price=9000000,@max_price=8000000; CALL tc_search('C10','min > max: rỗng',NULL); SET @min_price=NULL,@max_price=NULL;
SET @condition_group='USED'; CALL tc_search('C11','Nhóm tình trạng','ZZ-04,ZZ-05,ZZ-09'); SET @condition_group=NULL;
SET @min_battery=88;    CALL tc_search('C12','Pin tối thiểu, loại máy không ghi pin','ZZ-05,ZZ-09'); SET @min_battery=NULL;
SET @status='SOLD';     CALL tc_search('C13','Trạng thái SOLD','ZZ-03');
SET @status='ALL';      CALL tc_search('C14','Mọi trạng thái','ZZ-01,ZZ-02,ZZ-03,ZZ-04,ZZ-05,ZZ-06,ZZ-07,ZZ-08,ZZ-09,ZZ-10'); SET @status=NULL;
SET @model='alpha',@color='black',@max_price=8000000; CALL tc_search('C15','Kết hợp nhiều tiêu chí','ZZ-01,ZZ-02'); SET @model=NULL,@color=NULL,@max_price=NULL;

-- ===== D. TỒN KHO (v_stock_summary) =====
CALL tc_check('D01','Đếm available/reserved/sold/error', (SELECT CONCAT_WS('/',available_qty,reserved_qty,sold_qty,error_qty) FROM v_stock_summary WHERE variant_id=@v1),'2/1/1/1');
CALL tc_check('D02','Khoảng giá chỉ tính AVAILABLE',     (SELECT CONCAT(min_price,'-',max_price) FROM v_stock_summary WHERE variant_id=@v1),'9000000.00-10000000.00');
CALL tc_check('D03','Variant không có máy: toàn 0',      (SELECT CONCAT_WS('/',available_qty,reserved_qty,sold_qty,error_qty) FROM v_stock_summary WHERE variant_id=@v5),'0/0/0/0');
CALL tc_check('D04','Variant không có máy: giá NULL',    (SELECT min_price FROM v_stock_summary WHERE variant_id=@v5),NULL);

-- ===== E. MÁY THAY THẾ (truy vấn 4) và MÁY ĐÃ QUA TAY (truy vấn 5) =====
SET @imei='ZZ-03';
CALL tc_check('E01','Đúng mức 1/2/3, sắp theo chênh giá, biên +15%', (
    SELECT GROUP_CONCAT(CONCAT(lv,':',id) ORDER BY lv,gap) FROM (
        SELECT CASE WHEN s.variant_id=t.variant_id THEN 1 WHEN s.product_id=t.product_id THEN 2 ELSE 3 END lv,
               s.device_identifier id, ABS(s.selling_price-t.selling_price) gap
        FROM v_device_staff s JOIN v_device_staff t ON t.device_identifier=@imei
        WHERE s.status='AVAILABLE' AND s.device_id<>t.device_id AND s.product_type=t.product_type
          AND (s.product_id=t.product_id OR s.selling_price BETWEEN t.selling_price*0.85 AND t.selling_price*1.15)
    ) x), '1:ZZ-01,1:ZZ-02,2:ZZ-04,3:ZZ-05,3:ZZ-09');
CALL tc_check('E02','Chỉ máy còn hàng có handover_note', (SELECT GROUP_CONCAT(device_identifier ORDER BY device_identifier) FROM v_device_staff WHERE device_identifier LIKE 'ZZ-%' AND status='AVAILABLE' AND handover_note IS NOT NULL),'ZZ-02,ZZ-04,ZZ-05');

-- ===== F. MANAGER (v_device_manager, truy vấn 6-9) =====
CALL tc_check('F01','Lấy giá nhập của phiếu mới nhất', (SELECT CONCAT(last_inventory_cost,'|',last_receipt_type) FROM v_device_manager WHERE device_identifier='ZZ-02'),'6000000.00|CUSTOMER_BUYBACK');
CALL tc_check('F02','Nhiều phiếu vẫn chỉ 1 dòng/máy',  (SELECT COUNT(*) FROM v_device_manager WHERE device_identifier='ZZ-05'),'1');
CALL tc_check('F03','Máy chưa có phiếu nhập không hiện', (SELECT COUNT(*) FROM v_device_manager WHERE device_identifier='ZZ-10'),'0');
CALL tc_check('F04','Lịch sử nhập: mới nhất trước', (SELECT GROUP_CONCAT(dc.receipt_type ORDER BY dc.receipt_id DESC) FROM Device d JOIN DeviceCost dc ON dc.device_id=d.device_id WHERE d.device_identifier='ZZ-02'),'CUSTOMER_BUYBACK,INITIAL_PURCHASE');
CALL tc_check('F05','Tồn >= 30 ngày tính từ phiếu mới nhất', (SELECT GROUP_CONCAT(device_identifier ORDER BY DATEDIFF(CURDATE(),last_received_at) DESC) FROM v_device_manager WHERE device_identifier LIKE 'ZZ-%' AND status='AVAILABLE' AND DATEDIFF(CURDATE(),last_received_at)>=30),'ZZ-04,ZZ-01');
CALL tc_check('F06','Vốn đang tồn (loại SOLD)', (SELECT CONCAT(COUNT(*),'|',SUM(last_inventory_cost)) FROM v_device_manager WHERE device_identifier LIKE 'ZZ-%' AND status<>'SOLD'),'8|67200000.00');
CALL tc_check('F07','Thống kê theo trạng thái (truy vấn 8)', (SELECT GROUP_CONCAT(CONCAT(status,':',n,':',v) ORDER BY CAST(status AS CHAR)) FROM (SELECT status, COUNT(*) n, SUM(last_inventory_cost) v FROM v_device_manager WHERE device_identifier LIKE 'ZZ-%' GROUP BY status) x), 'AVAILABLE:6:51200000.00,ERROR:1:8000000.00,RESERVED:1:8000000.00,SOLD:1:8000000.00');

ROLLBACK;
SET timestamp = DEFAULT;
DROP PROCEDURE tc_check;
DROP PROCEDURE tc_search;

-- Bảng kết quả (câu cuối để phpMyAdmin hiển thị): FAIL nằm trên đầu
SELECT id, ten, ket_qua, thuc_te, mong_doi,
       SUM(ket_qua='FAIL') OVER () AS so_fail, COUNT(*) OVER () AS tong
FROM tc_kq
ORDER BY ket_qua, id;
