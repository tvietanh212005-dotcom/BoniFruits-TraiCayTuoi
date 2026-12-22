SELECT
    MaSP,
    TenSP,
    DonGia,
    SoLuong,
    HinhAnh,
    LoaiSP,
    DonVi,
    CongDung
FROM SanPham
WHERE LoaiSP = N'Nước ép'
ORDER BY MaSP;

SELECT
    TenSP,
    HinhAnh
FROM SanPham
WHERE LoaiSP = N'Nước ép';

SELECT
    MaSP,
    TenSP,
    HinhAnh,
    LoaiSP
FROM SanPham
ORDER BY MaSP;

USE TraiCayTuoi;

UPDATE SanPham
SET DonVi = N'chai'
WHERE LoaiSP = N'Nước ép';


USE TraiCayTuoi;

DELETE FROM SanPham
WHERE LoaiSP = N'Nước ép'
AND MaSP NOT IN
(
    SELECT MIN(MaSP)
    FROM SanPham
    WHERE LoaiSP = N'Nước ép'
    GROUP BY TenSP
);

SELECT MaSP, TenSP, DonGia, HinhAnh, LoaiSP, DonVi
FROM SanPham
WHERE LoaiSP = N'Nước ép'
ORDER BY MaSP;

USE TraiCayTuoi;

UPDATE SanPham
SET DonVi = N'chai'
WHERE TenSP LIKE N'Nước ép%';

SELECT MaSP, TenSP, DonGia, DonVi
FROM SanPham
WHERE TenSP LIKE N'Nước ép%'
ORDER BY MaSP;

SELECT
    MaSP,
    TenSP,
    DonGia,
    SoLuong,
    HinhAnh,
    DonVi
FROM SanPham
WHERE LoaiSP = N'Nước ép'
ORDER BY MaSP;