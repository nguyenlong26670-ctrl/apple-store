USE AppleStoreDB;

DELIMITER $$

CREATE PROCEDURE sp_pay_invoice(
    IN p_invoice_id INT,
    IN p_customer_name VARCHAR(255),
    IN p_phone_number VARCHAR(30),
    IN p_employee_id INT
)
BEGIN
    DECLARE v_invoice_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_customer_id INT DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_reserved_count INT DEFAULT 0;
    DECLARE v_rows INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Khoa va kiem tra hoa don.
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_invoice_status = NULL;
        SELECT status
          INTO v_invoice_status
          FROM Invoice
         WHERE invoice_id = p_invoice_id
         FOR UPDATE;
    END;

    IF v_invoice_status IS NULL OR v_invoice_status <> 'Unpaid' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Hoa don khong ton tai hoac khong o trang thai Unpaid.';
    END IF;

    -- Phai co it nhat mot chi tiet.
    SELECT COUNT(*)
      INTO v_detail_count
      FROM InvoiceDetail
     WHERE invoice_id = p_invoice_id;

    IF v_detail_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Hoa don chua co thiet bi, khong the thanh toan.';
    END IF;

    -- Tat ca thiet bi phai dang RESERVED.
    SELECT COUNT(*)
      INTO v_reserved_count
      FROM Device d
      JOIN InvoiceDetail id ON id.device_id = d.device_id
     WHERE id.invoice_id = p_invoice_id
       AND d.status = 'RESERVED';

    IF v_reserved_count <> v_detail_count THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Co thiet bi khong con o trang thai RESERVED.';
    END IF;

    -- Tim khach hang theo so dien thoai; neu chua co thi tao moi.
    SELECT MAX(customer_id)
      INTO v_customer_id
      FROM Customer
     WHERE phone_number = p_phone_number;

    IF v_customer_id IS NULL THEN
        INSERT INTO Customer (full_name, phone_number)
        VALUES (p_customer_name, p_phone_number);

        SET v_customer_id = LAST_INSERT_ID();
    END IF;

    -- Cap nhat hoa don.
    UPDATE Invoice
       SET customer_id = v_customer_id,
           employee_id = p_employee_id,
           status = 'Paid',
           paid_at = CURRENT_TIMESTAMP
     WHERE invoice_id = p_invoice_id
       AND status = 'Unpaid';

    SET v_rows = ROW_COUNT();
    IF v_rows <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the cap nhat trang thai hoa don thanh Paid.';
    END IF;

    -- Chuyen tat ca may trong hoa don sang SOLD.
    UPDATE Device d
    JOIN InvoiceDetail id ON id.device_id = d.device_id
       SET d.status = 'SOLD'
     WHERE id.invoice_id = p_invoice_id
       AND d.status = 'RESERVED';

    SET v_rows = ROW_COUNT();
    IF v_rows <> v_detail_count THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the chuyen tat ca thiet bi sang SOLD.';
    END IF;

    COMMIT;
END$$

DELIMITER ;
