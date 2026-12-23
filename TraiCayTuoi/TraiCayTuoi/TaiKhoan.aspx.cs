using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    // Tên lớp TaiKhoanPage để không trùng với lớp tiện ích Helpers.TaiKhoan
    public partial class TaiKhoanPage : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            TaiKhoan.YeuCauDangNhap(this);

            if (!IsPostBack)
            {
                LoadThongTin();
            }
        }

        private void LoadThongTin()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT HoTen, Email, SoDienThoai, DiaChi FROM KhachHang WHERE MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        txtHoTen.Text = r["HoTen"].ToString();
                        txtEmail.Text = r["Email"].ToString();
                        txtSoDienThoai.Text = r["SoDienThoai"].ToString();
                        txtDiaChi.Text = r["DiaChi"].ToString();
                    }
                }
            }
        }


        // =========================================
        // LƯU THÔNG TIN CÁ NHÂN
        // =========================================

        protected void btnLuuThongTin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string hoTen = txtHoTen.Text.Trim();
            string diaChi = txtDiaChi.Text.Trim();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE KhachHang
                    SET HoTen = @HoTen, SoDienThoai = @SoDienThoai, DiaChi = @DiaChi
                    WHERE MaKH = @MaKH", conn);
                cmd.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value = hoTen;
                cmd.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 20).Value = txtSoDienThoai.Text.Trim();
                cmd.Parameters.Add("@DiaChi", SqlDbType.NVarChar, 255).Value =
                    diaChi == "" ? (object)DBNull.Value : diaChi;
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            // Cập nhật tên trên menu (header đọc từ Session)
            Session["HoTen"] = hoTen;

            HienThongBao(lblThongBaoTT, "Đã lưu thông tin.", true);
        }


        // =========================================
        // ĐỔI MẬT KHẨU: mật khẩu cũ phải đúng mới được đổi
        // =========================================

        protected void btnDoiMatKhau_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Đổi trong 1 câu lệnh: chỉ UPDATE khi mật khẩu cũ khớp
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE KhachHang
                    SET MatKhau = @MatKhauMoi
                    WHERE MaKH = @MaKH AND MatKhau = @MatKhauCu", conn);
                cmd.Parameters.Add("@MatKhauMoi", SqlDbType.VarChar, 100).Value = BaoMat.MaHoaSHA256(txtMatKhauMoi.Text);
                cmd.Parameters.Add("@MatKhauCu", SqlDbType.VarChar, 100).Value = BaoMat.MaHoaSHA256(txtMatKhauCu.Text);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                conn.Open();
                int soDong = cmd.ExecuteNonQuery();

                if (soDong == 1)
                {
                    HienThongBao(lblThongBaoMK, "Đổi mật khẩu thành công.", true);
                }
                else
                {
                    HienThongBao(lblThongBaoMK, "Mật khẩu hiện tại không đúng.", false);
                }
            }
        }

        private void HienThongBao(System.Web.UI.WebControls.Label lbl, string noiDung, bool thanhCong)
        {
            lbl.Visible = true;
            lbl.Text = noiDung;
            lbl.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
