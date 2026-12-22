using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLyDanhMuc : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhMuc();
            }
        }

        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT dm.MaDM, dm.TenDM, dm.ThuTu,
                           (SELECT COUNT(*) FROM SanPham sp WHERE sp.MaDM = dm.MaDM) AS SoSanPham
                    FROM DanhMuc dm
                    ORDER BY dm.ThuTu, dm.TenDM";

                DataTable dt = new DataTable();
                new SqlDataAdapter(sql, conn).Fill(dt);

                gvDanhMuc.DataSource = dt;
                gvDanhMuc.DataBind();
            }
        }


        // =========================================
        // THÊM
        // =========================================

        protected void btnThem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int thuTu;
            int.TryParse(txtThuTu.Text.Trim(), out thuTu);

            string loi = LuuDanhMuc(0, txtTenDM.Text.Trim(), thuTu);

            if (loi == "")
            {
                txtTenDM.Text = "";
                txtThuTu.Text = "";
                HienThongBao("Đã thêm danh mục.", true);
            }
            else
            {
                HienThongBao(loi, false);
            }

            LoadDanhMuc();
        }


        // =========================================
        // SỬA TRÊN DÒNG
        // =========================================

        protected void gvDanhMuc_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvDanhMuc.EditIndex = e.NewEditIndex;   // dòng này chuyển sang EditItemTemplate
            LoadDanhMuc();
        }

        protected void gvDanhMuc_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvDanhMuc.EditIndex = -1;               // thoát chế độ sửa
            LoadDanhMuc();
        }

        protected void gvDanhMuc_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int maDM = Convert.ToInt32(gvDanhMuc.DataKeys[e.RowIndex].Value);
            GridViewRow row = gvDanhMuc.Rows[e.RowIndex];

            string ten = ((TextBox)row.FindControl("txtSuaTen")).Text.Trim();
            int thuTu;
            int.TryParse(((TextBox)row.FindControl("txtSuaThuTu")).Text.Trim(), out thuTu);

            string loi = LuuDanhMuc(maDM, ten, thuTu);

            if (loi == "")
            {
                gvDanhMuc.EditIndex = -1;
                HienThongBao("Đã cập nhật danh mục.", true);
            }
            else
            {
                HienThongBao(loi, false);
            }

            LoadDanhMuc();
        }


        /// <summary>maDM = 0: thêm mới; khác 0: sửa. Trả về "" nếu thành công.</summary>
        private string LuuDanhMuc(int maDM, string ten, int thuTu)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = maDM == 0
                    ? "INSERT INTO DanhMuc (TenDM, ThuTu) VALUES (@TenDM, @ThuTu)"
                    : "UPDATE DanhMuc SET TenDM = @TenDM, ThuTu = @ThuTu WHERE MaDM = @MaDM";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@TenDM", SqlDbType.NVarChar, 100).Value = ten;
                cmd.Parameters.Add("@ThuTu", SqlDbType.Int).Value = thuTu;
                cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = maDM;

                try
                {
                    conn.Open();
                    cmd.ExecuteNonQuery();
                    return "";
                }
                catch (SqlException ex)
                {
                    // 2627/2601: trùng tên (ràng buộc UNIQUE trên TenDM)
                    if (ex.Number == 2627 || ex.Number == 2601)
                    {
                        return "Tên danh mục \"" + ten + "\" đã tồn tại.";
                    }
                    throw;
                }
            }
        }


        // =========================================
        // XÓA: chỉ xóa được danh mục KHÔNG còn sản phẩm
        // =========================================

        protected void gvDanhMuc_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int maDM = Convert.ToInt32(gvDanhMuc.DataKeys[e.RowIndex].Value);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                SqlCommand cmdKT = new SqlCommand("SELECT COUNT(*) FROM SanPham WHERE MaDM = @MaDM", conn);
                cmdKT.Parameters.Add("@MaDM", SqlDbType.Int).Value = maDM;

                if (Convert.ToInt32(cmdKT.ExecuteScalar()) > 0)
                {
                    HienThongBao("Không xóa được: danh mục còn sản phẩm. Hãy chuyển sản phẩm sang danh mục khác trước.", false);
                }
                else
                {
                    SqlCommand cmd = new SqlCommand("DELETE FROM DanhMuc WHERE MaDM = @MaDM", conn);
                    cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = maDM;
                    cmd.ExecuteNonQuery();
                    HienThongBao("Đã xóa danh mục.", true);
                }
            }

            gvDanhMuc.EditIndex = -1;
            LoadDanhMuc();
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
