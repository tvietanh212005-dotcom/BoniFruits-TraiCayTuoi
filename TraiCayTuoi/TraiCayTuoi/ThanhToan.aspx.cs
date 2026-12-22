using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;
using TraiCayTuoi.Models;

namespace TraiCayTuoi
{
    public partial class ThanhToan : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        /// <summary>Mã giảm giá đã áp dụng thành công (giữ qua các lần postback).</summary>
        private string MaCodeDaApDung
        {
            get { return Convert.ToString(ViewState["MaCode"]); }
            set { ViewState["MaCode"] = value; }
        }


        protected void Page_Load(object sender, EventArgs e)
        {
            // 1. Bắt buộc đăng nhập
            TaiKhoan.YeuCauDangNhap(this);

            // 2. Giỏ trống -> quay lại giỏ hàng
            if (GioHang.Lay().Count == 0)
            {
                Response.Redirect("~/GioHang.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LamMoiGioHangTuCSDL();
                DienThongTinKhachHang();
                HienThongTinNganHang();
            }

            HienThiDonHang();
        }


        // =========================================
        // CẬP NHẬT GIÁ / TỒN KHO MỚI NHẤT TỪ CSDL
        // Giá có thể đã đổi, hàng có thể đã hết kể từ lúc khách thêm vào giỏ.
        // =========================================

        private void LamMoiGioHangTuCSDL()
        {
            List<GioHangItem> gio = GioHang.Lay();
            List<string> thayDoi = new List<string>();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                foreach (GioHangItem item in gio.ToArray())
                {
                    SqlCommand cmd = new SqlCommand(
                        "SELECT DonGia, SoLuong, TrangThai FROM SanPham WHERE MaSP = @MaSP", conn);
                    cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = item.MaSP;

                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (!r.Read() || !Convert.ToBoolean(r["TrangThai"]) || Convert.ToInt32(r["SoLuong"]) <= 0)
                        {
                            gio.Remove(item);
                            thayDoi.Add(item.TenSP + " đã hết hàng nên được bỏ khỏi giỏ");
                            continue;
                        }

                        item.DonGia = Convert.ToDecimal(r["DonGia"]);
                        item.TonKho = Convert.ToInt32(r["SoLuong"]);

                        if (item.SoLuong > item.TonKho)
                        {
                            item.SoLuong = item.TonKho;
                            thayDoi.Add(item.TenSP + " chỉ còn " + item.TonKho + " " + item.DonVi);
                        }
                    }
                }
            }

            if (gio.Count == 0)
            {
                Response.Redirect("~/GioHang.aspx");
                return;
            }

            if (thayDoi.Count > 0)
            {
                HienThongBao("Giỏ hàng đã được cập nhật: " + string.Join("; ", thayDoi) + ".", false);
            }
        }


        // =========================================
        // ĐIỀN SẴN THÔNG TIN TỪ TÀI KHOẢN
        // =========================================

        private void DienThongTinKhachHang()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT HoTen, SoDienThoai, DiaChi FROM KhachHang WHERE MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        txtTenNguoiNhan.Text = r["HoTen"].ToString();
                        txtSoDienThoai.Text = r["SoDienThoai"].ToString();
                        txtDiaChi.Text = r["DiaChi"].ToString();
                    }
                }
            }
        }

        private void HienThongTinNganHang()
        {
            // Thông tin tài khoản lấy từ Web.config (appSettings) để dễ thay đổi
            lblNganHang.Text = ConfigurationManager.AppSettings["NganHang"];
            lblSoTaiKhoan.Text = ConfigurationManager.AppSettings["SoTaiKhoan"];
            lblChuTaiKhoan.Text = ConfigurationManager.AppSettings["ChuTaiKhoan"];
        }

        protected void rblThanhToan_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlChuyenKhoan.Visible = rblThanhToan.SelectedValue == "Chuyển khoản";
        }


        // =========================================
        // HIỂN THỊ SẢN PHẨM + TÍNH TỔNG TIỀN
        // =========================================

        private void HienThiDonHang()
        {
            rptSanPham.DataSource = GioHang.Lay();
            rptSanPham.DataBind();

            decimal tamTinh = GioHang.TamTinh();
            decimal phiGiao = QuyTacDonHang.TinhPhiGiaoHang(tamTinh);
            decimal giamGia = 0;

            // Mã đã áp dụng trước đó: kiểm tra lại (giỏ có thể đã thay đổi)
            if (MaCodeDaApDung != "")
            {
                string loi;
                if (!QuyTacDonHang.KiemTraMaGiamGia(MaCodeDaApDung, tamTinh, out giamGia, out loi))
                {
                    HienKetQuaMa(loi, false);
                    MaCodeDaApDung = "";
                    giamGia = 0;
                }
            }

            lblTamTinh.Text = tamTinh.ToString("N0") + "đ";
            lblPhiGiao.Text = phiGiao == 0 ? "Miễn phí" : phiGiao.ToString("N0") + "đ";
            lblGiamGia.Text = giamGia == 0 ? "0đ" : "-" + giamGia.ToString("N0") + "đ";
            lblTongTien.Text = (tamTinh + phiGiao - giamGia).ToString("N0") + "đ";

            btnBoMa.Visible = MaCodeDaApDung != "";
            pnlMaGiam.Visible = MaCodeDaApDung == "";
        }


        // =========================================
        // MÃ GIẢM GIÁ
        // =========================================

        protected void btnApDung_Click(object sender, EventArgs e)
        {
            string ma = txtMaGiam.Text.Trim().ToUpper();

            if (ma == "")
            {
                HienKetQuaMa("Vui lòng nhập mã giảm giá.", false);
                return;
            }

            decimal giam;
            string loi;

            if (QuyTacDonHang.KiemTraMaGiamGia(ma, GioHang.TamTinh(), out giam, out loi))
            {
                MaCodeDaApDung = ma;
                HienKetQuaMa("Đã áp dụng mã " + ma + ": giảm " + giam.ToString("N0") + "đ.", true);
            }
            else
            {
                MaCodeDaApDung = "";
                HienKetQuaMa(loi, false);
            }

            HienThiDonHang();
        }

        protected void btnBoMa_Click(object sender, EventArgs e)
        {
            MaCodeDaApDung = "";
            txtMaGiam.Text = "";
            lblMaGiam.Visible = false;
            HienThiDonHang();
        }


        // =========================================
        // ĐẶT HÀNG - LƯU TRONG 1 GIAO DỊCH (TRANSACTION)
        //   Tất cả các bước thành công  -> Commit (lưu thật)
        //   Bất kỳ bước nào lỗi         -> Rollback (như chưa có gì xảy ra)
        // =========================================

        protected void btnDatHang_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            List<GioHangItem> gio = GioHang.Lay();
            int maDH;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                SqlTransaction tran = conn.BeginTransaction();

                try
                {
                    // ---- BƯỚC 1: lấy GIÁ và TỒN KHO thật trong CSDL (không tin giá trong Session) ----
                    decimal tamTinh = 0;
                    Dictionary<int, decimal> giaThat = new Dictionary<int, decimal>();

                    foreach (GioHangItem item in gio)
                    {
                        // UPDLOCK: khóa dòng sản phẩm đến hết giao dịch,
                        // tránh 2 khách cùng mua món cuối cùng một lúc
                        SqlCommand cmdSP = new SqlCommand(@"
                            SELECT DonGia, SoLuong, TrangThai
                            FROM SanPham WITH (UPDLOCK, ROWLOCK)
                            WHERE MaSP = @MaSP", conn, tran);
                        cmdSP.Parameters.Add("@MaSP", SqlDbType.Int).Value = item.MaSP;

                        using (SqlDataReader r = cmdSP.ExecuteReader())
                        {
                            if (!r.Read() || !Convert.ToBoolean(r["TrangThai"]))
                            {
                                throw new LoiDatHang(item.TenSP + " hiện không còn bán.");
                            }

                            if (Convert.ToInt32(r["SoLuong"]) < item.SoLuong)
                            {
                                throw new LoiDatHang(item.TenSP + " chỉ còn " + r["SoLuong"] + " " + item.DonVi + ".");
                            }

                            decimal gia = Convert.ToDecimal(r["DonGia"]);
                            giaThat[item.MaSP] = gia;
                            tamTinh += gia * item.SoLuong;
                        }
                    }

                    // ---- BƯỚC 2: phí giao hàng + mã giảm giá ----
                    decimal phiGiao = QuyTacDonHang.TinhPhiGiaoHang(tamTinh);
                    decimal giamGia = 0;
                    string maCode = MaCodeDaApDung;

                    if (maCode != "")
                    {
                        string loi;
                        if (!QuyTacDonHang.KiemTraMaGiamGia(conn, tran, maCode, tamTinh, out giamGia, out loi))
                        {
                            throw new LoiDatHang(loi);
                        }
                    }

                    decimal tongTien = tamTinh + phiGiao - giamGia;

                    // ---- BƯỚC 3: thêm ĐƠN HÀNG, lấy mã đơn vừa tạo (OUTPUT INSERTED.MaDH) ----
                    SqlCommand cmdDH = new SqlCommand(@"
                        INSERT INTO DonHang (MaKH, NgayDat, TamTinh, PhiGiaoHang, GiamGia, TongTien, MaCode,
                                             TrangThai, TenNguoiNhan, SoDienThoai, DiaChiGiao, GhiChu, PhuongThucTT)
                        OUTPUT INSERTED.MaDH
                        VALUES (@MaKH, GETDATE(), @TamTinh, @PhiGiao, @GiamGia, @TongTien, @MaCode,
                                N'Chờ xác nhận', @TenNguoiNhan, @SoDienThoai, @DiaChi, @GhiChu, @PhuongThuc)", conn, tran);

                    cmdDH.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();
                    cmdDH.Parameters.Add("@TamTinh", SqlDbType.Decimal).Value = tamTinh;
                    cmdDH.Parameters.Add("@PhiGiao", SqlDbType.Decimal).Value = phiGiao;
                    cmdDH.Parameters.Add("@GiamGia", SqlDbType.Decimal).Value = giamGia;
                    cmdDH.Parameters.Add("@TongTien", SqlDbType.Decimal).Value = tongTien;
                    cmdDH.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value =
                        maCode == "" ? (object)DBNull.Value : maCode;
                    cmdDH.Parameters.Add("@TenNguoiNhan", SqlDbType.NVarChar, 100).Value = txtTenNguoiNhan.Text.Trim();
                    cmdDH.Parameters.Add("@SoDienThoai", SqlDbType.VarChar, 20).Value = txtSoDienThoai.Text.Trim();
                    cmdDH.Parameters.Add("@DiaChi", SqlDbType.NVarChar, 255).Value = txtDiaChi.Text.Trim();
                    cmdDH.Parameters.Add("@GhiChu", SqlDbType.NVarChar, 500).Value =
                        txtGhiChu.Text.Trim() == "" ? (object)DBNull.Value : txtGhiChu.Text.Trim();
                    cmdDH.Parameters.Add("@PhuongThuc", SqlDbType.NVarChar, 50).Value = rblThanhToan.SelectedValue;

                    maDH = Convert.ToInt32(cmdDH.ExecuteScalar());

                    // ---- BƯỚC 4: thêm CHI TIẾT + TRỪ TỒN KHO ----
                    foreach (GioHangItem item in gio)
                    {
                        SqlCommand cmdCT = new SqlCommand(@"
                            INSERT INTO ChiTietDonHang (MaDH, MaSP, SoLuong, DonGia)
                            VALUES (@MaDH, @MaSP, @SoLuong, @DonGia)", conn, tran);
                        cmdCT.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                        cmdCT.Parameters.Add("@MaSP", SqlDbType.Int).Value = item.MaSP;
                        cmdCT.Parameters.Add("@SoLuong", SqlDbType.Int).Value = item.SoLuong;
                        cmdCT.Parameters.Add("@DonGia", SqlDbType.Decimal).Value = giaThat[item.MaSP];
                        cmdCT.ExecuteNonQuery();

                        // Điều kiện "SoLuong >= @SoLuong": không bao giờ để tồn kho bị âm
                        SqlCommand cmdKho = new SqlCommand(@"
                            UPDATE SanPham
                            SET SoLuong = SoLuong - @SoLuong
                            WHERE MaSP = @MaSP AND SoLuong >= @SoLuong", conn, tran);
                        cmdKho.Parameters.Add("@SoLuong", SqlDbType.Int).Value = item.SoLuong;
                        cmdKho.Parameters.Add("@MaSP", SqlDbType.Int).Value = item.MaSP;

                        if (cmdKho.ExecuteNonQuery() != 1)
                        {
                            throw new LoiDatHang(item.TenSP + " không đủ số lượng trong kho.");
                        }
                    }

                    // ---- BƯỚC 5: tăng số lượt đã dùng của mã giảm giá ----
                    if (maCode != "")
                    {
                        SqlCommand cmdMa = new SqlCommand(@"
                            UPDATE MaGiamGia
                            SET SoLuotDaDung = SoLuotDaDung + 1
                            WHERE MaCode = @MaCode
                              AND (SoLuotToiDa IS NULL OR SoLuotDaDung < SoLuotToiDa)", conn, tran);
                        cmdMa.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value = maCode;

                        if (cmdMa.ExecuteNonQuery() != 1)
                        {
                            throw new LoiDatHang("Mã giảm giá vừa hết lượt sử dụng.");
                        }
                    }

                    // ---- TẤT CẢ THÀNH CÔNG -> LƯU THẬT ----
                    tran.Commit();
                }
                catch (LoiDatHang ex)
                {
                    // Lỗi nghiệp vụ (hết hàng, mã hết hạn...): hủy giao dịch, báo cho khách
                    tran.Rollback();
                    HienThongBao("Không thể đặt hàng: " + ex.Message, false);
                    LamMoiGioHangTuCSDL();
                    HienThiDonHang();
                    return;
                }
                catch
                {
                    // Lỗi khác (mất kết nối...): hủy giao dịch rồi báo lỗi lên trên
                    tran.Rollback();
                    throw;
                }
            }

            // Đặt hàng xong: xóa giỏ, sang trang thành công
            GioHang.XoaHet();
            Response.Redirect("~/DatHangThanhCong.aspx?MaDH=" + maDH);
        }


        // =========================================
        // THÔNG BÁO
        // =========================================

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }

        private void HienKetQuaMa(string noiDung, bool thanhCong)
        {
            lblMaGiam.Visible = true;
            lblMaGiam.Text = noiDung;
            lblMaGiam.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }


    /// <summary>
    /// Lỗi nghiệp vụ khi đặt hàng (hết hàng, mã hết hạn...).
    /// Tách riêng để phân biệt với lỗi hệ thống.
    /// </summary>
    public class LoiDatHang : Exception
    {
        public LoiDatHang(string thongBao) : base(thongBao) { }
    }
}
