-- Stored procedure được tách từ apple_store_selling_procedures(2).sql
-- Chạy file này trong MySQL sau khi bảo đảm database AppleStoreDB đã tồn tại.

USE AppleStoreDB;

DELIMITER $$

CREATE PROCEDURE sp_add_device_to_invoice(
    IN p_invoice_id INT,
    IN p_device_identifier VARCHAR(50)
)
BEGIN
    DECLARE v_invoice_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_device_id INT DEFAULT NULL;
    DECLARE v_variant_id INT DEFAULT NULL;
    DECLARE v_selling_price DECIMAL(15,2) DEFAULT NULL;
    DECLARE v_condition_description TEXT DEFAULT NULL;
    DECLARE v_product_id INT DEFAULT NULL;
    DECLARE v_product_type VARCHAR(25) DEFAULT NULL;
    DECLARE v_warranty_months INT DEFAULT NULL;
    DECLARE v_receipt_id INT DEFAULT NULL;
    DECLARE v_device_discount_amount DECIMAL(15,2) DEFAULT 0;
    DECLARE v_subtotal DECIMAL(15,2) DEFAULT 0;
    DECLARE v_invoice_discount_amount DECIMAL(15,2) DEFAULT 0;
    DECLARE v_total_pay DECIMAL(15,2) DEFAULT 0;
    DECLARE v_rows INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Khoa hoa don truoc, dam bao khong them may vao hoa don da xu ly.
    SELECT status
      INTO v_invoice_status
      FROM Invoice
     WHERE invoice_id = p_invoice_id
     FOR UPDATE;

    IF v_invoice_status IS NULL OR v_invoice_status <> 'Unpaid' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Hoa don khong ton tai hoac khong o trang thai Unpaid.';
    END IF;

    -- Khoa thiet bi va lay thong tin may.
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_device_id = NULL;
        SELECT device_id, variant_id, selling_price, condition_description
          INTO v_device_id, v_variant_id, v_selling_price, v_condition_description
          FROM Device
         WHERE device_identifier = p_device_identifier
         FOR UPDATE;
    END;

    IF v_device_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong tim thay thiet bi.';
    END IF;

    -- Chi duoc them may AVAILABLE.
    IF EXISTS (
        SELECT 1 FROM Device
         WHERE device_id = v_device_id
           AND status <> 'AVAILABLE'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thiet bi khong o trang thai AVAILABLE.';
    END IF;

    -- Khong cho them cung mot may hai lan vao cung mot hoa don.
    IF EXISTS (
        SELECT 1 FROM InvoiceDetail
         WHERE invoice_id = p_invoice_id
           AND device_id = v_device_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thiet bi da ton tai trong hoa don nay.';
    END IF;

    -- Lay product_id va product_type de xac dinh chinh sach bao hanh.
    SELECT pv.product_id, p.product_type
      INTO v_product_id, v_product_type
      FROM Product_Variant AS pv
      JOIN Product AS p ON p.product_id = pv.product_id
     WHERE pv.variant_id = v_variant_id;

    -- Chi ap dung chinh sach bao hanh cho iPhone, iPad va MacBook.
    IF v_product_type NOT IN ('iPhone', 'iPad', 'MacBook') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loai san pham khong duoc cau hinh chinh sach bao hanh.';
    END IF;

    -- New seal va Full box duoc xem la may moi; cac tinh trang con lai ap dung muc bao hanh may khac.
    SET v_warranty_months =
        CASE
            WHEN v_product_type IN ('iPhone', 'iPad')
                 AND v_condition_description IN ('New seal', 'Full box')
                THEN 12
            WHEN v_product_type = 'MacBook'
                 AND v_condition_description IN ('New seal', 'Full box')
                THEN 24
            WHEN v_product_type IN ('iPhone', 'iPad')
                THEN 6
            WHEN v_product_type = 'MacBook'
                THEN 12
        END;

    -- Lay phieu nhap gan nhat.
    SELECT MAX(receipt_id)
      INTO v_receipt_id
      FROM DeviceCost
     WHERE device_id = v_device_id;

    IF v_receipt_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thiet bi chua co lich su nhap kho DeviceCost.';
    END IF;

    -- Tinh muc giam cao nhat trong cac chuong trinh PRODUCT / VARIANT / DEVICE.
    SELECT COALESCE(MAX(
               CASE
                   WHEN discount_type = 'Percent'
                       THEN ROUND(v_selling_price * discount_value / 100, 2)
                   ELSE discount_value
               END
           ), 0)
      INTO v_device_discount_amount
      FROM Discount
     WHERE is_active = TRUE
       AND CURRENT_TIMESTAMP BETWEEN valid_from AND valid_to
       AND (
              (discount_scope = 'PRODUCT' AND product_id = v_product_id)
           OR (discount_scope = 'VARIANT' AND variant_id = v_variant_id)
           OR (discount_scope = 'DEVICE' AND device_id = v_device_id)
       );

    SET v_device_discount_amount =
        LEAST(COALESCE(v_device_discount_amount, 0), v_selling_price);

    -- Them chi tiet hoa don.
    INSERT INTO InvoiceDetail
        (invoice_id, device_id, original_selling_price,
         device_discount_amount, final_amount, receipt_id, condition_at_sale,
         warranty_months)
    VALUES
        (p_invoice_id, v_device_id, v_selling_price,
         v_device_discount_amount, v_selling_price - v_device_discount_amount,
         v_receipt_id, v_condition_description, v_warranty_months);

    -- Chuyen may sang RESERVED va kiem tra so dong cap nhat.
    UPDATE Device
       SET status = 'RESERVED'
     WHERE device_id = v_device_id
       AND status = 'AVAILABLE';

    SET v_rows = ROW_COUNT();
    IF v_rows <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the giu thiet bi; trang thai co the da thay doi.';
    END IF;

    -- Tinh lai tong tien cho toan bo hoa don.
    SELECT COALESCE(SUM(final_amount), 0)
      INTO v_subtotal
      FROM InvoiceDetail
     WHERE invoice_id = p_invoice_id;

    SELECT COALESCE(MAX(
               CASE
                   WHEN discount_type = 'Percent'
                       THEN ROUND(v_subtotal * discount_value / 100, 2)
                   ELSE discount_value
               END
           ), 0)
      INTO v_invoice_discount_amount
      FROM Discount
     WHERE discount_scope = 'INVOICE'
       AND is_active = TRUE
       AND CURRENT_TIMESTAMP BETWEEN valid_from AND valid_to;

    SET v_invoice_discount_amount =
        LEAST(COALESCE(v_invoice_discount_amount, 0), v_subtotal);

    SET v_total_pay = v_subtotal - v_invoice_discount_amount;

    UPDATE Invoice
       SET subtotal = v_subtotal,
           invoice_discount_amount = v_invoice_discount_amount,
           total_pay = v_total_pay
     WHERE invoice_id = p_invoice_id
       AND status = 'Unpaid';

    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Khong the cap nhat tong tien hoa don.';
    END IF;

    COMMIT;
END$$

DELIMITER ;
