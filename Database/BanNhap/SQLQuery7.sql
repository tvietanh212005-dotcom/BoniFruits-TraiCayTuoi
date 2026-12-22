USE TraiCayTuoi;
GO

ALTER TABLE SanPham
ADD DonVi NVARCHAR(50) NULL;

ALTER TABLE SanPham
ADD CongDung NVARCHAR(1000) NULL;
GO

SELECT *
FROM SanPham;

USE TraiCayTuoi;

UPDATE SanPham
SET CongDung = N'• Bổ sung vitamin C và nước cho cơ thể.
• Có các chất chống oxy hóa tự nhiên.
• Hương vị tươi mát, phù hợp dùng trong ngày.'
WHERE TenSP = N'Nước ép cam';


UPDATE SanPham
SET CongDung = N'• Cung cấp vitamin C và một số dưỡng chất từ dứa.
• Có hương vị thơm, chua ngọt tự nhiên.
• Thích hợp dùng lạnh trong ngày.'
WHERE TenSP = N'Nước ép dứa';


UPDATE SanPham
SET CongDung = N'• Bổ sung nước và một số vitamin từ dưa hấu.
• Hương vị ngọt mát, dễ uống.
• Phù hợp sử dụng để bổ sung nước trong ngày.'
WHERE TenSP = N'Nước ép dưa hấu';


UPDATE SanPham
SET CongDung = N'• Cung cấp vitamin và các chất chống oxy hóa tự nhiên.
• Hương vị thơm nhẹ, ngọt tự nhiên.
• Phù hợp dùng vào bữa sáng hoặc trong ngày.'
WHERE TenSP = N'Nước ép táo';


UPDATE SanPham
SET CongDung = N'• Bổ sung vitamin C và các dưỡng chất từ ổi.
• Hương vị thơm, dễ uống.
• Phù hợp sử dụng trong ngày.'
WHERE TenSP = N'Nước ép ổi';


UPDATE SanPham
SET CongDung = N'• Cung cấp beta-carotene và một số vitamin từ cà rốt.
• Hương vị tự nhiên, dễ kết hợp với các loại nước ép khác.
• Phù hợp sử dụng trong chế độ ăn uống đa dạng.'
WHERE TenSP = N'Nước ép cà rốt';


UPDATE SanPham
SET CongDung = N'• Bổ sung nước và một số dưỡng chất từ cần tây.
• Hương vị thanh nhẹ.
• Có thể dùng kết hợp với các loại rau củ và trái cây khác.'
WHERE TenSP = N'Nước ép cần tây';


UPDATE SanPham
SET CongDung = N'• Cung cấp các chất chống oxy hóa tự nhiên.
• Có vitamin và khoáng chất từ quả lựu.
• Hương vị chua ngọt đặc trưng, dễ uống.'
WHERE TenSP = N'Nước ép lựu';


UPDATE SanPham
SET CongDung = N'• Bổ sung vitamin C và nước.
• Hương vị chua ngọt, thơm tự nhiên.
• Phù hợp dùng giải khát trong ngày.'
WHERE TenSP = N'Nước ép chanh dây';


UPDATE SanPham
SET CongDung = N'• Kết hợp dưỡng chất từ cam và cà rốt.
• Bổ sung vitamin C và beta-carotene.
• Hương vị thơm ngon, dễ uống.'
WHERE TenSP = N'Nước ép cam cà rốt';