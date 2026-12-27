using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using TraiCayTuoi.Helpers;
using TraiCayTuoi.Models;

namespace TraiCayTuoi
{
    /// <summary>
    /// "Đơn hàng của tôi" kiểu Shopee: tab theo trạng thái (kèm số đỏ),
    /// mỗi đơn 1 thẻ có danh sách sản phẩm, nút Đánh giá / Mua lại / Xem chi tiết.
    /// </summary>
    public partial class DonHangPage : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        private const int SO_DON_MOI_TRANG = 5;
        private const int SO_SAN_PHAM_HIEN = 3;   // mỗi thẻ hiện tối đa 3 sản phẩm, còn lại ghi "+ n sản phẩm khác"

        // Chi tiết của mọi đơn (nạp 1 lần, mỗi thẻ đơn lọc ra phần của mình)
        private DataTable _chiTiet;

        // Mã tab -> tên tab và điều kiện lọc (RowFilter của DataView)
        private static readonly string[,] DS_TAB =
        {
            { "tat-ca",       "Tất cả",       "" },
            { "cho-xac-nhan", "Chờ xác nhận", "TrangThai = 'Chờ xác nhận'" },
            { "dang-giao",    "Đang giao",    "TrangThai = 'Đang giao'" },
            { "cho-danh-gia", "Chờ đánh giá", "ChuaDanhGia = 1" },
            { "da-giao",      "Đã giao",      "TrangThai = 'Đã giao'" },
            { "da-huy",       "Đã hủy",       "TrangThai = 'Đã hủy'" }
        };

        /// <summary>Tab đang xem (từ ?tab=, mặc định "tat-ca"). Dùng trong markup để tô tab.</summary>
        protected string TabHienTai
        {
            get
            {
                string tab = Request.QueryString["tab"];
                for (int i = 0; i < DS_TAB.GetLength(0); i++)
                {
                    if (DS_TAB[i, 0] == tab) return tab;
                }
                return "tat-ca";
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            TaiKhoan.YeuCauDangNhap(this);

            if (!IsPostBack)
            {
                LoadDonHang();
            }
        }

        private void LoadDonHang()
        {
            DataTable donHang = new DataTable();
            _chiTiet = new DataTable();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // Mọi đơn của khách + cột ChuaDanhGia:
                // đơn đã giao còn ít nhất 1 sản phẩm khách chưa đánh giá
                SqlCommand cmd = new SqlCommand(@"
                    SELECT dh.MaDH, dh.NgayDat, dh.TongTien, dh.PhuongThucTT, dh.DaThanhToan, dh.TrangThai,
                           CASE WHEN dh.TrangThai = N'Đã giao' AND EXISTS (
                                    SELECT 1 FROM ChiTietDonHang ct
                                    WHERE ct.MaDH = dh.MaDH
                                      AND NOT EXISTS (SELECT 1 FROM DanhGia dg
                                                      WHERE dg.MaSP = ct.MaSP AND dg.MaKH = dh.MaKH))
                                THEN 1 ELSE 0 END AS ChuaDanhGia
                    FROM DonHang dh
                    WHERE dh.MaKH = @MaKH
                    ORDER BY dh.NgayDat DESC", conn);
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();
                new SqlDataAdapter(cmd).Fill(donHang);

                SqlCommand cmdCT = new SqlCommand(@"
                    SELECT ct.MaDH, ct.MaSP, sp.TenSP, sp.HinhAnh, sp.DonVi, ct.SoLuong, ct.DonGia
                    FROM ChiTietDonHang ct
                    INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                    INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                    WHERE dh.MaKH = @MaKH", conn);
                cmdCT.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();
                new SqlDataAdapter(cmdCT).Fill(_chiTiet);
            }

            LoadTab(donHang);

            // Lọc theo tab đang chọn (DataView.RowFilter: lọc ngay trên DataTable, không truy vấn lại)
            DataView dv = new DataView(donHang);
            dv.RowFilter = DieuKienLoc(TabHienTai);

            HienDanhSach(dv);
        }

        // Tên tab + số đỏ (chỉ 3 tab cần khách chú ý mới có số)
        private void LoadTab(DataTable donHang)
        {
            DataTable tab = new DataTable();
            tab.Columns.Add("Ma");
            tab.Columns.Add("Ten");
            tab.Columns.Add("SoDo", typeof(int));

            for (int i = 0; i < DS_TAB.GetLength(0); i++)
            {
                string ma = DS_TAB[i, 0];
                bool coSoDo = ma == "cho-xac-nhan" || ma == "dang-giao" || ma == "cho-danh-gia";
                int soDo = coSoDo ? donHang.Select(DS_TAB[i, 2]).Length : 0;
                tab.Rows.Add(ma, DS_TAB[i, 1], soDo);
            }

            rptTab.DataSource = tab;
            rptTab.DataBind();
        }

        private string DieuKienLoc(string maTab)
        {
            for (int i = 0; i < DS_TAB.GetLength(0); i++)
            {
                if (DS_TAB[i, 0] == maTab) return DS_TAB[i, 2];
            }
            return "";
        }

        // Phân trang bằng PagedDataSource (Repeater không có sẵn phân trang như GridView)
        private void HienDanhSach(DataView dv)
        {
            int trang;
            if (!int.TryParse(Request.QueryString["trang"], out trang) || trang < 1) trang = 1;

            PagedDataSource pds = new PagedDataSource();
            pds.DataSource = dv;
            pds.AllowPaging = true;
            pds.PageSize = SO_DON_MOI_TRANG;
            int soTrang = Math.Max(1, (int)Math.Ceiling(dv.Count / (double)SO_DON_MOI_TRANG));
            if (trang > soTrang) trang = soTrang;
            pds.CurrentPageIndex = trang - 1;

            rptDonHang.DataSource = pds;
            rptDonHang.DataBind();

            pnlTrong.Visible = dv.Count == 0;
            litTrong.Text = TabHienTai == "tat-ca"
                ? "Bạn chưa có đơn hàng nào."
                : "Không có đơn hàng nào ở mục này.";

            string goc = "~/DonHang.aspx?tab=" + TabHienTai + "&trang=";
            lnkTrangTruoc.Visible = trang > 1;
            lnkTrangTruoc.NavigateUrl = goc + (trang - 1);
            lnkTrangSau.Visible = trang < soTrang;
            lnkTrangSau.NavigateUrl = goc + (trang + 1);
            lblTrang.Visible = soTrang > 1;
            lblTrang.Text = "Trang " + trang + "/" + soTrang;
        }

        // Mỗi thẻ đơn: nạp Repeater sản phẩm lồng bên trong
        protected void rptDonHang_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            int maDH = Convert.ToInt32(DataBinder.Eval(e.Item.DataItem, "MaDH"));
            DataRow[] dong = _chiTiet.Select("MaDH = " + maDH);

            DataTable hien = _chiTiet.Clone();
            for (int i = 0; i < dong.Length && i < SO_SAN_PHAM_HIEN; i++)
            {
                hien.ImportRow(dong[i]);
            }

            Repeater rptSanPham = (Repeater)e.Item.FindControl("rptSanPham");
            rptSanPham.DataSource = hien;
            rptSanPham.DataBind();

            Literal litConLai = (Literal)e.Item.FindControl("litConLai");
            litConLai.Text = dong.Length > SO_SAN_PHAM_HIEN
                ? "<div class='muted order-more'>+ " + (dong.Length - SO_SAN_PHAM_HIEN) + " sản phẩm khác</div>"
                : "";
        }


        // =========================================
        // MUA LẠI: thêm lại các sản phẩm của đơn cũ vào giỏ hàng
        // (chỉ sản phẩm còn bán và còn hàng; số lượng không vượt tồn kho)
        // =========================================

        protected void rptDonHang_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "MuaLai") return;

            int maDH = Convert.ToInt32(e.CommandArgument);
            int soMonThem = 0, soMonHet = 0;

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                // dh.MaKH = @MaKH: chỉ mua lại được đơn của chính mình
                SqlCommand cmd = new SqlCommand(@"
                    SELECT ct.MaSP, ct.SoLuong, sp.TenSP, sp.HinhAnh, sp.DonVi, sp.DonGia,
                           sp.SoLuong AS TonKho, sp.TrangThai
                    FROM ChiTietDonHang ct
                    INNER JOIN DonHang dh ON dh.MaDH = ct.MaDH
                    INNER JOIN SanPham sp ON sp.MaSP = ct.MaSP
                    WHERE ct.MaDH = @MaDH AND dh.MaKH = @MaKH", conn);
                cmd.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        int tonKho = Convert.ToInt32(r["TonKho"]);
                        if (!Convert.ToBoolean(r["TrangThai"]) || tonKho <= 0)
                        {
                            soMonHet++;
                            continue;
                        }

                        // Giá lấy theo giá HIỆN TẠI của sản phẩm, không phải giá trong đơn cũ
                        GioHang.Them(new GioHangItem
                        {
                            MaSP = Convert.ToInt32(r["MaSP"]),
                            TenSP = r["TenSP"].ToString(),
                            HinhAnh = r["HinhAnh"].ToString(),
                            DonVi = r["DonVi"].ToString(),
                            DonGia = Convert.ToDecimal(r["DonGia"]),
                            SoLuong = Convert.ToInt32(r["SoLuong"]),
                            TonKho = tonKho
                        });
                        soMonThem++;
                    }
                }
            }

            if (soMonThem == 0)
            {
                lblThongBao.Visible = true;
                lblThongBao.CssClass = "alert alert-error";
                lblThongBao.Text = "Các sản phẩm trong đơn #" + maDH + " hiện đã hết hàng hoặc ngừng bán.";
                LoadDonHang();
                return;
            }

            // Báo cho trang Giỏ hàng biết có món không thêm được (nếu có)
            Response.Redirect("~/GioHang.aspx" + (soMonHet > 0 ? "?thieu=" + soMonHet : ""));
        }


        // =========================================
        // HÀM DÙNG TRONG MARKUP
        // =========================================

        /// <summary>Dòng mô tả ngắn cạnh trạng thái (giống Shopee)</summary>
        protected string MoTaTrangThai(string trangThai)
        {
            switch (trangThai)
            {
                case "Chờ xác nhận": return "Chờ cửa hàng xác nhận";
                case "Đang giao": return "Đơn hàng đang được giao đến bạn";
                case "Đã giao": return "Giao hàng thành công";
                default: return "Đơn hàng đã hủy";
            }
        }

        /// <summary>Đơn chuyển khoản, chưa trả tiền, chưa hủy -> nhắc khách chuyển khoản</summary>
        protected bool CanNhacTien(object phuongThuc, object daThanhToan, object trangThai)
        {
            return phuongThuc.ToString() == "Chuyển khoản"
                && !Convert.ToBoolean(daThanhToan)
                && trangThai.ToString() != "Đã hủy";
        }

        /// <summary>Màu nhãn trạng thái</summary>
        protected string CssTrangThai(string trangThai)
        {
            switch (trangThai)
            {
                case "Chờ xác nhận": return "badge-wait";
                case "Đang giao": return "badge-ship";
                case "Đã giao": return "badge-done";
                default: return "badge-cancel";
            }
        }
    }
}
