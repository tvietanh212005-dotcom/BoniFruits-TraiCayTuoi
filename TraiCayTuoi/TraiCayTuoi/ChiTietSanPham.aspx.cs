using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TraiCayTuoi
{
    public partial class ChiTietSanPham : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;


        // =========================================
        // ĐƠN GIÁ VÀ TỒN KHO LƯU TRONG VIEWSTATE
        // Đọc CSDL 1 lần khi mở trang, các lần bấm +/- sau đó
        // lấy lại từ ViewState, không phải truy vấn CSDL nữa.
        // =========================================

        private decimal DonGia
        {
            get { return ViewState["DonGia"] == null ? 0 : (decimal)ViewState["DonGia"]; }
            set { ViewState["DonGia"] = value; }
        }

        private int TonKho
        {
            get { return ViewState["TonKho"] == null ? 0 : (int)ViewState["TonKho"]; }
            set { ViewState["TonKho"] = value; }
        }


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadChiTietSanPham();
            }
        }


        // =========================================
        // LẤY MÃ SẢN PHẨM TRÊN URL: ChiTietSanPham.aspx?MaSP=5
        // =========================================

        private int GetMaSP()
        {
            int maSP;

            if (!int.TryParse(Request.QueryString["MaSP"], out maSP))
            {
                return 0;
            }

            return maSP;
        }


        // =========================================
        // HIỂN THỊ CHI TIẾT SẢN PHẨM
        // =========================================

        private void LoadChiTietSanPham()
        {
            int maSP = GetMaSP();

            // URL không có MaSP hợp lệ -> quay về danh sách
            if (maSP <= 0)
            {
                Response.Redirect("~/SanPham.aspx");
                return;
            }

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT sp.MaSP, sp.TenSP, sp.MoTa, sp.DonGia, sp.SoLuong,
                           sp.HinhAnh, sp.DonVi, sp.CongDung, sp.XuatXu,
                           sp.MaDM, dm.TenDM
                    FROM SanPham sp
                    INNER JOIN DanhMuc dm ON dm.MaDM = sp.MaDM
                    WHERE sp.MaSP = @MaSP
                      AND sp.TrangThai = 1";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

                conn.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    // Không có sản phẩm (sai mã hoặc đã ẩn) -> quay về danh sách
                    if (!reader.Read())
                    {
                        Response.Redirect("~/SanPham.aspx");
                        return;
                    }

                    // TÊN + TIÊU ĐỀ TRANG
                    string tenSP = reader["TenSP"].ToString();
                    lblTenSP.Text = tenSP;
                    lblTenBreadcrumb.Text = tenSP;
                    Page.Title = tenSP;

                    // DANH MỤC (link breadcrumb về đúng danh mục)
                    string tenDM = reader["TenDM"].ToString();
                    lblDanhMuc.Text = tenDM;
                    lnkDanhMuc.Text = tenDM;
                    lnkDanhMuc.NavigateUrl = "~/SanPham.aspx?MaDM=" + reader["MaDM"];

                    lblXuatXu.Text = reader["XuatXu"] == DBNull.Value
                        ? "Đang cập nhật"
                        : reader["XuatXu"].ToString();

                    // HÌNH ẢNH
                    imgSanPham.ImageUrl = "~/Images/" + reader["HinhAnh"];
                    imgSanPham.AlternateText = tenSP;

                    // MÔ TẢ, CÔNG DỤNG
                    lblMoTa.Text = reader["MoTa"].ToString();

                    lblCongDung.Text = reader["CongDung"] == DBNull.Value
                        ? "Thông tin công dụng đang được cập nhật."
                        : reader["CongDung"].ToString();

                    // ĐƠN GIÁ, ĐƠN VỊ
                    DonGia = Convert.ToDecimal(reader["DonGia"]);

                    string donVi = reader["DonVi"].ToString();
                    lblDonVi.Text = donVi == "" ? "kg" : donVi;

                    lblDonGia.Text = DonGia.ToString("N0") + "đ";
                    lblDonGia2.Text = DonGia.ToString("N0") + "đ";

                    // TỒN KHO
                    TonKho = Convert.ToInt32(reader["SoLuong"]);
                    CaiDatTonKho();

                    // LƯU Ý THEO DANH MỤC
                    HienThiLuuY(tenDM == "Nước ép");
                }
            }

            CapNhatSoLuong(1);
        }


        // =========================================
        // TỒN KHO: giới hạn số lượng được mua
        // =========================================

        private void CaiDatTonKho()
        {
            if (TonKho > 0)
            {
                lblTonKho.Text = "Còn " + TonKho + " " + lblDonVi.Text;

                // RangeValidator: chỉ cho mua từ 1 đến số tồn kho
                rvSoLuong.MaximumValue = TonKho.ToString();
                rvSoLuong.ErrorMessage = "Số lượng phải từ 1 đến " + TonKho + ".";
            }
            else
            {
                lblTonKho.Text = "Hết hàng";

                // Hết hàng: khóa nút mua và tắt Validator
                // (RangeValidator báo lỗi nếu MaximumValue < MinimumValue)
                rvSoLuong.Enabled = false;
                btnThemGioHang.Enabled = false;
                btnThemGioHang.Text = "Sản phẩm tạm hết hàng";
                btnTang.Enabled = false;
                btnGiam.Enabled = false;
                txtSoLuong.Enabled = false;
            }
        }


        private void HienThiLuuY(bool laNuocEp)
        {
            if (laNuocEp)
            {
                litLuuY.Text = @"
                    <ol>
                        <li>Nước ép nên được bảo quản lạnh sau khi nhận hàng.</li>
                        <li>Nên sử dụng trong thời gian ngắn để đảm bảo hương vị và chất lượng.</li>
                        <li>Lắc đều trước khi uống.</li>
                        <li>Không nên để sản phẩm ở nhiệt độ phòng trong thời gian dài.</li>
                        <li>Nếu sản phẩm có vấn đề, khách hàng vui lòng liên hệ bộ phận hỗ trợ.</li>
                    </ol>";
            }
            else
            {
                litLuuY.Text = @"
                    <ol>
                        <li>Trái cây được lựa chọn và chuẩn bị theo đơn hàng để đảm bảo độ tươi.</li>
                        <li>Khách hàng nên rửa sạch trái cây trước khi sử dụng.</li>
                        <li>Bảo quản trái cây ở nơi thoáng mát hoặc trong ngăn mát tủ lạnh tùy từng loại.</li>
                        <li>Trái cây sau khi cắt nên sử dụng sớm để đảm bảo chất lượng.</li>
                        <li>Nếu sản phẩm có vấn đề, khách hàng vui lòng liên hệ bộ phận hỗ trợ.</li>
                    </ol>";
            }
        }


        // =========================================
        // SỐ LƯỢNG: đọc ô nhập, cập nhật và tính tổng tiền
        // =========================================

        private int DocSoLuong()
        {
            int soLuong;

            if (!int.TryParse(txtSoLuong.Text.Trim(), out soLuong))
            {
                soLuong = 1;
            }

            return soLuong;
        }

        /// <summary>
        /// Đặt số lượng mới (tự giới hạn trong khoảng 1..TonKho) rồi tính lại tổng tiền.
        /// </summary>
        private void CapNhatSoLuong(int soLuong)
        {
            if (soLuong < 1)
            {
                soLuong = 1;
            }

            if (TonKho > 0 && soLuong > TonKho)
            {
                soLuong = TonKho;
            }

            txtSoLuong.Text = soLuong.ToString();
            lblSoLuong2.Text = soLuong.ToString();

            decimal tongTien = DonGia * soLuong;
            lblTongTien.Text = tongTien.ToString("N0") + "đ";
        }

        protected void btnGiam_Click(object sender, EventArgs e)
        {
            CapNhatSoLuong(DocSoLuong() - 1);
        }

        protected void btnTang_Click(object sender, EventArgs e)
        {
            CapNhatSoLuong(DocSoLuong() + 1);
        }

        // Người dùng tự gõ số rồi rời khỏi ô -> tính lại tổng tiền
        protected void txtSoLuong_TextChanged(object sender, EventArgs e)
        {
            CapNhatSoLuong(DocSoLuong());
        }


        // =========================================
        // TÌM KIẾM -> chuyển sang trang Sản phẩm
        // =========================================

        protected void btnSearchDetail_Click(object sender, EventArgs e)
        {
            string tuKhoa = txtSearchDetail.Text.Trim();

            Response.Redirect("~/SanPham.aspx?tuKhoa=" + Server.UrlEncode(tuKhoa));
        }


        // =========================================
        // THÊM VÀO GIỎ HÀNG
        // (Giỏ hàng lưu trong Session sẽ làm ở giai đoạn 3)
        // =========================================

        protected void btnThemGioHang_Click(object sender, EventArgs e)
        {
            // Validator chạy cả phía server: nếu số lượng sai thì dừng
            if (!Page.IsValid)
            {
                return;
            }

            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert alert-success";
            lblThongBao.Text = "Chức năng giỏ hàng sẽ hoạt động ở giai đoạn 3.";
        }
    }
}
