using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// THỐNG KÊ DOANH THU
    /// - Doanh thu chỉ tính đơn "Đã giao" (tiền đã thực thu), theo ngày ĐẶT hàng.
    /// - Có 2 cách nhóm: theo ngày hoặc theo tháng.
    /// </summary>
    public partial class ThongKe : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Mặc định: 6 tháng gần nhất, nhóm theo tháng
                DatKhoang(new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).AddMonths(-5), DateTime.Today, "thang");
                LoadThongKe();
            }
        }

        private void DatKhoang(DateTime tu, DateTime den, string nhom)
        {
            txtTuNgay.Text = tu.ToString("yyyy-MM-dd");
            txtDenNgay.Text = den.ToString("yyyy-MM-dd");
            rblNhom.SelectedValue = nhom;
        }

        /// <summary>Đọc khoảng ngày từ form. Trả về false nếu không hợp lệ.</summary>
        private bool DocKhoang(out DateTime tu, out DateTime den)
        {
            bool ok = DateTime.TryParseExact(txtTuNgay.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out tu)
                    & DateTime.TryParseExact(txtDenNgay.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out den);

            if (!ok)
            {
                HienThongBao("Vui lòng chọn đủ ngày bắt đầu và ngày kết thúc.", false);
                return false;
            }
            if (den < tu)
            {
                HienThongBao("Ngày kết thúc phải sau ngày bắt đầu.", false);
                return false;
            }
            if (rblNhom.SelectedValue == "ngay" && (den - tu).TotalDays > 92)
            {
                HienThongBao("Xem theo ngày tối đa 92 ngày. Khoảng dài hơn hãy chọn \"Theo tháng\".", false);
                return false;
            }
            return true;
        }


        // =========================================
        // NẠP TOÀN BỘ THỐNG KÊ
        // =========================================

        private void LoadThongKe()
        {
            DateTime tu, den;
            if (!DocKhoang(out tu, out den))
            {
                return;
            }

            bool theoNgay = rblNhom.SelectedValue == "ngay";
            lblTieuDeBieuDo.Text = "Doanh thu " + (theoNgay ? "theo ngày" : "theo tháng") +
                " từ " + tu.ToString("dd/MM/yyyy") + " đến " + den.ToString("dd/MM/yyyy");

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                LoadSoLieuTong(conn, tu, den);
                LoadTheoKy(conn, tu, den, theoNgay);
                LoadTopSanPham(conn, tu, den);
                LoadTheoDanhMuc(conn, tu, den);
                LoadTheoTrangThai(conn, tu, den);
            }
        }

        /// <summary>Tạo lệnh SQL có sẵn 2 tham số @Tu, @Den (dùng cho mọi truy vấn trong trang)</summary>
        private SqlCommand TaoLenh(SqlConnection conn, string sql, DateTime tu, DateTime den)
        {
            SqlCommand cmd = new SqlCommand(sql, conn);
            cmd.Parameters.Add("@Tu", SqlDbType.Date).Value = tu;
            cmd.Parameters.Add("@Den", SqlDbType.Date).Value = den;
            return cmd;
        }

        // Điều kiện khoảng ngày dùng chung: lấy đến HẾT ngày @Den
        const string DK_NGAY = " dh.NgayDat >= @Tu AND dh.NgayDat < DATEADD(DAY, 1, @Den) ";


        // ---------- 1. Ô SỐ LIỆU ----------
        private void LoadSoLieuTong(SqlConnection conn, DateTime tu, DateTime den)
        {
            SqlCommand cmd = TaoLenh(conn, @"
                SELECT
                    ISNULL(SUM(CASE WHEN dh.TrangThai = N'Đã giao' THEN dh.TongTien END), 0) AS DoanhThu,
                    COUNT(CASE WHEN dh.TrangThai = N'Đã giao' THEN 1 END)                    AS SoDon,
                    COUNT(CASE WHEN dh.TrangThai = N'Đã hủy' THEN 1 END)                     AS DonHuy,
                    COUNT(*)                                                                AS TongDon
                FROM DonHang dh
                WHERE" + DK_NGAY, tu, den);

            using (SqlDataReader r = cmd.ExecuteReader())
            {
                r.Read();
                decimal doanhThu = Convert.ToDecimal(r["DoanhThu"]);
                int soDon = Convert.ToInt32(r["SoDon"]);
                int donHuy = Convert.ToInt32(r["DonHuy"]);
                int tongDon = Convert.ToInt32(r["TongDon"]);

                lblDoanhThu.Text = doanhThu.ToString("N0") + "đ";
                lblSoDon.Text = soDon.ToString();
                lblTrungBinh.Text = (soDon == 0 ? 0 : doanhThu / soDon).ToString("N0") + "đ";
                lblDonHuy.Text = donHuy + (tongDon == 0 ? "" : " (" + (donHuy * 100.0 / tongDon).ToString("0") + "%)");
            }

            SqlCommand cmdSP = TaoLenh(conn, @"
                SELECT ISNULL(SUM(ct.SoLuong), 0)
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                WHERE dh.TrangThai = N'Đã giao' AND" + DK_NGAY, tu, den);
            lblSoSanPham.Text = Convert.ToInt32(cmdSP.ExecuteScalar()).ToString("N0");

            SqlCommand cmdKH = TaoLenh(conn, @"
                SELECT COUNT(*) FROM KhachHang
                WHERE Quyen = 1 AND NgayTao >= @Tu AND NgayTao < DATEADD(DAY, 1, @Den)", tu, den);
            lblKhachMoi.Text = Convert.ToInt32(cmdKH.ExecuteScalar()).ToString();
        }


        // ---------- 2. THEO KỲ (ngày / tháng) + DỮ LIỆU BIỂU ĐỒ ----------
        private void LoadTheoKy(SqlConnection conn, DateTime tu, DateTime den, bool theoNgay)
        {
            // Nhóm theo ngày: CAST(NgayDat AS DATE).  Theo tháng: ngày đầu tháng.
            string bieuThucKy = theoNgay
                ? "CAST(dh.NgayDat AS DATE)"
                : "DATEFROMPARTS(YEAR(dh.NgayDat), MONTH(dh.NgayDat), 1)";

            SqlCommand cmd = TaoLenh(conn,
                "SELECT " + bieuThucKy + @" AS Ky, COUNT(*) AS SoDon, SUM(dh.TongTien) AS DoanhThu
                 FROM DonHang dh
                 WHERE dh.TrangThai = N'Đã giao' AND" + DK_NGAY + @"
                 GROUP BY " + bieuThucKy, tu, den);

            // Đưa kết quả vào Dictionary để tra theo kỳ
            Dictionary<DateTime, decimal[]> duLieu = new Dictionary<DateTime, decimal[]>();
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    duLieu[Convert.ToDateTime(r["Ky"])] =
                        new decimal[] { Convert.ToDecimal(r["SoDon"]), Convert.ToDecimal(r["DoanhThu"]) };
                }
            }

            // Tạo ĐỦ các kỳ trong khoảng (kỳ không có đơn = 0) để biểu đồ liền mạch
            DataTable bang = new DataTable();
            bang.Columns.Add("Ky");
            bang.Columns.Add("SoDon", typeof(int));
            bang.Columns.Add("DoanhThu", typeof(decimal));

            List<string> nhan = new List<string>();
            List<string> doanhThu = new List<string>();
            List<string> soDon = new List<string>();

            DateTime ky = theoNgay ? tu.Date : new DateTime(tu.Year, tu.Month, 1);
            while (ky <= den)
            {
                decimal[] giaTri;
                if (!duLieu.TryGetValue(ky, out giaTri))
                {
                    giaTri = new decimal[] { 0, 0 };
                }

                string tenKy = theoNgay ? ky.ToString("dd/MM") : ky.ToString("MM/yyyy");
                bang.Rows.Add(theoNgay ? ky.ToString("dd/MM/yyyy") : "Tháng " + tenKy, (int)giaTri[0], giaTri[1]);

                nhan.Add("\"" + tenKy + "\"");
                soDon.Add(((int)giaTri[0]).ToString());
                doanhThu.Add(giaTri[1].ToString("0", CultureInfo.InvariantCulture));

                ky = theoNgay ? ky.AddDays(1) : ky.AddMonths(1);
            }

            gvTheoKy.DataSource = bang;
            gvTheoKy.DataBind();

            // Mảng JavaScript cho Chart.js, ví dụ: ["01/2027","02/2027"] và [1250000,980000]
            litNhan.Text = "[" + string.Join(",", nhan) + "]";
            litDoanhThu.Text = "[" + string.Join(",", doanhThu) + "]";
            litSoDon.Text = "[" + string.Join(",", soDon) + "]";
        }


        // ---------- 3. TOP 10 SẢN PHẨM BÁN CHẠY ----------
        private void LoadTopSanPham(SqlConnection conn, DateTime tu, DateTime den)
        {
            SqlCommand cmd = TaoLenh(conn, @"
                SELECT TOP 10 sp.TenSP, sp.DonVi,
                       SUM(ct.SoLuong) AS SoLuong,
                       SUM(ct.SoLuong * ct.DonGia) AS DoanhThu
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                WHERE dh.TrangThai = N'Đã giao' AND" + DK_NGAY + @"
                GROUP BY sp.MaSP, sp.TenSP, sp.DonVi
                ORDER BY SUM(ct.SoLuong * ct.DonGia) DESC", tu, den);

            DataTable dt = new DataTable();
            new SqlDataAdapter(cmd).Fill(dt);
            gvTopSanPham.DataSource = dt;
            gvTopSanPham.DataBind();
        }


        // ---------- 4. THEO DANH MỤC (kèm tỷ lệ %) ----------
        private void LoadTheoDanhMuc(SqlConnection conn, DateTime tu, DateTime den)
        {
            SqlCommand cmd = TaoLenh(conn, @"
                SELECT dm.TenDM,
                       SUM(ct.SoLuong) AS SoLuong,
                       SUM(ct.SoLuong * ct.DonGia) AS DoanhThu,
                       SUM(ct.SoLuong * ct.DonGia) * 100.0
                           / SUM(SUM(ct.SoLuong * ct.DonGia)) OVER () AS TyLe
                FROM ChiTietDonHang ct
                INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                INNER JOIN DanhMuc dm ON dm.MaDM = sp.MaDM
                WHERE dh.TrangThai = N'Đã giao' AND" + DK_NGAY + @"
                GROUP BY dm.TenDM
                ORDER BY DoanhThu DESC", tu, den);

            DataTable dt = new DataTable();
            new SqlDataAdapter(cmd).Fill(dt);
            gvDanhMuc.DataSource = dt;
            gvDanhMuc.DataBind();
        }


        // ---------- 5. THEO TRẠNG THÁI ----------
        private void LoadTheoTrangThai(SqlConnection conn, DateTime tu, DateTime den)
        {
            SqlCommand cmd = TaoLenh(conn, @"
                SELECT dh.TrangThai, COUNT(*) AS SoDon, SUM(dh.TongTien) AS TongTien
                FROM DonHang dh
                WHERE" + DK_NGAY + @"
                GROUP BY dh.TrangThai
                ORDER BY SoDon DESC", tu, den);

            DataTable dt = new DataTable();
            new SqlDataAdapter(cmd).Fill(dt);
            gvTrangThai.DataSource = dt;
            gvTrangThai.DataBind();
        }


        // =========================================
        // NÚT BẤM
        // =========================================

        protected void btnXem_Click(object sender, EventArgs e)
        {
            LoadThongKe();
        }

        protected void KhoangNhanh_Command(object sender, CommandEventArgs e)
        {
            DateTime homNay = DateTime.Today;

            switch (e.CommandArgument.ToString())
            {
                case "7": DatKhoang(homNay.AddDays(-6), homNay, "ngay"); break;
                case "30": DatKhoang(homNay.AddDays(-29), homNay, "ngay"); break;
                case "thangnay": DatKhoang(new DateTime(homNay.Year, homNay.Month, 1), homNay, "ngay"); break;
                case "6thang": DatKhoang(new DateTime(homNay.Year, homNay.Month, 1).AddMonths(-5), homNay, "thang"); break;
                case "namnay": DatKhoang(new DateTime(homNay.Year, 1, 1), homNay, "thang"); break;
            }

            LoadThongKe();
        }


        // =========================================
        // XUẤT CSV: mở được bằng Excel (có BOM UTF-8 để Excel đọc đúng tiếng Việt)
        // =========================================

        protected void btnXuatCSV_Click(object sender, EventArgs e)
        {
            LoadThongKe();          // nạp lại dữ liệu vào các GridView

            DateTime tu, den;
            if (!DocKhoang(out tu, out den))
            {
                return;
            }

            StringBuilder csv = new StringBuilder();
            csv.AppendLine("BÁO CÁO DOANH THU BONI FRUITS");
            csv.AppendLine("Từ ngày," + tu.ToString("dd/MM/yyyy") + ",Đến ngày," + den.ToString("dd/MM/yyyy"));
            csv.AppendLine("Doanh thu," + O(lblDoanhThu.Text));
            csv.AppendLine("Số đơn đã giao," + O(lblSoDon.Text));
            csv.AppendLine();

            csv.AppendLine("CHI TIẾT THEO KỲ");
            csv.AppendLine("Kỳ,Số đơn,Doanh thu (đ)");
            foreach (GridViewRow row in gvTheoKy.Rows)
            {
                csv.AppendLine(O(row.Cells[0].Text) + "," + O(row.Cells[1].Text) + "," + O(SoThuan(row.Cells[2].Text)));
            }
            csv.AppendLine();

            csv.AppendLine("TOP SẢN PHẨM BÁN CHẠY");
            csv.AppendLine("Hạng,Sản phẩm,Đã bán,Tiền hàng (đ)");
            DataTable top = (DataTable)gvTopSanPham.DataSource;
            for (int i = 0; i < top.Rows.Count; i++)
            {
                DataRow r = top.Rows[i];
                csv.AppendLine((i + 1) + "," + O(r["TenSP"].ToString()) + "," +
                               O(r["SoLuong"] + " " + r["DonVi"]) + "," +
                               Convert.ToDecimal(r["DoanhThu"]).ToString("0", CultureInfo.InvariantCulture));
            }

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.ContentEncoding = Encoding.UTF8;
            Response.AddHeader("Content-Disposition",
                "attachment; filename=ThongKe_" + tu.ToString("yyyyMMdd") + "_" + den.ToString("yyyyMMdd") + ".csv");
            Response.BinaryWrite(Encoding.UTF8.GetPreamble());     // BOM
            Response.Write(csv.ToString());
            Response.End();
        }

        /// <summary>Bọc giá trị trong dấu " để dấu phẩy trong nội dung không làm lệch cột</summary>
        private string O(string giaTri)
        {
            return "\"" + System.Web.HttpUtility.HtmlDecode(giaTri).Replace("\"", "\"\"") + "\"";
        }

        /// <summary>"1.250.000đ" -> "1250000"</summary>
        private string SoThuan(string s)
        {
            StringBuilder sb = new StringBuilder();
            foreach (char c in System.Web.HttpUtility.HtmlDecode(s))
            {
                if (char.IsDigit(c)) sb.Append(c);
            }
            return sb.ToString();
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
