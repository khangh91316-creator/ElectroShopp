-- ============================================================
-- ElectroShop — SQL Server Setup Script
-- Hệ thống bán hàng thiết bị điện tử — Nhóm 2 — HK252
-- ============================================================
-- Cách dùng:
--   1. Mở SQL Server Management Studio (SSMS)
--   2. Kết nối localhost
--   3. Chạy toàn bộ script này
-- LƯU Ý: Script này dùng để khởi tạo database từ đầu.
-- Nếu đã dùng EF Core Migrations thì KHÔNG cần chạy script này.
-- ============================================================

-- === TẠO DATABASE ===
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'ElectroShopDB')
BEGIN
    CREATE DATABASE [ElectroShopDB];
END
GO

USE [ElectroShopDB];
GO

-- === TẠO BẢNG ===
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Categories')
BEGIN
    CREATE TABLE [Categories] (
        [CategoryId] int NOT NULL IDENTITY,
        [Name] nvarchar(100) NOT NULL,
        [Description] nvarchar(500) NULL,
        [CreatedAt] datetime2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_Categories] PRIMARY KEY ([CategoryId])
    );
    CREATE UNIQUE INDEX [IX_Categories_Name] ON [Categories] ([Name]);
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Products')
BEGIN
    CREATE TABLE [Products] (
        [ProductId] int NOT NULL IDENTITY,
        [Name] nvarchar(200) NOT NULL,
        [Description] nvarchar(2000) NULL,
        [Price] decimal(18,0) NOT NULL,
        [StockQuantity] int NOT NULL,
        [ImageUrl] nvarchar(500) NULL,
        [Specifications] nvarchar(2000) NULL,
        [CategoryId] int NOT NULL,
        [IsActive] bit NOT NULL DEFAULT 1,
        [CreatedAt] datetime2 NOT NULL DEFAULT GETDATE(),
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Products] PRIMARY KEY ([ProductId]),
        CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([CategoryId]) REFERENCES [Categories]([CategoryId])
    );
    CREATE INDEX [IX_Products_CategoryId] ON [Products] ([CategoryId]);
    CREATE INDEX [IX_Products_IsActive] ON [Products] ([IsActive]);
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Orders')
BEGIN
    CREATE TABLE [Orders] (
        [OrderId] int NOT NULL IDENTITY,
        [CustomerName] nvarchar(100) NOT NULL,
        [Phone] nvarchar(20) NOT NULL,
        [Address] nvarchar(500) NOT NULL,
        [TotalAmount] decimal(18,0) NOT NULL,
        -- Status: 0=Mới, 1=Đang giao, 2=Giao thành công, 3=Giao không thành công, 4=Hoàn tất
        [Status] int NOT NULL DEFAULT 0,
        [Notes] nvarchar(500) NULL,
        [OrderDate] datetime2 NOT NULL DEFAULT GETDATE(),
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Orders] PRIMARY KEY ([OrderId])
    );
    CREATE INDEX [IX_Orders_Status] ON [Orders] ([Status]);
    CREATE INDEX [IX_Orders_OrderDate] ON [Orders] ([OrderDate]);
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'OrderDetails')
BEGIN
    CREATE TABLE [OrderDetails] (
        [OrderDetailId] int NOT NULL IDENTITY,
        [OrderId] int NOT NULL,
        [ProductId] int NOT NULL,
        [Quantity] int NOT NULL,
        [UnitPrice] decimal(18,0) NOT NULL,
        CONSTRAINT [PK_OrderDetails] PRIMARY KEY ([OrderDetailId]),
        CONSTRAINT [FK_OrderDetails_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Orders]([OrderId]) ON DELETE CASCADE,
        CONSTRAINT [FK_OrderDetails_Products] FOREIGN KEY ([ProductId]) REFERENCES [Products]([ProductId])
    );
    CREATE INDEX [IX_OrderDetails_OrderId] ON [OrderDetails] ([OrderId]);
    CREATE INDEX [IX_OrderDetails_ProductId] ON [OrderDetails] ([ProductId]);
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    CREATE TABLE [Users] (
        [UserId] int NOT NULL IDENTITY,
        [FullName] nvarchar(100) NOT NULL,
        [Email] nvarchar(200) NOT NULL,
        [PasswordHash] nvarchar(max) NOT NULL,
        -- Role: 0=Customer, 1=Admin
        [Role] int NOT NULL DEFAULT 0,
        [CreatedAt] datetime2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_Users] PRIMARY KEY ([UserId])
    );
    CREATE UNIQUE INDEX [IX_Users_Email] ON [Users] ([Email]);
END
GO

-- ============================================================
-- INSERT DỮ LIỆU MẪU (10 danh mục, 40 sản phẩm, 6 đơn hàng)
-- ============================================================

-- === CATEGORIES ===
SET IDENTITY_INSERT [Categories] ON;
INSERT INTO [Categories] ([CategoryId],[Name],[Description],[CreatedAt]) VALUES
(1, N'Laptop',      N'Máy tính xách tay các hãng', GETDATE()),
(2, N'Smartphone',  N'Điện thoại thông minh', GETDATE()),
(3, N'Tablet',      N'Máy tính bảng', GETDATE()),
(4, N'PC Gaming',   N'Máy tính để bàn gaming', GETDATE()),
(5, N'Màn hình',    N'Màn hình máy tính', GETDATE()),
(6, N'Bàn phím',    N'Bàn phím cơ và văn phòng', GETDATE()),
(7, N'Chuột',       N'Chuột gaming và văn phòng', GETDATE()),
(8, N'Tai nghe',    N'Tai nghe over-ear và in-ear', GETDATE()),
(9, N'Smartwatch',  N'Đồng hồ thông minh', GETDATE()),
(10,N'Phụ kiện',    N'Phụ kiện công nghệ khác', GETDATE());
SET IDENTITY_INSERT [Categories] OFF;
GO

-- === PRODUCTS (40 sản phẩm thực tế) ===
INSERT INTO [Products] ([Name],[Description],[Price],[StockQuantity],[CategoryId],[Specifications],[IsActive],[CreatedAt]) VALUES
-- Laptop (6)
(N'MacBook Air M3', N'Laptop Apple siêu mỏng nhẹ với chip M3, pin 18 giờ.', 27990000, 8, 1, N'Chip: Apple M3|RAM: 8GB Unified|SSD: 256GB|Màn hình: 13.6" Liquid Retina|Pin: 18 giờ', 1, GETDATE()),
(N'MacBook Pro 14 M3 Pro', N'Laptop chuyên nghiệp với chip M3 Pro, màn hình XDR.', 49990000, 5, 1, N'Chip: Apple M3 Pro|RAM: 18GB|SSD: 512GB|Màn hình: 14.2" Liquid Retina XDR|Pin: 17 giờ', 1, GETDATE()),
(N'Dell XPS 15', N'Laptop cao cấp với màn hình OLED 3.5K.', 35990000, 10, 1, N'CPU: Intel Core i7-13700H|RAM: 16GB DDR5|SSD: 512GB NVMe|Màn hình: 15.6" OLED 3.5K|Pin: 86Wh', 1, GETDATE()),
(N'ASUS ROG Strix G16', N'Laptop gaming mạnh mẽ với RTX 4060.', 32990000, 7, 1, N'CPU: Intel Core i7-13650HX|GPU: RTX 4060 8GB|RAM: 16GB DDR5|SSD: 512GB|Màn hình: 16" FHD+ 165Hz', 1, GETDATE()),
(N'Lenovo ThinkPad X1 Carbon Gen 11', N'Laptop doanh nhân siêu nhẹ 1.12kg.', 38990000, 4, 1, N'CPU: Intel Core i7-1365U|RAM: 16GB|SSD: 512GB|Màn hình: 14" 2.8K OLED|Trọng lượng: 1.12kg', 1, GETDATE()),
(N'Acer Nitro 5 AN515', N'Laptop gaming phổ thông giá tốt.', 18990000, 15, 1, N'CPU: AMD Ryzen 5 7535HS|GPU: RTX 4050 6GB|RAM: 8GB DDR5|SSD: 512GB|Màn hình: 15.6" FHD 144Hz', 1, GETDATE()),
-- Smartphone (6)
(N'iPhone 15 Pro Max', N'iPhone cao cấp nhất với chip A17 Pro, khung Titanium.', 34990000, 12, 2, N'Chip: A17 Pro|RAM: 8GB|Bộ nhớ: 256GB|Màn hình: 6.7" OLED ProMotion|Camera: 48MP', 1, GETDATE()),
(N'iPhone 15', N'iPhone phổ thông với Dynamic Island và camera 48MP.', 22990000, 20, 2, N'Chip: A16 Bionic|RAM: 6GB|Bộ nhớ: 128GB|Màn hình: 6.1" OLED|Camera: 48MP + 12MP', 1, GETDATE()),
(N'Samsung Galaxy S24 Ultra', N'Flagship Samsung với S-Pen, camera AI 200MP.', 31990000, 10, 2, N'Chip: Snapdragon 8 Gen 3|RAM: 12GB|Bộ nhớ: 256GB|Màn hình: 6.8" AMOLED 2X|Camera: 200MP', 1, GETDATE()),
(N'Samsung Galaxy A55', N'Smartphone tầm trung với camera OIS, chống nước IP67.', 9990000, 25, 2, N'Chip: Exynos 1480|RAM: 8GB|Bộ nhớ: 128GB|Màn hình: 6.6" Super AMOLED 120Hz|Pin: 5000mAh', 1, GETDATE()),
(N'Xiaomi 14', N'Flagship Xiaomi với camera Leica, sạc nhanh 90W.', 17990000, 18, 2, N'Chip: Snapdragon 8 Gen 3|RAM: 12GB|Bộ nhớ: 256GB|Màn hình: 6.36" AMOLED 120Hz|Camera: Leica 50MP', 1, GETDATE()),
(N'OPPO Find X7 Ultra', N'Flagship OPPO với 4 camera Hasselblad.', 24990000, 6, 2, N'Chip: Dimensity 9300|RAM: 16GB|Bộ nhớ: 256GB|Màn hình: 6.82" AMOLED 120Hz|Camera: Hasselblad 50MP', 1, GETDATE()),
-- Tablet (4)
(N'iPad Pro M4 11 inch', N'Tablet Apple mạnh nhất với chip M4 và Ultra Retina XDR.', 28990000, 6, 3, N'Chip: Apple M4|RAM: 8GB|Bộ nhớ: 256GB|Màn hình: 11" Ultra Retina XDR|Camera: 12MP', 1, GETDATE()),
(N'iPad Air M2', N'Tablet Apple tầm trung cao cấp, hỗ trợ Apple Pencil Pro.', 18990000, 10, 3, N'Chip: Apple M2|RAM: 8GB|Bộ nhớ: 128GB|Màn hình: 11" Liquid Retina|Camera: 12MP', 1, GETDATE()),
(N'Samsung Galaxy Tab S9 FE', N'Tablet Samsung tầm trung với bút S-Pen đi kèm.', 10990000, 14, 3, N'Chip: Exynos 1380|RAM: 6GB|Bộ nhớ: 128GB|Màn hình: 10.9" TFT 90Hz|Pin: 8000mAh', 1, GETDATE()),
(N'Xiaomi Pad 6', N'Tablet Xiaomi giá tốt với màn hình 144Hz.', 7990000, 20, 3, N'Chip: Snapdragon 870|RAM: 6GB|Bộ nhớ: 128GB|Màn hình: 11" IPS 144Hz|Pin: 8840mAh', 1, GETDATE()),
-- PC Gaming (2)
(N'PC ASUS ROG Strix GT15', N'Máy tính để bàn gaming với RTX 4070.', 42990000, 3, 4, N'CPU: Intel Core i7-13700F|GPU: RTX 4070 12GB|RAM: 32GB DDR5|SSD: 1TB NVMe|PSU: 700W', 1, GETDATE()),
(N'PC MSI MAG Infinite S3', N'PC gaming tầm trung gọn nhẹ.', 25990000, 5, 4, N'CPU: Intel Core i5-13400F|GPU: RTX 4060 8GB|RAM: 16GB DDR5|SSD: 512GB|PSU: 500W', 1, GETDATE()),
-- Màn hình (4)
(N'Dell UltraSharp U2723QE', N'Màn hình 4K IPS Black chuyên đồ họa, USB-C 90W.', 13990000, 8, 5, N'Kích thước: 27"|Độ phân giải: 4K UHD|Tấm nền: IPS Black|Cổng: USB-C 90W|HDR400', 1, GETDATE()),
(N'LG UltraGear 27GP850-B', N'Màn hình gaming 165Hz, 1ms, Nano IPS.', 9990000, 12, 5, N'Kích thước: 27"|Độ phân giải: QHD 2560x1440|Tấm nền: Nano IPS|Tần số: 165Hz|1ms', 1, GETDATE()),
(N'Samsung Odyssey G5 34"', N'Màn hình cong ultrawide gaming 165Hz.', 11990000, 6, 5, N'Kích thước: 34" Cong|Độ phân giải: UWQHD 3440x1440|Tấm nền: VA|Tần số: 165Hz|HDR10', 1, GETDATE()),
(N'ASUS ProArt PA278QV', N'Màn hình chuyên đồ họa, 100% sRGB.', 8990000, 9, 5, N'Kích thước: 27"|Độ phân giải: QHD 2560x1440|Tấm nền: IPS|100% sRGB|Calman Verified', 1, GETDATE()),
-- Bàn phím (3)
(N'Corsair K65 RGB Mini', N'Bàn phím cơ gaming compact 60%, Cherry MX Red.', 2490000, 0, 6, N'Switch: Cherry MX Red|Layout: 60% compact|Đèn: RGB per-key|Kết nối: USB-C', 1, GETDATE()),
(N'Logitech MX Keys S', N'Bàn phím không dây cho dân văn phòng.', 2790000, 18, 6, N'Kết nối: Bluetooth/USB|Backlit: Smart|Hỗ trợ: 3 thiết bị|Pin: 5 tháng|Layout: Full-size', 1, GETDATE()),
(N'Razer BlackWidow V4 75%', N'Bàn phím cơ gaming hot-swap, knob điều chỉnh.', 4290000, 7, 6, N'Switch: Razer Orange (hot-swap)|Layout: 75%|Đèn: Chroma RGB|Knob: Đa năng|USB-C', 1, GETDATE()),
-- Chuột (3)
(N'Logitech MX Master 3S', N'Chuột không dây cao cấp, cuộn MagSpeed.', 2290000, 14, 7, N'Cảm biến: Darkfield 8000 DPI|Kết nối: Bluetooth/USB|Pin: 70 ngày|Nút: Yên tĩnh', 1, GETDATE()),
(N'Razer DeathAdder V3', N'Chuột gaming siêu nhẹ 59g.', 1890000, 20, 7, N'Cảm biến: Focus Pro 30K DPI|Trọng lượng: 59g|Switch: Gen-3 Optical|Grip: Ergonomic', 1, GETDATE()),
(N'Logitech G502 X Plus', N'Chuột gaming không dây Lightspeed.', 3490000, 10, 7, N'Cảm biến: HERO 25K|Kết nối: Lightspeed/Bluetooth|Pin: 130 giờ|Trọng lượng: 106g', 1, GETDATE()),
-- Tai nghe (3)
(N'Sony WH-1000XM5', N'Tai nghe chống ồn hàng đầu, Hi-Res, 30 giờ pin.', 7490000, 15, 8, N'Driver: 30mm|Chống ồn: ANC chủ động|Bluetooth: 5.2 LDAC|Pin: 30 giờ|250g', 1, GETDATE()),
(N'Apple AirPods Pro 2 USB-C', N'Tai nghe true wireless Apple với ANC thích ứng.', 6290000, 20, 8, N'Driver: Custom Apple|Chống ồn: ANC thích ứng|Bluetooth: 5.3|Pin: 6h (30h case)|Chip: H2', 1, GETDATE()),
(N'JBL Tune 770NC', N'Tai nghe chống ồn giá tốt, pin 44 giờ.', 1990000, 30, 8, N'Driver: 40mm JBL Pure Bass|Chống ồn: ANC|Bluetooth: 5.3|Pin: 44 giờ|226g', 1, GETDATE()),
-- Smartwatch (3)
(N'Apple Watch Series 9', N'Đồng hồ Apple mới nhất với chip S9 SiP.', 10990000, 8, 9, N'Chip: S9 SiP|Màn hình: Always-On Retina LTPO|Chống nước: 50m|GPS: L1+L5|Pin: 18 giờ', 1, GETDATE()),
(N'Samsung Galaxy Watch 6 Classic', N'Smartwatch Samsung với viền xoay vật lý.', 8990000, 10, 9, N'Chip: Exynos W930|Màn hình: 1.47" Super AMOLED|Chống nước: 5ATM+IP68|Pin: 425mAh', 1, GETDATE()),
(N'Xiaomi Watch S3', N'Smartwatch Xiaomi với viền thay đổi được.', 3490000, 22, 9, N'Chip: BES 2700|Màn hình: 1.43" AMOLED|Chống nước: 5ATM|GPS: GNSS 5 hệ|Pin: 15 ngày', 1, GETDATE()),
-- Phụ kiện (4)
(N'Sạc nhanh Anker 65W GaN', N'Sạc nhanh USB-C GaN 3 cổng, siêu nhỏ gọn.', 890000, 40, 10, N'Công suất: 65W|Cổng: 2 USB-C + 1 USB-A|Công nghệ: GaN II', 1, GETDATE()),
(N'Ốp lưng MagSafe iPhone 15 Pro', N'Ốp lưng silicone chính hãng Apple với MagSafe.', 1290000, 50, 10, N'Chất liệu: Silicone|MagSafe: Có|Tương thích: iPhone 15 Pro', 1, GETDATE()),
(N'Cáp USB-C to USB-C Anker 100W', N'Cáp sạc nhanh 100W, dài 1.8m, bọc nylon.', 350000, 60, 10, N'Công suất: 100W PD|Chiều dài: 1.8m|Chất liệu: Nylon braided|Bảo hành: 18 tháng', 1, GETDATE()),
(N'Balo laptop TOMTOC A76', N'Balo laptop 15.6 inch chống sốc, chống nước.', 1490000, 25, 10, N'Kích thước: Laptop đến 15.6"|Chống sốc: CornerArmor|Chống nước: YKK|Dung tích: 22L', 1, GETDATE());
GO

-- === ORDERS MẪU (6 đơn — đủ các trạng thái) ===
-- Status: 0=Mới, 1=Đang giao, 2=Giao thành công, 3=Giao không thành công, 4=Hoàn tất
INSERT INTO [Orders] ([CustomerName],[Phone],[Address],[TotalAmount],[Status],[OrderDate]) VALUES
(N'Nguyễn Văn An',    N'0901234567', N'123 Nguyễn Huệ, Q.1, TP.HCM',             37780000, 0, DATEADD(DAY,-1,GETDATE())),
(N'Trần Thị Bình',    N'0912345678', N'456 Lê Lợi, Q.3, TP.HCM',                 34990000, 1, DATEADD(DAY,-3,GETDATE())),
(N'Lê Văn Cường',     N'0923456789', N'789 Trần Hưng Đạo, Q.5, TP.HCM',          29780000, 2, DATEADD(DAY,-5,GETDATE())),
(N'Phạm Thị Dung',    N'0934567890', N'321 Võ Văn Tần, Q.3, TP.HCM',             63980000, 0, DATEADD(DAY,-1,GETDATE())),
(N'Hoàng Minh Tuấn',  N'0945678901', N'55 Điện Biên Phủ, Q.Bình Thạnh, TP.HCM',  18990000, 1, DATEADD(DAY,-2,GETDATE())),
(N'Võ Thị Mai Linh',  N'0956789012', N'88 Cách Mạng Tháng 8, Q.10, TP.HCM',      12780000, 0, DATEADD(HOUR,-6,GETDATE()));
GO

-- === ORDER DETAILS ===
INSERT INTO [OrderDetails] ([OrderId],[ProductId],[Quantity],[UnitPrice]) VALUES
(1, 3,  1, 35990000),  -- Dell XPS 15
(1, 25, 1, 2290000),   -- Logitech MX Master 3S
(2, 7,  1, 34990000),  -- iPhone 15 Pro Max
(3, 1,  1, 27990000),  -- MacBook Air M3
(3, 31, 1, 1990000),   -- JBL Tune 770NC
(4, 9,  2, 31990000),  -- Samsung S24 Ultra x2
(5, 6,  1, 18990000),  -- Acer Nitro 5
(6, 29, 1, 7490000),   -- Sony WH-1000XM5
(6, 35, 1, 890000),    -- Anker 65W GaN
(6, 37, 1, 350000);    -- Cáp Anker 100W
GO

-- Lưu ý: Admin account được tạo tự động qua Program.cs khi startup.
-- Email: admin@electroshop.com | Password: Admin@123

PRINT N'=== ElectroShopDB setup hoàn tất! ==='
PRINT N'  - 10 Categories'
PRINT N'  - 40 Products'
PRINT N'  - 6 Orders'
PRINT N'  - 10 OrderDetails'
PRINT N'  - Users: Được seed tự động qua app'
GO
