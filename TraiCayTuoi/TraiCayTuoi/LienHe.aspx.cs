using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    /// <summary>
    /// Trang liên hệ: khách gửi tin nhắn, lưu vào bảng LienHe,
    /// quản trị viên / nhân viên xem ở Admin/QuanLyLienHe.aspx.
    /// </summary>
    public partial class LienHe : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        // Chống gửi liên tục: mỗi phiên làm việc phải cách nhau ít nhất 60 giây
        private const int GIAY_GIUA_HAI_LAN_GUI = 60;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            lnkHotline.Text = ConfigurationManager.AppSettings["Hotline"];
            lnkHotline.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineSo"];
            lnkHotlineQuaTang.Text = ConfigurationManager.AppSettings["HotlineQuaTang"];
            lnkHotlineQuaTang.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineQuaTangSo"];

            // Link tìm địa chỉ trên Google Maps
            lnkBanDo.NavigateUrl = "https://www.google.com/maps/search/?api=1&query="
                + Server.UrlEncode(ConfigurationManager.AppSettings["DiaChi"]);

            // Đang đăng nhập -> điền sẵn thông tin, khách đỡ phải gõ lại
            if (TaiKhoan.DaDangNhap())
            {
                DienSanThongTin(TaiKhoan.MaKH());
            }
        }

        private void DienSanThongTin(int maKH)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT HoTen, Email, SoDienThoai FROM KhachHang WHERE MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        txtHoTen.Text = r["HoTen"].ToString();
                        txtEmail.Text = r["Email"].ToString();
                        txtSoDienThoai.Text = r["SoDienThoai"].ToString();
                    }
                }
            }
        }

        protected void btnGui_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            object lanCuoi = Session["LienHeLanCuoi"];
            if (lanCuoi != null && (DateTime.Now - (DateTime)lanCuoi).TotalSeconds < GIAY_GIUA_HAI_LAN_GUI)
            {
                HienThongBao("Bạn vừa gửi tin nhắn. Vui lòng chờ một phút rồi gửi tiếp.", false);
                return;
            }

            string email = txtEmail.Text.Trim();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    INSERT INTO LienHe (HoTen, SoDienThoai, Email, ChuDe, NoiDung, MaKH)
                    VALUES (@HoTen, @SoDienThoai, @Email, @ChuDe, @NoiDung, @MaKH)", conn);

                cmd.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value = txtHoTen.Text.Trim();
                cmd.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 20).Value = txtSoDienThoai.Text.Trim();
                cmd.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value =
                    email == "" ? (object)DBNull.Value : email;
                cmd.Parameters.Add("@ChuDe", SqlDbType.NVarChar, 100).Value = ddlChuDe.SelectedValue;
                cmd.Parameters.Add("@NoiDung", SqlDbType.NVarChar, 1000).Value = txtNoiDung.Text.Trim();
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value =
                    TaiKhoan.DaDangNhap() ? (object)TaiKhoan.MaKH() : DBNull.Value;

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            Session["LienHeLanCuoi"] = DateTime.Now;

            // Gửi xong thì ẩn form, tránh bấm gửi lại
            pnlForm.Visible = false;
            HienThongBao("Cảm ơn " + Server.HtmlEncode(txtHoTen.Text.Trim()) +
                "! BONI FRUITS đã nhận tin nhắn và sẽ gọi lại qua số " +
                Server.HtmlEncode(txtSoDienThoai.Text.Trim()) + " sớm nhất.", true);
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
