/* ==========================================================================
   BONI FRUITS - SẢN PHẨM GIỎ QUÀ / TRÁP QUÀ
   --------------------------------------------------------------------------
   Chạy SAU file 04_NhanVien_FruitBox.sql. Chạy lại nhiều lần cũng không sao
   (sản phẩm nào đã có tên thì bỏ qua).
   Tên và giá do nhóm tự đặt để demo; quả trong giỏ thay đổi theo mùa.
   ========================================================================== */

USE TraiCayTuoi;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc WHERE TenDM = N'Giỏ quà - Tráp quà')
    INSERT INTO dbo.DanhMuc (TenDM, ThuTu) VALUES (N'Giỏ quà - Tráp quà', 2);
GO

DECLARE @MaDM INT = (SELECT MaDM FROM dbo.DanhMuc WHERE TenDM = N'Giỏ quà - Tráp quà');

DECLARE @SP TABLE (TenSP NVARCHAR(100), MoTa NVARCHAR(500), DonGia DECIMAL(18, 2),
                   SoLuong INT, HinhAnh NVARCHAR(255), DonVi NVARCHAR(50), CongDung NVARCHAR(1000));

INSERT INTO @SP VALUES
(N'Giỏ hoa quả kết hợp hoa tươi',
 N'Giỏ quà lớn kết hợp trái cây nhập khẩu (nho mẫu đơn, táo, lê, kiwi, cam) với hoa cẩm chướng, hoa hồng và cát tường, quây voan hồng.',
 1500000, 5, N'gio-hoa-qua-hoa-tuoi.jpg', N'giỏ',
 N'Mẫu sang trọng nhất của cửa hàng, hợp mừng khai trương, sinh nhật, kỷ niệm hoặc tặng đối tác. Nên đặt trước 1 ngày.'),

(N'Giỏ quà cao cấp nơ xanh lá',
 N'Giỏ lớn gồm nho mẫu đơn, lê Hàn Quốc, kiwi vàng, táo đỏ, táo xanh và cam, quây lưới xanh, thắt nơ lớn.',
 1200000, 8, N'gio-qua-cao-cap-xanh-la.jpg', N'giỏ',
 N'Hợp biếu tặng người lớn, thăm hỏi, quà Tết hoặc quà doanh nghiệp. Có thể thay quả theo mùa và theo ngân sách.'),

(N'Giỏ quà nho mẫu đơn - lê - táo',
 N'Giỏ quây lưới kem gồm nho mẫu đơn, lê Hàn Quốc, cam, táo New Zealand, thắt nơ ruy băng.',
 890000, 10, N'gio-qua-nho-le-tao.jpg', N'giỏ',
 N'Quả nhập khẩu tuyển chọn, xếp gọn đẹp, hợp tặng sinh nhật, tân gia hoặc thăm người ốm.'),

(N'Giỏ quà dưa lưới - cam vàng',
 N'Giỏ quây lưới vàng cam gồm dưa lưới, cam buộc dây trang trí và nho mẫu đơn, thắt nơ nâu.',
 850000, 10, N'gio-qua-dua-luoi-cam.jpg', N'giỏ',
 N'Tông vàng cam rực rỡ, mang ý nghĩa may mắn, hợp mừng tân gia, khai trương và quà Tết.'),

(N'Giỏ quà trắng kem',
 N'Giỏ quây lưới trắng kem gồm nho mẫu đơn, kiwi vàng, cam, táo và lê, thắt nơ trắng.',
 790000, 10, N'gio-qua-trang-kem.jpg', N'giỏ',
 N'Tông màu nhẹ nhàng, lịch sự, hợp thăm hỏi, cảm ơn hoặc dâng lễ.'),

(N'Giỏ quà hồng pastel',
 N'Giỏ quây lưới hồng pastel gồm nho mẫu đơn, kiwi, cam và lê, thắt nơ hồng.',
 750000, 10, N'gio-qua-hong-pastel.jpg', N'giỏ',
 N'Màu hồng nhẹ nhàng, hợp tặng mẹ, tặng cô giáo, sinh nhật bạn gái hoặc ngày 8/3, 20/10.'),

(N'Giỏ quà nho mẫu đơn - cam xanh lá',
 N'Giỏ nhỏ quây lưới xanh lá gồm nho mẫu đơn và cam, trang trí hoa cúc trắng.',
 690000, 10, N'gio-qua-nho-cam-xanh-la.jpg', N'giỏ',
 N'Mẫu giỏ nhỏ gọn, dễ cầm, hợp đi thăm hỏi hoặc làm quà cảm ơn.'),

(N'Giỏ quà nho mẫu đơn - cam nơ nâu',
 N'Giỏ nhỏ quây lưới vàng kem gồm nho mẫu đơn và cam, quai bọc nâu, thắt nơ nâu.',
 650000, 10, N'gio-qua-nho-cam-no-nau.jpg', N'giỏ',
 N'Giá vừa phải mà vẫn trang trọng, hợp quà thăm hỏi, quà biếu cuối năm.'),

(N'Hộp quà Always By Your Side',
 N'Hộp gỗ kraft thắt nơ nâu "Always By Your Side" gồm lê vàng, nho đỏ và táo New Zealand.',
 590000, 10, N'hop-qua-always-by-your-side.jpg', N'hộp',
 N'Dạng hộp chữ nhật dễ mang, hợp tặng người thân, bạn bè hoặc đồng nghiệp.'),

(N'Tráp quà tri ân thầy cô',
 N'Tráp kraft 6 ô gồm nho mẫu đơn, táo Envy, cam, kiwi, kèm thiệp "Ơn thầy cô" và hoa cúc trang trí.',
 550000, 10, N'trap-qua-tri-an.jpg', N'tráp',
 N'Mẫu tri ân dịp 20/11, có thể đổi thiệp theo dịp (sinh nhật, cảm ơn, chúc mừng) và thêm nắp trong thắt nơ.'),

(N'Hộp quà táo đỏ 8 quả',
 N'Hộp quà đỏ kèm túi xách gồm 8 quả táo đỏ nhập khẩu loại to, lót cỏ trang trí.',
 459000, 10, N'hop-qua-tao-do.jpg', N'hộp',
 N'Màu đỏ may mắn, hợp quà Tết, quà biếu và quà doanh nghiệp số lượng lớn.'),

(N'Hộp quà Thank you hồng',
 N'Hộp giấy hồng "Thank you" 4 ô gồm lê Hàn Quốc, táo, cam vàng và nho mẫu đơn, lót giấy nhún.',
 450000, 10, N'hop-qua-thank-you.jpg', N'hộp',
 N'Hộp nhỏ xinh để nói lời cảm ơn, hợp tặng đồng nghiệp, khách hàng hoặc bạn bè.');

INSERT INTO dbo.SanPham (TenSP, MoTa, DonGia, SoLuong, HinhAnh, TrangThai, DonVi, CongDung, MaDM, XuatXu)
SELECT s.TenSP, s.MoTa, s.DonGia, s.SoLuong, s.HinhAnh, 1, s.DonVi, s.CongDung, @MaDM, N'Đóng giỏ tại cửa hàng'
FROM @SP s
WHERE NOT EXISTS (SELECT 1 FROM dbo.SanPham sp WHERE sp.TenSP = s.TenSP);
GO

/* KIỂM TRA: phải ra 12 dòng */
SELECT sp.MaSP, sp.TenSP, sp.DonGia, sp.DonVi, sp.HinhAnh
FROM dbo.SanPham sp
INNER JOIN dbo.DanhMuc dm ON dm.MaDM = sp.MaDM
WHERE dm.TenDM = N'Giỏ quà - Tráp quà'
ORDER BY sp.DonGia DESC;
