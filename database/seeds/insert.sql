USE AppleStoreDB;


INSERT INTO Account (username, password, role, is_active) VALUES
    ('manager', 'manager', 'MANAGER', TRUE),
    ('staff', 'staff', 'STAFF', TRUE);

INSERT INTO StoreEmployee (account_id, full_name, pin, is_active) VALUES
    (1, 'Nguyen Ngoc Long', '123456', TRUE),
    (2, 'Nguyen Thuy Linh', '111111', TRUE),
    (2, 'Le Thi Ngoc Han', '222222', TRUE),
    (2, 'Pham Gia Huy', '333333', TRUE),
    (2, 'Vo Thao Vy', '444444', FALSE),
    (2, 'Đang Quoc Bao', '555555', FALSE),
    (2, 'Nguyen Anh Minh', '666666', TRUE);


-- Bổ sung sẵn các model và phiên bản của các máy để không cần update khi cửa hàng nhập thêm các máy mới
INSERT INTO Product (product_type, model_name) VALUES
-- Iphone 
    ('iPhone', 'iPhone 11 Pro Max'),
    ('iPhone', 'iPhone 12'),
    ('iPhone', 'iPhone 12 Pro'),
	('iPhone', 'iPhone 12 Pro Max'),
	('iPhone', 'iPhone 13'),
	('iPhone', 'iPhone 13 Pro Max'),
	('iPhone', 'iPhone 14'),
	('iPhone', 'iPhone 14 Plus'),
	('iPhone', 'iPhone 14 Pro Max'),
	('iPhone', 'iPhone 15'),
	('iPhone', 'iPhone 15 Pro'),
	('iPhone', 'iPhone 15 Pro Max'),
	('iPhone', 'iPhone 16'),
	('iPhone', 'iPhone 16 Pro Max'), 
    ('iPhone', 'iPhone 16e'),
	('iPhone', 'iPhone 17'),
	('iPhone', 'iPhone 17 Pro'),
	('iPhone', 'iPhone 17 Pro Max'),
	('iPhone', 'iPhone 17e'),
	('iPhone', 'iPhone Air'),
	('iPhone', 'iPhone 18 Pro'),
	('iPhone', 'iPhone 18 Pro Max'),
	('iPhone', 'iPhone Duo'),

-- Ipad
    ('iPad', 'iPad Pro M4'),
    ('iPad', 'iPad Pro M5'),
	('iPad', 'iPad Air M2'),
    ('iPad', 'iPad Air M3'),
    ('iPad', 'iPad mini A17 Pro'),
    
-- Macbook 
    ('MacBook', 'MacBook Air M3'),
	('MacBook', 'MacBook Air M4'),
    ('MacBook', 'MacBook Air M5'),
    ('MacBook', 'MacBook Pro M3'),
    ('MacBook', 'MacBook Pro M4'),
    ('MacBook', 'MacBook Pro M5');
    
    

INSERT INTO Product_Variant (product_id, sku, color, storage_gb, ram_gb, chip, screen_size) VALUES
-- iPhone 11 Pro Max (product_id = 1)
(1, 'IP11PM-64-SG-VNA', 'Space Gray', 64, 4, 'A13 Bionic', 6.50),
(1, 'IP11PM-64-SL-VNA', 'Silver', 64, 4, 'A13 Bionic', 6.50),
(1, 'IP11PM-256-GD-VNA', 'Gold', 256, 4, 'A13 Bionic', 6.50),
(1, 'IP11PM-256-MG-VNA', 'Midnight Green', 256, 4, 'A13 Bionic', 6.50),

-- iPhone 12 (product_id = 2)
(2, 'IP12-64-BK-VNA', 'Black', 64, 4, 'A14 Bionic', 6.10),
(2, 'IP12-64-WH-VNA', 'White', 64, 4, 'A14 Bionic', 6.10),
(2, 'IP12-128-BL-VNA', 'Blue', 128, 4, 'A14 Bionic', 6.10),
(2, 'IP12-128-PR-VNA', 'Purple', 128, 4, 'A14 Bionic', 6.10),

-- iPhone 12 Pro (product_id = 3)
(3, 'IP12P-128-PB-VNA', 'Pacific Blue', 128, 6, 'A14 Bionic', 6.10),
(3, 'IP12P-256-GD-VNA', 'Gold', 256, 6, 'A14 Bionic', 6.10),
(3, 'IP12P-256-GR-VNA', 'Graphite', 256, 6, 'A14 Bionic', 6.10),

-- iPhone 12 Pro Max (product_id = 4)
(4, 'IP12PM-128-GD-VNA', 'Gold', 128, 6, 'A14 Bionic', 6.70),
(4, 'IP12PM-256-GD-VNA', 'Gold', 256, 6, 'A14 Bionic', 6.70),
(4, 'IP12PM-256-SL-VNA', 'Silver', 256, 6, 'A14 Bionic', 6.70),
(4, 'IP12PM-512-GR-VNA', 'Graphite', 512, 6, 'A14 Bionic', 6.70),

-- iPhone 13 (product_id = 5)
(5, 'IP13-128-PK-VNA', 'Pink', 128, 4, 'A15 Bionic', 6.10),
(5, 'IP13-256-ML-VNA', 'Midnight', 256, 4, 'A15 Bionic', 6.10),
(5, 'IP13-128-BL-VNA', 'Blue', 128, 4, 'A15 Bionic', 6.10),

-- iPhone 13 Pro Max (product_id = 6)
(6, 'IP13PM-128-SG-VNA', 'Sierra Blue', 128, 6, 'A15 Bionic', 6.70),
(6, 'IP13PM-256-SB-VNA', 'Sierra Blue', 256, 6, 'A15 Bionic', 6.70),
(6, 'IP13PM-512-GD-VNA', 'Gold', 512, 6, 'A15 Bionic', 6.70),
(6, 'IP13PM-1TB-GR-VNA', 'Graphite', 1024, 6, 'A15 Bionic', 6.70),

-- iPhone 14 (product_id = 7)
(7, 'IP14-128-PL-VNA', 'Purple', 128, 6, 'A15 Bionic', 6.10),
(7, 'IP14-256-ST-VNA', 'Starlight', 256, 6, 'A15 Bionic', 6.10),
(7, 'IP14-128-BL-VNA', 'Blue', 128, 6, 'A15 Bionic', 6.10),

-- iPhone 14 Plus (product_id = 8)
(8, 'IP14PL-128-BL-VNA', 'Blue', 128, 6, 'A15 Bionic', 6.70),
(8, 'IP14PL-256-ML-VNA', 'Midnight', 256, 6, 'A15 Bionic', 6.70),
(8, 'IP14PL-128-PL-VNA', 'Purple', 128, 6, 'A15 Bionic', 6.70),

-- iPhone 14 Pro Max (product_id = 9)
(9, 'IP14PM-128-DP-VNA', 'Deep Purple', 128, 6, 'A16 Bionic', 6.70),
(9, 'IP14PM-256-DP-VNA', 'Deep Purple', 256, 6, 'A16 Bionic', 6.70),
(9, 'IP14PM-512-SB-VNA', 'Space Black', 512, 6, 'A16 Bionic', 6.70),
(9, 'IP14PM-1TB-GD-VNA', 'Gold', 1024, 6, 'A16 Bionic', 6.70),

-- iPhone 15 (product_id = 10)
(10, 'IP15-128-PK-VNA', 'Pink', 128, 6, 'A16 Bionic', 6.10),
(10, 'IP15-256-BK-VNA', 'Black', 256, 6, 'A16 Bionic', 6.10),
(10, 'IP15-512-GN-VNA', 'Green', 512, 6, 'A16 Bionic', 6.10),
(10, 'IP15-128-BL-VNA', 'Blue', 128, 6, 'A16 Bionic', 6.10),

-- iPhone 15 Pro (product_id = 11)
(11, 'IP15P-128-NT-VNA', 'Natural Titanium', 128, 8, 'A17 Pro', 6.10),
(11, 'IP15P-256-BT-VNA', 'Blue Titanium', 256, 8, 'A17 Pro', 6.10),
(11, 'IP15P-1TB-BKT-VNA', 'Black Titanium', 1024, 8, 'A17 Pro', 6.10),
(11, 'IP15P-512-NT-VNA', 'Natural Titanium', 512, 8, 'A17 Pro', 6.10),

-- iPhone 15 Pro Max (product_id = 12)
(12, 'IP15PM-256-NT-VNA', 'Natural Titanium', 256, 8, 'A17 Pro', 6.70),
(12, 'IP15PM-512-WT-VNA', 'White Titanium', 512, 8, 'A17 Pro', 6.70),
(12, 'IP15PM-1TB-BT-VNA', 'Blue Titanium', 1024, 8, 'A17 Pro', 6.70),
(12, 'IP15PM-256-BKT-VNA', 'Black Titanium', 256, 8, 'A17 Pro', 6.70),

-- iPhone 16 (product_id = 13)
(13, 'IP16-128-UL-VNA', 'Ultramarine', 128, 8, 'A18', 6.10),
(13, 'IP16-256-TE-VNA', 'Teal', 256, 8, 'A18', 6.10),
(13, 'IP16-512-BK-VNA', 'Black', 512, 8, 'A18', 6.10),
(13, 'IP16-128-PK-VNA', 'Pink', 128, 8, 'A18', 6.10),

-- iPhone 16 Pro Max (product_id = 14)
(14, 'IP16PM-256-NT-VNA', 'Natural Titanium', 256, 8, 'A18 Pro', 6.90),
(14, 'IP16PM-512-DS-VNA', 'Desert Titanium', 512, 8, 'A18 Pro', 6.90),
(14, 'IP16PM-1TB-WT-VNA', 'White Titanium', 1024, 8, 'A18 Pro', 6.90),
(14, 'IP16PM-256-BT-VNA', 'Black Titanium', 256, 8, 'A18 Pro', 6.90),

-- iPhone 16e (product_id = 15)
(15, 'IP16E-128-BK-VNA', 'Black', 128, 8, 'A18', 6.10),
(15, 'IP16E-256-WH-VNA', 'White', 256, 8, 'A18', 6.10),

-- iPhone 17 (product_id = 16)
(16, 'IP17-256-MB-VNA', 'Mist Blue', 256, 8, 'A19', 6.30),
(16, 'IP17-512-SG-VNA', 'Sage', 512, 8, 'A19', 6.30),
(16, 'IP17-256-LV-VNA', 'Lavender', 256, 8, 'A19', 6.30),
(16, 'IP17-256-BK-VNA', 'Black', 256, 8, 'A19', 6.30),

-- iPhone 17 Pro (product_id = 17)
(17, 'IP17P-256-SL-VNA', 'Silver', 256, 12, 'A19 Pro', 6.30),
(17, 'IP17P-512-OR-VNA', 'Cosmic Orange', 512, 12, 'A19 Pro', 6.30),
(17, 'IP17P-1TB-BL-VNA', 'Deep Blue', 1024, 12, 'A19 Pro', 6.30),
(17, 'IP17P-256-OR-VNA', 'Cosmic Orange', 256, 12, 'A19 Pro', 6.30),

-- iPhone 17 Pro Max (product_id = 18)
(18, 'IP17PM-256-OR-VNA', 'Cosmic Orange', 256, 12, 'A19 Pro', 6.90),
(18, 'IP17PM-512-SL-VNA', 'Silver', 512, 12, 'A19 Pro', 6.90),
(18, 'IP17PM-1TB-BL-VNA', 'Deep Blue', 1024, 12, 'A19 Pro', 6.90),
(18, 'IP17PM-256-SL-VNA', 'Silver', 256, 12, 'A19 Pro', 6.90),

-- iPhone 17e (product_id = 19)
(19, 'IP17E-256-BK-VNA', 'Black', 256, 8, 'A19', 6.10),
(19, 'IP17E-512-SP-VNA', 'Soft Pink', 512, 8, 'A19', 6.10),

-- iPhone Air (product_id = 20)
(20, 'IPAIR-256-SB-VNA', 'Sky Blue', 256, 12, 'A19 Pro', 6.50),
(20, 'IPAIR-512-LG-VNA', 'Light Gold', 512, 12, 'A19 Pro', 6.50),
(20, 'IPAIR-1TB-CW-VNA', 'Cloud White', 1024, 12, 'A19 Pro', 6.50),
(20, 'IPAIR-256-BK-VNA', 'Space Black', 256, 12, 'A19 Pro', 6.50),

-- iPhone 18 Pro (product_id = 21)
(21, 'IP18P-256-BG-VNA', 'Burgundy', 256, 12, 'A20 Pro', 6.30),
(21, 'IP18P-512-GL-VNA', 'Glacier', 512, 12, 'A20 Pro', 6.30),
(21, 'IP18P-1TB-SL-VNA', 'Silver', 1024, 12, 'A20 Pro', 6.30),

-- iPhone 18 Pro Max (product_id = 22)
(22, 'IP18PM-256-BK-VNA', 'Black', 256, 12, 'A20 Pro', 6.90),
(22, 'IP18PM-512-BG-VNA', 'Burgundy', 512, 12, 'A20 Pro', 6.90),
(22, 'IP18PM-512-GL-VNA', 'Glacier', 512, 12, 'A20 Pro', 6.90),

-- iPhone Duo (product_id = 23)
(23, 'IPDUO-256-NS-VNA', 'Night Sky', 256, 12, 'A20 Pro', 7.60),
(23, 'IPDUO-512-SW-VNA', 'Star White', 512, 12, 'A20 Pro', 7.60),
(23, 'IPDUO-1TB-NS-VNA', 'Night Sky', 1024, 12, 'A20 Pro', 7.60),
(23, 'IPDUO-2TB-SW-VNA', 'Star White', 2048, 12, 'A20 Pro', 7.60),

-- iPad Pro M4 (product_id = 24)
(24, 'IPPM4-256-SB-VNA', 'Space Black', 256, 8, 'Apple M4', 11.10),
(24, 'IPPM4-512-SL-VNA', 'Silver', 512, 8, 'Apple M4', 13),
(24, 'IPPM4-256-SL-VNA', 'Silver', 256, 8, 'Apple M4', 11.10),

-- iPad Pro M5 (product_id = 25)
(25, 'IPPM5-256-SB-VNA', 'Space Black', 256, 12, 'Apple M5', 11.10),
(25, 'IPPM5-512-SL-VNA', 'Silver', 512, 12, 'Apple M5', 13),
(25, 'IPPM5-256-SL-VNA', 'Silver', 256, 12, 'Apple M5', 11.10),

-- iPad Air M2 (product_id = 26)
(26, 'IPAIRM2-128-BL-VNA', 'Blue', 128, 8, 'Apple M2', 11),
(26, 'IPAIRM2-256-PU-VNA', 'Purple', 256, 8, 'Apple M2', 13),
(26, 'IPAIRM2-128-ST-VNA', 'Starlight', 128, 8, 'Apple M2', 11),

-- iPad Air M3 (product_id = 27)
(27, 'IPAIRM3-128-ST-VNA', 'Starlight', 128, 8, 'Apple M3', 11),
(27, 'IPAIRM3-256-SG-VNA', 'Space Gray', 256, 8, 'Apple M3', 13),
(27, 'IPAIRM3-128-BL-VNA', 'Blue', 128, 8, 'Apple M3', 11),

-- iPad mini A17 Pro (product_id = 28)
(28, 'IPMINI17-128-PU-VNA', 'Purple', 128, 8, 'A17 Pro', 8.30),
(28, 'IPMINI17-256-BL-VNA', 'Blue', 256, 8, 'A17 Pro', 8.30),
(28, 'IPMINI17-512-SG-VNA', 'Space Gray', 512, 8, 'A17 Pro', 8.30),
(28, 'IPMINI17-256-ST-VNA', 'Starlight', 256, 8, 'A17 Pro', 8.30),

-- MacBook Air M3 (product_id = 29)
(29, 'MBAM3-256-MN-VNA', 'Midnight', 256, 8, 'Apple M3', 13.60),
(29, 'MBAM3-512-SL-VNA', 'Silver', 512, 16, 'Apple M3', 15.30),
(29, 'MBAM3-256-SL-VNA', 'Silver', 256, 8, 'Apple M3', 13.60),

-- MacBook Air M4 (product_id = 30)
(30, 'MBAM4-256-SB-VNA', 'Sky Blue', 256, 16, 'Apple M4', 13.60),
(30, 'MBAM4-512-MN-VNA', 'Midnight', 512, 16, 'Apple M4', 15.30),
(30, 'MBAM4-256-SL-VNA', 'Silver', 256, 16, 'Apple M4', 13.60),

-- MacBook Air M5 (product_id = 31)
(31, 'MBAM5-512-SB-VNA', 'Sky Blue', 512, 16, 'Apple M5', 13.60),
(31, 'MBAM5-1TB-SL-VNA', 'Silver', 1024, 24, 'Apple M5', 15.30),

-- MacBook Pro M3 (product_id = 32)
(32, 'MBPM3-512-SG-VNA', 'Space Gray', 512, 8, 'Apple M3', 14.20),
(32, 'MBPM3-1TB-SL-VNA', 'Silver', 1024, 16, 'Apple M3', 14.20),
(32, 'MBPM3-512-SL-VNA', 'Silver', 512, 8, 'Apple M3', 14.20),

-- MacBook Pro M4 (product_id = 33)
(33, 'MBPM4-512-SB-VNA', 'Space Black', 512, 16, 'Apple M4', 14.20),
(33, 'MBPM4-1TB-SL-VNA', 'Silver', 1024, 24, 'Apple M4', 14.20),
(33, 'MBPM4-512-SL-VNA', 'Silver', 512, 16, 'Apple M4', 14.20),

-- MacBook Pro M5 (product_id = 34)
(34, 'MBPM5-512-SB-VNA', 'Space Black', 512, 16, 'Apple M5', 14.20),
(34, 'MBPM5-1TB-SL-VNA', 'Silver', 1024, 24, 'Apple M5', 14.20),
(34, 'MBPM5-1TB-SB-VNA', 'Space Black', 1024, 32, 'Apple M5', 14.20);


-- Các thiết bị trong kho 
INSERT INTO device (device_identifier , variant_id, condition_description, selling_price, status) VALUES
-- 35 iPhone 
-- 3 iPhone 13
-- 16 IP13-128-PK-VNA: 2 máy
('357214466236938', 16, 'Battery 95%, good physical condition, Fully functional', 11990000, 'SOLD'),
('357352752144547', 16, 'New seal, Full box', 13690000, 'SOLD'),
-- 18 IP13-128-BL-VNA: 1 máy
('350544223924773', 18, 'New seal, Full box', 13990000, 'AVAILABLE'),

-- 2 iPhone 14
-- 23 IP14-128-PL-VNA: 1 máy
('355667365184735', 23, 'Open box', 15000000, 'SOLD'),
-- 25 IP14-128-BL-VNA: 1 máy
('353754145303991', 25, 'New seal, Full box', 15990000, 'AVAILABLE'),

-- 2 iPhone 14 Pro Max
-- 29 IP14PM-128-DP-VNA: 1 máy
('357465637269196', 29, 'New seal, Full box', 26990000, 'AVAILABLE'),
-- 30 IP14PM-256-DP-VNA: 1 máy
('352144473430809', 30, 'New seal, Full box', 29990000, 'AVAILABLE'),

-- 3 iPhone 15
-- 33 IP15-128-PK-VNA: 1 máy
('353866983350387', 33, 'New seal, Full box', 21990000, 'AVAILABLE'),
-- 34 IP15-256-BK-VNA: 2 máy
('354391574565441', 34, 'Open box', 24000000, 'AVAILABLE'),
('351096461269857', 34, 'New seal, Full box', 24990000, 'AVAILABLE'),


-- 4 iPhone 15 Pro Max
-- 41 IP15PM-256-NT-VNA: 3 máy
('357133031008541', 41, 'New seal, Full box', 27770000, 'SOLD'), -- Chỉ update giá của máy AVAILBLE nên máy đã sold vẫn lưu giá lúc được bán 
('350029379733053', 41, 'Battery 96%, good physical condition, Fully functional', 25000000, 'SOLD'),
('352591299967408', 41, 'Open box', 27000000, 'AVAILABLE'),
-- 42 IP15PM-512-WT-VNA: 1 máy
('350394873945243', 42, 'New seal, Full box', 32490000, 'AVAILABLE'),

-- 3 iPhone 16
-- 45 IP16-128-UL-VNA: 1 máy
('352286771599221', 45, 'New seal, Full box', 22990000, 'SOLD'),
-- 46 IP16-256-TE-VNA: 1 máy
('351498192076637', 46, 'New seal, Full box', 25490000, 'SOLD'),
-- 48 IP16-128-PK-VNA: 1 máy
('355493137895148', 48, 'New seal, Full box', 22990000, 'AVAILABLE'),

-- 3 iPhone 16 Pro Max
-- 49 IP16PM-256-NT-VNA: 2 máy
('355600982935452', 49, 'Battery 94%, good physical condition, Fully functional', 28990000, 'AVAILABLE'),
('358108902887255', 49, 'New seal, Full box', 30990000, 'AVAILABLE'),
-- 52 IP16PM-256-BT-VNA: 1 máy
('351129607496074', 52, 'New seal, Full box', 30990000, 'AVAILABLE'),


-- 3 iPhone 17 Pro
-- 60 IP17P-512-OR-VNA: 2 máy
('359312625123340', 60, 'New seal, Full box', 37290000, 'SOLD'),
('352571976435747', 60, 'Open box', 36790000, 'AVAILABLE'),
-- 62 IP17P-256-OR-VNA: 1 máy
('358839341329471', 62, 'New seal, Full box', 30990000, 'AVAILABLE'),

-- 5 iPhone 17 Pro Max
-- 63 IP17PM-256-OR-VNA: 3 máy
('350201209856640', 63, 'New seal, Full box', 33490000, 'AVAILABLE'),
('355426446138222', 63, 'Battery 98%, good physical condition, Fully functional', 33000000, 'AVAILABLE'),
('358708031905629', 63, 'New seal, Full box', 32490000, 'SOLD'),
-- 66 IP17PM-256-SL-VNA: 2 máy
('357020208691755', 66, 'Battery 94%, good physical condition, Fully functional', 30490000, 'AVAILABLE'),
('359264505622067', 66, 'New seal, Full box', 33490000, 'AVAILABLE'),

-- 4 iPhone 18 Pro Max
-- 77 IP18PM-512-BG-VNA: 2 máy
('350919542026320', 77, 'Open box', 48490000, 'AVAILABLE'),
('357544835578101', 77, 'New seal, Full box', 48490000, 'SOLD'),
-- 78 IP18PM-512-GL-VNA: 2 máy
('350288871619596', 78, 'New seal, Full box', 48490000, 'AVAILABLE'),
('359252712201445', 78, 'New seal, Full box', 48490000, 'AVAILABLE'),

-- 3 máy iPhone Duo
-- 81 IPDUO-1TB-NS-VNA: 3 máy 
('353452731253213', 81, 'New seal, Full box', 84490000, 'AVAILABLE'),
('350280064677283', 81, 'New seal, Full box', 84490000, 'SOLD'),
('350566033615242', 81, 'New seal, Full box', 84490000, 'AVAILABLE'),

-- 15 Ipad
-- 4 Ipad Pro M4
-- 84 IPPM4-512-SL-VNA: 2 máy 
('63EAZ0ALTZNX', 84, 'New seal, Full box', 39990000, 'AVAILABLE'),
('6SGLRXLM0GVW', 84, 'New seal, Full box', 39990000, 'AVAILABLE'),
-- 85 IPPM4-256-SL-VNA: 2 máy
('Y6MSRXPBAWED', 85, 'Battery 92%, good physical condition, Fully functional', 24990000, 'AVAILABLE'),
('1GB1T618RD7L', 85, 'New seal, Full box', 27990000, 'AVAILABLE'),

-- 4 Ipad Pro M5 
-- 87 IPPM5-512-SL-VNA: 1 máy
('L221HHJERLSE', 87, 'New seal, Full box', 44990000, 'AVAILABLE'),
-- 88 IPPM5-256-SL-VNA: 3 máy
('B72GRLX0TB8D', 88, 'New seal, Full box', 34190000, 'AVAILABLE'),
('FVMMVVA18A34', 88, 'New seal, Full box', 34190000, 'AVAILABLE'),
('8WF9PQSCLMHW', 88, 'Battery 90%, good physical condition, Fully functional', 30000000, 'AVAILABLE'),

-- 3 Ipad Air M2
-- 91 IPAIRM2-128-ST-VNA: 3
('HAEZV70SD80T', 91, 'New seal, Full box', 14990000, 'SOLD'),
('NY6ZX5S2BNJ2', 91, 'New seal, Full box', 14990000, 'AVAILABLE'),
('CJ0XF1FXRVHW', 91, 'Open box', 14000000, 'AVAILABLE'),

-- 2 Ipad Air M3
-- 94 IPAIRM3-128-BL-VNA: 2
('A990PLAFFPQZ', 94, 'Open box', 16490000, 'AVAILABLE'),
('DGLWP08QM4TP', 94, 'New seal, Full box', 17490000, 'AVAILABLE'),

-- 2 máy Ipad Mini A17
-- 98 IPMINI17-256-ST-VNA: 2
('HFK62XPTXG3M', 98, 'New seal, Full box', 18990000, 'AVAILABLE'),
('YJQBN5VQ1SZD', 98, 'New seal, Full box', 18990000, 'AVAILABLE'),

-- 15 Macbook
-- 3 MacBook Air M3
-- 99 MBAM3-256-MN-VNA: 2 máy
('M2CH575A89MW', 99, 'New seal, Full box', 21990000, 'AVAILABLE'),
('SX7FHNJDAMTM', 99, 'New seal, Full box', 21990000, 'AVAILABLE'),
-- 100 MBAM3-512-SL-VNA: 1 máy
('YCNDGMMHE8AJ', 100, 'New seal, Full box', 31990000, 'AVAILABLE'),

-- 5 MacBook Air M4
-- 102 MBAM4-256-SB-VNA: 2 máy
('AAGADG6C3AVV', 102, 'New seal, Full box', 25990000, 'SOLD'),
('X6VXE0YD3VDM', 102, 'New seal, Full box', 25990000, 'AVAILABLE'),
-- 103 MBAM4-512-MN-VNA: 2 máy
('LZETX62MK74E', 103, 'New seal, Full box', 34990000, 'AVAILABLE'),
('J5L7AFGWMZSL', 103, 'Battery 95%, good physical condition, Fully functional', 30990000, 'AVAILABLE'),
-- 104 MBAM4-256-SL-VNA: 1 máy
('KMF30ELC5BDL', 104, 'New seal, Full box', 25990000, 'SOLD'),

-- 1 MacBook Air M5
-- 105 MBAM5-512-SB-VNA: 1 máy
('QJ6JMRBD92N3', 105, 'New seal, Full box', 35990000, 'AVAILABLE'),

-- 1 MacBook Pro M3
-- 107 MBPM3-512-SG-VNA: 1 máy
('6R4G4QWS0T9E', 107, 'New seal, Full box', 31990000, 'SOLD'),

-- 3 MacBook Pro M4
-- 110 MBPM4-512-SB-VNA: 2 máy 
('7775B17WFPNY', 110, 'New seal, Full box', 36890000, 'AVAILABLE'),
('0NVDLFDNG9GA', 110, 'Battery 98%, good physical condition, Fully functional', 34000000, 'AVAILABLE'),
-- 112 MBPM4-512-SL-VNA: 1 máy
('F45MQZ9Q866G', 112, 'New seal, Full box', 36890000, 'AVAILABLE'),

-- 2 MacBook Pro M5
-- 113 MBPM5-512-SB-VNA: 2 máy
('T079CFNBWT8R', 113, 'New seal, Full box', 47990000, 'AVAILABLE'),
('J9F0GYA5MV77', 113, 'New seal, Full box', 47990000, 'AVAILABLE');



INSERT INTO DeviceCost (device_id, received_at, inventory_cost, purchase_source, receipt_type) VALUES
(2,  '2026-02-10', 12000000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 13,690,000
(15, '2026-02-10', 20920000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 22,990,000
(21, '2026-02-10', 33560000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 37,290,000

(43, '2026-02-10', 27500000, 'Supplier', 'INITIAL_PURCHASE'), -- khách mua máy sau đó một thời gian sử dụng thì bán lại cho cửa hàng - AVAILABLE

(30, '2026-02-10', 44130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 48,490,000
(44, '2026-02-10', 13640000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 14,990,000
(58, '2026-02-10', 23130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 25,990,000
(1,  '2026-02-18', 10670000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - SOLD | Pin 95%,  selling 11,990,000
(12, '2026-02-27', 22380000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - SOLD | Pin 96%,  selling 25,000,000
(4,  '2026-03-06', 13500000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - SOLD | Open box, selling 15,000,000
(11, '2026-03-10', 25000000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 27,770,000
(16, '2026-03-10', 22180000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 25,490,000
(26, '2026-03-10', 28470000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 32,490,000

(38, '2026-03-10', 21740000, 'Supplier', 'INITIAL_PURCHASE'), -- khách mua máy mới tại của hàng, sau 1 thời gian sử dụng khác trade in máy khác 

(34, '2026-03-10', 77310000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 84,490,000
(54, '2026-03-10', 23130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 25,990,000
(60, '2026-03-10', 27830000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - SOLD | selling 31,990,000

(57, '2026-03-10', 29580000, 'Supplier', 'INITIAL_PURCHASE'), -- khách mua máy sau đó một thời gian sử dụng thì bán lại cho cửa hàng - AVAILABLE

(9,  '2026-06-04', 21600000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 24,000,000
(46, '2026-06-11', 12600000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 14,000,000
(3,  '2026-06-15', 12310000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 13,990,000
(7,  '2026-06-15', 27290000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 29,990,000
(14, '2026-06-15', 28590000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 32,490,000
(20, '2026-06-15', 27580000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 30,990,000

(25, '2026-06-15', 29470000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 33,490,000

(32, '2026-06-15', 44130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 48,490,000
(36, '2026-06-15', 34790000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 39,990,000
(40, '2026-06-15', 40040000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 44,990,000
(45, '2026-06-15', 13640000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 14,990,000
(50, '2026-06-15', 17090000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 18,990,000
(53, '2026-06-15', 27830000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 31,990,000
(59, '2026-06-15', 31670000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 35,990,000
(64, '2026-06-15', 41270000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 47,990,000
(29, '2026-06-19', 43160000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 48,490,000

(18, '2026-06-27', 25510000, 'Customer', 'CUSTOMER_TRADE_IN'), -- Open box, used - AVAILABLE | Pin 94%,   selling 28,990,000 
-- trade với máy SOLD device_id 21 (selling 37,290,000)

(27, '2026-07-08', 26830000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Pin 94%,    selling 30,490,000

(43, '2026-07-14', 25500000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Pin 90%,    selling 30,000,000
-- cửa hàng mua lại máy khách đã mua của cửa hàng 

(5,  '2026-07-15', 14390000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 15,990,000
(8,  '2026-07-15', 19570000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 21,990,000
(17, '2026-07-15', 20920000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 22,990,000
(23, '2026-07-15', 27580000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 30,990,000
(28, '2026-07-15', 29470000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 33,490,000
(33, '2026-07-15', 77310000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 84,490,000
(37, '2026-07-15', 34790000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 39,990,000
(41, '2026-07-15', 29400000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 34,190,000
(48, '2026-07-15', 15390000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 17,490,000
(51, '2026-07-15', 19570000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 21,990,000
(55, '2026-07-15', 23130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 25,990,000
(61, '2026-07-15', 33200000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 36,890,000
(65, '2026-07-15', 41270000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 47,990,000
(13, '2026-07-22', 24030000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 27,000,000

(57, '2026-07-30', 27580000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Pin 95%,    selling 30,990,000
-- cửa hàng mua lại máy khách đã mua của cửa hàng 

(47, '2026-08-02', 14680000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 16,490,000
(22, '2026-08-09', 33110000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Open box,   selling 36,790,000
-- cửa hàng mua lại máy khách đã mua của cửa hàng  
(25, '2026-08-14', 28470000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Pin 98%  selling 33,000,000

(6,  '2026-08-15', 23480000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 26,990,000
(10, '2026-08-15', 21490000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 24,990,000
(19, '2026-08-15', 27580000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 30,990,000
(24, '2026-08-15', 29470000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 33,490,000
(31, '2026-08-15', 44130000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 48,490,000
(35, '2026-08-15', 77310000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 84,490,000
(39, '2026-08-15', 25190000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 27,990,000
(42, '2026-08-15', 29400000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 34,190,000
(49, '2026-08-15', 17090000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 18,990,000
(52, '2026-08-15', 19570000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 21,990,000
(56, '2026-08-15', 31840000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 34,990,000
(63, '2026-08-15', 33200000, 'Supplier', 'INITIAL_PURCHASE'), -- New seal, Full box - AVAILABLE | selling 36,890,000
(62, '2026-08-17', 30600000, 'Customer', 'CUSTOMER_BUYBACK'), -- Open box, used - AVAILABLE | Pin 98%,    selling 34,000,000

(38, '2026-08-23', 21740000, 'Customer', 'CUSTOMER_TRADE_IN'); -- Open box, used - AVAILABLE | Pin 92%,   selling 24,990,000 
-- trade với máy SOLD device_id 58 (selling 25,990,000)


-- Các trường hợp có thể xảy ra, khách return máy đã mua, khách mua máy của cửa hàng sau đó bán lại, khách mua mới đổi cũ

-- có 2 máy là khách mua của cửa hàng sau đó bán lại cho cửa hàng (CUSTOMER_BUYBACK) -> nhập lại máy đã bán về available
-- có 2 trường hợp khách trade - in máy cũ lấy máy mới -> nhập lại máy cũ và kho sau đó bán máy mới 
-- (trong đó 1 trường hợp mua máy của cửa hàng sau đó bán lại máy cũ và mua máy mới tại của hảng)
-- 1 trường hợp khách trả lại máy 

-- các trường hợp buy_back còn lại là khách mua máy mua chỗ khác sau đó bán lại cho cửa hàng 
-- chú ý các trường hợp này để tạo hóa đơn 
  
  
  

INSERT INTO Customer (full_name, phone_number, created_at) VALUES
-- [1] Nguyễn Văn An -- mua 1 máy
--   + 2026-02-12: device_id 2  (New seal, Full box, selling 13,690,000) -- nhập kho 2026-02-10
('Nguyễn Văn An', '0903482716', '2026-02-12'),

-- [2] Trần Thị Bích Ngọc -- mua 2 máy (cùng 1 lần mua)
--   + 2026-02-15: device_id 15 (New seal, Full box, selling 22,990,000) -- nhập kho 2026-02-10
--   + 2026-02-15: device_id 44 (New seal, Full box, selling 14,990,000) -- nhập kho 2026-02-10
('Trần Thị Bích Ngọc', '0912835947', '2026-02-15'),

-- [3] Lê Hoàng Minh -- mua 1 máy
--   + 2026-02-25: device_id 1  (Open box, used, Pin 95%, selling 11,990,000) -- nhập kho 2026-02-18 (CUSTOMER_BUYBACK)
('Lê Hoàng Minh', '0978164203', '2026-02-25'),

-- [4] Phạm Quốc Huy -- mua 1 máy
--   + 2026-03-02: device_id 30 (New seal, Full box, selling 48,490,000) -- nhập kho 2026-02-10
('Phạm Quốc Huy', '0936758921', '2026-03-02'),

-- [5] Đặng Thị Mai Anh -- mua 1 máy
--   + 2026-03-08: device_id 12 (Open box, used, Pin 96%, selling 25,000,000) -- nhập kho 2026-02-27 (CUSTOMER_BUYBACK)
('Đặng Thị Mai Anh', '0987341562', '2026-03-08'),

-- [6] Bùi Đức Thắng -- mua 1 máy
--   + 2026-03-15: device_id 4  (Open box, used, selling 15,000,000) -- nhập kho 2026-03-06 (CUSTOMER_BUYBACK)
('Bùi Đức Thắng', '0962470835', '2026-03-15'),

-- [7] Hoàng Gia Bảo -- mua 2 máy (cùng 1 lần mua)
--   + 2026-03-18: device_id 11 (New seal, Full box, selling 27,770,000) -- nhập kho 2026-03-10
--   + 2026-03-18: device_id 16 (New seal, Full box, selling 25,490,000) -- nhập kho 2026-03-10
('Hoàng Gia Bảo', '0905623198', '2026-03-18'),

-- [8] Ngô Thanh Tùng -- mua 2 máy (2 lần mua khác ngày, khách quay lại mua thêm)
--   + 2026-03-22: device_id 26 (New seal, Full box, selling 32,490,000) -- nhập kho 2026-03-10
--   + 2026-04-10: device_id 60 (New seal, Full box, selling 31,990,000) -- nhập kho 2026-03-10
('Ngô Thanh Tùng', '0938916742', '2026-03-22'),

-- [9] Phan Anh Dũng -- mua 2 máy, CÓ TRADE-IN
--   + 2026-03-25: device_id 38 (New seal, Full box, selling 27,990,000) -- nhập kho 2026-03-10
--       > 2026-08-23: TRADE-IN: dùng máy 38 một thời gian rồi đem đổi lấy máy mới
--                     (máy 38 nhập lại kho: CUSTOMER_TRADE_IN, giá nhập 21,740,000, Pin 92%, trạng thái AVAILABLE)
--   + 2026-08-23: device_id 58 (New seal, Full box, selling 25,990,000) -- nhập kho 2026-02-10
--                 (mua mới bằng cách trade-in máy 38)
('Phan Anh Dũng', '0977285014', '2026-03-25'),

-- [10] Đỗ Thị Lan Phương -- mua 1 máy
--   + 2026-03-28: device_id 34 (New seal, Full box, selling 84,490,000) -- nhập kho 2026-03-10
('Đỗ Thị Lan Phương', '0914509386', '2026-03-28'),

-- [11] Vũ Minh Khôi -- mua 1 máy
--   + 2026-04-05: device_id 54 (New seal, Full box, selling 25,990,000) -- nhập kho 2026-03-10
('Vũ Minh Khôi', '0988732451', '2026-04-05'),

-- [12] Dương Tuấn Kiệt -- mua 1 máy, SAU ĐÓ BÁN LẠI CHO CỬA HÀNG
--   + 2026-04-20: device_id 43 (New seal, Full box, selling 34,190,000) -- nhập kho 2026-02-10
--       > 2026-07-14: BÁN LẠI cho cửa hàng sau một thời gian sử dụng
--                     (máy 43 nhập lại kho: CUSTOMER_BUYBACK, giá nhập 25,500,000, Pin 90%, trạng thái AVAILABLE)
('Dương Tuấn Kiệt', '0352846179', '2026-04-20'),

-- [13] Lý Ngọc Diệp -- mua 1 máy, SAU ĐÓ BÁN LẠI CHO CỬA HÀNG
--   + 2026-05-12: device_id 57 (New seal, Full box, selling 34,990,000) -- nhập kho 2026-03-10
--       > 2026-07-30: BÁN LẠI cho cửa hàng sau một thời gian sử dụng
--                     (máy 57 nhập lại kho: CUSTOMER_BUYBACK, giá nhập 27,580,000, Pin 95%, trạng thái AVAILABLE)
('Lý Ngọc Diệp', '0763195428', '2026-05-12'),

-- [14] Trịnh Thu Trang -- mua 1 máy, CÓ TRADE-IN máy cũ
--   + 2026-06-27: device_id 21 (New seal, Full box, selling 37,290,000) -- nhập kho 2026-02-10
--       > 2026-06-27: TRADE-IN: khách đem máy cũ device_id 18 (mua ở nơi khác, Pin 94%) đổi lấy máy 21
--                     (máy 18 nhập kho: CUSTOMER_TRADE_IN, giá nhập 25,510,000, trạng thái AVAILABLE)
('Trịnh Thu Trang', '0868427350', '2026-06-27'),

-- [15] Mai Xuân Quý -- mua 1 máy, SAU ĐÓ TRẢ LẠI (RETURN)
--   + 2026-07-13: device_id 25 (New seal, Full box, selling 33,490,000) -- nhập kho 2026-06-15
--       > 2026-07-14: RETURN: khách trả lại máy sau 1 ngày 
--                     (máy 25 nhập lại kho: CUSTOMER_RETURN, giá nhập 29,470,000, trạng thái AVAILABLE)
('Mai Xuân Quý', '0397618254', '2026-07-13');

-- TỔNG KẾT
--   15 khách hàng, 19 lượt mua máy
--   Khách mua nhiều máy: Trần Thị Bích Ngọc (2), Hoàng Gia Bảo (2), Ngô Thanh Tùng (2), Phan Anh Dũng (2)
--   Trade-in : 2 trường hợp -> Phan Anh Dũng (máy 38 đổi lấy máy 58), Trịnh Thu Trang (máy 18 đổi lấy máy 21)
--   Return   : 1 trường hợp -> Mai Xuân Quý (máy 25)
--   Bán lại cho cửa hàng (đã mua của cửa hàng trước đó): 2 trường hợp -> Dương Tuấn Kiệt (máy 43), Lý Ngọc Diệp (máy 57)



-- Chương trình giảm giá 1 triệu cho phiên bản variant_id 63, áp dụng 1 tuần (16/03 - 22/03/2026)
INSERT INTO Discount (discount_scope, product_id, variant_id, device_id, discount_type, discount_value, valid_from, valid_to, is_active)
VALUES ('VARIANT', NULL, 63, NULL, 'Fixed_amount', 1000000, '2026-03-16 00:00:00', '2026-03-22 23:59:59', FALSE);


INSERT INTO Invoice
    (invoice_number, customer_id, employee_id, status, created_at, paid_at,
     subtotal, invoice_discount_amount, total_pay) VALUES

-- [1] Nguyễn Văn An (customer 1) -- 1 máy: device 2
('INV-20260212-01', 1, 2, 'Paid', '2026-02-12 10:15:00', '2026-02-12 10:32:00', 13690000, 0, 13690000),

-- [2] Trần Thị Bích Ngọc (customer 2) -- 2 máy: device 15, 44
('INV-20260215-01', 2, 3, 'Paid', '2026-02-15 14:20:00', '2026-02-15 14:41:00', 37980000, 0, 37980000),

-- [3] Lê Hoàng Minh (customer 3) -- 1 máy: device 1 (máy cũ thu từ khách)
('INV-20260225-01', 3, 4, 'Paid', '2026-02-25 09:45:00', '2026-02-25 09:58:00', 11990000, 0, 11990000),

-- [4] Phạm Quốc Huy (customer 4) -- 1 máy: device 30
('INV-20260302-01', 4, 7, 'Paid', '2026-03-02 16:05:00', '2026-03-02 16:30:00', 48490000, 0, 48490000),

-- [5] Đặng Thị Mai Anh (customer 5) -- 1 máy: device 12 (máy cũ thu từ khách)
('INV-20260308-01', 5, 2, 'Paid', '2026-03-08 11:10:00', '2026-03-08 11:25:00', 25000000, 0, 25000000),

-- [6] Bùi Đức Thắng (customer 6) -- 1 máy: device 4 (open box, thu từ khách)
('INV-20260315-01', 6, 3, 'Paid', '2026-03-15 15:40:00', '2026-03-15 15:52:00', 15000000, 0, 15000000),

-- [7] Hoàng Gia Bảo (customer 7) -- 2 máy: device 11, 16
('INV-20260318-01', 7, 4, 'Paid', '2026-03-18 10:30:00', '2026-03-18 10:55:00', 53260000, 0, 53260000),

-- [8] Ngô Thanh Tùng (customer 8) -- 1 máy: device 26, CÓ GIẢM GIÁ (Discount id 1: variant 63, giảm 1,000,000, 16/03 - 22/03/2026)
('INV-20260322-01', 8, 7, 'Paid', '2026-03-22 13:25:00', '2026-03-22 13:48:00', 32490000, 0, 32490000),

-- [9] Phan Anh Dũng (customer 9) -- 1 máy: device 38 (lần mua đầu; ngày 23/08 sẽ đem máy này trade-in, xem hóa đơn [17])
('INV-20260325-01', 9, 2, 'Paid', '2026-03-25 17:10:00', '2026-03-25 17:22:00', 27990000, 0, 27990000),

-- [10] Đỗ Thị Lan Phương (customer 10) -- 1 máy: device 34
('INV-20260328-01', 10, 3, 'Paid', '2026-03-28 11:00:00', '2026-03-28 11:40:00', 84490000, 0, 84490000),

-- [11] Vũ Minh Khôi (customer 11) -- 1 máy: device 54
('INV-20260405-01', 11, 4, 'Paid', '2026-04-05 14:50:00', '2026-04-05 15:05:00', 25990000, 0, 25990000),

-- [12] Ngô Thanh Tùng (customer 8, khách quay lại mua thêm) -- 1 máy: device 60
('INV-20260410-01', 8, 7, 'Paid', '2026-04-10 09:30:00', '2026-04-10 09:44:00', 31990000, 0, 31990000),

-- [13] Dương Tuấn Kiệt (customer 12) -- 1 máy: device 43 (ngày 14/07 bán lại cho cửa hàng: CUSTOMER_BUYBACK, receipt 37)
('INV-20260420-01', 12, 2, 'Paid', '2026-04-20 16:15:00', '2026-04-20 16:33:00', 34190000, 0, 34190000),

-- [14] Lý Ngọc Diệp (customer 13) -- 1 máy: device 57 (ngày 30/07 bán lại cho cửa hàng: CUSTOMER_BUYBACK, receipt 53)
('INV-20260512-01', 13, 3, 'Paid', '2026-05-12 10:05:00', '2026-05-12 10:21:00', 34990000, 0, 34990000),

-- [15] Trịnh Thu Trang (customer 14) -- 1 máy: device 21
--      Cùng ngày khách TRADE-IN máy cũ device 18: ghi riêng thành phiếu nhập receipt 35
--      (CUSTOMER_TRADE_IN, giá nhập 25,510,000), không trừ vào hóa đơn này
('INV-20260627-01', 14, 4, 'Paid', '2026-06-27 15:00:00', '2026-06-27 15:35:00', 37290000, 0, 37290000),

-- [16] Mai Xuân Quý (customer 15) -- 1 máy: device 25 (ngày 14/08 khách bán lại cho cửa hàng: CUSTOMER_BUYBACK, receipt 38)
('INV-20260713-01', 15, 7, 'Paid', '2026-07-13 11:45:00', '2026-07-13 11:58:00', 33490000, 0, 33490000),

-- [17] Phan Anh Dũng (customer 9) -- 1 máy: device 58
--      Cùng ngày khách TRADE-IN máy device 38 (đã mua ngày 25/03, hóa đơn [9]): ghi riêng thành phiếu nhập
--      receipt 69 (CUSTOMER_TRADE_IN, giá nhập 21,740,000), không trừ vào hóa đơn này
('INV-20260823-01', 9, 2, 'Paid', '2026-08-23 14:10:00', '2026-08-23 14:50:00', 25990000, 0, 25990000);


INSERT INTO InvoiceDetail
    (invoice_id, device_id, original_selling_price, device_discount_amount, final_amount, receipt_id, condition_at_sale, warranty_months) VALUES

-- Hóa đơn 1 (INV-20260212-01) -- Nguyễn Văn An
(1, 2,  13690000, 0, 13690000, 1,  'New seal, Full box', 12),   -- nhập kho 2026-02-10 (receipt 1)

-- Hóa đơn 2 (INV-20260215-01) -- Trần Thị Bích Ngọc
(2, 15, 22990000, 0, 22990000, 2,  'New seal, Full box', 12),   -- nhập kho 2026-02-10 (receipt 2)
(2, 44, 14990000, 0, 14990000, 6,  'New seal, Full box', 12),   -- nhập kho 2026-02-10 (receipt 6)

-- Hóa đơn 3 (INV-20260225-01) -- Lê Hoàng Minh
(3, 1,  11990000, 0, 11990000, 8,  'Battery 95%, good physical condition, Fully functional', 6), -- nhập kho 2026-02-18 (receipt 8, CUSTOMER_BUYBACK)

-- Hóa đơn 4 (INV-20260302-01) -- Phạm Quốc Huy
(4, 30, 48490000, 0, 48490000, 5,  'New seal, Full box', 12),   -- nhập kho 2026-02-10 (receipt 5)

-- Hóa đơn 5 (INV-20260308-01) -- Đặng Thị Mai Anh
(5, 12, 25000000, 0, 25000000, 9,  'Battery 96%, good physical condition, Fully functional', 6), -- nhập kho 2026-02-27 (receipt 9, CUSTOMER_BUYBACK)

-- Hóa đơn 6 (INV-20260315-01) -- Bùi Đức Thắng
(6, 4,  15000000, 0, 15000000, 10, 'Open box', 6),             -- nhập kho 2026-03-06 (receipt 10, CUSTOMER_BUYBACK)

-- Hóa đơn 7 (INV-20260318-01) -- Hoàng Gia Bảo
(7, 11, 27770000, 0, 27770000, 11, 'New seal, Full box', 12),   -- nhập kho 2026-03-10 (receipt 11)
(7, 16, 25490000, 0, 25490000, 12, 'New seal, Full box', 12),   -- nhập kho 2026-03-10 (receipt 12)

-- Hóa đơn 8 (INV-20260322-01) -- Ngô Thanh Tùng -- GIẢM GIÁ 1,000,000 (Discount id 1, variant 63)
(8, 26, 33490000, 1000000, 32490000, 13, 'New seal, Full box', 12), -- nhập kho 2026-03-10 (receipt 13)

-- Hóa đơn 9 (INV-20260325-01) -- Phan Anh Dũng (lần 1)
(9, 38, 27990000, 0, 27990000, 14, 'New seal, Full box', 12),   -- nhập kho 2026-03-10 (receipt 14, INITIAL_PURCHASE; không dùng receipt 69 vì đó là phiếu trade-in sau này)

-- Hóa đơn 10 (INV-20260328-01) -- Đỗ Thị Lan Phương
(10, 34, 84490000, 0, 84490000, 15, 'New seal, Full box', 12),  -- nhập kho 2026-03-10 (receipt 15)

-- Hóa đơn 11 (INV-20260405-01) -- Vũ Minh Khôi
(11, 54, 25990000, 0, 25990000, 16, 'New seal, Full box', 24),  -- nhập kho 2026-03-10 (receipt 16)

-- Hóa đơn 12 (INV-20260410-01) -- Ngô Thanh Tùng (lần 2)
(12, 60, 31990000, 0, 31990000, 17, 'New seal, Full box', 24),  -- nhập kho 2026-03-10 (receipt 17)

-- Hóa đơn 13 (INV-20260420-01) -- Dương Tuấn Kiệt
(13, 43, 34190000, 0, 34190000, 4,  'New seal, Full box', 12),  -- nhập kho 2026-02-10 (receipt 4, INITIAL_PURCHASE; không dùng receipt 37 là phiếu buyback sau này)

-- Hóa đơn 14 (INV-20260512-01) -- Lý Ngọc Diệp
(14, 57, 34990000, 0, 34990000, 18, 'New seal, Full box', 24),  -- nhập kho 2026-03-10 (receipt 18, INITIAL_PURCHASE; không dùng receipt 53 là phiếu buyback sau này)

-- Hóa đơn 15 (INV-20260627-01) -- Trịnh Thu Trang (cùng ngày trade-in máy 18, nhập kho ở receipt 35)
(15, 21, 37290000, 0, 37290000, 3,  'New seal, Full box', 12),  -- nhập kho 2026-02-10 (receipt 3)

-- Hóa đơn 16 (INV-20260713-01) -- Mai Xuân Quý
(16, 25, 33490000, 0, 33490000, 25, 'New seal, Full box', 12),  -- nhập kho 2026-06-15 (receipt 25, INITIAL_PURCHASE; không dùng receipt 38 là phiếu return sau này)

-- Hóa đơn 17 (INV-20260823-01) -- Phan Anh Dũng (lần 2, cùng ngày trade-in máy 38, nhập kho ở receipt 69)
(17, 58, 25990000, 0, 25990000, 7,  'New seal, Full box', 24);  -- nhập kho 2026-02-10 (receipt 7)

