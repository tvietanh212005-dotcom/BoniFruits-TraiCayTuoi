using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using TraiCayTuoi.Helpers;
using TraiCayTuoi.Models;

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

        // Thông tin cần cho giỏ hàng, cũng giữ trong ViewState
        private string TenSP
        {
            get { return Convert.ToString(ViewState["TenSP"]); }
            set { ViewState["TenSP"] = value; }
        }

        private string HinhAnh
        {
            get { return Convert.ToString(ViewState["HinhAnh"]); }
            set { ViewState["HinhAnh"] = value; }
        }


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadChiTietSanPham();
                LoadDanhGia();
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
                    TenSP = tenSP;
                    HinhAnh = reader["HinhAnh"].ToString();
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
        // THÊM VÀO GIỎ HÀNG (lưu trong Session qua lớp GioHang)
        // =========================================

        protected void btnThemGioHang_Click(object sender, EventArgs e)
        {
            // Validator chạy cả phía server: nếu số lượng sai thì dừng
            if (!Page.IsValid || TonKho <= 0)
            {
                return;
            }

            int soLuongThem = DocSoLuong();

            GioHangItem item = new GioHangItem
            {
                MaSP = GetMaSP(),
                TenSP = TenSP,
                HinhAnh = HinhAnh,
                DonVi = lblDonVi.Text,
                DonGia = DonGia,
                SoLuong = soLuongThem,
                TonKho = TonKho
            };

            int soLuongTrongGio = GioHang.Them(item);

            pnlDaThem.Visible = true;

            if (soLuongTrongGio < soLuongThem || soLuongTrongGio == TonKho)
            {
                lblThongBao.Text = "Giỏ hàng đã có " + soLuongTrongGio + " " + lblDonVi.Text +
                    " " + TenSP + " (tối đa theo số lượng còn trong kho). ";
            }
            else
            {
                lblThongBao.Text = "Đã thêm " + soLuongThem + " " + lblDonVi.Text + " " + TenSP +
                    " vào giỏ hàng (trong giỏ: " + soLuongTrongGio + "). ";
            }
        }


        // =========================================
        // ĐÁNH GIÁ SẢN PHẨM
        // =========================================

        private void LoadDanhGia()
        {
            int maSP = GetMaSP();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // 1. ĐIỂM TRUNG BÌNH + SỐ LƯỢT
                SqlCommand cmdTk = new SqlCommand(@"
                    SELECT COUNT(*) AS SoLuot, AVG(CAST(SoSao AS FLOAT)) AS TrungBinh
                    FROM DanhGia
                    WHERE MaSP = @MaSP AND HienThi = 1", conn);
                cmdTk.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

                using (SqlDataReader r = cmdTk.ExecuteReader())
                {
                    r.Read();
                    int soLuot = Convert.ToInt32(r["SoLuot"]);

                    if (soLuot == 0)
                    {
                        lblTongQuanDanhGia.Text = "Chưa có đánh giá nào.";
                        lblSaoTrungBinh.Text = "Chưa có đánh giá";
                    }
                    else
                    {
                        double tb = Convert.ToDouble(r["TrungBinh"]);
                        string sao = VeSao(tb);

                        lblTongQuanDanhGia.Text = sao + " <strong>" + tb.ToString("0.0") + "/5</strong> (" + soLuot + " đánh giá)";
                        lblSaoTrungBinh.Text = sao + " " + tb.ToString("0.0") + " · " + soLuot + " đánh giá";
                    }
                }

                // 2. DANH SÁCH ĐÁNH GIÁ (mới nhất lên đầu)
                SqlCommand cmdDs = new SqlCommand(@"
                    SELECT dg.SoSao, dg.NoiDung, dg.NgayDanhGia, kh.HoTen
                    FROM DanhGia dg
                    INNER JOIN KhachHang kh ON kh.MaKH = dg.MaKH
                    WHERE dg.MaSP = @MaSP AND dg.HienThi = 1
                    ORDER BY dg.NgayDanhGia DESC", conn);
                cmdDs.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

                DataTable dt = new DataTable();
                new SqlDataAdapter(cmdDs).Fill(dt);
                rptDanhGia.DataSource = dt;
                rptDanhGia.DataBind();

                // 3. KHÁCH NÀY CÓ ĐƯỢC VIẾT ĐÁNH GIÁ KHÔNG?
                string lyDo;
                pnlVietDanhGia.Visible = DuocDanhGia(conn, maSP, out lyDo);
                lblDanhGiaInfo.Text = lyDo;
                lblDanhGiaInfo.Visible = lyDo != "";
            }
        }

        /// <summary>
        /// Chỉ khách ĐÃ ĐĂNG NHẬP, ĐÃ NHẬN HÀNG (đơn "Đã giao" có sản phẩm này)
        /// và CHƯA đánh giá sản phẩm này mới được viết đánh giá.
        /// </summary>
        private bool DuocDanhGia(SqlConnection conn, int maSP, out string lyDo)
        {
            if (!TaiKhoan.DaDangNhap())
            {
                lyDo = "Vui lòng <a href=\"" + ResolveUrl("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl)) +
                       "\">đăng nhập</a> để đánh giá sản phẩm.";
                return false;
            }

            int maKH = TaiKhoan.MaKH();

            SqlCommand cmdMua = new SqlCommand(@"
                SELECT COUNT(*)
                FROM DonHang dh
                INNER JOIN ChiTietDonHang ct ON ct.MaDH = dh.MaDH
                WHERE dh.MaKH = @MaKH AND ct.MaSP = @MaSP AND dh.TrangThai = N'Đã giao'", conn);
            cmdMua.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;
            cmdMua.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

            if (Convert.ToInt32(cmdMua.ExecuteScalar()) == 0)
            {
                lyDo = "Chỉ khách hàng đã mua và nhận sản phẩm này mới có thể đánh giá.";
                return false;
            }

            SqlCommand cmdDaDG = new SqlCommand(
                "SELECT COUNT(*) FROM DanhGia WHERE MaKH = @MaKH AND MaSP = @MaSP", conn);
            cmdDaDG.Parameters.Add("@MaKH", SqlDbType.Int).Value = maKH;
            cmdDaDG.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;

            if (Convert.ToInt32(cmdDaDG.ExecuteScalar()) > 0)
            {
                lyDo = "Bạn đã đánh giá sản phẩm này. Cảm ơn bạn!";
                return false;
            }

            lyDo = "";
            return true;
        }

        protected void btnGuiDanhGia_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int maSP = GetMaSP();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // Kiểm tra lại phía server: không tin vào việc nút có hiện hay không
                string lyDo;
                if (!DuocDanhGia(conn, maSP, out lyDo))
                {
                    LoadDanhGia();
                    return;
                }

                string noiDung = txtNoiDungDanhGia.Text.Trim();

                SqlCommand cmd = new SqlCommand(@"
                    INSERT INTO DanhGia (MaSP, MaKH, SoSao, NoiDung)
                    VALUES (@MaSP, @MaKH, @SoSao, @NoiDung)", conn);
                cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = maSP;
                cmd.Parameters.Add("@MaKH", SqlDbType.Int).Value = TaiKhoan.MaKH();
                cmd.Parameters.Add("@SoSao", SqlDbType.TinyInt).Value = Convert.ToByte(rblSoSao.SelectedValue);
                cmd.Parameters.Add("@NoiDung", SqlDbType.NVarChar, 1000).Value =
                    noiDung == "" ? (object)DBNull.Value : noiDung;

                cmd.ExecuteNonQuery();
            }

            txtNoiDungDanhGia.Text = "";
            rblSoSao.ClearSelection();
            LoadDanhGia();
        }

        /// <summary>
        /// Vẽ 5 ngôi sao theo điểm (làm tròn), ví dụ 4.3 -> 4 sao vàng + 1 sao xám.
        /// protected: được gọi cả từ Repeater trong ChiTietSanPham.aspx
        /// </summary>
        protected string VeSao(double diem)
        {
            int soSao = (int)Math.Round(diem);
            return "<span class=\"stars\">" + new string('★', soSao) +
                   "<span class=\"stars-off\">" + new string('★', 5 - soSao) + "</span></span>";
        }
    }
}
