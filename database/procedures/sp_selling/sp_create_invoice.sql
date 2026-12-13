-- Tạo hóa đơn 
USE AppleStoreDB;

DELIMITER $$

CREATE PROCEDURE sp_create_invoice(
    IN p_invoice_number VARCHAR(50),
    OUT p_invoice_id INT
)
BEGIN
    INSERT INTO Invoice
        (invoice_number, customer_id, employee_id, status,
         created_at, paid_at, cancelled_at,
         subtotal, invoice_discount_amount, total_pay)
    VALUES
        (p_invoice_number, NULL, NULL, 'Unpaid',
         CURRENT_TIMESTAMP, NULL, NULL,
         0, 0, 0);

    SET p_invoice_id = LAST_INSERT_ID();
END$$

DELIMITER ;
