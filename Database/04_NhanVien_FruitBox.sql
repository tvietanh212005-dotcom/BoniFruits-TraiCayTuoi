/* ==========================================================================
   BONI FRUITS - CẬP NHẬT CƠ SỞ DỮ LIỆU: NHÂN VIÊN + SẢN PHẨM FRUIT BOX
   --------------------------------------------------------------------------
   Chạy SAU file 03_CapNhat_GiaiDoan4.sql. Chạy lại nhiều lần cũng không sao.

   Nội dung:
     1. Thêm vai trò Nhân viên: Quyen 0 = quản trị viên, 1 = khách hàng, 2 = nhân viên
     2. Tài khoản nhân viên mẫu: nhanvien@bonifruits.vn / NhanVien@123
     3. 9 sản phẩm Fruit box (ảnh đã có trong thư mục Images)
   ========================================================================== */

USE TraiCayTuoi;
GO

/* --------------------------------------------------------------------------
   1. RÀNG BUỘC QUYỀN: chỉ nhận 0, 1, 2
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_KhachHang_Quyen')
    ALTER TABLE dbo.KhachHang
    ADD CONSTRAINT CK_KhachHang_Quyen CHECK (Quyen IN (0, 1, 2));
GO

/* --------------------------------------------------------------------------
   2. TÀI KHOẢN NHÂN VIÊN MẪU (mật khẩu NhanVien@123, đã mã hóa SHA-256)
      Tài khoản thật: quản trị viên tự cấp ở trang Quản trị > Nhân viên.
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM dbo.KhachHang WHERE Email = 'nhanvien@bonifruits.vn')
    INSERT INTO dbo.KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen)
    VALUES (N'Nhân viên cửa hàng', 'nhanvien@bonifruits.vn',
            '9C1BCD468B0D33338E9611CDEC914A3EDD305018DFAFFA6E1A322CBE5839605D',
            NULL, NULL, 2);
GO

/* --------------------------------------------------------------------------
   3. SẢN PHẨM FRUIT BOX
      Danh mục được tạo lại nếu chưa chạy file 03 (an toàn khi chạy lại).
      Thêm theo tên: sản phẩm nào đã có thì bỏ qua, không tạo trùng.
   -------------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Trái cây cắt sẵn & Fruit box')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Trái cây cắt sẵn & Fruit box', 1);
GO

DECLARE @MaDM INT = (SELECT MaDM FROM dbo.DanhMuc WHERE TenDM = N'Trái cây cắt sẵn & Fruit box');

DECLARE @SP TABLE (TenSP NVARCHAR(100), MoTa NVARCHAR(500), DonGia DECIMAL(18, 2),
                   SoLuong INT, HinhAnh NVARCHAR(255), DonVi NVARCHAR(50), CongDung NVARCHAR(1000));

INSERT INTO @SP VALUES
(N'Hộp quà Fruitbox 4 ô Just for you',
 N'Hộp nắp trong thắt nơ "Just for you" gồm 4 ô: xoài, dưa hấu tạo hình hoa, nho xanh cắt hoa và táo đỏ.',
 169000, 20, N'fruitbox-4o-qua-tang.jpg', N'hộp',
 N'Trái cây cắt trong ngày, rửa sạch và xếp sẵn, mở nắp là ăn được ngay. Hợp làm quà sinh nhật, quà cảm ơn hoặc thăm hỏi.'),

(N'Fruitbox 4 ô Doraemon',
 N'Hộp 4 ô: táo đỏ, dưa vàng, nho xanh cắt hoa và dưa hấu dập hình Doraemon, các bé rất thích.',
 139000, 20, N'fruitbox-4o-doraemon.jpg', N'hộp',
 N'Trái cây tươi cắt sẵn, tiện mang đi học, đi làm hoặc dùng cho buổi tiệc nhỏ của bé.'),

(N'Fruitbox 4 ô Xoài - Dưa hấu - Nho - Táo',
 N'Hộp 4 ô gồm xoài chín, dưa hấu tạo hình hoa, nho xanh và táo đỏ, trang trí hoa cúc nhỏ.',
 139000, 20, N'fruitbox-4o-xoai-dua-hau.jpg', N'hộp',
 N'Kết hợp vị ngọt của xoài, mát của dưa hấu và giòn của táo, nho. Dùng ngay trong ngày để ngon nhất.'),

(N'Fruitbox 4 ô Lê - Dưa vàng - Dưa hấu - Nho',
 N'Hộp 4 ô thanh mát: lê, dưa vàng, dưa hấu và nho xanh cắt hoa.',
 129000, 20, N'fruitbox-4o-le-dua-vang.jpg', N'hộp',
 N'Các loại quả nhiều nước, vị ngọt nhẹ, hợp dùng sau bữa ăn hoặc những ngày nóng.'),

(N'Hộp quà Fruitbox Bưởi đỏ',
 N'Hộp nắp trong thắt nơ "Just for you": bưởi đỏ tách múi, dưa vàng, xoài và nho xanh.',
 159000, 20, N'fruitbox-buoi-do.jpg', N'hộp',
 N'Bưởi đỏ đã bóc sẵn từng múi, không cần gọt. Hợp làm quà tặng nhỏ hoặc mang đến văn phòng.'),

(N'Hộp quà Fruitbox 9 ô Just for you',
 N'Hộp lớn 9 ô nắp trong, thắt nơ, có nhãn cửa hàng: dưa vàng, dưa hấu, thanh long đỏ, táo, cam, nho đỏ, nho xanh, xoài và trái cây theo mùa.',
 349000, 15, N'fruitbox-9o-qua-tang.jpg', N'hộp',
 N'Đủ cho 4-6 người dùng. Hợp làm quà biếu, quà sự kiện, tiếp khách hoặc liên hoan văn phòng.'),

(N'Fruitbox 9 ô',
 N'Hộp 9 ô gồm 9 loại trái cây cắt sẵn: dưa vàng, dưa hấu, thanh long đỏ, táo, cam, nho đỏ, nho xanh, xoài và trái cây theo mùa.',
 299000, 15, N'fruitbox-9o.jpg', N'hộp',
 N'Nhiều loại quả trong một hộp, đủ cho 4-6 người. Hợp cho tiệc nhỏ, họp nhóm hoặc gia đình.'),

(N'Fruitbox 4 ô Thanh long - Dưa lê - Dưa vàng - Dưa hấu',
 N'Hộp 4 ô: thanh long đỏ tạo hình hoa, dưa lê, dưa vàng và dưa hấu dập hình Doraemon.',
 139000, 20, N'fruitbox-4o-thanh-long.jpg', N'hộp',
 N'Các loại dưa mát, ít chua, kèm thanh long đỏ nhiều chất xơ. Dùng ngay trong ngày để ngon nhất.'),

(N'Khay trái cây mix 3 loại',
 N'Khay giấy gồm dưa vàng, thanh long đỏ và nho đỏ, phần vừa cho 1-2 người.',
 59000, 30, N'khay-trai-cay-mix.jpg', N'khay',
 N'Phần ăn nhỏ gọn, giá dễ chịu, hợp ăn xế hoặc tráng miệng sau bữa trưa.');

INSERT INTO dbo.SanPham (TenSP, MoTa, DonGia, SoLuong, HinhAnh, TrangThai, DonVi, CongDung, MaDM, XuatXu)
SELECT s.TenSP, s.MoTa, s.DonGia, s.SoLuong, s.HinhAnh, 1, s.DonVi, s.CongDung, @MaDM, N'Cắt trong ngày'
FROM @SP s
WHERE NOT EXISTS (SELECT 1 FROM dbo.SanPham sp WHERE sp.TenSP = s.TenSP);
GO

/* --------------------------------------------------------------------------
   KIỂM TRA
   -------------------------------------------------------------------------- */
SELECT MaKH, HoTen, Email, Quyen FROM dbo.KhachHang WHERE Quyen IN (0, 2);

SELECT sp.MaSP, sp.TenSP, sp.DonGia, sp.DonVi, sp.HinhAnh
FROM dbo.SanPham sp
INNER JOIN dbo.DanhMuc dm ON dm.MaDM = sp.MaDM
WHERE dm.TenDM = N'Trái cây cắt sẵn & Fruit box'
ORDER BY sp.MaSP;
