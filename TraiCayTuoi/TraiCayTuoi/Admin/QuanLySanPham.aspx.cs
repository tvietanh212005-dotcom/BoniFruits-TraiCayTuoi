using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLySanPham : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhMuc();

                // ?loc=het: sản phẩm đang bán nhưng hết hàng (từ số cam trên menu)
                if (Request.QueryString["loc"] == "het")
                {
                    ddlTrangThai.SelectedValue = "het";
                }

                // Thông báo sau khi lưu ở trang SanPhamForm (SanPhamForm chuyển về kèm ?luu=ok)
                if (Request.QueryString["luu"] == "ok")
                {
                    HienThongBao("Đã lưu sản phẩm.", true);
                }

                LoadSanPham();
            }
        }

        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlDataAdapter da = new SqlDataAdapter(
                    "SELECT MaDM, TenDM FROM DanhMuc ORDER BY ThuTu, TenDM", conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlDanhMuc.DataSource = dt;
                ddlDanhMuc.DataTextField = "TenDM";
                ddlDanhMuc.DataValueField = "MaDM";
                ddlDanhMuc.DataBind();

                // Thêm lựa chọn "Tất cả" lên đầu danh sách
                ddlDanhMuc.Items.Insert(0, new ListItem("Tất cả danh mục", "0"));
            }
        }


        // =========================================
        // DANH SÁCH SẢN PHẨM THEO BỘ LỌC
        // DaBan: tổng số lượng đã bán trong các đơn "Đã giao" (truy vấn con)
        // =========================================

        private void LoadSanPham()
        {
            string trangThai = ddlTrangThai.SelectedValue;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT sp.MaSP, sp.TenSP, sp.DonGia, sp.DonVi, sp.SoLuong, sp.HinhAnh,
                           sp.XuatXu, sp.TrangThai, dm.TenDM,
                           ISNULL((SELECT SUM(ct.SoLuong)
                                   FROM ChiTietDonHang ct
                                   INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                                   WHERE ct.MaSP = sp.MaSP AND dh.TrangThai = N'Đã giao'), 0) AS DaBan
                    FROM SanPham sp
                    INNER JOIN DanhMuc dm ON dm.MaDM = sp.MaDM
                    WHERE (@MaDM = 0 OR sp.MaDM = @MaDM)
                      AND (@TuKhoa = N'' OR sp.TenSP COLLATE Latin1_General_CI_AI LIKE N'%' + @TuKhoa + N'%')
                      AND (@TrangThai = '' OR
                           (@TrangThai = '1' AND sp.TrangThai = 1) OR
                           (@TrangThai = '0' AND sp.TrangThai = 0) OR
                           (@TrangThai = 'saphet' AND sp.SoLuong <= 10) OR
                           (@TrangThai = 'het' AND sp.TrangThai = 1 AND sp.SoLuong <= 0))
                    ORDER BY sp.MaSP DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = Convert.ToInt32(ddlDanhMuc.SelectedValue);
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = txtTimKiem.Text.Trim();
                cmd.Parameters.Add("@TrangThai", SqlDbType.VarChar, 10).Value = trangThai;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmd).Fill(dt);

                gvSanPham.DataSource = dt;
                gvSanPham.DataBind();

                lblSoLuong.Text = dt.Rows.Count + " sản phẩm";

                SqlCommand cmdHet = new SqlCommand(
                    "SELECT COUNT(*) FROM SanPham WHERE TrangThai = 1 AND SoLuong <= 0", conn);
                conn.Open();   // Fill ở trên đã tự đóng kết nối
                int soHet = Convert.ToInt32(cmdHet.ExecuteScalar());
                lnkHetHang.Visible = soHet > 0 && trangThai != "het";
                lnkHetHang.Text = "Có " + soHet + " sản phẩm đang bán nhưng đã hết hàng. Bấm để xem và nhập thêm.";
            }
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvSanPham.PageIndex = 0;
            LoadSanPham();
        }

        protected void gvSanPham_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSanPham.PageIndex = e.NewPageIndex;
            LoadSanPham();
        }


        // =========================================
        // NÚT TRÊN TỪNG DÒNG: ẨN/HIỆN, XÓA
        // =========================================

        protected void gvSanPham_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "AnHien" && e.CommandName != "Xoa")
            {
                return;   // lệnh "Page" của phân trang
            }

            int maSP = Convert.ToInt32(e.CommandArgument);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                if (e.CommandName == "AnHien")
                {
                    // Đảo trạng thái: 1 -> 0, 0 -> 1
                    SqlCommand cmd = new SqlCommand(
                        "UPDATE SanPham SET TrangThai = 1 - TrangThai WHERE MaSP = @MaSP", conn);
                    cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;
                    cmd.ExecuteNonQuery();

                    HienThongBao("Đã đổi trạng thái sản phẩm mã " + maSP + ".", true);
                }
                else
                {
                    // Sản phẩm đã có trong đơn hàng thì KHÔNG xóa (để đơn cũ vẫn xem được),
                    // chỉ cho ẩn
                    SqlCommand cmdKT = new SqlCommand(
                        "SELECT COUNT(*) FROM ChiTietDonHang WHERE MaSP = @MaSP", conn);
                    cmdKT.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

                    if (Convert.ToInt32(cmdKT.ExecuteScalar()) > 0)
                    {
                        HienThongBao("Không xóa được: sản phẩm đã có trong đơn hàng. Hãy dùng chức năng Ẩn.", false);
                    }
                    else
                    {
                        SqlCommand cmdXoa = new SqlCommand(@"
                            DELETE FROM DanhGia WHERE MaSP = @MaSP;
                            DELETE FROM SanPham WHERE MaSP = @MaSP;", conn);
                        cmdXoa.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;
                        cmdXoa.ExecuteNonQuery();

                        HienThongBao("Đã xóa sản phẩm mã " + maSP + ".", true);
                    }
                }
            }

            LoadSanPham();
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
