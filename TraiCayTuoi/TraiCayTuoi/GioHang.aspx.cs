using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;
using TraiCayTuoi.Models;

namespace TraiCayTuoi
{
    // Đặt tên lớp là GioHangPage để không trùng với lớp tiện ích Helpers.GioHang
    public partial class GioHangPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Từ nút "Mua lại" ở trang Đơn hàng: có món không thêm được vì hết hàng / ngừng bán
                int thieu;
                if (int.TryParse(Request.QueryString["thieu"], out thieu) && thieu > 0)
                {
                    HienThongBao("Đã thêm lại các sản phẩm còn hàng. Có " + thieu +
                        " sản phẩm đã hết hàng hoặc ngừng bán nên không thêm được.", false);
                }
                HienThiGioHang();
            }
        }


        // =========================================
        // HIỂN THỊ GIỎ HÀNG + TÍNH TIỀN
        // =========================================

        private void HienThiGioHang()
        {
            List<GioHangItem> gio = GioHang.Lay();

            bool coHang = gio.Count > 0;
            pnlTrong.Visible = !coHang;
            pnlCoHang.Visible = coHang;

            gvGioHang.DataSource = gio;
            gvGioHang.DataBind();

            if (!coHang)
            {
                return;
            }

            decimal tamTinh = GioHang.TamTinh();
            decimal phiGiao = QuyTacDonHang.TinhPhiGiaoHang(tamTinh);
            decimal conThieu = QuyTacDonHang.ConThieuDeMienPhi(tamTinh);

            lblTamTinh.Text = tamTinh.ToString("N0") + "đ";
            lblPhiGiao.Text = phiGiao == 0 ? "Miễn phí" : phiGiao.ToString("N0") + "đ";
            lblTongCong.Text = (tamTinh + phiGiao).ToString("N0") + "đ";

            lblGoiYMienPhi.Text = conThieu > 0
                ? "Mua thêm " + conThieu.ToString("N0") + "đ để được miễn phí giao hàng."
                : "Đơn hàng được miễn phí giao hàng.";
        }


        // =========================================
        // NÚT XÓA TRÊN TỪNG DÒNG (GridView RowCommand)
        // =========================================

        protected void gvGioHang_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Xoa")
            {
                int maSP = Convert.ToInt32(e.CommandArgument);
                GioHang.Xoa(maSP);

                HienThongBao("Đã xóa sản phẩm khỏi giỏ hàng.", true);
                HienThiGioHang();
            }
        }


        // =========================================
        // CẬP NHẬT SỐ LƯỢNG: đọc TextBox trên từng dòng của GridView
        // =========================================

        private void LuuSoLuongDaSua()
        {
            foreach (GridViewRow row in gvGioHang.Rows)
            {
                int maSP = Convert.ToInt32(gvGioHang.DataKeys[row.RowIndex].Value);
                TextBox txt = (TextBox)row.FindControl("txtSoLuong");

                int soLuong;
                if (int.TryParse(txt.Text.Trim(), out soLuong))
                {
                    GioHang.CapNhat(maSP, soLuong);   // <= 0 thì tự xóa khỏi giỏ
                }
            }
        }

        protected void btnCapNhat_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            LuuSoLuongDaSua();
            HienThongBao("Đã cập nhật giỏ hàng.", true);
            HienThiGioHang();
        }

        protected void btnXoaHet_Click(object sender, EventArgs e)
        {
            GioHang.XoaHet();
            HienThiGioHang();
        }

        protected void btnThanhToan_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            // Lưu số lượng khách vừa sửa (nếu quên bấm Cập nhật) rồi mới sang thanh toán
            LuuSoLuongDaSua();

            if (GioHang.Lay().Count == 0)
            {
                HienThiGioHang();
                return;
            }

            Response.Redirect("~/ThanhToan.aspx");
        }


        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
