using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi.UserControls
{
    public partial class UC_Header : System.Web.UI.UserControl
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhMuc();
            }

            DanhDauMenuDangChon();
        }


        // =========================================
        // SỐ MÓN TRONG GIỎ HÀNG + TÀI KHOẢN
        // Dùng PreRender (chạy SAU sự kiện Click của nút) để thông tin
        // cập nhật ngay khi khách vừa bấm "Thêm vào giỏ hàng" / "Lưu thay đổi".
        // =========================================

        protected void Page_PreRender(object sender, EventArgs e)
        {
            // Tên tài khoản cũng hiển thị ở đây: nếu khách vừa sửa họ tên (TaiKhoan.aspx)
            // thì menu đổi tên ngay trong lần tải trang đó
            HienThiTaiKhoan();

            int soLuong = GioHang.TongSoLuong();

            lnkGioHang.Text = soLuong > 0
                ? "Giỏ hàng <span class=\"cart-count\">" + soLuong + "</span>"
                : "Giỏ hàng";

            // Số đỏ ở "Đơn hàng": số đơn đang xử lý (chờ xác nhận + đang giao) của khách
            int donDangXuLy = TaiKhoan.DaDangNhap() ? DemDonDangXuLy(TaiKhoan.MaKH()) : 0;
            lnkDonHang.Text = donDangXuLy > 0
                ? "Đơn hàng <span class=\"cart-count\" title=\"Đơn đang xử lý\">" + donDangXuLy + "</span>"
                : "Đơn hàng";
        }

        private int DemDonDangXuLy(int maKH)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT COUNT(*) FROM DonHang
                    WHERE MaKH = @MaKH AND TrangThai IN (N'Chờ xác nhận', N'Đang giao')", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;
                conn.Open();
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }


        // =========================================
        // DANH MỤC TRONG MENU XỔ XUỐNG
        // =========================================

        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = "SELECT MaDM, TenDM FROM DanhMuc ORDER BY ThuTu, TenDM";

                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptDanhMuc.DataSource = dt;
                rptDanhMuc.DataBind();
            }
        }


        // =========================================
        // HIỂN THỊ TÀI KHOẢN THEO SESSION
        //   Session["MaKH"], Session["HoTen"], Session["Quyen"]
        //   được gán khi đăng nhập thành công (trang DangNhap.aspx)
        // =========================================

        private void HienThiTaiKhoan()
        {
            bool daDangNhap = Session["MaKH"] != null;

            pnlChuaDangNhap.Visible = !daDangNhap;
            pnlDaDangNhap.Visible = daDangNhap;

            if (daDangNhap)
            {
                lblHoTen.Text = Server.HtmlEncode(Convert.ToString(Session["HoTen"]));

                // Quản trị viên (0) và nhân viên (2) -> hiện thêm link vào trang quản trị
                lnkQuanTri.Visible = PhanQuyen.VaoDuocKhuQuanTri(Convert.ToInt32(Session["Quyen"]));
            }
        }


        // =========================================
        // TÔ SÁNG MỤC MENU CỦA TRANG ĐANG XEM
        // =========================================

        private void DanhDauMenuDangChon()
        {
            // Ví dụ: "~/SanPham.aspx" -> "sanpham.aspx"
            string trangHienTai = System.IO.Path
                .GetFileName(Page.AppRelativeVirtualPath)
                .ToLower();

            HyperLink[] dsMenu = { lnkTrangChu, lnkSanPham, lnkGioHang, lnkDonHang, lnkLienHe };

            foreach (HyperLink link in dsMenu)
            {
                string trangCuaLink = System.IO.Path
                    .GetFileName(link.NavigateUrl)
                    .ToLower();

                bool laTrangHienTai =
                    trangCuaLink == trangHienTai ||
                    (trangCuaLink == "sanpham.aspx" && trangHienTai == "chitietsanpham.aspx");

                link.CssClass = laTrangHienTai ? "active" : "";
            }
        }


        // =========================================
        // ĐĂNG XUẤT
        // =========================================

        protected void btnDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();     // xóa toàn bộ thông tin đăng nhập (và giỏ hàng)
            Session.Abandon();   // hủy phiên làm việc

            Response.Redirect("~/TrangChu.aspx");
        }
    }
}
