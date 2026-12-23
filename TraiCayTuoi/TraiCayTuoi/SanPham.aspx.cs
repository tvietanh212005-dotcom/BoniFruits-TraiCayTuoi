using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;
using TraiCayTuoi.Models;

namespace TraiCayTuoi
{
    public partial class SanPham : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        // Mã danh mục đang lọc (0 = tất cả). Dùng trong SanPham.aspx để tô sáng nút danh mục.
        protected int MaDMDangChon = 0;


        protected void Page_Load(object sender, EventArgs e)
        {
            // Đọc tham số trên URL: SanPham.aspx?MaDM=2&tuKhoa=tao
            int.TryParse(Request.QueryString["MaDM"], out MaDMDangChon);

            if (!IsPostBack)
            {
                string tuKhoa = Request.QueryString["tuKhoa"];
                txtTimKiem.Text = tuKhoa;

                LoadDanhMuc();
                LoadSanPham(MaDMDangChon, tuKhoa);

                lnkTatCa.CssClass = MaDMDangChon == 0 ? "active" : "";
            }
        }


        // =========================================
        // DANH SÁCH NÚT LỌC DANH MỤC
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

                // Đổi tiêu đề trang theo tên danh mục đang xem
                foreach (DataRow row in dt.Rows)
                {
                    if (Convert.ToInt32(row["MaDM"]) == MaDMDangChon)
                    {
                        lblTieuDe.Text = row["TenDM"].ToString();
                        Page.Title = row["TenDM"].ToString();
                    }
                }
            }
        }


        // =========================================
        // HIỂN THỊ SẢN PHẨM (lọc theo danh mục + từ khóa)
        //   maDM = 0        -> không lọc danh mục
        //   tuKhoa rỗng     -> không lọc từ khóa
        // Dùng tham số (@MaDM, @TuKhoa) để chống SQL Injection
        // COLLATE Latin1_General_CI_AI: so sánh KHÔNG phân biệt hoa/thường
        // và KHÔNG phân biệt dấu -> gõ "dua" vẫn tìm ra "Dừa", "Dưa hấu"...
        // =========================================

        private void LoadSanPham(int maDM, string tuKhoa)
        {
            tuKhoa = (tuKhoa ?? "").Trim();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT sp.MaSP, sp.TenSP, sp.MoTa, sp.DonGia, sp.SoLuong,
                           sp.HinhAnh, sp.DonVi, sp.XuatXu, dm.TenDM
                    FROM SanPham sp
                    INNER JOIN DanhMuc dm ON dm.MaDM = sp.MaDM
                    WHERE sp.TrangThai = 1
                      AND (@MaDM = 0 OR sp.MaDM = @MaDM)
                      AND (@TuKhoa = N''
                           OR sp.TenSP COLLATE Latin1_General_CI_AI LIKE N'%' + @TuKhoa + N'%')
                    ORDER BY dm.ThuTu, sp.MaSP";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = maDM;
                cmd.Parameters.Add("@TuKhoa", SqlDbType.NVarChar, 100).Value = tuKhoa;

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptSanPham.DataSource = dt;
                rptSanPham.DataBind();

                // Thông báo số kết quả / không có kết quả
                pnlKhongCo.Visible = dt.Rows.Count == 0;

                if (tuKhoa != "")
                {
                    lblKetQua.Text = "Tìm thấy " + dt.Rows.Count +
                        " sản phẩm cho từ khóa \"" + Server.HtmlEncode(tuKhoa) + "\"";
                }
                else
                {
                    lblKetQua.Text = dt.Rows.Count + " sản phẩm";
                }
            }
        }


        // =========================================
        // NÚT "+ GIỎ HÀNG" TRÊN TỪNG SẢN PHẨM (Repeater ItemCommand)
        // Lấy lại giá + tồn kho từ CSDL rồi thêm 1 đơn vị vào giỏ
        // =========================================

        protected void rptSanPham_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "ThemGio")
            {
                return;
            }

            int maSP = Convert.ToInt32(e.CommandArgument);

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT MaSP, TenSP, HinhAnh, DonVi, DonGia, SoLuong
                    FROM SanPham
                    WHERE MaSP = @MaSP AND TrangThai = 1", conn);
                cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read() || Convert.ToInt32(r["SoLuong"]) <= 0)
                    {
                        return;
                    }

                    GioHangItem item = new GioHangItem
                    {
                        MaSP = maSP,
                        TenSP = r["TenSP"].ToString(),
                        HinhAnh = r["HinhAnh"].ToString(),
                        DonVi = r["DonVi"].ToString(),
                        DonGia = Convert.ToDecimal(r["DonGia"]),
                        SoLuong = 1,
                        TonKho = Convert.ToInt32(r["SoLuong"])
                    };

                    int trongGio = GioHang.Them(item);

                    pnlDaThem.Visible = true;
                    lblDaThem.Text = "Đã thêm " + item.TenSP + " vào giỏ hàng (trong giỏ: " +
                        trongGio + " " + item.DonVi + "). ";
                }
            }
        }


        // =========================================
        // NÚT TÌM KIẾM
        // Chuyển sang URL có tham số để có thể quay lại / chia sẻ link
        // =========================================

        protected void btnTimKiem_Click(object sender, EventArgs e)
        {
            string tuKhoa = txtTimKiem.Text.Trim();

            string url = "~/SanPham.aspx?tuKhoa=" + Server.UrlEncode(tuKhoa);

            if (MaDMDangChon > 0)
            {
                url += "&MaDM=" + MaDMDangChon;
            }

            Response.Redirect(url);
        }
    }
}
