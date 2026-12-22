INSERT INTO SanPham
(
    TenSP,
    MoTa,
    DonGia,
    SoLuong,
    HinhAnh,
    LoaiSP,
    TrangThai,
    DonVi,
    CongDung
)
VALUES
(
N'Nước ép cam',
N'Nước ép cam tươi, hương vị tự nhiên.',
45000,
50,
N'nuoc-ep-cam.jpg',
N'Nước ép',
1,
N'Chai',
N'Cung cấp vitamin C và một số chất dinh dưỡng từ cam.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép dứa',
N'Nước ép dứa tươi, vị chua ngọt tự nhiên.',
45000,
50,
N'nuoc-ep-dua.jpg',
N'Nước ép',
1,
N'Chai',
N'Cung cấp vitamin và các chất dinh dưỡng từ dứa.'
);


INSERT INTO SanPham
VALUES
(
N'Nước ép dưa hấu',
N'Nước ép dưa hấu tươi, vị ngọt nhẹ.',
40000,
50,
N'nuoc-ep-dua-hau.jpg',
N'Nước ép',
1,
N'Chai',
N'Có hàm lượng nước cao, góp phần bổ sung nước cho cơ thể.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép táo',
N'Nước ép táo tươi với hương vị thanh nhẹ.',
45000,
50,
N'nuoc-ep-tao.jpg',
N'Nước ép',
1,
N'Chai',
N'Cung cấp một số vitamin và chất dinh dưỡng từ táo.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép ổi',
N'Nước ép ổi tươi, thơm và có vị chua ngọt.',
45000,
50,
N'nuoc-ep-oi.jpg',
N'Nước ép',
1,
N'Chai',
N'Ổi là nguồn cung cấp vitamin C và chất xơ.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép cà rốt',
N'Nước ép cà rốt tươi.',
40000,
50,
N'nuoc-ep-ca-rot.jpg',
N'Nước ép',
1,
N'Chai',
N'Cà rốt cung cấp beta-carotene và một số vitamin.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép cần tây',
N'Nước ép cần tây tươi.',
45000,
50,
N'nuoc-ep-can-tay.jpg',
N'Nước ép',
1,
N'Chai',
N'Cung cấp nước và một số vitamin, khoáng chất từ cần tây.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép lựu',
N'Nước ép lựu với vị chua ngọt tự nhiên.',
55000,
50,
N'nuoc-ep-luu.jpg',
N'Nước ép',
1,
N'Chai',
N'Lựu cung cấp vitamin và các hợp chất chống oxy hóa tự nhiên.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép chanh dây',
N'Nước ép chanh dây thơm, vị chua ngọt.',
45000,
50,
N'nuoc-ep-chanh-day.jpg',
N'Nước ép',
1,
N'Chai',
N'Cung cấp vitamin và hương vị trái cây tự nhiên.'
);

INSERT INTO SanPham
VALUES
(
N'Nước ép cam cà rốt',
N'Hỗn hợp nước ép cam và cà rốt.',
50000,
50,
N'nuoc-ep-cam-ca-rot.jpg',
N'Nước ép',
1,
N'Chai',
N'Kết hợp nguồn vitamin và dưỡng chất từ cam và cà rốt.'
);

SELECT *
FROM SanPham
WHERE LoaiSP = N'Nước ép';

UPDATE SanPham
SET DonVi = N'Kg'
WHERE LoaiSP <> N'Nước ép';

UPDATE SanPham
SET DonVi = N'Chai'
WHERE LoaiSP = N'Nước ép';

SELECT *
FROM SanPham;

USE TraiCayTuoi;

SELECT *
FROM SanPham
ORDER BY MaSP;

USE TraiCayTuoi;

UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, chất xơ và các hợp chất chống oxy hóa. Phù hợp để bổ sung trái cây vào chế độ ăn hằng ngày.'
WHERE TenSP = N'Táo Mỹ';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Giàu vitamin C và các hợp chất thực vật. Cam có vị ngọt thanh, mọng nước và phù hợp dùng trực tiếp hoặc chế biến thành nước ép.'
WHERE TenSP = N'Cam Úc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, folate và các chất chống oxy hóa. Xoài có vị ngọt tự nhiên và thích hợp dùng làm món tráng miệng hoặc sinh tố.'
WHERE TenSP = N'Xoài Cát';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp chất xơ, vitamin C và vitamin K cùng nhiều hợp chất thực vật. Nho có thể dùng trực tiếp hoặc chế biến thành nước ép.'
WHERE TenSP = N'Nho Mỹ';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Giàu vitamin C, chất xơ và các hợp chất chống oxy hóa. Dâu tây có vị chua ngọt và thích hợp dùng trực tiếp hoặc chế biến thành đồ uống.'
WHERE TenSP = N'Dâu Tây';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Dưa hấu chứa nhiều nước, góp phần bổ sung lượng chất lỏng trong chế độ ăn và cung cấp một số vitamin cùng hợp chất thực vật.'
WHERE TenSP = N'Dưa Hấu';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C và các hợp chất thực vật. Thanh long có vị thanh mát và hàm lượng nước tương đối cao.'
WHERE TenSP = N'Thanh Long';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Sầu riêng cung cấp năng lượng, chất xơ, kali và một số vitamin, khoáng chất. Có hương vị đặc trưng và thường được dùng trực tiếp.'
WHERE TenSP = N'Sầu Riêng Ri6';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Măng cụt cung cấp vitamin C, chất xơ và các hợp chất thực vật. Quả có vị ngọt dịu, thích hợp dùng trực tiếp.'
WHERE TenSP = N'Măng Cụt';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, nước và một số khoáng chất. Chôm chôm có vị ngọt, mọng nước và thích hợp dùng trực tiếp.'
WHERE TenSP = N'Chôm Chôm';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, chất xơ và các hợp chất thực vật. Nhãn có vị ngọt tự nhiên và thường được dùng như món tráng miệng.'
WHERE TenSP = N'Nhãn Lồng';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C và một số chất chống oxy hóa. Vải thiều có vị ngọt thơm, mọng nước và phù hợp dùng trực tiếp.'
WHERE TenSP = N'Vải Thiều';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, chất xơ và một số hợp chất thực vật. Bưởi có vị thanh, mọng nước và thích hợp dùng trực tiếp.'
WHERE TenSP = N'Bưởi Da Xanh';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, chất xơ và các vitamin, khoáng chất khác. Mít có vị ngọt đậm và thường được dùng trực tiếp.'
WHERE TenSP = N'Mít Thái';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Chuối cung cấp carbohydrate, chất xơ và kali. Đây là loại quả tiện lợi, phù hợp dùng trong các bữa ăn nhẹ.'
WHERE TenSP = N'Chuối Việt Nam';


UPDATE SanPham
SET
    DonVi = N'quả',
    CongDung = N'Nước dừa tự nhiên cung cấp nước và một số chất điện giải như kali. Dừa xiêm thường được sử dụng như một loại đồ uống giải khát.'
WHERE TenSP = N'Dừa Xiêm';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp chất xơ, vitamin C và các hợp chất thực vật. Táo có vị ngọt thanh và phù hợp dùng trực tiếp.'
WHERE TenSP = N'Táo Trung Quốc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp chất xơ, vitamin C và một số hợp chất thực vật. Lê có hàm lượng nước cao và vị ngọt thanh.'
WHERE TenSP = N'Lê Trung Quốc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, nước và các hợp chất thực vật. Quýt có vị ngọt thanh, thơm và dễ sử dụng.'
WHERE TenSP = N'Quýt Trung Quốc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Giàu chất xơ và cung cấp vitamin C cùng các hợp chất thực vật. Táo Envy có vị ngọt, giòn và thơm.'
WHERE TenSP = N'Táo Envy Mỹ';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, vitamin K, chất xơ và các hợp chất chống oxy hóa đặc trưng của nhóm quả mọng.'
WHERE TenSP = N'Việt Quất Mỹ';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, vitamin K, chất xơ và các hợp chất thực vật. Nho không hạt thuận tiện để dùng trực tiếp.'
WHERE TenSP = N'Nho Không Hạt Mỹ';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, kali và các hợp chất chống oxy hóa. Cherry có vị chua ngọt đặc trưng và thích hợp dùng trực tiếp.'
WHERE TenSP = N'Cherry Úc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, vitamin K và các hợp chất thực vật. Nho xanh có vị ngọt thanh và mọng nước.'
WHERE TenSP = N'Nho Xanh Úc';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Kiwi giàu vitamin C và cung cấp chất xơ, kali cùng nhiều hợp chất thực vật. Có vị chua ngọt đặc trưng.'
WHERE TenSP = N'Kiwi New Zealand';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp chất xơ, vitamin C và các hợp chất thực vật. Táo New Zealand có vị giòn, ngọt thanh và thơm.'
WHERE TenSP = N'Táo New Zealand';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C và các hợp chất thực vật. Cam Nam Phi có vị ngọt thanh, nhiều nước và phù hợp dùng trực tiếp hoặc làm nước ép.'
WHERE TenSP = N'Cam Nam Phi';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Cung cấp vitamin C, vitamin K, chất xơ và các hợp chất thực vật. Nho Nam Phi có vị ngọt và mọng nước.'
WHERE TenSP = N'Nho Nam Phi';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Sầu riêng cung cấp năng lượng, chất xơ, kali và một số vitamin, khoáng chất. Sầu riêng Thái có hương vị đậm đặc trưng.'
WHERE TenSP = N'Sầu Riêng Thái';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Măng cụt cung cấp vitamin C, chất xơ và các hợp chất thực vật. Có vị ngọt dịu, mọng nước và phù hợp dùng trực tiếp.'
WHERE TenSP = N'Măng Cụt Thái';


UPDATE SanPham
SET
    DonVi = N'kg',
    CongDung = N'Me cung cấp một số khoáng chất và hợp chất thực vật. Có vị chua đặc trưng, thường được sử dụng trong đồ uống và món ăn.'
WHERE TenSP = N'Me Thái';


UPDATE SanPham
SET
    DonVi = N'quả',
    CongDung = N'Nước dừa cung cấp nước và một số chất điện giải như kali. Dừa non có vị thanh mát và thường được dùng trực tiếp.'
WHERE TenSP = N'Dừa Non Thái';

SELECT MaSP, TenSP, DonVi, CongDung
FROM SanPham
ORDER BY MaSP;

USE TraiCayTuoi;

INSERT INTO SanPham
(
    TenSP,
    MoTa,
    DonGia,
    SoLuong,
    HinhAnh,
    LoaiSP,
    TrangThai,
    DonVi,
    CongDung
)
VALUES
(
    N'Nước ép cam',
    N'Nước ép cam tươi, vị ngọt thanh và thơm tự nhiên.',
    45000,
    50,
    N'nuoc-ep-cam.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cung cấp vitamin C và các hợp chất thực vật từ cam. Thích hợp dùng như một thức uống trái cây trong chế độ ăn hằng ngày.'
),
(
    N'Nước ép dứa',
    N'Nước ép dứa tươi với hương thơm đặc trưng và vị chua ngọt tự nhiên.',
    45000,
    50,
    N'nuoc-ep-dua.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cung cấp vitamin C và các chất dinh dưỡng từ dứa. Có hương vị thơm, chua ngọt và thích hợp dùng lạnh.'
),
(
    N'Nước ép dưa hấu',
    N'Nước ép dưa hấu tươi, nhiều nước và có vị ngọt tự nhiên.',
    40000,
    50,
    N'nuoc-ep-dua-hau.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cung cấp nước và một số vitamin, hợp chất thực vật từ dưa hấu. Phù hợp dùng như thức uống giải khát.'
),
(
    N'Nước ép táo',
    N'Nước ép táo có vị ngọt thanh, thơm nhẹ và dễ uống.',
    45000,
    50,
    N'nuoc-ep-tao.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cung cấp một số vitamin, chất dinh dưỡng và hợp chất thực vật từ táo. Có hương vị nhẹ và dễ kết hợp trong chế độ ăn.'
),
(
    N'Nước ép ổi',
    N'Nước ép ổi thơm tự nhiên, có vị ngọt thanh và giàu hương vị trái cây.',
    45000,
    50,
    N'nuoc-ep-oi.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Ổi là nguồn cung cấp vitamin C và chất xơ khi ăn nguyên quả. Nước ép ổi mang hương vị đặc trưng của ổi và phù hợp dùng như đồ uống trái cây.'
),
(
    N'Nước ép cà rốt',
    N'Nước ép cà rốt có màu cam tự nhiên, vị nhẹ và dễ kết hợp với các loại nước ép khác.',
    40000,
    50,
    N'nuoc-ep-ca-rot.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cà rốt cung cấp beta-carotene và nhiều dưỡng chất thực vật. Nước ép cà rốt có hương vị nhẹ và thường được kết hợp với trái cây.'
),
(
    N'Nước ép cần tây',
    N'Nước ép cần tây có hương vị đặc trưng, thường được kết hợp với trái cây để dễ uống hơn.',
    45000,
    50,
    N'nuoc-ep-can-tay.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Cần tây chứa nhiều nước và một số vitamin, khoáng chất cùng hợp chất thực vật. Có thể kết hợp với trái cây trong các loại nước ép.'
),
(
    N'Nước ép lựu',
    N'Nước ép lựu có màu đỏ đẹp mắt, vị chua ngọt và hương thơm đặc trưng.',
    55000,
    50,
    N'nuoc-ep-luu.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Lựu cung cấp vitamin C, vitamin K, kali và nhiều hợp chất thực vật. Nước ép lựu có hương vị chua ngọt đặc trưng.'
),
(
    N'Nước ép chanh dây',
    N'Nước ép chanh dây có vị chua thơm đặc trưng và thường được dùng lạnh.',
    45000,
    50,
    N'nuoc-ep-chanh-day.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Chanh dây cung cấp vitamin C và các hợp chất thực vật. Có hương thơm đặc trưng và vị chua tự nhiên.'
),
(
    N'Nước ép cam cà rốt',
    N'Sự kết hợp giữa cam và cà rốt tạo nên thức uống có vị ngọt thanh, màu sắc tự nhiên và hương thơm dễ uống.',
    50000,
    50,
    N'nuoc-ep-cam-ca-rot.jpg',
    N'Nước ép',
    1,
    N'chai',
    N'Kết hợp vitamin C từ cam với beta-carotene và các dưỡng chất thực vật từ cà rốt. Có hương vị hài hòa giữa trái cây và rau củ.'
);
USE TraiCayTuoi;

UPDATE SanPham
SET DonVi = N'chai'
WHERE LoaiSP = N'Nước ép';

SELECT MaSP, TenSP, DonGia, DonVi
FROM SanPham
WHERE LoaiSP = N'Nước ép'
ORDER BY MaSP;

