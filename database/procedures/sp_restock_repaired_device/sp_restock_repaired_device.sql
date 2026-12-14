-- Bán lại máy lỗi sau khi sửa 
DELIMITER //

CREATE PROCEDURE sp_restock_repaired_device(
    IN p_device_identifier VARCHAR(50),
    IN p_condition_description TEXT,
    IN p_selling_price DECIMAL(15,2),
    IN p_inventory_cost DECIMAL(15,2),
    IN p_purchase_source VARCHAR(100)
)
BEGIN
    DECLARE v_device_id INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;
    DECLARE v_receipt_id INT;

    -- Nếu xảy ra lỗi, hoàn tác toàn bộ transaction
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. Kiểm tra dữ liệu đầu vào
    IF p_device_identifier IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Device identifier cannot be empty';
    END IF;

    IF p_condition_description IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Condition description cannot be empty';
    END IF;

    IF p_selling_price IS NULL OR p_selling_price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Selling price must be greater than 0';
    END IF;

    IF p_inventory_cost IS NULL OR p_inventory_cost < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inventory cost cannot be negative';
    END IF;

    IF p_purchase_source IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Purchase source cannot be empty';
    END IF;

    -- 2. Tìm thiết bị và khóa bản ghi
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_not_found = TRUE;

        SELECT device_id, status
        INTO v_device_id, v_status
        FROM Device
        WHERE device_identifier = p_device_identifier
        FOR UPDATE;
    END;

    -- 3. Kiểm tra thiết bị có tồn tại không
    IF v_not_found = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Device does not exist';
    END IF;

    -- 4. Kiểm tra trạng thái thiết bị
    IF v_status <> 'ERROR' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only ERROR devices can be restocked';
    END IF;

    -- 5. Cập nhật thông tin thiết bị
    UPDATE Device
    SET
        condition_description = p_condition_description,
        selling_price = p_selling_price,
        status = 'AVAILABLE'
    WHERE device_id = v_device_id;

    -- 6. Tạo phiếu nhập kho mới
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
        'REPAIR_RESTOCK'
    );

    SET v_receipt_id = LAST_INSERT_ID();

    -- 7. Hoàn tất transaction
    COMMIT;

    -- 8. Trả về kết quả
    SELECT
        v_receipt_id AS receipt_id,
        v_device_id AS device_id,
        p_device_identifier AS device_identifier,
        'AVAILABLE' AS new_status,
        p_selling_price AS selling_price,
        p_inventory_cost AS inventory_cost,
        'Device restocked successfully' AS message;

END //

DELIMITER ;

-- test 
CALL sp_restock_repaired_device(
    'ABC123',
    'Máy sửa màn hình, hoạt động bình thường',
    13500000, 
    12500000, -- -- giá vốn mới sẽ bằng giá nhập cũ + giá sửa chữa 
    'INTERNAL_REPAIR'
);