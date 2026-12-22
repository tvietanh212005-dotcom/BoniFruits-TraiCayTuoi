using System;
using System.Web.UI;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// Master Page của khu vực quản trị.
    /// KIỂM TRA QUYỀN đặt ở đây nên MỌI trang dùng Admin.Master đều được bảo vệ,
    /// không cần viết lại đoạn kiểm tra ở từng trang.
    /// </summary>
    public partial class AdminMaster : MasterPage
    {
        // Page_Init chạy TRƯỚC Page_Load của trang con
        // -> chặn ngay từ đầu, trang con chưa kịp đọc dữ liệu
        protected void Page_Init(object sender, EventArgs e)
        {
            // Chưa đăng nhập -> sang trang đăng nhập, đăng nhập xong quay lại đúng trang này
            if (Session["MaKH"] == null)
            {
                Response.Redirect("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            // Đã đăng nhập nhưng không phải admin (Quyen khác 0)
            if (Convert.ToInt32(Session["Quyen"]) != 0)
            {
                Session.Clear();
                Response.Redirect("~/DangNhap.aspx?loi=quyen");
                return;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            lblHoTen.Text = Server.HtmlEncode(Convert.ToString(Session["HoTen"]));
        }

        protected void btnDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/DangNhap.aspx");
        }
    }
}
