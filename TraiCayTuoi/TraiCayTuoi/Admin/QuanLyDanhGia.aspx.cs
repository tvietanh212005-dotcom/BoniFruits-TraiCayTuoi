using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLyDanhGia : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhGia();
            }
        }

        private void LoadDanhGia()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT dg.MaDG, dg.NgayDanhGia, dg.SoSao, dg.NoiDung, dg.HienThi, sp.TenSP, kh.HoTen
                    FROM DanhGia dg
                    INNER JOIN SanPham sp ON sp.MaSP = dg.MaSP
                    INNER JOIN KhachHang kh ON kh.MaKH = dg.MaKH
                    WHERE (@SoSao = 0 OR dg.SoSao = @SoSao)
                      AND (@HienThi = '' OR dg.HienThi = CASE @HienThi WHEN '1' THEN 1 ELSE 0 END)
                    ORDER BY dg.NgayDanhGia DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@SoSao", SqlDbType.Int).Value = Convert.ToInt32(ddlSoSao.SelectedValue);
                cmd.Parameters.Add("@HienThi", SqlDbType.VarChar, 1).Value = ddlHienThi.SelectedValue;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);
                gvDanhGia.DataSource = dt;
                gvDanhGia.DataBind();
            }
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvDanhGia.PageIndex = 0;
            LoadDanhGia();
        }

        protected void gvDanhGia_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDanhGia.PageIndex = e.NewPageIndex;
            LoadDanhGia();
        }

        // Ẩn đánh giá không phù hợp (ngôn từ xấu, spam...): không xóa, chỉ không hiện ra trang sản phẩm
        protected void gvDanhGia_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "AnHien")
            {
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("UPDATE DanhGia SET HienThi = 1 - HienThi WHERE MaDG = @MaDG", conn);
                cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = Convert.ToInt32(e.CommandArgument);
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Đã đổi trạng thái hiển thị.";
            LoadDanhGia();
        }
    }
}
