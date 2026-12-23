using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;

namespace TraiCayTuoi.Admin
{
    public partial class ChiTietDonHangAdmin : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        private int MaDH
        {
            get
            {
                int ma;
                int.TryParse(Request.QueryString["MaDH"], out ma);
                return ma;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDonHang();
            }
        }


        // =========================================
        // HIỂN THỊ ĐƠN + CHỈ HIỆN NÚT HỢP LỆ
        // =========================================

        private void LoadDonHang()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                SqlCommand cmd = new SqlCommand(@"
                    SELECT dh.*, kh.HoTen, kh.Email
                    FROM DonHang dh
                    INNER JOIN KhachHang kh ON kh.MaKH = dh.MaKH
                    WHERE dh.MaDH = @MaDH", conn);
                cmd.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;

                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        Response.Redirect("~/Admin/QuanLyDonHang.aspx");
                        return;
                    }

                    string trangThai = r["TrangThai"].ToString();
                    string phuongThuc = r["PhuongThucTT"].ToString();
                    bool daThanhToan = Convert.ToBoolean(r["DaThanhToan"]);

                    lblMaDH.Text = MaDH.ToString();
                    Page.Title = "Đơn hàng #" + MaDH;
                    lblTrangThai.Text = trangThai;
                    lblTrangThai.CssClass = XuLyDonHang.CssTrangThai(trangThai);

                    lblNguoiNhan.Text = Server.HtmlEncode(r["TenNguoiNhan"].ToString());
                    lblSdt.Text = Server.HtmlEncode(r["SoDienThoai"].ToString());
                    lblDiaChi.Text = Server.HtmlEncode(r["DiaChiGiao"].ToString());
                    lblGhiChu.Text = r["GhiChu"] == DBNull.Value ? "(không có)" : Server.HtmlEncode(r["GhiChu"].ToString());

                    lblKhachHang.Text = Server.HtmlEncode(r["HoTen"].ToString()) + " · " + Server.HtmlEncode(r["Email"].ToString());
                    lnkDonCuaKhach.NavigateUrl = "~/Admin/QuanLyDonHang.aspx?MaKH=" + r["MaKH"];

                    lblTamTinh.Text = Convert.ToDecimal(r["TamTinh"]).ToString("N0") + "đ";
                    decimal phi = Convert.ToDecimal(r["PhiGiaoHang"]);
                    lblPhiGiao.Text = phi == 0 ? "Miễn phí" : phi.ToString("N0") + "đ";
                    decimal giam = Convert.ToDecimal(r["GiamGia"]);
                    lblGiamGia.Text = giam == 0 ? "0đ" : "-" + giam.ToString("N0") + "đ";
                    lblMaCode.Text = r["MaCode"] == DBNull.Value ? "" : "(" + r["MaCode"] + ")";
                    lblTongTien.Text = Convert.ToDecimal(r["TongTien"]).ToString("N0") + "đ";
                    lblPhuongThuc.Text = phuongThuc;
                    lblDaThanhToan.Text = daThanhToan ? "Đã thanh toán" : "Chưa thanh toán";
                    lblNgayDat.Text = Convert.ToDateTime(r["NgayDat"]).ToString("dd/MM/yyyy HH:mm");
                    lblNgayCapNhat.Text = r["NgayCapNhat"] == DBNull.Value
                        ? "-" : Convert.ToDateTime(r["NgayCapNhat"]).ToString("dd/MM/yyyy HH:mm");

                    // Nút nào hiện phụ thuộc vào quy tắc chuyển trạng thái
                    btnXacNhan.Visible = XuLyDonHang.DuocChuyen(trangThai, XuLyDonHang.DANG_GIAO);
                    btnDaGiao.Visible = XuLyDonHang.DuocChuyen(trangThai, XuLyDonHang.DA_GIAO);
                    btnHuy.Visible = XuLyDonHang.DuocChuyen(trangThai, XuLyDonHang.DA_HUY);

                    // Xác nhận nhận tiền: chỉ với đơn chuyển khoản, chưa thanh toán, chưa hủy
                    btnDaThanhToan.Visible = phuongThuc == "Chuyển khoản" && !daThanhToan
                                             && trangThai != XuLyDonHang.DA_HUY;

                    btnXoaDon.Visible = trangThai == XuLyDonHang.DA_HUY && PhanQuyen.LaQuanTri();

                    lblKetThuc.Text = (trangThai == XuLyDonHang.DA_GIAO || trangThai == XuLyDonHang.DA_HUY)
                        ? "Đơn đã kết thúc, không thể đổi trạng thái." : "";

                    // Đơn chuyển khoản đã trả tiền mà bị hủy -> nhắc hoàn tiền cho khách
                    if (trangThai == XuLyDonHang.DA_HUY && daThanhToan && phuongThuc == "Chuyển khoản")
                    {
                        lblKetThuc.Text += " Khách đã chuyển khoản: cần hoàn tiền cho khách.";
                        lblKetThuc.CssClass = "stock-low";
                    }
                }

                SqlCommand cmdCT = new SqlCommand(@"
                    SELECT sp.TenSP, sp.HinhAnh, sp.DonVi, ct.SoLuong, ct.DonGia, ct.SoLuong * ct.DonGia AS ThanhTien
                    FROM ChiTietDonHang ct
                    INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                    WHERE ct.MaDH = @MaDH", conn);
                cmdCT.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmdCT).Fill(dt);
                gvChiTiet.DataSource = dt;
                gvChiTiet.DataBind();
            }
        }


        // =========================================
        // ĐỔI TRẠNG THÁI: 3 nút dùng chung 1 hàm (OnCommand + CommandArgument)
        // =========================================

        protected void DoiTrangThai_Command(object sender, CommandEventArgs e)
        {
            string trangThaiMoi = e.CommandArgument.ToString();
            string loi = XuLyDonHang.DoiTrangThai(MaDH, trangThaiMoi);

            if (loi == "")
            {
                HienThongBao("Đã chuyển đơn sang \"" + trangThaiMoi + "\"." +
                    (trangThaiMoi == XuLyDonHang.DA_HUY ? " Tồn kho đã được cộng lại." : ""), true);
            }
            else
            {
                HienThongBao(loi, false);
            }

            LoadDonHang();
        }

        protected void btnDaThanhToan_Click(object sender, EventArgs e)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
                    UPDATE DonHang SET DaThanhToan = 1, NgayCapNhat = GETDATE()
                    WHERE MaDH = @MaDH AND TrangThai <> N'Đã hủy'", conn);
                cmd.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            HienThongBao("Đã xác nhận nhận tiền chuyển khoản.", true);
            LoadDonHang();
        }

        // =========================================
        // XÓA ĐƠN ĐÃ HỦY
        // Xóa chi tiết trước rồi mới xóa đơn (khóa ngoại ChiTietDonHang -> DonHang),
        // gói trong 1 Transaction: lỗi giữa chừng thì không xóa gì cả.
        // Tồn kho và lượt mã giảm giá đã được trả lại lúc hủy nên không cần xử lý thêm.
        // =========================================

        protected void btnXoaDon_Click(object sender, EventArgs e)
        {
            // Kiểm tra lại ở máy chủ: nút bị ẩn chưa đủ, người dùng có thể tự gửi yêu cầu
            if (!PhanQuyen.LaQuanTri())
            {
                HienThongBao("Chỉ quản trị viên mới được xóa đơn.", false);
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                SqlTransaction tran = conn.BeginTransaction();

                try
                {
                    SqlCommand cmdTT = new SqlCommand(
                        "SELECT TrangThai FROM DonHang WITH (UPDLOCK) WHERE MaDH = @MaDH", conn, tran);
                    cmdTT.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;
                    object tt = cmdTT.ExecuteScalar();

                    if (tt == null || tt.ToString() != XuLyDonHang.DA_HUY)
                    {
                        tran.Rollback();
                        HienThongBao("Chỉ xóa được đơn đang ở trạng thái \"Đã hủy\".", false);
                        LoadDonHang();
                        return;
                    }

                    SqlCommand cmdCT = new SqlCommand(
                        "DELETE FROM ChiTietDonHang WHERE MaDH = @MaDH", conn, tran);
                    cmdCT.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;
                    cmdCT.ExecuteNonQuery();

                    SqlCommand cmdDH = new SqlCommand(
                        "DELETE FROM DonHang WHERE MaDH = @MaDH AND TrangThai = N'Đã hủy'", conn, tran);
                    cmdDH.Parameters.Add("@MaDH", SqlDbType.Int).Value = MaDH;
                    cmdDH.ExecuteNonQuery();

                    tran.Commit();
                }
                catch
                {
                    tran.Rollback();
                    throw;
                }
            }

            Response.Redirect("~/Admin/QuanLyDonHang.aspx?xoa=" + MaDH);
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
