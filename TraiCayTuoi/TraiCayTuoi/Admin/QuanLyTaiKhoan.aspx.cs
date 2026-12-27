using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// Cấp và quản lý tài khoản nội bộ (Quyen 0 = quản trị viên, 2 = nhân viên).
    /// Chỉ quản trị viên vào được (Admin.Master chặn nhân viên qua PhanQuyen).
    /// </summary>
    public partial class QuanLyTaiKhoan : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTaiKhoan();
            }
        }

        private int MaKHDangDangNhap
        {
            get { return Convert.ToInt32(Session["MaKH"]); }
        }

        /// <summary>Dòng này có phải tài khoản đang đăng nhập không (dùng trong markup).</summary>
        protected bool LaToi(object maKH)
        {
            return Convert.ToInt32(maKH) == MaKHDangDangNhap;
        }

        private void LoadTaiKhoan()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT MaKH, HoTen, Email, SoDienThoai, Quyen, TrangThai, NgayTao
                    FROM KhachHang
                    WHERE Quyen IN (0, 2)
                    ORDER BY Quyen, HoTen", conn);

                DataTable dt = new DataTable();
                da.Fill(dt);
                gvTaiKhoan.DataSource = dt;
                gvTaiKhoan.DataBind();
            }
        }


        // =========================================
        // CẤP TÀI KHOẢN MỚI
        // =========================================

        protected void btnTao_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string email = txtEmail.Text.Trim().ToLower();
            int quyen = Convert.ToInt32(ddlVaiTro.SelectedValue);

            // Chỉ cho chọn 2 vai trò nội bộ (phòng trường hợp sửa giá trị gửi lên)
            if (quyen != PhanQuyen.QUAN_TRI && quyen != PhanQuyen.NHAN_VIEN)
            {
                HienThongBao("Vai trò không hợp lệ.", false);
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // Email là tên đăng nhập -> không được trùng với bất kỳ tài khoản nào (kể cả khách)
                SqlCommand cmdKiemTra = new SqlCommand(
                    "SELECT COUNT(*) FROM KhachHang WHERE Email = @Email", conn);
                cmdKiemTra.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;

                if (Convert.ToInt32(cmdKiemTra.ExecuteScalar()) > 0)
                {
                    HienThongBao("Email này đã có tài khoản (có thể là tài khoản khách hàng). Hãy dùng email khác.", false);
                    return;
                }

                SqlCommand cmd = new SqlCommand(@"
                    INSERT INTO KhachHang (HoTen, Email, MatKhau, SoDienThoai, DiaChi, Quyen)
                    VALUES (@HoTen, @Email, @MatKhau, @SoDienThoai, NULL, @Quyen)", conn);
                cmd.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value = txtHoTen.Text.Trim();
                cmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;
                cmd.Parameters.Add("@MatKhau", SqlDbType.VarChar, 100).Value = BaoMat.MaHoaSHA256(txtMatKhau.Text);
                string sdt = txtSoDienThoai.Text.Trim();
                cmd.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 20).Value =
                    sdt == "" ? (object)DBNull.Value : sdt;
                cmd.Parameters.Add("@Quyen", SqlDbType.Int).Value = quyen;

                cmd.ExecuteNonQuery();
            }

            HienThongBao("Đã cấp tài khoản " + PhanQuyen.TenVaiTro(quyen).ToLower() + " cho " +
                Server.HtmlEncode(email) + ".", true);

            txtHoTen.Text = txtEmail.Text = txtSoDienThoai.Text = "";
            ddlVaiTro.SelectedIndex = 0;
            LoadTaiKhoan();
        }


        // =========================================
        // ĐỔI VAI TRÒ / ĐẶT LẠI MẬT KHẨU / KHÓA - MỞ KHÓA
        // Điều kiện "MaKH <> @Toi" trong câu SQL: không ai tự khóa / tự hạ quyền của mình,
        // nên luôn còn ít nhất 1 quản trị viên đang hoạt động (chính người đang thao tác).
        // =========================================

        protected void gvTaiKhoan_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DoiVaiTro" && e.CommandName != "DatLaiMatKhau" && e.CommandName != "KhoaMo")
                return;

            int maKH = Convert.ToInt32(e.CommandArgument);

            if (maKH == MaKHDangDangNhap)
            {
                HienThongBao("Không thể tự thay đổi tài khoản của chính mình ở đây.", false);
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                if (e.CommandName == "DoiVaiTro")
                {
                    ChayLenh(conn, @"
                        UPDATE KhachHang
                        SET Quyen = CASE WHEN Quyen = 0 THEN 2 ELSE 0 END
                        WHERE MaKH = @MaKH AND MaKH <> @Toi AND Quyen IN (0, 2)", maKH, null);
                    HienThongBao("Đã đổi vai trò.", true);
                }
                else if (e.CommandName == "KhoaMo")
                {
                    ChayLenh(conn, @"
                        UPDATE KhachHang SET TrangThai = 1 - TrangThai
                        WHERE MaKH = @MaKH AND MaKH <> @Toi AND Quyen IN (0, 2)", maKH, null);
                    HienThongBao("Đã đổi trạng thái tài khoản.", true);
                }
                else
                {
                    // Không thể xem lại mật khẩu cũ (chỉ lưu chuỗi SHA-256) -> tạo mật khẩu tạm mới
                    string matKhauTam = TaoMatKhauTam();
                    int soDong = ChayLenh(conn, @"
                        UPDATE KhachHang SET MatKhau = @MatKhau
                        WHERE MaKH = @MaKH AND MaKH <> @Toi AND Quyen IN (0, 2)", maKH, BaoMat.MaHoaSHA256(matKhauTam));

                    if (soDong > 0)
                    {
                        HienThongBao("Mật khẩu tạm mới: <strong>" + matKhauTam + "</strong>. " +
                            "Hãy gửi cho người dùng và nhắc họ đổi lại. Mật khẩu này chỉ hiện một lần.", true);
                    }
                }
            }

            LoadTaiKhoan();
        }

        private int ChayLenh(SqlConnection conn, string sql, int maKH, string matKhauMaHoa)
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;
            cmd.Parameters.Add("@Toi", SqlDbType.Int).Value = MaKHDangDangNhap;
            if (matKhauMaHoa != null)
            {
                cmd.Parameters.Add("@MatKhau", SqlDbType.VarChar, 100).Value = matKhauMaHoa;
            }
            return cmd.ExecuteNonQuery();
        }

        /// <summary>
        /// Mật khẩu tạm 8 ký tự, bỏ các ký tự dễ nhầm (0/O, 1/l/I).
        /// Dùng bộ sinh số ngẫu nhiên an toàn thay vì Random.
        /// </summary>
        private static string TaoMatKhauTam()
        {
            const string KY_TU = "ABCDEFGHJKMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789";
            byte[] ngauNhien = new byte[8];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(ngauNhien);
            }

            StringBuilder sb = new StringBuilder();
            foreach (byte b in ngauNhien)
            {
                sb.Append(KY_TU[b % KY_TU.Length]);
            }
            return sb.ToString();
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
