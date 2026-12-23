using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    /// <summary>
    /// Thêm mới (không có MaSP trên URL) hoặc sửa (SanPhamForm.aspx?MaSP=5) sản phẩm.
    /// </summary>
    public partial class SanPhamForm : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        const int DUNG_LUONG_TOI_DA = 2 * 1024 * 1024;     // 2MB
        static readonly string[] DUOI_FILE_HOP_LE = { ".jpg", ".jpeg", ".png", ".webp" };

        /// <summary>Mã sản phẩm đang sửa (0 = thêm mới)</summary>
        private int MaSP
        {
            get
            {
                int ma;
                int.TryParse(Request.QueryString["MaSP"], out ma);
                return ma;
            }
        }

        /// <summary>Tên file ảnh hiện tại (giữ trong ViewState khi sửa)</summary>
        private string AnhHienTai
        {
            get { return Convert.ToString(ViewState["AnhHienTai"]); }
            set { ViewState["AnhHienTai"] = value; }
        }


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDanhMuc();

                if (MaSP > 0)
                {
                    lblTieuDe.Text = "Sửa sản phẩm";
                    Page.Title = "Sửa sản phẩm";
                    LoadSanPham();
                }
                else
                {
                    Page.Title = "Thêm sản phẩm";
                }
            }
        }

        private void LoadDanhMuc()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlDataAdapter da = new SqlDataAdapter(
                    "SELECT MaDM, TenDM FROM DanhMuc ORDER BY ThuTu, TenDM", conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlDanhMuc.DataSource = dt;
                ddlDanhMuc.DataTextField = "TenDM";
                ddlDanhMuc.DataValueField = "MaDM";
                ddlDanhMuc.DataBind();
            }
        }


        // =========================================
        // SỬA: ĐỔ DỮ LIỆU CŨ LÊN FORM
        // =========================================

        private void LoadSanPham()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("SELECT * FROM SanPham WHERE MaSP = @MaSP", conn);
                cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = MaSP;

                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        Response.Redirect("~/Admin/QuanLySanPham.aspx");
                        return;
                    }

                    txtTenSP.Text = r["TenSP"].ToString();
                    ddlDanhMuc.SelectedValue = r["MaDM"].ToString();
                    txtXuatXu.Text = r["XuatXu"].ToString();
                    txtDonGia.Text = Convert.ToDecimal(r["DonGia"]).ToString("0");
                    txtSoLuong.Text = r["SoLuong"].ToString();
                    txtMoTa.Text = r["MoTa"].ToString();
                    txtCongDung.Text = r["CongDung"].ToString();
                    chkTrangThai.Checked = Convert.ToBoolean(r["TrangThai"]);

                    // Đơn vị cũ không có trong danh sách thì thêm vào để không bị mất
                    string donVi = r["DonVi"].ToString();
                    if (donVi != "" && ddlDonVi.Items.FindByValue(donVi) == null)
                    {
                        ddlDonVi.Items.Add(new ListItem(donVi));
                    }
                    if (donVi != "")
                    {
                        ddlDonVi.SelectedValue = donVi;
                    }

                    AnhHienTai = r["HinhAnh"].ToString();
                    HienAnh();
                }
            }
        }

        private void HienAnh()
        {
            bool coAnh = AnhHienTai != "";
            imgHienTai.Visible = coAnh;
            lblChuaCoAnh.Visible = !coAnh;

            if (coAnh)
            {
                imgHienTai.ImageUrl = "~/Images/" + AnhHienTai;
            }
        }


        // =========================================
        // LƯU ẢNH TẢI LÊN
        // Trả về tên file mới, hoặc null nếu file không hợp lệ (loi chứa lý do)
        // =========================================

        private string LuuAnhTaiLen(out string loi)
        {
            loi = "";

            string duoi = Path.GetExtension(fuHinhAnh.FileName).ToLower();

            if (Array.IndexOf(DUOI_FILE_HOP_LE, duoi) < 0)
            {
                loi = "Ảnh phải là file JPG, PNG hoặc WEBP.";
                return null;
            }

            if (fuHinhAnh.PostedFile.ContentLength > DUNG_LUONG_TOI_DA)
            {
                loi = "Ảnh vượt quá 2MB.";
                return null;
            }

            if (!fuHinhAnh.PostedFile.ContentType.StartsWith("image/"))
            {
                loi = "File tải lên không phải là ảnh.";
                return null;
            }

            // Đặt tên mới theo thời gian để không trùng / không ghi đè ảnh có sẵn
            string tenFile = "sp-" + DateTime.Now.ToString("yyyyMMdd-HHmmssfff") + duoi;
            fuHinhAnh.SaveAs(Server.MapPath("~/Images/" + tenFile));

            return tenFile;
        }


        // =========================================
        // LƯU SẢN PHẨM (THÊM hoặc SỬA)
        // =========================================

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            // 1. ẢNH
            string hinhAnh = AnhHienTai;

            if (fuHinhAnh.HasFile)
            {
                string loi;
                string tenMoi = LuuAnhTaiLen(out loi);

                if (tenMoi == null)
                {
                    HienThongBao(loi, false);
                    return;
                }

                hinhAnh = tenMoi;
            }

            if (hinhAnh == "")
            {
                HienThongBao("Vui lòng chọn ảnh cho sản phẩm.", false);
                return;
            }

            // 2. LƯU VÀO CSDL
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = MaSP == 0
                    ? @"INSERT INTO SanPham (TenSP, MaDM, XuatXu, DonGia, DonVi, SoLuong, MoTa, CongDung, HinhAnh, TrangThai)
                        VALUES (@TenSP, @MaDM, @XuatXu, @DonGia, @DonVi, @SoLuong, @MoTa, @CongDung, @HinhAnh, @TrangThai)"
                    : @"UPDATE SanPham
                        SET TenSP = @TenSP, MaDM = @MaDM, XuatXu = @XuatXu, DonGia = @DonGia, DonVi = @DonVi,
                            SoLuong = @SoLuong, MoTa = @MoTa, CongDung = @CongDung, HinhAnh = @HinhAnh,
                            TrangThai = @TrangThai
                        WHERE MaSP = @MaSP";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@TenSP", SqlDbType.NVarChar, 100).Value = txtTenSP.Text.Trim();
                cmd.Parameters.Add("@MaDM", SqlDbType.Int).Value = Convert.ToInt32(ddlDanhMuc.SelectedValue);
                cmd.Parameters.Add("@XuatXu", SqlDbType.NVarChar, 50).Value = GiaTriHoacNull(txtXuatXu.Text);
                cmd.Parameters.Add("@DonGia", SqlDbType.Decimal).Value = Convert.ToDecimal(txtDonGia.Text.Trim());
                cmd.Parameters.Add("@DonVi", SqlDbType.NVarChar, 50).Value = ddlDonVi.SelectedValue;
                cmd.Parameters.Add("@SoLuong", SqlDbType.Int).Value = Convert.ToInt32(txtSoLuong.Text.Trim());
                cmd.Parameters.Add("@MoTa", SqlDbType.NVarChar, 500).Value = GiaTriHoacNull(txtMoTa.Text);
                cmd.Parameters.Add("@CongDung", SqlDbType.NVarChar, 1000).Value = GiaTriHoacNull(txtCongDung.Text);
                cmd.Parameters.Add("@HinhAnh", SqlDbType.NVarChar, 255).Value = hinhAnh;
                cmd.Parameters.Add("@TrangThai", SqlDbType.Bit).Value = chkTrangThai.Checked;
                cmd.Parameters.Add("@MaSP", SqlDbType.Int).Value = MaSP;

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            Response.Redirect("~/Admin/QuanLySanPham.aspx?luu=ok");
        }

        /// <summary>Ô để trống -> lưu NULL vào CSDL</summary>
        private object GiaTriHoacNull(string giaTri)
        {
            giaTri = giaTri.Trim();
            return giaTri == "" ? (object)DBNull.Value : giaTri;
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
