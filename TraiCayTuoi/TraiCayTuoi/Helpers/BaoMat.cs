using System.Security.Cryptography;
using System.Text;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// Các hàm bảo mật dùng chung.
    /// </summary>
    public static class BaoMat
    {
        /// <summary>
        /// Mã hóa mật khẩu bằng SHA-256, trả về chuỗi 64 ký tự HEX viết HOA.
        ///
        /// - Mã hóa MỘT CHIỀU: từ chuỗi mã hóa không thể suy ngược ra mật khẩu.
        /// - Khi đăng nhập: mã hóa mật khẩu người dùng vừa gõ rồi SO SÁNH với
        ///   chuỗi đã lưu trong CSDL (không bao giờ giải mã).
        /// - Kết quả giống hệt hàm của SQL Server:
        ///     CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Admin@123'), 2)
        ///   nên tài khoản mẫu tạo bằng script SQL vẫn đăng nhập được.
        /// </summary>
        public static string MaHoaSHA256(string matKhau)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(matKhau));

                StringBuilder sb = new StringBuilder();
                foreach (byte b in bytes)
                {
                    sb.Append(b.ToString("X2"));   // X2 = 2 ký tự HEX viết hoa
                }

                return sb.ToString();
            }
        }
    }
}
