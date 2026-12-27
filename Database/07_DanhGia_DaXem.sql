/* ==========================================================================
   BONI FRUITS - CỘT "ĐÃ XEM" CHO ĐÁNH GIÁ
   --------------------------------------------------------------------------
   Chạy SAU file 06. Chạy lại nhiều lần cũng không sao.
   Đánh giá 1-2 sao mà quản trị chưa xem -> hiện số đỏ ở menu Đánh giá.
   Đánh giá đã có từ trước coi như đã xem (để số đỏ bắt đầu từ 0).
   ========================================================================== */

USE TraiCayTuoi;
GO

IF COL_LENGTH('dbo.DanhGia', 'DaXem') IS NULL
BEGIN
    ALTER TABLE dbo.DanhGia
    ADD DaXem BIT NOT NULL CONSTRAINT DF_DanhGia_DaXem DEFAULT 0;
END
GO

-- Chỉ chạy lần đầu: lúc này mọi dòng đều có DaXem = 0 (giá trị mặc định vừa thêm)
IF NOT EXISTS (SELECT 1 FROM dbo.DanhGia WHERE DaXem = 1)
    UPDATE dbo.DanhGia SET DaXem = 1;
GO

SELECT COUNT(*) AS TongDanhGia,
       SUM(CASE WHEN SoSao <= 2 AND DaXem = 0 THEN 1 ELSE 0 END) AS DanhGiaXauChuaXem
FROM dbo.DanhGia;
