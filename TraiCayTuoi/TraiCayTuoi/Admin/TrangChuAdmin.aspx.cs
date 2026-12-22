using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TraiCayTuoi.Admin
{
    public partial class TrangChuAdmin : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Không cần kiểm tra quyền ở đây: Admin.Master đã chặn từ Page_Init
            if (!IsPostBack)
            {
                LoadSoLieu();
            }
        }


        // =========================================
        // SỐ LIỆU TỔNG QUAN
        // ExecuteScalar: lấy về đúng 1 giá trị (ô đầu tiên của kết quả)
        // =========================================

        private void LoadSoLieu()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                lblSoSanPham.Text = LayMotGiaTri(conn,
                    "SELECT COUNT(*) FROM SanPham WHERE TrangThai = 1").ToString();

                lblSoKhachHang.Text = LayMotGiaTri(conn,
                    "SELECT COUNT(*) FROM KhachHang WHERE Quyen = 1").ToString();

                lblDonChoXacNhan.Text = LayMotGiaTri(conn,
                    "SELECT COUNT(*) FROM DonHang WHERE TrangThai = N'Chờ xác nhận'").ToString();

                // ISNULL: chưa có đơn nào thì SUM trả về NULL -> đổi thành 0
                decimal doanhThu = Convert.ToDecimal(LayMotGiaTri(conn,
                    "SELECT ISNULL(SUM(TongTien), 0) FROM DonHang WHERE TrangThai = N'Đã giao'"));

                lblDoanhThu.Text = doanhThu.ToString("N0") + "đ";
            }
        }

        private object LayMotGiaTri(SqlConnection conn, string sql)
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            return cmd.ExecuteScalar();
        }
    }
}
