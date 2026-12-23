using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    public partial class DangNhap : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        // Tên cookie dùng để ghi nhớ email
        const string COOKIE_EMAIL = "BoniFruits_Email";


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Vừa đăng ký xong (DangKy.aspx chuyển sang kèm ?dangky=ok&email=...)
                if (Request.QueryString["dangky"] == "ok")
                {
                    HienThongBao("Đăng ký thành công! Mời bạn đăng nhập.", true);
                    txtEmail.Text = Request.QueryString["email"];
                }
                // Bị chuyển sang đây vì chưa đăng nhập / không đủ quyền
                else if (Request.QueryString["loi"] == "quyen")
                {
                    HienThongBao("Bạn cần đăng nhập bằng tài khoản quản trị hoặc nhân viên để vào trang này.", false);
                }
                // Đang dùng khu quản trị thì bị khóa tài khoản / bị đổi quyền
                else if (Request.QueryString["loi"] == "khoa")
                {
                    HienThongBao("Tài khoản của bạn đã bị khóa hoặc thay đổi quyền. Vui lòng liên hệ quản trị viên.", false);
                }
                else if (Request.QueryString["ReturnUrl"] != null)
                {
                    HienThongBao("Vui lòng đăng nhập để tiếp tục.", false);
                }

                // Đọc cookie: nếu lần trước có chọn "Ghi nhớ" thì điền sẵn email
                HttpCookie cookie = Request.Cookies[COOKIE_EMAIL];
                if (cookie != null && txtEmail.Text == "")
                {
                    txtEmail.Text = cookie.Value;
                    chkGhiNho.Checked = true;
                }
            }
        }


        protected void btnDangNhap_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string email = txtEmail.Text.Trim().ToLower();
            string matKhauMaHoa = BaoMat.MaHoaSHA256(txtMatKhau.Text);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // So sánh chuỗi mã hóa, KHÔNG so sánh mật khẩu gốc
                string sql = @"
                    SELECT MaKH, HoTen, Quyen, TrangThai
                    FROM KhachHang
                    WHERE Email = @Email AND MatKhau = @MatKhau";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;
                cmd.Parameters.Add("@MatKhau", SqlDbType.VarChar, 100).Value = matKhauMaHoa;

                conn.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    // Sai email hoặc mật khẩu.
                    // Không nói rõ sai cái nào để kẻ xấu không dò được email nào có tài khoản.
                    if (!reader.Read())
                    {
                        HienThongBao("Email hoặc mật khẩu không đúng.", false);
                        return;
                    }

                    // Tài khoản bị admin khóa
                    if (!Convert.ToBoolean(reader["TrangThai"]))
                    {
                        HienThongBao("Tài khoản của bạn đã bị khóa. Vui lòng liên hệ cửa hàng.", false);
                        return;
                    }

                    // ĐĂNG NHẬP THÀNH CÔNG: lưu thông tin vào Session
                    Session["MaKH"] = Convert.ToInt32(reader["MaKH"]);
                    Session["HoTen"] = reader["HoTen"].ToString();
                    Session["Quyen"] = Convert.ToInt32(reader["Quyen"]);
                }
            }

            GhiNhoEmail(email);

            ChuyenTrangSauDangNhap();
        }


        // =========================================
        // COOKIE GHI NHỚ EMAIL (lưu 30 ngày trên trình duyệt)
        // =========================================

        private void GhiNhoEmail(string email)
        {
            if (chkGhiNho.Checked)
            {
                HttpCookie cookie = new HttpCookie(COOKIE_EMAIL, email);
                cookie.Expires = DateTime.Now.AddDays(30);
                cookie.HttpOnly = true;      // JavaScript không đọc được cookie
                Response.Cookies.Add(cookie);
            }
            else
            {
                // Bỏ chọn -> xóa cookie bằng cách cho hết hạn
                HttpCookie cookie = new HttpCookie(COOKIE_EMAIL, "");
                cookie.Expires = DateTime.Now.AddDays(-1);
                Response.Cookies.Add(cookie);
            }
        }


        // =========================================
        // PHÂN QUYỀN: quản trị viên / nhân viên -> trang quản trị, khách -> trang trước đó / trang chủ
        // =========================================

        private void ChuyenTrangSauDangNhap()
        {
            int quyen = Convert.ToInt32(Session["Quyen"]);
            string returnUrl = Request.QueryString["ReturnUrl"];

            // Chỉ quay lại địa chỉ NỘI BỘ của web (bắt đầu bằng "/" nhưng không phải "//")
            // để tránh bị lừa chuyển sang trang web lạ
            bool returnUrlHopLe = !string.IsNullOrEmpty(returnUrl)
                                  && returnUrl.StartsWith("/")
                                  && !returnUrl.StartsWith("//");

            if (returnUrlHopLe)
            {
                bool laTrangAdmin = returnUrl.ToLower().Contains("/admin/");

                // Chỉ quản trị viên / nhân viên mới được quay về trang admin
                if (!laTrangAdmin || PhanQuyen.VaoDuocKhuQuanTri(quyen))
                {
                    Response.Redirect(returnUrl);
                    return;
                }
            }

            if (PhanQuyen.VaoDuocKhuQuanTri(quyen))
            {
                Response.Redirect("~/Admin/TrangChuAdmin.aspx");
            }
            else
            {
                Response.Redirect("~/TrangChu.aspx");
            }
        }


        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
