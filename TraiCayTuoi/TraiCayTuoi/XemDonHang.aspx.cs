using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi
{
    public partial class XemDonHang : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        /// <summary>Đơn đã giao -> hiện link "Đánh giá sản phẩm" (dùng trong Repeater)</summary>
        protected bool DaGiao = false;


        protected void Page_Load(object sender, EventArgs e)
        {
            TaiKhoan.YeuCauDangNhap(this);

            if (!IsPostBack)
            {
                LoadDonHang();
            }
        }

        private int GetMaDH()
        {
            int maDH;
            int.TryParse(Request.QueryString["MaDH"], out maDH);
            return maDH;
        }


        // =========================================
        // HIỂN THỊ ĐƠN HÀNG (chỉ đơn của chính khách này)
        // =========================================

        private void LoadDonHang()
        {
            int maDH = GetMaDH();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                SqlCommand cmd = new SqlCommand(@"
                    SELECT * FROM DonHang WHERE MaDH = @MaDH AND MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                string trangThai;

                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        Response.Redirect("~/DonHang.aspx");
                        return;
                    }

                    trangThai = r["TrangThai"].ToString();
                    DaGiao = trangThai == "Đã giao";

                    lblMaDH.Text = maDH.ToString();
                    Page.Title = "Đơn hàng #" + maDH;
                    lblTrangThai.Text = trangThai;
                    lblTrangThai.CssClass = "badge " + CssTrangThai(trangThai);
                    litTienTrinh.Text = VeTienTrinh(trangThai);

                    lblNguoiNhan.Text = Server.HtmlEncode(r["TenNguoiNhan"].ToString());
                    lblSdt.Text = Server.HtmlEncode(r["SoDienThoai"].ToString());
                    lblDiaChi.Text = Server.HtmlEncode(r["DiaChiGiao"].ToString());
                    lblGhiChu.Text = r["GhiChu"] == DBNull.Value ? "(không có)" : Server.HtmlEncode(r["GhiChu"].ToString());
                    lblNgayDat.Text = Convert.ToDateTime(r["NgayDat"]).ToString("dd/MM/yyyy HH:mm");

                    lblTamTinh.Text = Convert.ToDecimal(r["TamTinh"]).ToString("N0") + "đ";
                    decimal phi = Convert.ToDecimal(r["PhiGiaoHang"]);
                    lblPhiGiao.Text = phi == 0 ? "Miễn phí" : phi.ToString("N0") + "đ";
                    decimal giam = Convert.ToDecimal(r["GiamGia"]);
                    lblGiamGia.Text = giam == 0 ? "0đ" : "-" + giam.ToString("N0") + "đ";
                    lblMaCode.Text = r["MaCode"] == DBNull.Value ? "" : "(" + r["MaCode"] + ")";
                    lblTongTien.Text = Convert.ToDecimal(r["TongTien"]).ToString("N0") + "đ";

                    string pt = r["PhuongThucTT"].ToString();
                    lblPhuongThuc.Text = pt == "COD" ? "Khi nhận hàng (COD)" : "Chuyển khoản";
                    lblDaThanhToan.Text = Convert.ToBoolean(r["DaThanhToan"]) ? "Đã thanh toán" : "Chưa thanh toán";

                    btnHuyDon.Visible = trangThai == "Chờ xác nhận";
                }

                // CHI TIẾT ĐƠN (JOIN với SanPham để lấy tên, ảnh)
                SqlCommand cmdCT = new SqlCommand(@"
                    SELECT ct.MaSP, sp.TenSP, sp.HinhAnh, sp.DonVi, ct.SoLuong, ct.DonGia,
                           ct.SoLuong * ct.DonGia AS ThanhTien,
                           CASE WHEN EXISTS (SELECT 1 FROM DanhGia dg
                                             WHERE dg.MaSP = ct.MaSP AND dg.MaKH = @MaKH)
                                THEN 1 ELSE 0 END AS DaDanhGia
                    FROM ChiTietDonHang ct
                    INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                    WHERE ct.MaDH = @MaDH", conn);
                cmdCT.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                cmdCT.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmdCT).Fill(dt);
                rptChiTiet.DataSource = dt;
                rptChiTiet.DataBind();
            }
        }


        // =========================================
        // HỦY ĐƠN - TRANSACTION: đổi trạng thái + TRẢ LẠI TỒN KHO + trả lượt mã giảm giá
        // =========================================

        protected void btnHuyDon_Click(object sender, EventArgs e)
        {
            int maDH = GetMaDH();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                SqlTransaction tran = conn.BeginTransaction();

                try
                {
                    // 1. Chỉ hủy được khi đơn của mình VÀ còn "Chờ xác nhận"
                    SqlCommand cmdHuy = new SqlCommand(@"
                        UPDATE DonHang
                        SET TrangThai = N'Đã hủy', NgayCapNhat = GETDATE()
                        WHERE MaDH = @MaDH AND MaKH = @MaKH AND TrangThai = N'Chờ xác nhận'", conn, tran);
                    cmdHuy.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                    cmdHuy.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                    if (cmdHuy.ExecuteNonQuery() != 1)
                    {
                        // Có thể cửa hàng vừa xác nhận đơn
                        tran.Rollback();
                        HienThongBao("Không thể hủy: đơn hàng đã được cửa hàng xử lý.", false);
                        LoadDonHang();
                        return;
                    }

                    // 2. Trả lại tồn kho (UPDATE kết hợp JOIN)
                    SqlCommand cmdKho = new SqlCommand(@"
                        UPDATE sp
                        SET sp.SoLuong = sp.SoLuong + ct.SoLuong
                        FROM SanPham sp
                        INNER JOIN ChiTietDonHang ct ON ct.MaSP = sp.MaSP
                        WHERE ct.MaDH = @MaDH", conn, tran);
                    cmdKho.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                    cmdKho.ExecuteNonQuery();

                    // 3. Trả lại 1 lượt dùng cho mã giảm giá (nếu đơn có dùng mã)
                    SqlCommand cmdMa = new SqlCommand(@"
                        UPDATE MaGiamGia
                        SET SoLuotDaDung = SoLuotDaDung - 1
                        WHERE SoLuotDaDung > 0
                          AND MaCode = (SELECT MaCode FROM DonHang WHERE MaDH = @MaDH)", conn, tran);
                    cmdMa.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                    cmdMa.ExecuteNonQuery();

                    tran.Commit();
                }
                catch
                {
                    tran.Rollback();
                    throw;
                }
            }

            HienThongBao("Đã hủy đơn hàng #" + maDH + ".", true);
            LoadDonHang();
        }


        // =========================================
        // HIỂN THỊ
        // =========================================

        private string VeTienTrinh(string trangThai)
        {
            if (trangThai == "Đã hủy")
            {
                return "<div class=\"steps\"><div class=\"step cancel\">Đơn hàng đã bị hủy</div></div>";
            }

            string[] cacBuoc = { "Chờ xác nhận", "Đang giao", "Đã giao" };
            int viTri = Array.IndexOf(cacBuoc, trangThai);

            StringBuilder sb = new StringBuilder("<div class=\"steps\">");
            for (int i = 0; i < cacBuoc.Length; i++)
            {
                sb.Append("<div class=\"step" + (i <= viTri ? " done" : "") + "\">" +
                          (i + 1) + ". " + cacBuoc[i] + "</div>");
            }
            sb.Append("</div>");
            return sb.ToString();
        }

        private string CssTrangThai(string trangThai)
        {
            switch (trangThai)
            {
                case "Chờ xác nhận": return "badge-wait";
                case "Đang giao": return "badge-ship";
                case "Đã giao": return "badge-done";
                default: return "badge-cancel";
            }
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
