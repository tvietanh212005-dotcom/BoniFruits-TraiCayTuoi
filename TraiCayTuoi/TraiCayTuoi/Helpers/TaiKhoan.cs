using System;
using System.Web;
using System.Web.UI;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// Hỗ trợ kiểm tra đăng nhập cho các trang của khách hàng.
    /// </summary>
    public static class TaiKhoan
    {
        public static bool DaDangNhap()
        {
            return HttpContext.Current.Session["MaKH"] != null;
        }

        /// <summary>Mã khách đang đăng nhập (0 nếu chưa đăng nhập).</summary>
        public static int MaKH()
        {
            object ma = HttpContext.Current.Session["MaKH"];
            return ma == null ? 0 : Convert.ToInt32(ma);
        }

        /// <summary>
        /// Gọi ở đầu Page_Load của trang BẮT BUỘC đăng nhập.
        /// Chưa đăng nhập -> chuyển sang DangNhap.aspx, đăng nhập xong quay lại đúng trang.
        /// </summary>
        public static void YeuCauDangNhap(Page page)
        {
            if (!DaDangNhap())
            {
                page.Response.Redirect("~/DangNhap.aspx?ReturnUrl=" +
                    page.Server.UrlEncode(page.Request.RawUrl));
            }
        }
    }
}
