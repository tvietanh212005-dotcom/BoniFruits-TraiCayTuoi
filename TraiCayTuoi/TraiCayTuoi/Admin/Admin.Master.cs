using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// Master Page của khu vực quản trị.
    /// KIỂM TRA QUYỀN đặt ở đây nên MỌI trang dùng Admin.Master đều được bảo vệ,
    /// không cần viết lại đoạn kiểm tra ở từng trang.
    /// </summary>
    public partial class AdminMaster : MasterPage
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        // Page_Init chạy TRƯỚC Page_Load của trang con
        // -> chặn ngay từ đầu, trang con chưa kịp đọc dữ liệu
        protected void Page_Init(object sender, EventArgs e)
        {
            // 1. Chưa đăng nhập -> sang trang đăng nhập, đăng nhập xong quay lại đúng trang này
            if (Session["MaKH"] == null)
            {
                Response.Redirect("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            // 2. Đọc lại quyền + trạng thái từ CSDL (không tin hoàn toàn vào Session):
            //    nếu quản trị viên vừa khóa tài khoản hoặc đổi quyền của người này,
            //    người đó bị đẩy ra ngay ở lần bấm tiếp theo, không phải chờ đăng xuất.
            int quyen = DocQuyenTuCSDL(Convert.ToInt32(Session["MaKH"]));

            if (!PhanQuyen.VaoDuocKhuQuanTri(quyen))
            {
                bool laKhach = quyen == PhanQuyen.KHACH_HANG
                               && Convert.ToInt32(Session["Quyen"]) == PhanQuyen.KHACH_HANG;

                if (laKhach)
                {
                    // Khách hàng gõ nhầm địa chỉ quản trị: giữ nguyên đăng nhập và giỏ hàng
                    Response.Redirect("~/DangNhap.aspx?loi=quyen");
                }
                else
                {
                    // Tài khoản vừa bị khóa hoặc bị hạ quyền: đăng xuất ngay
                    Session.Clear();
                    Response.Redirect("~/DangNhap.aspx?loi=khoa");
                }
                return;
            }

            Session["Quyen"] = quyen;

            // Gắn số đỏ vào menu ở bước cuối cùng trước khi hiển thị (xem ThemSoCanXuLy)
            Page.PreRenderComplete += ThemSoCanXuLy;

            // 3. Nhân viên mở trang chỉ dành cho quản trị viên -> về Tổng quan kèm thông báo
            if (!PhanQuyen.DuocVaoTrang(quyen, Request.Path))
            {
                Response.Redirect("~/Admin/TrangChuAdmin.aspx?loi=quyen");
                return;
            }
        }

        /// <summary>
        /// Trả về Quyen của tài khoản, hoặc -1 nếu tài khoản không còn / đã bị khóa.
        /// </summary>
        private int DocQuyenTuCSDL(int maKH)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT Quyen, TrangThai FROM KhachHang WHERE MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read() || !Convert.ToBoolean(r["TrangThai"]))
                    {
                        return -1;
                    }
                    return Convert.ToInt32(r["Quyen"]);
                }
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            string hoTen = Convert.ToString(Session["HoTen"]).Trim();
            string vaiTro = PhanQuyen.TenVaiTro(Session["Quyen"]);

            lblHoTen.Text = Server.HtmlEncode(hoTen);
            lblVaiTro.Text = vaiTro;

            // Tên tài khoản trùng tên vai trò (vd. tài khoản "Quản trị viên") -> không hiện 2 lần
            lblVaiTro.Visible = !string.Equals(hoTen, vaiTro, StringComparison.OrdinalIgnoreCase);
        }

        // Menu tạo từ Web.sitemap: mục nào người đang đăng nhập không được vào thì bỏ đi
        protected void mnuAdmin_MenuItemDataBound(object sender, MenuEventArgs e)
        {
            if (!PhanQuyen.DuocVaoTrang(PhanQuyen.QuyenHienTai(), e.Item.NavigateUrl))
            {
                mnuAdmin.Items.Remove(e.Item);
            }
        }

        // =========================================
        // SỐ ĐỎ TRÊN MENU (giống Messenger): số việc đang chờ xử lý
        //   Đơn hàng: đơn "Chờ xác nhận"
        //   Liên hệ : tin nhắn chưa xử lý
        // Chạy ở PreRenderComplete = SAU khi trang xử lý xong nút bấm,
        // nên vừa xác nhận đơn / đánh dấu tin nhắn là số giảm ngay.
        // =========================================
        private void ThemSoCanXuLy(object sender, EventArgs e)
        {
            int donCho, lienHeCho;
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT (SELECT COUNT(*) FROM DonHang WHERE TrangThai = N'Chờ xác nhận') AS DonCho,
                           (SELECT COUNT(*) FROM LienHe WHERE DaXuLy = 0) AS LienHeCho", conn);
                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    r.Read();
                    donCho = Convert.ToInt32(r["DonCho"]);
                    lienHeCho = Convert.ToInt32(r["LienHeCho"]);
                }
            }

            foreach (MenuItem item in mnuAdmin.Items)
            {
                // Bỏ số cũ (menu có thể được khôi phục từ ViewState kèm số của lần trước)
                item.Text = Regex.Replace(item.Text, @"\s*<span class=""menu-badge"">.*?</span>", "");

                string trang = System.IO.Path.GetFileName(item.NavigateUrl).ToLower();
                if (trang == "quanlydonhang.aspx") item.Text += TaoSoDo(donCho);
                if (trang == "quanlylienhe.aspx") item.Text += TaoSoDo(lienHeCho);
            }

            // Tiêu đề tab trình duyệt: "(3) Đơn hàng - Quản trị..." -> thấy ngay cả khi đang ở tab khác
            int tong = donCho + lienHeCho;
            if (tong > 0)
            {
                Page.Title = "(" + tong + ") " + Page.Title;
            }
        }

        private static string TaoSoDo(int soLuong)
        {
            if (soLuong <= 0) return "";
            return " <span class=\"menu-badge\">" + (soLuong > 99 ? "99+" : soLuong.ToString()) + "</span>";
        }

        protected void btnDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/DangNhap.aspx");
        }
    }
}
