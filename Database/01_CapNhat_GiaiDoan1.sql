/* ==========================================================================
   BONI FRUITS - CẬP NHẬT CƠ SỞ DỮ LIỆU (GIAI ĐOẠN 1)
   --------------------------------------------------------------------------
   Chạy file này MỘT LẦN trong SSMS sau khi đã có database TraiCayTuoi
   (tạo từ 00_TraiCayTuoi_full.sql). Chạy lại nhiều lần cũng không sao:
   mỗi bước đều kiểm tra "đã có chưa" rồi mới làm.

   Nội dung:
     1. Bảng DanhMuc (Trái cây Việt Nam / Trái cây nhập khẩu / Nước ép)
     2. SanPham: thêm MaDM (khóa ngoại tới DanhMuc), XuatXu; bỏ cột LoaiSP
     3. KhachHang: thêm Quyen (0 = admin, 1 = khách hàng), TrangThai, NgayTao;
        Email không được trùng
     4. DonHang: thêm thông tin giao hàng
     5. Ràng buộc CHECK: giá, số lượng không âm
     6. Tài khoản mẫu: 1 admin + 1 khách hàng (mật khẩu mã hóa SHA-256)
   ========================================================================== */

USE TraiCayTuoi;
GO

/* --------------------------------------------------------------------------
   1. BẢNG DANH MỤC
   -------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.DanhMuc', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DanhMuc
    (
        MaDM   INT IDENTITY(1,1) PRIMARY KEY,
        TenDM  NVARCHAR(100) NOT NULL,
        ThuTu  INT NOT NULL DEFAULT 0,          -- thứ tự hiển thị trên web
        CONSTRAINT UQ_DanhMuc_TenDM UNIQUE (TenDM)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Trái cây Việt Nam')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Trái cây Việt Nam', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Trái cây nhập khẩu')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Trái cây nhập khẩu', 2);
IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Nước ép')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Nước ép', 3);
GO

/* --------------------------------------------------------------------------
   2. SẢN PHẨM: THÊM MaDM, XuatXu
   -------------------------------------------------------------------------- */
IF COL_LENGTH(N'dbo.SanPham', N'MaDM') IS NULL
    ALTER TABLE dbo.SanPham ADD MaDM INT NULL;
IF COL_LENGTH(N'dbo.SanPham', N'XuatXu') IS NULL
    ALTER TABLE dbo.SanPham ADD XuatXu NVARCHAR(50) NULL;
GO

/* Chuyển dữ liệu từ cột LoaiSP cũ sang MaDM + XuatXu.
   Dùng EXEC vì khi chạy lại lần 2, cột LoaiSP đã bị xóa. */
IF COL_LENGTH(N'dbo.SanPham', N'LoaiSP') IS NOT NULL
BEGIN
    EXEC(N'
        UPDATE sp
        SET MaDM = dm.MaDM
        FROM dbo.SanPham sp
        JOIN dbo.DanhMuc dm ON dm.TenDM =
            CASE
                WHEN sp.LoaiSP = N''Nước ép''           THEN N''Nước ép''
                WHEN sp.LoaiSP = N''Trái cây Việt Nam'' THEN N''Trái cây Việt Nam''
                ELSE N''Trái cây nhập khẩu''
            END
        WHERE sp.MaDM IS NULL;

        UPDATE dbo.SanPham
        SET XuatXu =
            CASE
                WHEN LoaiSP = N''Trái cây Việt Nam''    THEN N''Việt Nam''
                WHEN LoaiSP = N''Trái cây Mỹ''          THEN N''Mỹ''
                WHEN LoaiSP = N''Trái cây Australia''   THEN N''Úc''
                WHEN LoaiSP = N''Trái cây New Zealand'' THEN N''New Zealand''
                WHEN LoaiSP = N''Trái cây Nam Phi''     THEN N''Nam Phi''
                WHEN LoaiSP = N''Trái cây Thái Lan''    THEN N''Thái Lan''
                WHEN LoaiSP = N''Trái cây Trung Quốc''  THEN N''Trung Quốc''
                WHEN LoaiSP = N''Nước ép''              THEN N''Việt Nam''
                WHEN TenSP LIKE N''%Mỹ%''               THEN N''Mỹ''
                WHEN TenSP LIKE N''%Úc%''               THEN N''Úc''
                ELSE N''Nhập khẩu''
            END
        WHERE XuatXu IS NULL;
    ');
END
GO

/* Sản phẩm nào chưa có danh mục (nếu có) thì đưa vào "Trái cây nhập khẩu" */
UPDATE dbo.SanPham
SET MaDM = (SELECT MaDM FROM dbo.DanhMuc WHERE TenDM = N'Trái cây nhập khẩu')
WHERE MaDM IS NULL;
GO

/* MaDM bắt buộc + khóa ngoại */
IF EXISTS (SELECT 1 FROM sys.columns
           WHERE object_id = OBJECT_ID(N'dbo.SanPham') AND name = N'MaDM' AND is_nullable = 1)
    ALTER TABLE dbo.SanPham ALTER COLUMN MaDM INT NOT NULL;
GO

IF OBJECT_ID(N'dbo.FK_SanPham_DanhMuc', N'F') IS NULL
    ALTER TABLE dbo.SanPham
    ADD CONSTRAINT FK_SanPham_DanhMuc FOREIGN KEY (MaDM) REFERENCES dbo.DanhMuc(MaDM);
GO

/* Bỏ cột LoaiSP: thông tin đã nằm trong MaDM + XuatXu, giữ lại sẽ bị trùng lặp dữ liệu */
IF COL_LENGTH(N'dbo.SanPham', N'LoaiSP') IS NOT NULL
    ALTER TABLE dbo.SanPham DROP COLUMN LoaiSP;
GO

/* Đơn vị tính mặc định */
UPDATE dbo.SanPham SET DonVi = N'kg' WHERE DonVi IS NULL OR DonVi = N'';
GO

/* --------------------------------------------------------------------------
   3. KHÁCH HÀNG: PHÂN QUYỀN
   -------------------------------------------------------------------------- */
IF COL_LENGTH(N'dbo.KhachHang', N'Quyen') IS NULL
    ALTER TABLE dbo.KhachHang
    ADD Quyen INT NOT NULL CONSTRAINT DF_KhachHang_Quyen DEFAULT 1;      -- 0 = admin, 1 = khách
IF COL_LENGTH(N'dbo.KhachHang', N'TrangThai') IS NULL
    ALTER TABLE dbo.KhachHang
    ADD TrangThai BIT NOT NULL CONSTRAINT DF_KhachHang_TrangThai DEFAULT 1; -- 1 = hoạt động, 0 = bị khóa
IF COL_LENGTH(N'dbo.KhachHang', N'NgayTao') IS NULL
    ALTER TABLE dbo.KhachHang
    ADD NgayTao DATETIME NOT NULL CONSTRAINT DF_KhachHang_NgayTao DEFAULT GETDATE();
GO

/* Một email chỉ đăng ký được một tài khoản */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'UX_KhachHang_Email' AND object_id = OBJECT_ID(N'dbo.KhachHang'))
    CREATE UNIQUE INDEX UX_KhachHang_Email ON dbo.KhachHang(Email) WHERE Email IS NOT NULL;
GO

/* --------------------------------------------------------------------------
   4. ĐƠN HÀNG: THÔNG TIN GIAO HÀNG
   -------------------------------------------------------------------------- */
IF COL_LENGTH(N'dbo.DonHang', N'TenNguoiNhan') IS NULL
    ALTER TABLE dbo.DonHang ADD TenNguoiNhan NVARCHAR(100) NULL;
IF COL_LENGTH(N'dbo.DonHang', N'SoDienThoai') IS NULL
    ALTER TABLE dbo.DonHang ADD SoDienThoai VARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.DonHang', N'DiaChiGiao') IS NULL
    ALTER TABLE dbo.DonHang ADD DiaChiGiao NVARCHAR(255) NULL;
IF COL_LENGTH(N'dbo.DonHang', N'GhiChu') IS NULL
    ALTER TABLE dbo.DonHang ADD GhiChu NVARCHAR(500) NULL;
IF COL_LENGTH(N'dbo.DonHang', N'PhuongThucTT') IS NULL
    ALTER TABLE dbo.DonHang
    ADD PhuongThucTT NVARCHAR(50) NOT NULL CONSTRAINT DF_DonHang_PhuongThucTT DEFAULT N'COD';
GO

/* --------------------------------------------------------------------------
   5. RÀNG BUỘC KIỂM TRA DỮ LIỆU
   -------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.CK_SanPham_DonGia', N'C') IS NULL
    ALTER TABLE dbo.SanPham ADD CONSTRAINT CK_SanPham_DonGia CHECK (DonGia >= 0);
IF OBJECT_ID(N'dbo.CK_SanPham_SoLuong', N'C') IS NULL
    ALTER TABLE dbo.SanPham ADD CONSTRAINT CK_SanPham_SoLuong CHECK (SoLuong >= 0);
IF OBJECT_ID(N'dbo.CK_ChiTietDonHang_SoLuong', N'C') IS NULL
    ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT CK_ChiTietDonHang_SoLuong CHECK (SoLuong > 0);
GO

/* --------------------------------------------------------------------------
   6. TÀI KHOẢN MẪU (mật khẩu lưu dạng SHA-256, chữ HOA, 64 ký tự)
      admin@bonifruits.vn  /  Admin@123   -> quyền admin
      khach@bonifruits.vn  /  Khach@123   -> khách hàng
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM dbo.KhachHang WHERE Email = 'admin@bonifruits.vn')
    INSERT INTO dbo.KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen)
    VALUES (N'Quản trị viên', 'admin@bonifruits.vn',
            CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Admin@123'), 2),
            '0900000000', N'Hà Nội', 0);

IF NOT EXISTS (SELECT 1 FROM dbo.KhachHang WHERE Email = 'khach@bonifruits.vn')
    INSERT INTO dbo.KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen)
    VALUES (N'Nguyễn Văn Khách', 'khach@bonifruits.vn',
            CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Khach@123'), 2),
            '0911111111', N'Hà Nội', 1);
GO

/* --------------------------------------------------------------------------
   KIỂM TRA KẾT QUẢ
   -------------------------------------------------------------------------- */
SELECT dm.TenDM, COUNT(sp.MaSP) AS SoSanPham
FROM dbo.DanhMuc dm
LEFT JOIN dbo.SanPham sp ON sp.MaDM = dm.MaDM
GROUP BY dm.TenDM, dm.ThuTu
ORDER BY dm.ThuTu;

SELECT MaKH, HoTen, Email, Quyen FROM dbo.KhachHang;
GO
