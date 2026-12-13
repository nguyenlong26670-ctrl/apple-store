USE AppleStoreDB;

DELIMITER $$

CREATE PROCEDURE sp_cancel_invoice(
    IN p_invoice_id INT,
    IN p_cancellation_reason VARCHAR(500)
)
BEGIN
    DECLARE v_invoice_status VARCHAR(20) DEFAULT NULL;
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

    SELECT COUNT(*)
      INTO v_detail_count
      FROM InvoiceDetail
     WHERE invoice_id = p_invoice_id;

    -- Neu hoa don co may, tat ca phai dang RESERVED moi duoc huy.
    SELECT COUNT(*)
      INTO v_reserved_count
      FROM Device d
      JOIN InvoiceDetail id ON id.device_id = d.device_id
     WHERE id.invoice_id = p_invoice_id
       AND d.status = 'RESERVED';

    IF v_reserved_count <> v_detail_count THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Co thiet bi khong con o trang thai RESERVED; khong the huy an toan.';
    END IF;

    -- Chuyen hoa don sang Cancelled; khong dat cac truong tien ve 0.
    UPDATE Invoice
       SET status = 'Cancelled',
           cancelled_at = CURRENT_TIMESTAMP,
           cancellation_reason = p_cancellation_reason
     WHERE invoice_id = p_invoice_id
       AND status = 'Unpaid';

    SET v_rows = ROW_COUNT();
    IF v_rows <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the cap nhat hoa don sang Cancelled.';
    END IF;

    -- Giai phong thiet bi.
    UPDATE Device d
    JOIN InvoiceDetail id ON id.device_id = d.device_id
       SET d.status = 'AVAILABLE'
     WHERE id.invoice_id = p_invoice_id
       AND d.status = 'RESERVED';

    SET v_rows = ROW_COUNT();
    IF v_rows <> v_detail_count THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the giai phong tat ca thiet bi.';
    END IF;

    -- Xoa chi tiet hoa don theo yeu cau nghiep vu.
    DELETE FROM InvoiceDetail
     WHERE invoice_id = p_invoice_id;

    COMMIT;
END$$

DELIMITER ;
