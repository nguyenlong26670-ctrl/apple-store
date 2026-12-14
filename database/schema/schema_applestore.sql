drop database if exists AppleStoreDB;
create database AppleStoreDB;

use AppleStoreDB;

-- Khi đăng nhập vào hệ thống người dùng cần nhập đúng tài khoản và mật khẩu 
-- Sau đó yêu cầu nhập mã nhân viên và mã pin để xác nhận người dùng còn được phép truy cập vào hệ thống không
 
 -- Bảng thông tin Account của hệ thống 
 -- Hệ thống gồm 2 Account: MANAGER và STAFF 
 -- Các nhân viên dùng chung 1 tài khoản STAFF
 
create table Account (
	account_id int auto_increment primary key,
	username varchar(50) not null unique,
	password varchar(255) not null,
	role enum('MANAGER', 'STAFF') not null unique,
	is_active boolean not null default TRUE
); 

-- Bảng quản lý nhân viên trong cửa hàng
-- Manager được toàn quyền truy cập trong hệ thống: Quản lý kho Device, giá bán, giá nhập, giảm giá, hóa đơn, doanh thu... và vẫn có thể bán hàng
-- Nhân viên chỉ có quyền bán hàng, xem giá bán sản phẩm, không được xem giá gốc của sản phẩm 

-- Để xác nhân nhân viên bán hàng sau ta sử dụng employee_id và mã pin của nhân viên được cấp
-- Sau khi khách thanh toán nhân viên cần xác nhận thanh toán hoàn tất (PAID) sau đó nhập employee_id và mã pin để xác nhận nhân viên thực hiện bán hàng 
create table StoreEmployee ( 
	employee_id int auto_increment primary key,
	account_id int not null,
	full_name varchar(255) not null, 
	pin varchar(255) not null unique,         -- mã PIN riêng của nhân viên
	is_active boolean not null default true,  -- cho biết nhân viên còn được sử dụng tài khoản không 

	foreign key (account_id) references Account (account_id)
);

-- Một nhân viên chỉ liên kết với một tài khoản.
-- Nhiều nhân viên có thể dùng chung tài khoản STAFF.
-- Tài khoản MANAGER chỉ liên kết với nhân viên quản lý.
-- Kiểm tra role của Account bằng Trigger.

-- Bảng thông tin về các sản phẩm cửa hàng bán
create table Product (
	product_id int auto_increment primary key, 
	product_type varchar(25) not null, -- iphone, macbook, ipad
	model_name varchar (255) not null, -- iphone 17, iphone 17 promax, macbook m4,... 
	unique (product_type, model_name)
);

-- Các phiên bản của các model sản phẩm
create table Product_Variant(
	variant_id int auto_increment primary key, -- mã phiên bản 
	product_id int not null, 
	sku varchar(255) not null unique, -- Stock Keeping Unit: mã định danh nội bộ ví dụ IP16PM-512-TD-VNA :IP16PM: iPhone 16 Pro Max, 512: 512GB, TD: Titan Đen, VNA: Chính hãng VN
	color varchar(50) not null,
	storage_gb int check (storage_gb > 0),
	ram_gb int check (ram_gb > 0),
	chip varchar(50),
	screen_size decimal (4,2) check (screen_size > 0),
	
    foreign key (product_id) references Product (product_id)
);

-- Từng thiết bị trong kho
create table Device (
	device_id INT AUTO_INCREMENT PRIMARY KEY, 
    device_identifier VARCHAR(50) NOT NULL UNIQUE, -- mã định danh thiết bị: imei / serial number 
	variant_id int not null, -- Phiên bản của thiết bị
	condition_description text, -- tình trạng máy 
	selling_price decimal (15, 2) not null check (selling_price > 0), -- giá bán chưa tính giảm giá
	status	enum ('AVAILABLE', 'RESERVED', 'SOLD', 'ERROR') not null, -- tình trạng thiết bị

	foreign key (variant_id) references product_variant (variant_id)
);

-- Cần xét các trường hợp chuyển trạng thái thiết bị 


-- giá gốc của từng thiết bị 
-- 1 thiết bị (1 device_id) có thể được nhập vào kho nhiều lần trong trường hợp khách mua máy của cửa hàng sau đó bán lại máy cho cửa hàng hoặc trả lại máy và của hàng hoàn tiền
-- Với mỗi receipt_id là 1 thiết bị được nhập vào kho 
-- Khi nhập thiết bị vào kho
-- Nếu device_id đã có trong kho đồng thời status = 'SOLD' thì nghĩa là mua lại của khách 
-- lúc này ta sẽ insert thêm 1 receipt_id mới nhưng cùng device_id và receipt_id lớn nhất của 1 device_id là giá nhập sau cùng của sản phẩm 
create table DeviceCost (
	receipt_id INT PRIMARY KEY AUTO_INCREMENT, -- phiếu nhập thiết bị 
	device_id int not null,
	received_at DATE NOT NULL, -- thời điểm nhập thiết bị 
	inventory_cost DECIMAL(15, 2) NOT NULL CHECK (inventory_cost >= 0), -- chi phí nhập thiết bị 
	purchase_source VARCHAR(100) NOT NULL,
	receipt_type ENUM('INITIAL_PURCHASE', 'CUSTOMER_TRADE_IN', 'CUSTOMER_BUYBACK', 'REPAIR_RESTOCK') NOT NULL,

	UNIQUE (receipt_id, device_id),

	FOREIGN KEY (device_id) REFERENCES device (device_id)
);

-- Một thiết bị không thể INITIAL_PURCHASE > 1 lần 

-- Bảng thông tin khách hàng 
create table customer (
	customer_id	int auto_increment primary key,
	full_name varchar(255) not null,
	phone_number varchar(15) not null  unique,
	created_at timestamp default current_timestamp
);

-- Hóa đơn tính tổng tiền các sản phẩm 
create table invoice (
    invoice_id int auto_increment primary key,
    invoice_number varchar(50) not null unique,
    customer_id int,
    employee_id int, -- nhân viên xác nhận thanh toán 
    status enum('Unpaid', 'Paid', 'Cancelled') not null default 'Unpaid',

    created_at timestamp not null default current_timestamp, -- thời gian tạo hóa đơn
    paid_at timestamp, -- thời gian khách thanh toán
    cancelled_at timestamp, 
    cancellation_reason text,
    -- subtotal = tổng các final_amount của các thiết bị 
    subtotal decimal(15,2) not null check (subtotal >= 0),
    -- giảm giá trên toàn bộ hóa đơn 
    invoice_discount_amount decimal(15,2) not null default 0
        check (invoice_discount_amount >= 0),
	-- total_pay = subtotal - invoice_discount_amount
    total_pay decimal(15,2) not null
        check (total_pay >= 0),

    constraint chk_invoice_total
        check (total_pay = subtotal - invoice_discount_amount),
	check (invoice_discount_amount <= subtotal),
    constraint chk_invoice_payment
        check (
            (status = 'Unpaid'
				AND paid_at IS NULL
				AND cancelled_at IS NULL
				AND employee_id IS NULL)
            or
            (status = 'Paid'
				AND paid_at IS NOT NULL
				AND cancelled_at IS NULL
				AND employee_id IS NOT NULL)
			or 
           (status = 'Cancelled'
			and paid_at is null
			and cancelled_at is not null)
        ),
        
        CHECK (paid_at IS NULL OR paid_at >= created_at),

		CHECK (cancelled_at IS NULL OR cancelled_at >= created_at),

        foreign key (customer_id) references customer(customer_id),

        foreign key (employee_id) references StoreEmployee(employee_id)
);

-- Chi tiết từng thiết bị có trong hóa đơn 
-- Ta tham chiếu device_id đến device_id trong bảng Device để lấy thông tin original_selling_price của sản phẩm tại thời điểm bán và insert vào original_selling_price
-- selling_price có thể thay đổi theo thời gian nhưng original_selling_price là giá tại thời điểm bán được lưu trong hóa đơn nên không thay đổi gì
-- Ta tham chiếu receipt_id đến bảng DeviceCost và lấy receipt_id max của device_id là giá nhập sau cùng của sản phẩm đó 
create table InvoiceDetail (
	invoice_detail_id INT AUTO_INCREMENT PRIMARY KEY,
	invoice_id INT NOT NULL,
	device_id int not null,
	original_selling_price decimal(15,2) not null,	 
	device_discount_amount decimal(15,2) not null default 0, -- giảm giá theo từng device (nếu có)
	final_amount decimal(15,2) not null ,
	receipt_id INT NOT NULL,
    condition_at_sale TEXT,
    warranty_months INT NOT NULL DEFAULT 0, -- số tháng bảo hành (thời gian bảo hành tính từ ngày mua sản phẩm)
	
    CHECK (warranty_months >= 0),
	CHECK (original_selling_price > 0),
	CHECK (device_discount_amount >= 0),
	CHECK (device_discount_amount <= original_selling_price),
	CHECK (final_amount >= 0),
	CHECK (final_amount = original_selling_price - device_discount_amount),

	FOREIGN KEY (receipt_id, device_id) REFERENCES DeviceCost(receipt_id, device_id),

	foreign key (invoice_id) references Invoice(invoice_id),
            
	UNIQUE (invoice_id, device_id) -- ngăn 1 thiết bị xuất hiện nhiều lần trong 1 hóa đơn 
    
    
);

-- Thông tin về chương trình giảm giá 
CREATE TABLE Discount (
    discount_id INT AUTO_INCREMENT PRIMARY KEY,

    -- Phạm vi áp dụng giảm giá
    discount_scope ENUM(
        'PRODUCT',
        'VARIANT',
        'DEVICE',
        'INVOICE'
    ) NOT NULL,

    product_id INT,
    variant_id INT,
    device_id INT,

    discount_type ENUM('Percent', 'Fixed_amount') NOT NULL,
    discount_value DECIMAL(15,2) NOT NULL,

    valid_from DATETIME NOT NULL,
    valid_to DATETIME NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    -- Xác định đúng đối tượng giảm giá
    CHECK (
        (
            discount_scope = 'PRODUCT'
            AND product_id IS NOT NULL
            AND variant_id IS NULL
            AND device_id IS NULL
        )
        OR
        (
            discount_scope = 'VARIANT'
            AND product_id IS NULL
            AND variant_id IS NOT NULL
            AND device_id IS NULL
        )
        OR
        (
            discount_scope = 'DEVICE'
            AND product_id IS NULL
            AND variant_id IS NULL
            AND device_id IS NOT NULL
        )
        OR
        (
            discount_scope = 'INVOICE'
            AND product_id IS NULL
            AND variant_id IS NULL
            AND device_id IS NULL
        )
    ),

    CHECK (
        discount_value > 0
        AND (
            (discount_type = 'Percent' AND discount_value <= 100)
            OR discount_type = 'Fixed_amount'
        )
    ),

    CHECK (valid_to > valid_from),

    FOREIGN KEY (product_id) REFERENCES Product(product_id),
    FOREIGN KEY (variant_id) REFERENCES Product_Variant(variant_id),
    FOREIGN KEY (device_id) REFERENCES Device(device_id)
);

-- cần kiểm tra điều kiện áp dụng giảm giá 
-- is_active = TRUE
-- AND CURRENT_TIMESTAMP >= valid_from
-- AND CURRENT_TIMESTAMP <= valid_to
