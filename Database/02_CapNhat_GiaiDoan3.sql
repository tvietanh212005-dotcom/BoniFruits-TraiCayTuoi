/* ==========================================================================
   BONI FRUITS - CẬP NHẬT CƠ SỞ DỮ LIỆU (GIAI ĐOẠN 3: MUA HÀNG)
   --------------------------------------------------------------------------
   Chạy SAU file 01_CapNhat_GiaiDoan1.sql. Chạy lại nhiều lần cũng không sao.

   Nội dung:
     1. DonHang: tách tiền (tạm tính, phí giao, giảm giá), mã giảm giá,
        trạng thái thanh toán, ngày cập nhật; giới hạn giá trị TrangThai
     2. Bảng MaGiamGia (mã giảm giá) + 3 mã mẫu
     3. Bảng DanhGia (khách đánh giá sản phẩm đã mua)
   ========================================================================== */

USE TraiCayTuoi;
GO

/* --------------------------------------------------------------------------
   1. ĐƠN HÀNG
      TongTien = TamTinh + PhiGiaoHang - GiamGia
   -------------------------------------------------------------------------- */
IF COL_LENGTH(N'dbo.DonHang', N'TamTinh') IS NULL
    ALTER TABLE dbo.DonHang ADD TamTinh DECIMAL(18,2) NOT NULL CONSTRAINT DF_DonHang_TamTinh DEFAULT 0;
IF COL_LENGTH(N'dbo.DonHang', N'PhiGiaoHang') IS NULL
    ALTER TABLE dbo.DonHang ADD PhiGiaoHang DECIMAL(18,2) NOT NULL CONSTRAINT DF_DonHang_PhiGiaoHang DEFAULT 0;
IF COL_LENGTH(N'dbo.DonHang', N'GiamGia') IS NULL
    ALTER TABLE dbo.DonHang ADD GiamGia DECIMAL(18,2) NOT NULL CONSTRAINT DF_DonHang_GiamGia DEFAULT 0;
IF COL_LENGTH(N'dbo.DonHang', N'MaCode') IS NULL
    ALTER TABLE dbo.DonHang ADD MaCode VARCHAR(30) NULL;                    -- mã giảm giá đã dùng
IF COL_LENGTH(N'dbo.DonHang', N'DaThanhToan') IS NULL
    ALTER TABLE dbo.DonHang ADD DaThanhToan BIT NOT NULL CONSTRAINT DF_DonHang_DaThanhToan DEFAULT 0;
IF COL_LENGTH(N'dbo.DonHang', N'NgayCapNhat') IS NULL
    ALTER TABLE dbo.DonHang ADD NgayCapNhat DATETIME NULL;                  -- lần đổi trạng thái gần nhất
GO

/* Đơn cũ (nếu có): coi toàn bộ TongTien là tạm tính */
UPDATE dbo.DonHang SET TamTinh = TongTien WHERE TamTinh = 0 AND TongTien > 0;
UPDATE dbo.DonHang SET TrangThai = N'Chờ xác nhận' WHERE TrangThai IS NULL;
GO

/* Trạng thái chỉ được là 1 trong 4 giá trị */
IF OBJECT_ID(N'dbo.CK_DonHang_TrangThai', N'C') IS NULL
    ALTER TABLE dbo.DonHang ADD CONSTRAINT CK_DonHang_TrangThai
        CHECK (TrangThai IN (N'Chờ xác nhận', N'Đang giao', N'Đã giao', N'Đã hủy'));
IF OBJECT_ID(N'dbo.CK_DonHang_PhuongThucTT', N'C') IS NULL
    ALTER TABLE dbo.DonHang ADD CONSTRAINT CK_DonHang_PhuongThucTT
        CHECK (PhuongThucTT IN (N'COD', N'Chuyển khoản'));
IF OBJECT_ID(N'dbo.CK_DonHang_Tien', N'C') IS NULL
    ALTER TABLE dbo.DonHang ADD CONSTRAINT CK_DonHang_Tien
        CHECK (TamTinh >= 0 AND PhiGiaoHang >= 0 AND GiamGia >= 0 AND TongTien >= 0);
GO

/* --------------------------------------------------------------------------
   2. MÃ GIẢM GIÁ
      KieuGiam = 1: giảm theo %      (GiaTri = 10  -> giảm 10%, tối đa GiamToiDa)
      KieuGiam = 2: giảm số tiền     (GiaTri = 20000 -> giảm 20.000đ)
   -------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.MaGiamGia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MaGiamGia
    (
        MaCode        VARCHAR(30)    NOT NULL PRIMARY KEY,
        MoTa          NVARCHAR(200)  NULL,
        KieuGiam      TINYINT        NOT NULL,
        GiaTri        DECIMAL(18,2)  NOT NULL,
        GiamToiDa     DECIMAL(18,2)  NULL,          -- chỉ dùng cho giảm %
        DonToiThieu   DECIMAL(18,2)  NOT NULL CONSTRAINT DF_MaGiamGia_DonToiThieu DEFAULT 0,
        NgayBatDau    DATE           NOT NULL,
        NgayKetThuc   DATE           NOT NULL,
        SoLuotToiDa   INT            NULL,          -- NULL = không giới hạn
        SoLuotDaDung  INT            NOT NULL CONSTRAINT DF_MaGiamGia_SoLuotDaDung DEFAULT 0,
        TrangThai     BIT            NOT NULL CONSTRAINT DF_MaGiamGia_TrangThai DEFAULT 1,

        CONSTRAINT CK_MaGiamGia_KieuGiam CHECK (KieuGiam IN (1, 2)),
        CONSTRAINT CK_MaGiamGia_GiaTri   CHECK (GiaTri > 0 AND (KieuGiam = 2 OR GiaTri <= 100)),
        CONSTRAINT CK_MaGiamGia_Ngay     CHECK (NgayKetThuc >= NgayBatDau),
        CONSTRAINT CK_MaGiamGia_SoLuot   CHECK (SoLuotDaDung >= 0)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.MaGiamGia WHERE MaCode = 'BONI10')
    INSERT INTO dbo.MaGiamGia (MaCode, MoTa, KieuGiam, GiaTri, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc, SoLuotToiDa)
    VALUES ('BONI10', N'Giảm 10% (tối đa 50.000đ) cho đơn từ 200.000đ', 1, 10, 50000, 200000, '2026-01-01', '2027-12-31', 100);

IF NOT EXISTS (SELECT 1 FROM dbo.MaGiamGia WHERE MaCode = 'CHAOBAN')
    INSERT INTO dbo.MaGiamGia (MaCode, MoTa, KieuGiam, GiaTri, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc, SoLuotToiDa)
    VALUES ('CHAOBAN', N'Giảm 20.000đ cho đơn từ 100.000đ', 2, 20000, NULL, 100000, '2026-01-01', '2027-12-31', NULL);

IF NOT EXISTS (SELECT 1 FROM dbo.MaGiamGia WHERE MaCode = 'HETHAN')
    INSERT INTO dbo.MaGiamGia (MaCode, MoTa, KieuGiam, GiaTri, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc, SoLuotToiDa)
    VALUES ('HETHAN', N'Mã mẫu đã hết hạn (dùng để thử báo lỗi)', 2, 50000, NULL, 0, '2025-01-01', '2025-12-31', NULL);
GO

/* --------------------------------------------------------------------------
   3. ĐÁNH GIÁ SẢN PHẨM
      Mỗi khách chỉ đánh giá 1 lần cho 1 sản phẩm (UNIQUE MaSP + MaKH)
   -------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.DanhGia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DanhGia
    (
        MaDG         INT IDENTITY(1,1) PRIMARY KEY,
        MaSP         INT            NOT NULL,
        MaKH         INT            NOT NULL,
        SoSao        TINYINT        NOT NULL,
        NoiDung      NVARCHAR(1000) NULL,
        NgayDanhGia  DATETIME       NOT NULL CONSTRAINT DF_DanhGia_Ngay DEFAULT GETDATE(),
        HienThi      BIT            NOT NULL CONSTRAINT DF_DanhGia_HienThi DEFAULT 1,   -- admin có thể ẩn

        CONSTRAINT FK_DanhGia_SanPham   FOREIGN KEY (MaSP) REFERENCES dbo.SanPham(MaSP),
        CONSTRAINT FK_DanhGia_KhachHang FOREIGN KEY (MaKH) REFERENCES dbo.KhachHang(MaKH),
        CONSTRAINT CK_DanhGia_SoSao     CHECK (SoSao BETWEEN 1 AND 5),
        CONSTRAINT UQ_DanhGia_SP_KH     UNIQUE (MaSP, MaKH)
    );
END
GO

/* --------------------------------------------------------------------------
   KIỂM TRA KẾT QUẢ
   -------------------------------------------------------------------------- */
SELECT MaCode, MoTa, NgayKetThuc, SoLuotToiDa FROM dbo.MaGiamGia;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'DonHang'
ORDER BY ORDINAL_POSITION;
GO
