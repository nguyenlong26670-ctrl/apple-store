DELIMITER //
-- FUNCTION tính ngày kết thúc bảo hành 
CREATE FUNCTION fn_warranty_end_date(p_paid_at DATETIME, p_warranty_months INT)
RETURNS DATETIME
DETERMINISTIC -- vì ngày kết bảo hành không thay đổi nên kết quả trả về phải giống nhau khi nhận vào cùng 1 tham số đàu vào 
BEGIN
    DECLARE v_end_date DATETIME;

    IF p_paid_at IS NULL OR p_warranty_months IS NULL THEN
        RETURN NULL;
    END IF;

    SET v_end_date = DATE_ADD(
        p_paid_at,
        INTERVAL p_warranty_months MONTH
    );

    RETURN v_end_date;
END //

DELIMITER ;