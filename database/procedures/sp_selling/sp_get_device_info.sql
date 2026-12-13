DELIMITER $$

-- Giúp hiển thị thông tin máy khi nhập device_identifier của thiết bị 
CREATE PROCEDURE sp_get_device_info(
    IN p_device_identifier VARCHAR(50)
)
BEGIN
    SELECT d.device_identifier, p.model_name, 
    pv.sku, pv.color, pv.storage_gb, pv.ram_gb, pv.chip, pv.screen_size, 
    d.condition_description, d.selling_price, d.status 
    -- hiển thị thêm trạng thái để nhân viên không chọn nữa nếu máy không AVAILABLE 
    FROM Device d
    JOIN Product_Variant pv using (variant_id)
    JOIN Product p using (product_id)
    WHERE d.device_identifier = p_device_identifier;
END $$

DELIMITER ;