using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    public partial class DangKy : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;


        protected void Page_Load(object sender, EventArgs e)
        {
            // Đã đăng nhập rồi thì không cần đăng ký nữa
            if (Session["MaKH"] != null)
            {
                Response.Redirect("~/TrangChu.aspx");
            }
        }


        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            // 1. Kiểm tra lại phía server (phòng khi trình duyệt tắt JavaScript)
            if (!Page.IsValid)
            {
                return;
            }

            string hoTen = txtHoTen.Text.Trim();
            string email = txtEmail.Text.Trim().ToLower();
            string soDienThoai = txtSoDienThoai.Text.Trim();
            string diaChi = txtDiaChi.Text.Trim();

            // 2. Email đã có người dùng chưa?
            if (EmailDaTonTai(email))
            {
                HienThongBao("Email này đã được đăng ký. Vui lòng dùng email khác hoặc đăng nhập.", false);
                return;
            }

            // 3. Lưu tài khoản mới (mật khẩu đã mã hóa SHA-256, Quyen = 1: khách hàng)
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    INSERT INTO KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen)
                    VALUES (@HoTen, @Email, @MatKhau, @SoDienThoai, @DiaChi, 1)";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value = hoTen;
                cmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;
                cmd.Parameters.Add("@MatKhau", SqlDbType.VarChar, 100).Value = BaoMat.MaHoaSHA256(txtMatKhau.Text);
                cmd.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 20).Value = soDienThoai;
                cmd.Parameters.Add("@DiaChi", SqlDbType.NVarChar, 255).Value =
                    diaChi == "" ? (object)DBNull.Value : diaChi;

                try
                {
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                catch (SqlException ex)
                {
                    // 2601 / 2627: vi phạm ràng buộc không trùng (2 người đăng ký cùng email cùng lúc)
                    if (ex.Number == 2601 || ex.Number == 2627)
                    {
                        HienThongBao("Email này đã được đăng ký.", false);
                        return;
                    }
                    throw;
                }
            }

            // 4. Thành công -> sang trang đăng nhập, điền sẵn email
            Response.Redirect("~/DangNhap.aspx?dangky=ok&email=" + Server.UrlEncode(email));
        }


        // =========================================
        // KIỂM TRA EMAIL ĐÃ TỒN TẠI (ExecuteScalar trả về 1 giá trị)
        // =========================================

        private bool EmailDaTonTai(string email)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = "SELECT COUNT(*) FROM KhachHang WHERE Email = @Email";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;

                conn.Open();
                int soLuong = Convert.ToInt32(cmd.ExecuteScalar());

                return soLuong > 0;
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
