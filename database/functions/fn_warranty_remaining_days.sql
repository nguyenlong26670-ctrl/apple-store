DELIMITER //
-- function tính số ngày bảo hành còn lại 
CREATE FUNCTION fn_warranty_remaining_days (p_end_date DATETIME)
RETURNS INT
NOT DETERMINISTIC
BEGIN
    DECLARE v_remaining_days INT;

    IF p_end_date IS NULL THEN
        RETURN NULL;
    END IF;

    SET v_remaining_days = DATEDIFF(
        DATE(p_end_date),
        CURDATE()
    );
	-- Nếu hết hạn bảo hành thì trả về 0 
    IF v_remaining_days < 0 THEN
        SET v_remaining_days = 0;
    END IF;

    RETURN v_remaining_days;
END //

DELIMITER ;