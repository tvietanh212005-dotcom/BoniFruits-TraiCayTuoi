using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    public partial class DonHangPage : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            TaiKhoan.YeuCauDangNhap(this);

            if (!IsPostBack)
            {
                LoadDonHang();
            }
        }

        private void LoadDonHang()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Đếm số sản phẩm của mỗi đơn bằng truy vấn con
                string sql = @"
                    SELECT dh.MaDH, dh.NgayDat, dh.TongTien, dh.PhuongThucTT, dh.TrangThai,
                           (SELECT COUNT(*) FROM ChiTietDonHang ct WHERE ct.MaDH = dh.MaDH) AS SoSanPham
                    FROM DonHang dh
                    WHERE dh.MaKH = @MaKH
                      AND (@TrangThai = N'' OR dh.TrangThai = @TrangThai)
                    ORDER BY dh.NgayDat DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = ddlTrangThai.SelectedValue;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);

                gvDonHang.DataSource = dt;
                gvDonHang.DataBind();
            }
        }

        protected void ddlTrangThai_SelectedIndexChanged(object sender, EventArgs e)
        {
            gvDonHang.PageIndex = 0;
            LoadDonHang();
        }

        // Chuyển trang của GridView: đổi PageIndex rồi nạp lại dữ liệu
        protected void gvDonHang_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDonHang.PageIndex = e.NewPageIndex;
            LoadDonHang();
        }

        /// <summary>Màu nhãn trạng thái (dùng trong DonHang.aspx)</summary>
        protected string CssTrangThai(string trangThai)
        {
            switch (trangThai)
            {
                case "Chờ xác nhận": return "badge-wait";
                case "Đang giao": return "badge-ship";
                case "Đã giao": return "badge-done";
                default: return "badge-cancel";
            }
        }
    }
}
