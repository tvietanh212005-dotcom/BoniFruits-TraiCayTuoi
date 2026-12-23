using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    public partial class DatHangThanhCong : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            TaiKhoan.YeuCauDangNhap(this);

            if (!IsPostBack)
            {
                int maDH;
                int.TryParse(Request.QueryString["MaDH"], out maDH);

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // MaKH = @MaKH: khách chỉ xem được đơn CỦA MÌNH (đổi số trên URL cũng không xem được đơn người khác)
                    SqlCommand cmd = new SqlCommand(@"
                        SELECT MaDH, TongTien, PhuongThucTT, TrangThai
                        FROM DonHang
                        WHERE MaDH = @MaDH AND MaKH = @MaKH", conn);
                    cmd.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                    cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                    conn.Open();
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            Response.Redirect("~/DonHang.aspx");
                            return;
                        }

                        decimal tongTien = Convert.ToDecimal(r["TongTien"]);
                        string phuongThuc = r["PhuongThucTT"].ToString();

                        lblMaDH.Text = maDH.ToString();
                        lblTongTien.Text = tongTien.ToString("N0") + "đ";
                        lblPhuongThuc.Text = phuongThuc == "COD" ? "Thanh toán khi nhận hàng" : "Chuyển khoản";
                        lblTrangThai.Text = r["TrangThai"].ToString();
                        lnkXemDon.NavigateUrl = "~/XemDonHang.aspx?MaDH=" + maDH;

                        if (phuongThuc == "Chuyển khoản")
                        {
                            pnlChuyenKhoan.Visible = true;
                            lblNganHang.Text = ConfigurationManager.AppSettings["NganHang"];
                            lblSoTaiKhoan.Text = ConfigurationManager.AppSettings["SoTaiKhoan"];
                            lblChuTaiKhoan.Text = ConfigurationManager.AppSettings["ChuTaiKhoan"];
                            lblSoTienCK.Text = tongTien.ToString("N0") + "đ";
                            lblNoiDungCK.Text = "BONI " + maDH;
                        }
                    }
                }
            }
        }
    }
}
