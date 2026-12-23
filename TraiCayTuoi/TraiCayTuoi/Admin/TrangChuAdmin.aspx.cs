using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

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
                // Admin.Master chuyển về đây khi nhân viên mở trang chỉ dành cho quản trị viên
                if (Request.QueryString["loi"] == "quyen")
                {
                    lblThongBao.Visible = true;
                    lblThongBao.CssClass = "alert alert-error";
                    lblThongBao.Text = "Trang đó chỉ dành cho quản trị viên.";
                }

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

                if (PhanQuyen.LaQuanTri())
                {
                    // ISNULL: chưa có đơn nào thì SUM trả về NULL -> đổi thành 0
                    decimal doanhThu = Convert.ToDecimal(LayMotGiaTri(conn,
                        "SELECT ISNULL(SUM(TongTien), 0) FROM DonHang WHERE TrangThai = N'Đã giao'"));

                    lblDoanhThu.Text = doanhThu.ToString("N0") + "đ";
                }
                else
                {
                    // Nhân viên không xem doanh thu
                    lblTieuDeO4.Text = "Đơn đang giao";
                    lblDoanhThu.CssClass = "";
                    lblDoanhThu.Text = LayMotGiaTri(conn,
                        "SELECT COUNT(*) FROM DonHang WHERE TrangThai = N'Đang giao'").ToString();
                }

                // 5 đơn mới nhất
                DataTable dtDon = new DataTable();
                new SqlDataAdapter(new SqlCommand(@"
                    SELECT TOP 5 MaDH, NgayDat, TenNguoiNhan, TongTien, TrangThai
                    FROM DonHang ORDER BY NgayDat DESC", conn)).Fill(dtDon);
                gvDonMoi.DataSource = dtDon;
                gvDonMoi.DataBind();

                // Sản phẩm đang bán nhưng sắp hết hàng
                DataTable dtSapHet = new DataTable();
                new SqlDataAdapter(new SqlCommand(@"
                    SELECT MaSP, TenSP, SoLuong, DonVi
                    FROM SanPham WHERE TrangThai = 1 AND SoLuong <= 10
                    ORDER BY SoLuong", conn)).Fill(dtSapHet);
                gvSapHet.DataSource = dtSapHet;
                gvSapHet.DataBind();
            }
        }

        private object LayMotGiaTri(SqlConnection conn, string sql)
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            return cmd.ExecuteScalar();
        }
    }
}
