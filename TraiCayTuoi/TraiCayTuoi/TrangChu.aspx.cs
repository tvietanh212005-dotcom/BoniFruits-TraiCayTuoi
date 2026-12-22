using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TraiCayTuoi
{
    public partial class TrangChu : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        // Số sản phẩm hiển thị cho mỗi danh mục trên trang chủ
        const int SO_SAN_PHAM_MOI_DANH_MUC = 4;


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhMuc();
            }
        }


        // =========================================
        // LẤY DANH SÁCH DANH MỤC (Repeater ngoài)
        // =========================================

        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Chỉ lấy danh mục ĐANG CÓ sản phẩm bán (danh mục trống không hiện ra trang chủ)
                string sql = @"
                    SELECT dm.MaDM, dm.TenDM
                    FROM DanhMuc dm
                    WHERE EXISTS (SELECT 1 FROM SanPham sp
                                  WHERE sp.MaDM = dm.MaDM AND sp.TrangThai = 1)
                    ORDER BY dm.ThuTu, dm.TenDM";

                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptDanhMuc.DataSource = dt;
                rptDanhMuc.DataBind();
            }
        }


        // =========================================
        // LẤY SẢN PHẨM CỦA 1 DANH MỤC (Repeater trong)
        // Được gọi từ TrangChu.aspx:
        //   DataSource='<%# LaySanPhamTheoDanhMuc(...) %>'
        // nên phải là protected (trang .aspx mới gọi được)
        // =========================================

        protected DataTable LaySanPhamTheoDanhMuc(int maDM)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT TOP (@SoLuong)
                           MaSP, TenSP, DonGia, DonVi, HinhAnh, XuatXu
                    FROM SanPham
                    WHERE TrangThai = 1
                      AND MaDM = @MaDM
                    ORDER BY MaSP";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@SoLuong", SqlDbType.Int).Value = SO_SAN_PHAM_MOI_DANH_MUC;
                cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = maDM;

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                return dt;
            }
        }
    }
}
