DELIMITER $$

DROP PROCEDURE IF EXISTS sp_remove_device_from_invoice $$

CREATE PROCEDURE sp_remove_device_from_invoice(
    IN p_invoice_id INT,
    IN p_device_identifier VARCHAR(50)
)
BEGIN
    DECLARE v_invoice_status VARCHAR(20);
    DECLARE v_device_id INT;
    DECLARE v_subtotal DECIMAL(15,2) DEFAULT 0;
    DECLARE v_invoice_discount DECIMAL(15,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. Khóa và kiểm tra hóa đơn
    SELECT status
    INTO v_invoice_status
    FROM Invoice
    WHERE invoice_id = p_invoice_id
    FOR UPDATE;

    IF v_invoice_status <> 'Unpaid' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only Unpaid invoices can remove devices';
    END IF;

    -- 2. Tìm thiết bị trong hóa đơn
    SELECT d.device_id
    INTO v_device_id
    FROM InvoiceDetail id
    JOIN Device d ON id.device_id = d.device_id
    WHERE id.invoice_id = p_invoice_id
      AND d.device_identifier = p_device_identifier
    FOR UPDATE;

    -- 3. Kiểm tra thiết bị đang được giữ
    IF NOT EXISTS (
        SELECT 1
        FROM Device
        WHERE device_id = v_device_id
          AND status = 'RESERVED'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Device is not RESERVED';
    END IF;

    -- 4. Giải phóng thiết bị
    UPDATE Device
    SET status = 'AVAILABLE'
    WHERE device_id = v_device_id
      AND status = 'RESERVED';

    -- 5. Xóa thiết bị khỏi hóa đơn
    DELETE FROM InvoiceDetail
    WHERE invoice_id = p_invoice_id
      AND device_id = v_device_id;

    -- 6. Tính lại subtotal
    SELECT COALESCE(SUM(final_amount), 0)
    INTO v_subtotal
    FROM InvoiceDetail
    WHERE invoice_id = p_invoice_id;

    -- 7. Tính lại giảm giá hóa đơn
    SELECT COALESCE(
        MAX(
            CASE
                WHEN discount_type = 'Percent'
                    THEN v_subtotal * discount_value / 100
                WHEN discount_type = 'Fixed_amount'
                    THEN discount_value
            END
        ), 0
    )
    INTO v_invoice_discount
    FROM Discount
    WHERE discount_scope = 'INVOICE'
      AND is_active = TRUE
      AND CURRENT_TIMESTAMP BETWEEN valid_from AND valid_to;

    -- Không để số tiền giảm vượt quá subtotal
    SET v_invoice_discount = LEAST(
        v_invoice_discount,
        v_subtotal
    );

    -- 8. Cập nhật tổng tiền hóa đơn
    UPDATE Invoice
    SET subtotal = v_subtotal,
        invoice_discount_amount = v_invoice_discount,
        total_pay = v_subtotal - v_invoice_discount
    WHERE invoice_id = p_invoice_id;

    COMMIT;
END $$

DELIMITER ;