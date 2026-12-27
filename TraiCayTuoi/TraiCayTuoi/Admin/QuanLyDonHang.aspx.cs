using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLyDonHang : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Lọc nhanh qua URL: ?tt=Đang giao (từ ô đếm trạng thái) hoặc ?MaKH=5 (từ trang khách hàng)
                string tt = Request.QueryString["tt"];
                if (tt != null && ddlTrangThai.Items.FindByValue(tt) != null)
                {
                    ddlTrangThai.SelectedValue = tt;
                }

                // ?tien=chua: đơn chuyển khoản chưa nhận tiền (từ số xanh trên menu)
                if (Request.QueryString["tien"] == "chua")
                {
                    ddlThanhToan.SelectedValue = "chua";
                }

                // Vừa xóa một đơn đã hủy ở trang chi tiết (?xoa=MaDH)
                int maXoa;
                if (int.TryParse(Request.QueryString["xoa"], out maXoa))
                {
                    lblThongBao.Visible = true;
                    lblThongBao.CssClass = "alert alert-success";
                    lblThongBao.Text = "Đã xóa đơn #" + maXoa + ".";
                }

                LoadDemTrangThai();
                LoadDonHang();
            }
        }

        private int MaKHLoc()
        {
            int maKH;
            int.TryParse(Request.QueryString["MaKH"], out maKH);
            return maKH;
        }


        // =========================================
        // ĐẾM SỐ ĐƠN THEO TỪNG TRẠNG THÁI (GROUP BY)
        // =========================================

        private void LoadDemTrangThai()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT TrangThai, COUNT(*) AS SoDon
                    FROM DonHang
                    GROUP BY TrangThai
                    ORDER BY CASE TrangThai
                                 WHEN N'Chờ xác nhận' THEN 1 WHEN N'Đang giao' THEN 2
                                 WHEN N'Đã giao' THEN 3 ELSE 4 END";

                DataTable dt = new DataTable();
                new SqlDataAdapter(sql, conn).Fill(dt);
                rptDemTrangThai.DataSource = dt;
                rptDemTrangThai.DataBind();

                // Đơn chuyển khoản chưa nhận tiền (chưa hủy) - cùng điều kiện với số xanh trên menu
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*) FROM DonHang
                    WHERE PhuongThucTT = N'Chuyển khoản' AND DaThanhToan = 0 AND TrangThai <> N'Đã hủy'", conn);
                conn.Open();
                int chuaNhanTien = Convert.ToInt32(cmd.ExecuteScalar());
                lnkChuaNhanTien.Text = "Chuyển khoản chưa nhận tiền: " + chuaNhanTien;
                lnkChuaNhanTien.Visible = chuaNhanTien > 0;
            }
        }


        // =========================================
        // DANH SÁCH ĐƠN THEO BỘ LỌC
        // =========================================

        private void LoadDonHang()
        {
            DateTime tuNgay, denNgay;
            bool coTuNgay = DateTime.TryParse(txtTuNgay.Text, out tuNgay);
            bool coDenNgay = DateTime.TryParse(txtDenNgay.Text, out denNgay);

            string tuKhoa = txtTimKiem.Text.Trim().TrimStart('#');
            int maDHTim;
            int.TryParse(tuKhoa, out maDHTim);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Lọc đến hết ngày "đến": NgayDat < (denNgay + 1 ngày)
                string sql = @"
                    SELECT MaDH, NgayDat, TenNguoiNhan, SoDienThoai, TongTien, PhuongThucTT, DaThanhToan, TrangThai
                    FROM DonHang
                    WHERE (@TrangThai = N'' OR TrangThai = @TrangThai)
                      AND (@MaKH = 0 OR MaKH = @MaKH)
                      AND (@Tien = '' OR (PhuongThucTT = N'Chuyển khoản' AND DaThanhToan = 0 AND TrangThai <> N'Đã hủy'))
                      AND (@TuNgay IS NULL OR NgayDat >= @TuNgay)
                      AND (@DenNgay IS NULL OR NgayDat < DATEADD(DAY, 1, @DenNgay))
                      AND (@TuKhoa = N''
                           OR MaDH = @MaDHTim
                           OR TenNguoiNhan COLLATE Latin1_General_CI_AI LIKE N'%' + @TuKhoa + N'%'
                           OR SoDienThoai LIKE '%' + @TuKhoa + '%')
                    ORDER BY NgayDat DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@TrangThai", SqlDbType.NVarChar, 50).Value = ddlTrangThai.SelectedValue;
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = MaKHLoc();
                cmd.Parameters.Add("@Tien", SqlDbType.VarChar, 10).Value = ddlThanhToan.SelectedValue;
                cmd.Parameters.Add("@TuNgay", SqlDbType.Date).Value = coTuNgay ? (object)tuNgay : DBNull.Value;
                cmd.Parameters.Add("@DenNgay", SqlDbType.Date).Value = coDenNgay ? (object)denNgay : DBNull.Value;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = tuKhoa;
                cmd.Parameters.Add("@MaDHTim", SqlDbType.Int).Value = maDHTim;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);

                gvDonHang.DataSource = dt;
                gvDonHang.DataBind();

                // Tổng tiền của các đơn đang hiển thị (Compute = tính trên DataTable, không cần truy vấn lại)
                object tong = dt.Rows.Count > 0 ? dt.Compute("SUM(TongTien)", "") : 0;
                lblTongKet.Text = dt.Rows.Count + " đơn · tổng giá trị " +
                    Convert.ToDecimal(tong).ToString("N0") + "đ" +
                    (MaKHLoc() > 0 ? " · đang xem đơn của khách mã " + MaKHLoc() : "");
            }
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvDonHang.PageIndex = 0;
            LoadDonHang();
        }

        protected void gvDonHang_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDonHang.PageIndex = e.NewPageIndex;
            LoadDonHang();
        }
    }
}
