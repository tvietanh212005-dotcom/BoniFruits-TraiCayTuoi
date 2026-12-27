using System;
using System.Linq;
using System.Web;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// PHÂN QUYỀN theo cột KhachHang.Quyen:
    ///   0 = Quản trị viên : vào được mọi trang quản trị
    ///   2 = Nhân viên     : xử lý đơn, sản phẩm, danh mục, đánh giá
    ///                       (không xem doanh thu, không quản lý khách hàng, mã giảm giá, tài khoản)
    ///   1 = Khách hàng    : không vào được khu quản trị
    /// Mọi quy tắc phân quyền nằm ở đây, các trang chỉ gọi lại.
    /// </summary>
    public static class PhanQuyen
    {
        public const int QUAN_TRI = 0;
        public const int KHACH_HANG = 1;
        public const int NHAN_VIEN = 2;

        // Trang quản trị mà NHÂN VIÊN không được vào (tên file, chữ thường)
        private static readonly string[] TRANG_CHI_QUAN_TRI =
        {
            "quanlykhachhang.aspx",
            "quanlymagiamgia.aspx",
            "thongke.aspx",
            "quanlytaikhoan.aspx"
        };

        /// <summary>Quyền của người đang đăng nhập (-1 nếu chưa đăng nhập).</summary>
        public static int QuyenHienTai()
        {
            object q = HttpContext.Current.Session["Quyen"];
            return q == null ? -1 : Convert.ToInt32(q);
        }

        public static bool LaQuanTri()
        {
            return QuyenHienTai() == QUAN_TRI;
        }

        /// <summary>Quản trị viên và nhân viên được vào khu quản trị.</summary>
        public static bool VaoDuocKhuQuanTri(int quyen)
        {
            return quyen == QUAN_TRI || quyen == NHAN_VIEN;
        }

        /// <summary>
        /// Kiểm tra một trang quản trị (đường dẫn hoặc tên file) có được phép với quyền này không.
        /// </summary>
        public static bool DuocVaoTrang(int quyen, string duongDan)
        {
            if (!VaoDuocKhuQuanTri(quyen)) return false;
            if (quyen == QUAN_TRI) return true;

            string tenFile = System.IO.Path.GetFileName(duongDan ?? "").ToLower();
            int viTriHoi = tenFile.IndexOf('?');
            if (viTriHoi >= 0) tenFile = tenFile.Substring(0, viTriHoi);

            // FriendlyUrls có thể bỏ đuôi .aspx -> so sánh cả hai dạng
            if (!tenFile.EndsWith(".aspx")) tenFile += ".aspx";

            return !TRANG_CHI_QUAN_TRI.Contains(tenFile);
        }

        public static string TenVaiTro(object quyen)
        {
            switch (Convert.ToInt32(quyen))
            {
                case QUAN_TRI: return "Quản trị viên";
                case NHAN_VIEN: return "Nhân viên";
                default: return "Khách hàng";
            }
        }
    }
}
