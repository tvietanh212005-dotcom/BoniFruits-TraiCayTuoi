/* ==========================================================================
   BONI FRUITS - CẬP NHẬT CƠ SỞ DỮ LIỆU (GIAI ĐOẠN 4: QUẢN TRỊ)
   --------------------------------------------------------------------------
   Chạy SAU file 02_CapNhat_GiaiDoan3.sql. Chạy lại nhiều lần cũng không sao.

   Nội dung:
     1. Thêm 2 danh mục đúng với mặt hàng thật của cửa hàng
     2. Chỉ mục (index) giúp tìm kiếm / thống kê nhanh hơn
   ========================================================================== */

USE TraiCayTuoi;
GO

/* --------------------------------------------------------------------------
   1. DANH MỤC MỚI (sản phẩm sẽ được thêm sau)
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Trái cây cắt sẵn & Fruit box')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Trái cây cắt sẵn & Fruit box', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Giỏ quà - Tráp quà')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Giỏ quà - Tráp quà', 2);

/* Sắp lại thứ tự hiển thị: cắt sẵn, giỏ quà, trái cây VN, nhập khẩu, nước ép */
UPDATE dbo.DanhMuc SET ThuTu = 3 WHERE TenDM = N'Trái cây Việt Nam';
UPDATE dbo.DanhMuc SET ThuTu = 4 WHERE TenDM = N'Trái cây nhập khẩu';
UPDATE dbo.DanhMuc SET ThuTu = 5 WHERE TenDM = N'Nước ép';
GO

/* --------------------------------------------------------------------------
   2. CHỈ MỤC: các cột hay dùng để lọc / nối bảng
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_DonHang_TrangThai_NgayDat')
    CREATE INDEX IX_DonHang_TrangThai_NgayDat ON dbo.DonHang (TrangThai, NgayDat);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_DonHang_MaKH')
    CREATE INDEX IX_DonHang_MaKH ON dbo.DonHang (MaKH);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ChiTietDonHang_MaDH')
    CREATE INDEX IX_ChiTietDonHang_MaDH ON dbo.ChiTietDonHang (MaDH);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SanPham_MaDM')
    CREATE INDEX IX_SanPham_MaDM ON dbo.SanPham (MaDM);
GO

/* KIỂM TRA */
SELECT dm.MaDM, dm.TenDM, dm.ThuTu, COUNT(sp.MaSP) AS SoSanPham
FROM dbo.DanhMuc dm
LEFT JOIN dbo.SanPham sp ON sp.MaDM = dm.MaDM
GROUP BY dm.MaDM, dm.TenDM, dm.ThuTu
ORDER BY dm.ThuTu;
GO
