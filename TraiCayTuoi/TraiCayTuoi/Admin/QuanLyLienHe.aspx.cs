using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// Xem tin nhắn khách gửi từ trang Liên hệ, đánh dấu đã xử lý (đã gọi lại).
    /// Quản trị viên và nhân viên đều vào được.
    /// </summary>
    public partial class QuanLyLienHe : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadLienHe();
            }
        }

        private void LoadLienHe()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Tham số rỗng = không lọc theo điều kiện đó
                SqlCommand cmd = new SqlCommand(@"
                    SELECT MaLH, HoTen, SoDienThoai, Email, ChuDe, NoiDung, NgayGui, DaXuLy, NgayXuLy
                    FROM LienHe
                    WHERE (@DaXuLy = '' OR DaXuLy = CASE WHEN @DaXuLy = '1' THEN 1 ELSE 0 END)
                      AND (@TuKhoa = N''
                           OR HoTen LIKE N'%' + @TuKhoa + N'%'
                           OR SoDienThoai LIKE '%' + @TuKhoa + '%'
                           OR NoiDung LIKE N'%' + @TuKhoa + N'%')
                    ORDER BY NgayGui DESC", conn);

                cmd.Parameters.Add("@DaXuLy", SqlDbType.VarChar, 1).Value = ddlTrangThai.SelectedValue;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = txtTuKhoa.Text.Trim();

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                lblSoLuong.Text = dt.Rows.Count + " tin nhắn";
                gvLienHe.DataSource = dt;
                gvLienHe.DataBind();
            }
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvLienHe.PageIndex = 0;
            LoadLienHe();
        }

        protected void gvLienHe_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvLienHe.PageIndex = e.NewPageIndex;
            LoadLienHe();
        }

        protected void gvLienHe_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DoiTrangThai") return;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Đánh dấu đã xử lý thì ghi lại thời điểm, mở lại thì xóa thời điểm
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE LienHe
                    SET DaXuLy = 1 - DaXuLy,
                        NgayXuLy = CASE WHEN DaXuLy = 0 THEN GETDATE() ELSE NULL END
                    WHERE MaLH = @MaLH", conn);
                cmd.Parameters.Add("@MaLH", SqlDbType.Int).Value = Convert.ToInt32(e.CommandArgument);

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Đã cập nhật trạng thái tin nhắn.";
            LoadLienHe();
        }
    }
}
