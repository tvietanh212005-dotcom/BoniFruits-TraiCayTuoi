using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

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
                // ?loc=moi: đánh giá 1-2 sao chưa xem (từ số đỏ trên menu)
                if (Request.QueryString["loc"] == "moi")
                {
                    ddlHienThi.SelectedValue = "moi";
                }
                LoadDanhGia();
            }
        }

        private void LoadDanhGia()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT dg.MaDG, dg.NgayDanhGia, dg.SoSao, dg.NoiDung, dg.HienThi, dg.DaXem, sp.TenSP, kh.HoTen
                    FROM DanhGia dg
                    INNER JOIN SanPham sp ON sp.MaSP = dg.MaSP
                    INNER JOIN KhachHang kh ON kh.MaKH = dg.MaKH
                    WHERE (@SoSao = 0 OR dg.SoSao = @SoSao)
                      AND (@HienThi = ''
                           OR (@HienThi = 'moi' AND dg.SoSao <= 2 AND dg.DaXem = 0)
                           OR (@HienThi IN ('0', '1') AND dg.HienThi = CASE @HienThi WHEN '1' THEN 1 ELSE 0 END))
                    -- Đánh giá xấu chưa xem lên đầu, sau đó mới nhất trước
                    ORDER BY CASE WHEN dg.SoSao <= 2 AND dg.DaXem = 0 THEN 0 ELSE 1 END, dg.NgayDanhGia DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@SoSao", SqlDbType.Int).Value = Convert.ToInt32(ddlSoSao.SelectedValue);
                cmd.Parameters.Add("@HienThi", SqlDbType.VarChar, 3).Value = ddlHienThi.SelectedValue;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);
                gvDanhGia.DataSource = dt;
                gvDanhGia.DataBind();

                SqlCommand cmdDem = new SqlCommand(
                    "SELECT COUNT(*) FROM DanhGia WHERE SoSao <= 2 AND DaXem = 0", conn);
                conn.Open();
                btnDaXemTatCa.Visible = Convert.ToInt32(cmdDem.ExecuteScalar()) > 0;
            }
        }

        /// <summary>Người đang đăng nhập có phải quản trị viên không (hiện nút Xóa)</summary>
        protected bool LaQuanTri
        {
            get { return PhanQuyen.LaQuanTri(); }
        }

        /// <summary>Đánh giá 1-2 sao chưa xem (dùng trong markup)</summary>
        protected bool LaDanhGiaXauMoi(object soSao, object daXem)
        {
            return Convert.ToInt32(soSao) <= 2 && !Convert.ToBoolean(daXem);
        }

        // Xóa vĩnh viễn 1 đánh giá. Kiểm tra quyền lại ở máy chủ: nút bị ẩn chưa đủ an toàn
        private void XoaDanhGia(int maDG)
        {
            if (!PhanQuyen.LaQuanTri())
            {
                lblThongBao.Visible = true;
                lblThongBao.CssClass = "alert alert-error";
                lblThongBao.Text = "Chỉ quản trị viên mới được xóa đánh giá.";
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM DanhGia WHERE MaDG = @MaDG", conn);
                cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = maDG;
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Đã xóa đánh giá.";
            LoadDanhGia();
        }

        protected void btnDaXemTatCa_Click(object sender, EventArgs e)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("UPDATE DanhGia SET DaXem = 1 WHERE DaXem = 0", conn);
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Đã đánh dấu tất cả đánh giá là đã xem.";
            LoadDanhGia();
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
            if (e.CommandName == "Xoa")
            {
                XoaDanhGia(Convert.ToInt32(e.CommandArgument));
                return;
            }

            if (e.CommandName != "AnHien" && e.CommandName != "DaXem")
            {
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Ẩn/hiện cũng tính là đã xem
                string sql = e.CommandName == "AnHien"
                    ? "UPDATE DanhGia SET HienThi = 1 - HienThi, DaXem = 1 WHERE MaDG = @MaDG"
                    : "UPDATE DanhGia SET DaXem = 1 WHERE MaDG = @MaDG";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaDG", SqlDbType.Int).Value = Convert.ToInt32(e.CommandArgument);
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = e.CommandName == "AnHien" ? "Đã đổi trạng thái hiển thị." : "Đã đánh dấu đã xem.";
            LoadDanhGia();
        }
    }
}
