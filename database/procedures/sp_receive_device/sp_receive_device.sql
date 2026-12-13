-- Quy trình nhập thiết bị vào kho: Khi cửa hàng nhập thiết bị vào kho device (có thể đến từ nhà phân phối hoặc khách hàng bán lại máy cho cửa hàng)
--  Ta cần xử lý 2 trường hợp:
--    1. IMEI/Serial chưa tồn tại trong Device -> Ta nhập thiết bị vào device đồng thời nhập giá gốc của thiết bị đó 

--    2. IMEI/Serial đã tồn tại trong Device (Khách bán lại máy trong cửa hàng) -> Khách mua máy của cửa hàng sau đó bán lại cho cửa hàng 
-- 																				   Ta cần chuyển trạng thái máy sang AVAILABLE sau đó 

--  Loại phiếu nhập:
--    INITIAL_PURCHASE  : Nhập máy từ nhà cung cấp.
--    CUSTOMER_TRADE_IN : Nhận máy cũ từ khách để đổi máy. (Quy trình đổi máy sẽ thực hiện thành 2 bước: Mua lại máy cũ của khách và tạo hóa đơn bán máy mới cho khách 
--    CUSTOMER_BUYBACK  : Mua lại máy từ khách hàng.
--
--  Lưu ý:
--  CUSTOMER_TRADE_IN và CUSTOMER_BUYBACK không yêu cầu thiết bị phải từng được bán bởi cửa hàng.
--  Mỗi lần nhập kho tạo một bản ghi mới trong DeviceCost.
--  Không ghi đè lịch sử giá nhập cũ.
--  Máy sau khi nhập kho có trạng thái AVAILABLE.

USE AppleStoreDB;

DROP PROCEDURE IF EXISTS sp_receive_device;

DELIMITER $$

CREATE PROCEDURE sp_receive_device (
    IN p_device_identifier     VARCHAR(50),
    IN p_variant_id            INT,
    IN p_condition_description TEXT,
    IN p_inventory_cost        DECIMAL(15,2),
    IN p_selling_price         DECIMAL(15,2),
    IN p_purchase_source       VARCHAR(100),
    IN p_receipt_type          VARCHAR(20)
)
BEGIN

    -- 1. KHAI BÁO BIẾN
    DECLARE v_device_id  INT DEFAULT NULL;
    DECLARE v_status     VARCHAR(20);
    DECLARE v_variant_id INT;
    DECLARE v_receipt_id INT;
    DECLARE v_message    VARCHAR(150);

    -- Cờ xác định có tìm thấy thiết bị hay không.
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    -- 2. XỬ LÝ LỖI
    -- Không tìm thấy thiết bị trong SELECT ... INTO.
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    -- Lỗi trùng khóa UNIQUE.
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Dữ liệu bị trùng, vui lòng kiểm tra lại IMEI/Serial và lịch sử nhập kho.';
    END;

    -- Các lỗi còn lại.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- 3. KIỂM TRA THÔNG TIN ĐẦU VÀO
    IF p_device_identifier IS NULL OR p_device_identifier = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'IMEI/Serial không được để trống.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM Product_Variant
        WHERE variant_id = p_variant_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Phiên bản sản phẩm không tồn tại.';
    END IF;

    IF p_inventory_cost IS NULL OR p_inventory_cost < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Giá nhập phải lớn hơn hoặc bằng 0.';
    END IF;

    IF p_selling_price IS NULL OR p_selling_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Giá bán phải lớn hơn 0.';
    END IF;

    IF p_purchase_source IS NULL OR p_purchase_source = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Nguồn nhập không được để trống.';
    END IF;

    IF p_receipt_type IS NULL OR p_receipt_type = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loại phiếu nhập không được để trống.';
    END IF;

    IF p_receipt_type NOT IN (
        'INITIAL_PURCHASE',
        'CUSTOMER_TRADE_IN',
        'CUSTOMER_BUYBACK'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loại phiếu nhập không hợp lệ.';
    END IF;

    -- 4. BẮT ĐẦU TRANSACTION

    START TRANSACTION;

    -- 5. TÌM THIẾT BỊ THEO IMEI/SERIAL

    SET v_not_found = FALSE;

    SELECT
        device_id,
        status,
        variant_id
    INTO
        v_device_id,
        v_status,
        v_variant_id
    FROM Device
    WHERE device_identifier = p_device_identifier
    FOR UPDATE;

    -- 6. NHÁNH 1: THIẾT BỊ CHƯA TỒN TẠI

    IF v_not_found = TRUE THEN

        -- 6.1 Thêm thiết bị mới.
        INSERT INTO Device (
            device_identifier,
            variant_id,
            condition_description,
            selling_price,
            status
        )
        VALUES (
            p_device_identifier,
            p_variant_id,
            p_condition_description,
            p_selling_price,
            'AVAILABLE'
        );

        SET v_device_id = LAST_INSERT_ID();

        -- 6.2 Ghi nhận lịch sử nhập kho.
        INSERT INTO DeviceCost (
            device_id,
            received_at,
            inventory_cost,
            purchase_source,
            receipt_type
        )
        VALUES (
            v_device_id,
            CURRENT_DATE(),
            p_inventory_cost,
            p_purchase_source,
            p_receipt_type
        );

        SET v_receipt_id = LAST_INSERT_ID();

        -- 6.3 Thông báo theo loại phiếu nhập.
        IF p_receipt_type = 'INITIAL_PURCHASE' THEN

            SET v_message = 'Nhập máy mới từ nhà cung cấp thành công.';

        ELSEIF p_receipt_type = 'CUSTOMER_TRADE_IN' THEN

            SET v_message = 'Nhận máy khách đổi thành công.';

        ELSEIF p_receipt_type = 'CUSTOMER_BUYBACK' THEN

            SET v_message = 'Mua lại máy từ khách hàng thành công.';

        END IF;

    ELSE

        -- ============================================================
        -- 7. NHÁNH 2: THIẾT BỊ ĐÃ TỒN TẠI
        -- ============================================================

        IF v_status = 'SOLD' THEN

            -- 7.1 Chỉ cho phép CUSTOMER_TRADE_IN hoặc CUSTOMER_BUYBACK.
            IF p_receipt_type NOT IN (
                'CUSTOMER_TRADE_IN',
                'CUSTOMER_BUYBACK'
            ) THEN
                SIGNAL SQLSTATE '45000'
                    SET MESSAGE_TEXT =
                    'Máy đã bán, chỉ được nhập lại bằng CUSTOMER_TRADE_IN hoặc CUSTOMER_BUYBACK.';
            END IF;

            -- 7.2 Kiểm tra phiên bản thiết bị.
            IF v_variant_id <> p_variant_id THEN
                SIGNAL SQLSTATE '45000'
                    SET MESSAGE_TEXT =
                    'Phiên bản sản phẩm không khớp với thiết bị đã lưu.';
            END IF;

            -- 7.3 Ghi nhận lịch sử nhập kho mới.
            INSERT INTO DeviceCost (
                device_id,
                received_at,
                inventory_cost,
                purchase_source,
                receipt_type
            )
            VALUES (
                v_device_id,
                CURRENT_DATE(),
                p_inventory_cost,
                p_purchase_source,
                p_receipt_type
            );

            SET v_receipt_id = LAST_INSERT_ID();

            -- 7.4 Cập nhật thông tin thiết bị.
            UPDATE Device
            SET
                condition_description = p_condition_description,
                selling_price = p_selling_price,
                status = 'AVAILABLE'
            WHERE device_id = v_device_id;

            SET v_message = 'Nhập lại thiết bị đã bán thành công.';

        ELSEIF v_status = 'AVAILABLE' THEN

            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT =
                'Thiết bị đang có trong kho (AVAILABLE), không thể nhập lại.';

        ELSEIF v_status = 'RESERVED' THEN

            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT =
                'Thiết bị đang được giữ cho hóa đơn chưa thanh toán (RESERVED).';

        ELSEIF v_status = 'ERROR' THEN

            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT =
                'Thiết bị đang ở trạng thái ERROR, cần xử lý riêng.';

        ELSE

            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT =
                'Trạng thái thiết bị không hợp lệ.';

        END IF;

    END IF;

    -- 8. HOÀN TẤT TRANSACTION

    COMMIT;

    SELECT
        v_device_id AS device_id,
        v_receipt_id AS receipt_id,
        v_message AS message;

END$$

DELIMITER ;




-- test
-- Trường hợp A: Khách mua máy ở cửa hàng khác, mang đến bán lại
CALL sp_receive_device(
    '356789120000001',
    1,
    'Máy đã qua sử dụng, ngoại hình tốt',
    11000000,
    13500000,
    'Khách hàng mua từ cửa hàng khác',
    'CUSTOMER_BUYBACK'
);
-- Trường hợp B: Khách mua máy ở cửa hàng khác, mang đến đổi máy
CALL sp_receive_device(
    '356789120000002',
    1,
    'Máy đã qua sử dụng, trầy nhẹ',
    12000000,
    14000000,
    'Khách hàng mua từ cửa hàng khác',
    'CUSTOMER_TRADE_IN'
);

-- Trường hợp C: Khách bán lại máy từng mua tại cửa hàng của bạn
CALL sp_receive_device(
    '356789120000003',
    1,
    'Máy đã qua sử dụng, trầy nhẹ',
    11000000,
    13500000,
    'Khách hàng bán lại',
    'CUSTOMER_BUYBACK'
);