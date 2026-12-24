/* ==========================================================================
   BONI FRUITS - BẢNG LIÊN HỆ + DỮ LIỆU MẪU ĐỂ DEMO THỐNG KÊ
   --------------------------------------------------------------------------
   Chạy SAU file 05_GioQua_TrapQua.sql.

   1. Bảng LienHe: tin nhắn khách gửi từ trang Liên hệ
   2. 8 khách hàng mẫu (email đuôi @mau.bonifruits.vn, mật khẩu Khach@123)
   3. Đơn hàng mẫu từ 01/07/2026 đến hôm qua, số đơn tăng dần theo tháng
   4. Đánh giá mẫu cho một phần sản phẩm đã giao
   5. Vài tin nhắn liên hệ mẫu

   - Đơn mẫu có GhiChu = N'[Dữ liệu mẫu]'. Đã có đơn mẫu thì không tạo lại.
   - Đơn mẫu là đơn cũ nên KHÔNG trừ tồn kho hiện tại.
   - Tiền tính đúng quy tắc của web: phí giao 30.000đ, miễn phí từ 500.000đ.
   - Muốn xóa toàn bộ dữ liệu mẫu: xem PHẦN 6 ở cuối file.
   ========================================================================== */

USE TraiCayTuoi;
GO

/* --------------------------------------------------------------------------
   1. BẢNG LIÊN HỆ
   -------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.LienHe', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LienHe
    (
        MaLH        INT IDENTITY(1,1) PRIMARY KEY,
        HoTen       NVARCHAR(100)  NOT NULL,
        SoDienThoai VARCHAR(20)    NOT NULL,
        Email       VARCHAR(100)   NULL,
        ChuDe       NVARCHAR(100)  NOT NULL,
        NoiDung     NVARCHAR(1000) NOT NULL,
        NgayGui     DATETIME       NOT NULL CONSTRAINT DF_LienHe_NgayGui DEFAULT GETDATE(),
        MaKH        INT            NULL,      -- có giá trị nếu khách gửi khi đang đăng nhập
        DaXuLy      BIT            NOT NULL CONSTRAINT DF_LienHe_DaXuLy DEFAULT 0,
        NgayXuLy    DATETIME       NULL,

        CONSTRAINT FK_LienHe_KhachHang FOREIGN KEY (MaKH) REFERENCES dbo.KhachHang(MaKH)
    );

    CREATE INDEX IX_LienHe_DaXuLy_NgayGui ON dbo.LienHe (DaXuLy, NgayGui DESC);
END
GO

/* --------------------------------------------------------------------------
   2. KHÁCH HÀNG MẪU (mật khẩu Khach@123)
   -------------------------------------------------------------------------- */
DECLARE @MK VARCHAR(100) = 'C7ED651FC927ED4B22D85F530405EFB8D7234201659C772D352D9017FD154A43';

DECLARE @Khach TABLE (HoTen NVARCHAR(100), Email VARCHAR(100), SoDienThoai VARCHAR(20),
                      DiaChi NVARCHAR(255), NgayTao DATETIME);
INSERT INTO @Khach VALUES
(N'Nguyễn Thị Lan',    'lan.nguyen@mau.bonifruits.vn',  '0912000001', N'12 Trần Phú, Hà Đông, Hà Nội',        '2026-06-20'),
(N'Trần Minh Đức',     'duc.tran@mau.bonifruits.vn',    '0912000002', N'45 Quang Trung, Hà Đông, Hà Nội',     '2026-07-05'),
(N'Lê Thu Hà',         'ha.le@mau.bonifruits.vn',       '0912000003', N'8 Nguyễn Trãi, Thanh Xuân, Hà Nội',   '2026-07-28'),
(N'Phạm Quốc Huy',     'huy.pham@mau.bonifruits.vn',    '0912000004', N'102 Tô Hiệu, Hà Đông, Hà Nội',        '2026-08-15'),
(N'Vũ Ngọc Anh',       'anh.vu@mau.bonifruits.vn',      '0912000005', N'27 Lê Trọng Tấn, Hà Đông, Hà Nội',    '2026-09-03'),
(N'Đỗ Thanh Hương',    'huong.do@mau.bonifruits.vn',    '0912000006', N'5 Văn Phú, Hà Đông, Hà Nội',          '2026-10-10'),
(N'Hoàng Văn Nam',     'nam.hoang@mau.bonifruits.vn',   '0912000007', N'66 Kiến Hưng, Hà Đông, Hà Nội',       '2026-11-02'),
(N'Bùi Khánh Linh',    'linh.bui@mau.bonifruits.vn',    '0912000008', N'19 Phùng Hưng, Hà Đông, Hà Nội',      '2026-12-01');

INSERT INTO dbo.KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen, NgayTao)
SELECT k.HoTen, k.Email, @MK, k.SoDienThoai, k.DiaChi, 1, k.NgayTao
FROM @Khach k
WHERE NOT EXISTS (SELECT 1 FROM dbo.KhachHang kh WHERE kh.Email = k.Email);
GO

/* --------------------------------------------------------------------------
   3. ĐƠN HÀNG MẪU
   -------------------------------------------------------------------------- */
IF EXISTS (SELECT 1 FROM dbo.DonHang WHERE GhiChu = N'[Dữ liệu mẫu]')
BEGIN
    PRINT N'Đã có đơn hàng mẫu, bỏ qua phần 3 và 4.';
END
ELSE
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    DECLARE @Ngay DATE = '2026-07-01';
    DECLARE @HomNay DATE = CAST(GETDATE() AS DATE);
    DECLARE @SoDonToiDa INT, @SoDon INT, @i INT, @SoMon INT, @Rand INT, @CachDay INT;
    DECLARE @MaKH INT, @HoTen NVARCHAR(100), @Sdt VARCHAR(20), @DiaChi NVARCHAR(255);
    DECLARE @MaDH INT, @TamTinh DECIMAL(18, 2), @Phi DECIMAL(18, 2);
    DECLARE @TrangThai NVARCHAR(50), @PhuongThuc NVARCHAR(50), @DaThanhToan BIT, @NgayDat DATETIME;

    WHILE @Ngay < @HomNay
    BEGIN
        -- Tháng càng về sau càng nhiều đơn (tháng 7: 0-1 đơn/ngày ... tháng 12: 0-3 đơn/ngày), cuối tuần thêm 1
        SET @SoDonToiDa = 2 + DATEDIFF(MONTH, '2026-07-01', @Ngay) / 2;
        SET @SoDon = ABS(CHECKSUM(NEWID())) % @SoDonToiDa;
        -- 01/01/1900 là thứ Hai -> phần dư 5 = thứ Bảy, 6 = Chủ nhật (không phụ thuộc cài đặt DATEFIRST)
        IF DATEDIFF(DAY, '19000101', @Ngay) % 7 IN (5, 6) SET @SoDon = @SoDon + 1;

        SET @CachDay = DATEDIFF(DAY, @Ngay, @HomNay);
        SET @i = 0;

        WHILE @i < @SoDon
        BEGIN
            -- Khách mẫu đã đăng ký trước ngày đặt
            SELECT TOP 1 @MaKH = MaKH, @HoTen = HoTen, @Sdt = SoDienThoai, @DiaChi = DiaChi
            FROM dbo.KhachHang
            WHERE Email LIKE '%@mau.bonifruits.vn' AND NgayTao <= @Ngay
            ORDER BY NEWID();

            IF @MaKH IS NOT NULL
            BEGIN
                -- Giờ đặt ngẫu nhiên từ 8:00 đến 21:00
                SET @NgayDat = DATEADD(MINUTE, 480 + ABS(CHECKSUM(NEWID())) % 780, CAST(@Ngay AS DATETIME));

                -- Trạng thái: đơn cũ hơn 3 ngày phần lớn đã giao, khoảng 10% bị hủy
                SET @Rand = ABS(CHECKSUM(NEWID())) % 100;
                IF @CachDay > 3
                    SET @TrangThai = CASE WHEN @Rand < 90 THEN N'Đã giao' ELSE N'Đã hủy' END;
                ELSE
                    SET @TrangThai = CASE WHEN @Rand < 40 THEN N'Chờ xác nhận'
                                          WHEN @Rand < 75 THEN N'Đang giao'
                                          ELSE N'Đã giao' END;

                SET @PhuongThuc = CASE WHEN ABS(CHECKSUM(NEWID())) % 100 < 60 THEN N'COD' ELSE N'Chuyển khoản' END;
                SET @DaThanhToan = CASE WHEN @TrangThai = N'Đã giao' THEN 1
                                        WHEN @TrangThai = N'Đã hủy' THEN 0
                                        WHEN @PhuongThuc = N'Chuyển khoản' AND ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 1
                                        ELSE 0 END;

                INSERT INTO dbo.DonHang (MaKH, NgayDat, TamTinh, PhiGiaoHang, GiamGia, TongTien, TrangThai,
                                         TenNguoiNhan, SoDienThoai, DiaChiGiao, GhiChu, PhuongThucTT, DaThanhToan, NgayCapNhat)
                VALUES (@MaKH, @NgayDat, 0, 0, 0, 0, @TrangThai,
                        @HoTen, @Sdt, @DiaChi, N'[Dữ liệu mẫu]', @PhuongThuc, @DaThanhToan,
                        CASE WHEN @TrangThai = N'Chờ xác nhận' THEN NULL ELSE DATEADD(HOUR, 3, @NgayDat) END);

                SET @MaDH = SCOPE_IDENTITY();

                -- 1-3 sản phẩm khác nhau, mỗi món 1-2 đơn vị, giá lấy theo giá hiện tại
                SET @SoMon = 1 + ABS(CHECKSUM(NEWID())) % 3;
                INSERT INTO dbo.ChiTietDonHang (MaDH, MaSP, SoLuong, DonGia)
                SELECT TOP (@SoMon) @MaDH, MaSP, 1 + ABS(CHECKSUM(NEWID())) % 2, DonGia
                FROM dbo.SanPham
                WHERE TrangThai = 1
                ORDER BY NEWID();

                -- Tạm tính, phí giao, tổng tiền: cùng quy tắc với Helpers/QuyTacDonHang.cs
                SELECT @TamTinh = SUM(SoLuong * DonGia) FROM dbo.ChiTietDonHang WHERE MaDH = @MaDH;
                SET @Phi = CASE WHEN @TamTinh >= 500000 THEN 0 ELSE 30000 END;

                UPDATE dbo.DonHang
                SET TamTinh = @TamTinh, PhiGiaoHang = @Phi, TongTien = @TamTinh + @Phi
                WHERE MaDH = @MaDH;
            END

            SET @MaKH = NULL;
            SET @i = @i + 1;
        END

        SET @Ngay = DATEADD(DAY, 1, @Ngay);
    END

    /* ----------------------------------------------------------------------
       4. ĐÁNH GIÁ MẪU: khoảng 1/3 cặp (khách, sản phẩm) đã giao có đánh giá
          (mỗi khách chỉ đánh giá 1 lần mỗi sản phẩm - ràng buộc UQ_DanhGia_SP_KH)
       ---------------------------------------------------------------------- */
    DECLARE @NhanXet TABLE (STT INT IDENTITY(0,1), SoSao TINYINT, NoiDung NVARCHAR(200));
    INSERT INTO @NhanXet (SoSao, NoiDung) VALUES
    (5, N'Quả tươi, cắt đẹp, giao đúng giờ. Sẽ ủng hộ tiếp!'),
    (5, N'Đặt làm quà sinh nhật, người nhận rất thích.'),
    (5, N'Đóng gói cẩn thận, shop tư vấn nhiệt tình.'),
    (4, N'Quả ngon, giá hơi cao một chút nhưng xứng đáng.'),
    (5, N'Hộp quà sang, hợp đi biếu.'),
    (4, N'Giao nhanh, quả ngọt. Lần sau mong có thêm mẫu hộp nhỏ.'),
    (3, N'Quả ổn nhưng giao muộn hơn hẹn khoảng 30 phút.'),
    (5, N'Nước ép tươi, không quá ngọt, rất hợp khẩu vị.');

    INSERT INTO dbo.DanhGia (MaSP, MaKH, SoSao, NoiDung, NgayDanhGia, HienThi)
    SELECT x.MaSP, x.MaKH, nx.SoSao, nx.NoiDung, DATEADD(DAY, 1, x.NgayGiao), 1
    FROM (
        SELECT ct.MaSP, dh.MaKH, MAX(dh.NgayDat) AS NgayGiao,
               ABS(CHECKSUM(NEWID())) % 100 AS R
        FROM dbo.ChiTietDonHang ct
        INNER JOIN dbo.DonHang dh ON dh.MaDH = ct.MaDH
        WHERE dh.GhiChu = N'[Dữ liệu mẫu]' AND dh.TrangThai = N'Đã giao'
        GROUP BY ct.MaSP, dh.MaKH
    ) x
    CROSS APPLY (SELECT SoSao, NoiDung FROM @NhanXet WHERE STT = (x.MaSP + x.MaKH) % 8) nx
    WHERE x.R < 33
      AND NOT EXISTS (SELECT 1 FROM dbo.DanhGia dg WHERE dg.MaSP = x.MaSP AND dg.MaKH = x.MaKH);

    COMMIT TRANSACTION;
    SET NOCOUNT OFF;
END
GO

/* --------------------------------------------------------------------------
   5. LIÊN HỆ MẪU
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM dbo.LienHe WHERE Email LIKE '%@mau.bonifruits.vn')
    INSERT INTO dbo.LienHe (HoTen, SoDienThoai, Email, ChuDe, NoiDung, NgayGui, DaXuLy, NgayXuLy) VALUES
    (N'Trần Minh Đức', '0912000002', 'duc.tran@mau.bonifruits.vn', N'Đặt giỏ quà / quà doanh nghiệp',
     N'Công ty mình cần 20 giỏ quà Tết khoảng 800.000đ/giỏ, giao trước 20 tháng Chạp. Shop báo giá giúp mình nhé.',
     DATEADD(DAY, -2, GETDATE()), 0, NULL),
    (N'Lê Thu Hà', '0912000003', 'ha.le@mau.bonifruits.vn', N'Hỏi về sản phẩm',
     N'Fruit box có giao trong ngày không ạ? Mình muốn đặt lúc 9h sáng, nhận trước 11h.',
     DATEADD(DAY, -5, GETDATE()), 1, DATEADD(DAY, -5, GETDATE()));
GO

/* --------------------------------------------------------------------------
   KIỂM TRA
   -------------------------------------------------------------------------- */
SELECT FORMAT(NgayDat, 'MM/yyyy') AS Thang,
       COUNT(*) AS SoDon,
       SUM(CASE WHEN TrangThai = N'Đã giao' THEN TongTien ELSE 0 END) AS DoanhThu
FROM dbo.DonHang
WHERE GhiChu = N'[Dữ liệu mẫu]'
GROUP BY FORMAT(NgayDat, 'MM/yyyy'), YEAR(NgayDat), MONTH(NgayDat)
ORDER BY YEAR(NgayDat), MONTH(NgayDat);

SELECT COUNT(*) AS SoDanhGiaMau FROM dbo.DanhGia dg
INNER JOIN dbo.KhachHang kh ON kh.MaKH = dg.MaKH WHERE kh.Email LIKE '%@mau.bonifruits.vn';
GO

/* --------------------------------------------------------------------------
   6. XÓA TOÀN BỘ DỮ LIỆU MẪU (bỏ chú thích /* */ rồi chạy riêng đoạn này)
   --------------------------------------------------------------------------
BEGIN TRANSACTION;
DELETE ct FROM dbo.ChiTietDonHang ct INNER JOIN dbo.DonHang dh ON dh.MaDH = ct.MaDH WHERE dh.GhiChu = N'[Dữ liệu mẫu]';
DELETE FROM dbo.DonHang WHERE GhiChu = N'[Dữ liệu mẫu]';
DELETE dg FROM dbo.DanhGia dg INNER JOIN dbo.KhachHang kh ON kh.MaKH = dg.MaKH WHERE kh.Email LIKE '%@mau.bonifruits.vn';
DELETE FROM dbo.LienHe WHERE Email LIKE '%@mau.bonifruits.vn';
DELETE FROM dbo.KhachHang WHERE Email LIKE '%@mau.bonifruits.vn'
    AND MaKH NOT IN (SELECT MaKH FROM dbo.DonHang) AND MaKH NOT IN (SELECT MaKH FROM dbo.DanhGia);
COMMIT TRANSACTION;
*/
