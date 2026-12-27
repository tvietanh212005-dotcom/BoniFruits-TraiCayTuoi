using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    /// <summary>
    /// Trang giới thiệu cửa hàng.
    /// Nội dung tĩnh, riêng danh mục + số sản phẩm đọc từ CSDL,
    /// phí giao lấy từ QuyTacDonHang (đổi quy tắc 1 chỗ, trang này tự đổi theo).
    /// </summary>
    public partial class GioiThieu : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            litPhiGiao.Text = QuyTacDonHang.PHI_GIAO_HANG.ToString("N0") + "đ";
            litMienPhi.Text = QuyTacDonHang.MIEN_PHI_GIAO_TU.ToString("N0") + "đ";

            lnkHotline.Text = ConfigurationManager.AppSettings["Hotline"];
            lnkHotline.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineSo"];
            lnkHotlineQuaTang.Text = ConfigurationManager.AppSettings["HotlineQuaTang"];
            lnkHotlineQuaTang.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineQuaTangSo"];

            LoadDanhMuc();
        }

        // Chỉ hiện danh mục đang có sản phẩm bán (giống trang chủ)
        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT dm.MaDM, dm.TenDM, COUNT(sp.MaSP) AS SoSanPham
                    FROM DanhMuc dm
                    INNER JOIN SanPham sp ON sp.MaDM = dm.MaDM AND sp.TrangThai = 1
                    GROUP BY dm.MaDM, dm.TenDM, dm.ThuTu
                    ORDER BY dm.ThuTu, dm.TenDM", conn);

                DataTable dt = new DataTable();
                da.Fill(dt);
                rptDanhMuc.DataSource = dt;
                rptDanhMuc.DataBind();
            }
        }
    }
}
