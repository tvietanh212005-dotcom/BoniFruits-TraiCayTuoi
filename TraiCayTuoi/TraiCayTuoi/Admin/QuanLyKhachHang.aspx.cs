using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLyKhachHang : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadKhachHang();
            }
        }

        // Chỉ hiện tài khoản khách hàng (Quyen = 1), không hiện tài khoản admin
        private void LoadKhachHang()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT kh.MaKH, kh.HoTen, kh.Email, kh.SoDienThoai, kh.NgayTao, kh.TrangThai,
                           (SELECT COUNT(*) FROM DonHang dh WHERE dh.MaKH = kh.MaKH) AS SoDon,
                           ISNULL((SELECT SUM(dh.TongTien) FROM DonHang dh
                                   WHERE dh.MaKH = kh.MaKH AND dh.TrangThai = N'Đã giao'), 0) AS DaChi
                    FROM KhachHang kh
                    WHERE kh.Quyen = 1
                      AND (@TrangThai = '' OR kh.TrangThai = CASE @TrangThai WHEN '1' THEN 1 ELSE 0 END)
                      AND (@TuKhoa = N''
                           OR kh.HoTen COLLATE Latin1_General_CI_AI LIKE N'%' + @TuKhoa + N'%'
                           OR kh.Email LIKE '%' + @TuKhoa + '%'
                           OR kh.SoDienThoai LIKE '%' + @TuKhoa + '%')
                    ORDER BY kh.NgayTao DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@TrangThai", SqlDbType.VarChar, 1).Value = ddlTrangThai.SelectedValue;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = txtTimKiem.Text.Trim();

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);

                gvKhachHang.DataSource = dt;
                gvKhachHang.DataBind();
                lblSoLuong.Text = dt.Rows.Count + " khách hàng";
            }
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvKhachHang.PageIndex = 0;
            LoadKhachHang();
        }

        protected void gvKhachHang_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvKhachHang.PageIndex = e.NewPageIndex;
            LoadKhachHang();
        }

        // KHÓA / MỞ KHÓA: tài khoản bị khóa sẽ không đăng nhập được (kiểm tra ở DangNhap.aspx)
        protected void gvKhachHang_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "KhoaMo")
            {
                return;
            }

            int maKH = Convert.ToInt32(e.CommandArgument);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(
                    "UPDATE KhachHang SET TrangThai = 1 - TrangThai WHERE MaKH = @MaKH AND Quyen = 1", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Đã đổi trạng thái tài khoản mã " + maKH + ".";

            LoadKhachHang();
        }
    }
}
