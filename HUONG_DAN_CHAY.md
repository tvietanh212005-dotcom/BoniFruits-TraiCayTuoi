# Hướng dẫn chạy dự án BONI FRUITS (dành cho nhóm)

Website bán trái cây **BONI FRUITS** – đồ án môn **Phát triển web nâng cao**
Giáo viên hướng dẫn: **thầy Vũ Đình Thắng**
Nhóm: Trần Việt Anh · Nguyễn Bích Ngọc · Nguyễn Duy Hoàng Phúc · Nông Văn Trường

Làm lần lượt **Bước 1 → Bước 5**. Mất khoảng 15–20 phút cho lần đầu.

---

## Cần cài sẵn

| Phần mềm | Ghi chú |
|---|---|
| **Visual Studio** bản mới (2022 cập nhật mới nhất hoặc 2026) | Khi cài, tích **ASP.NET and web development**. Dự án dùng **.NET Framework 4.7.2** và file solution dạng **.slnx** (bản Visual Studio cũ không mở được – hãy cập nhật). |
| **SQL Server Express** (2019 trở lên) | Bản miễn phí của Microsoft. |
| **SQL Server Management Studio (SSMS)** | Để chạy các file script tạo cơ sở dữ liệu. |

---

## Bước 1. Tải code về máy

1. Mở Visual Studio → **Clone a repository**.
2. **Repository location**: `https://github.com/tvietanh212005-dotcom/BoniFruits-TraiCayTuoi`
3. **Path**: chọn **một thư mục trống** (ví dụ `D:\BoniFruits`). Thư mục đã có file sẽ bị báo lỗi *"The local path is not valid"*.
4. Bấm **Clone** và chờ tải xong.

> Không dùng Visual Studio? Trên trang GitHub bấm nút xanh **Code → Download ZIP**, giải nén ra một thư mục.

---

## Bước 2. Tạo cơ sở dữ liệu (quan trọng nhất)

1. Mở **SSMS**, ô **Server name** nhập `.\SQLEXPRESS` → **Connect**.
   *Ghi lại đúng tên server bạn dùng để kết nối – cần cho Bước 3.*
2. Trong thư mục code, mở thư mục **`Database`**. Chạy **lần lượt từng file theo đúng thứ tự số**:
   cách chạy mỗi file: SSMS → **File → Open → File...** → chọn file → bấm **Execute** (F5).

| Thứ tự | File | Làm gì | Kết quả đúng |
|---|---|---|---|
| 1 | `00_TraiCayTuoi_full.sql` | Tạo CSDL `TraiCayTuoi`, các bảng, sản phẩm ban đầu | Tab **Messages** không có dòng chữ đỏ |
| 2 | `01_CapNhat_GiaiDoan1.sql` | Danh mục, tài khoản quản trị/khách | Có bảng kết quả |
| 3 | `02_CapNhat_GiaiDoan3.sql` | Đặt hàng, mã giảm giá, đánh giá | Có bảng kết quả |
| 4 | `03_CapNhat_GiaiDoan4.sql` | 2 danh mục Fruit box, Giỏ quà | Có bảng kết quả |
| 5 | `04_NhanVien_FruitBox.sql` | Vai trò nhân viên + 9 sản phẩm Fruit box | Bảng thứ 2 ra **9 dòng** |
| 6 | `05_GioQua_TrapQua.sql` | 12 sản phẩm Giỏ quà – Tráp quà | Ra **12 dòng** |
| 7 | `06_LienHe_DuLieuMau.sql` | Bảng Liên hệ + **đơn hàng mẫu 7–12/2026** cho trang Thống kê | Bảng doanh thu theo 6 tháng |
| 8 | `07_DanhGia_DaXem.sql` | Cột "đã xem" cho đánh giá | 1 dòng kết quả |

⚠️ **Không bỏ file, không đảo thứ tự.** Thiếu một file là trang web báo lỗi kiểu *"Invalid column name ..."* hoặc *"Invalid object name ..."*.

Kiểm tra nhanh sau khi chạy xong cả 8 file:

```sql
USE TraiCayTuoi;
SELECT COUNT(*) AS SoSanPham FROM SanPham;   -- khoảng 63
SELECT COUNT(*) AS SoDonHang FROM DonHang;   -- khoảng 200–250 (đơn mẫu tạo ngẫu nhiên)
```

---

## Bước 3. Kiểm tra chuỗi kết nối

Mở file **`TraiCayTuoi\TraiCayTuoi\Web.config`**, tìm dòng:

```xml
connectionString="Data Source=.\SQLEXPRESS;Initial Catalog=TraiCayTuoi;Integrated Security=True"
```

- Nếu ở Bước 2 bạn kết nối SSMS bằng đúng `.\SQLEXPRESS` → **không cần sửa gì**.
- Nếu tên server khác (ví dụ `.`, `localhost`, `TEN-MAY\SQLEXPRESS`, `(localdb)\MSSQLLocalDB`) → thay phần sau `Data Source=` bằng đúng tên đó rồi lưu file.

> Chỉ sửa trên máy mình. **Đừng đẩy (push) thay đổi Web.config lên GitHub**, vì máy các bạn khác sẽ bị sai theo.

---

## Bước 4. Mở và chạy web

1. Mở file **`TraiCayTuoi\TraiCayTuoi.slnx`** bằng Visual Studio.
2. Menu **Build → Rebuild Solution**.
   Lần đầu Visual Studio sẽ tự tải các gói NuGet (cần mạng). Nếu báo thiếu gói: chuột phải vào Solution → **Restore NuGet Packages** → Rebuild lại.
3. Bấm **Ctrl + F5** → trình duyệt mở trang chủ BONI FRUITS.
   Lần đầu trình duyệt có thể hỏi tin cậy chứng chỉ HTTPS của IIS Express → chọn **Yes**.

---

## Bước 5. Đăng nhập thử

| Vai trò | Email | Mật khẩu | Vào được |
|---|---|---|---|
| Quản trị viên | `admin@bonifruits.vn` | `Admin@123` | Toàn bộ trang quản trị (nút **Quản trị** trên menu) |
| Nhân viên | `nhanvien@bonifruits.vn` | `NhanVien@123` | Sản phẩm, danh mục, đơn hàng, đánh giá, liên hệ (không xem doanh thu) |
| Khách hàng | `khach@bonifruits.vn` | `Khach@123` | Mua hàng, đơn hàng của tôi, đánh giá |
| 8 khách mẫu | `...@mau.bonifruits.vn` (vd. `lan.nguyen@mau.bonifruits.vn`) | `Khach@123` | Có sẵn lịch sử đơn hàng |

Hoặc bấm **Đăng ký** để tạo tài khoản khách mới.

---

## Đi một vòng xem sản phẩm (gợi ý khi demo)

**Phía khách hàng**
1. Trang chủ → chọn sản phẩm → **Thêm vào giỏ** → **Giỏ hàng** → **Thanh toán**.
2. Thử mã giảm giá **BONI10** (giảm 10%, đơn từ 200.000đ) hoặc **CHAOBAN** (giảm 20.000đ).
3. Chọn **Chuyển khoản** để thấy mã QR, hoặc **COD**.
4. **Đơn hàng** (menu trên): tab Chờ xác nhận / Đang giao / Chờ đánh giá…, nút **Mua lại**, **Đánh giá**.
5. **Liên hệ**: gửi tin nhắn cho cửa hàng.

**Phía quản trị** (đăng nhập admin)
1. **Tổng quan**: đơn mới, sản phẩm sắp hết hàng. Các **số đỏ / xanh / cam** trên menu là việc cần xử lý.
2. **Đơn hàng**: xác nhận → đang giao → đã giao (hủy đơn tự trả lại tồn kho).
3. **Sản phẩm**: thêm / sửa (tải ảnh), ẩn / hiện. **Danh mục**: sửa ngay trên dòng.
4. **Thống kê**: chọn "6 tháng" → biểu đồ doanh thu, top bán chạy, **Xuất Excel (CSV)**.
5. **Nhân viên**: cấp tài khoản nhân viên / quản trị, khóa, đặt lại mật khẩu.

---

## Lỗi thường gặp

| Hiện tượng | Nguyên nhân | Cách sửa |
|---|---|---|
| *A network-related or instance-specific error... / Cannot open database "TraiCayTuoi"* | Sai tên server trong Web.config, hoặc chưa chạy script 00 | Làm lại Bước 2 và Bước 3 |
| *Invalid column name '...'* / *Invalid object name '...'* | Thiếu một trong các script 01–07 | Chạy file còn thiếu, đúng thứ tự |
| Script 00 báo *Database 'TraiCayTuoi' already exists* hoặc trùng bảng | Máy đã có CSDL cũ | Trong SSMS: chuột phải **Databases → TraiCayTuoi → Delete** (tích *Close existing connections*) rồi chạy lại từ 00 |
| Build báo thiếu `Microsoft.AspNet.FriendlyUrls` hoặc gói khác | Chưa tải gói NuGet | Chuột phải Solution → **Restore NuGet Packages** → Rebuild |
| Tiếng Việt bị lỗi font (Trang chá»§...) | File bị lưu sai mã hóa khi sửa | Đừng sửa file bằng Notepad; dùng Visual Studio |
| Gõ `<` hoặc `>` vào ô nhập thì ra trang lỗi | Cơ chế chống chèn mã độc mặc định của ASP.NET | Bình thường, không phải lỗi |

Không tự xử lý được → chụp **toàn bộ** màn hình lỗi gửi Việt Anh.

---

## Cấu trúc thư mục chính

```
Database/                     8 file script tạo CSDL (chạy theo thứ tự 00 → 07)
TraiCayTuoi/TraiCayTuoi.slnx  file mở dự án
TraiCayTuoi/TraiCayTuoi/
  Site.Master                 khung giao diện trang bán hàng
  UserControls/               UC_Header (menu), UC_Footer
  *.aspx                      các trang khách: TrangChu, SanPham, ChiTietSanPham, GioHang,
                              ThanhToan, DonHang, XemDonHang, DangKy, DangNhap, TaiKhoan,
                              GioiThieu, LienHe, KhongTimThay (404)
  Admin/                      các trang quản trị + Admin.Master (kiểm tra quyền)
  Helpers/                    xử lý dùng chung: mã hóa mật khẩu, giỏ hàng, quy tắc đơn hàng,
                              phân quyền...
  Images/                     ảnh sản phẩm
  Content/boni.css            toàn bộ giao diện
  Web.config                  chuỗi kết nối, thông tin cửa hàng
  Web.sitemap                 menu bên trái trang quản trị
```

---

## Lấy bản mới nhất khi Việt Anh cập nhật

Visual Studio → menu **Git → Pull**. Nếu có file script mới trong `Database`, chạy thêm file đó.

> Muốn sửa code: báo Việt Anh trước để tránh hai người sửa cùng một chỗ.
