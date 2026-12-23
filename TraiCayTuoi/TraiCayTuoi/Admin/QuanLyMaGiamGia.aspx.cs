using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace TraiCayTuoi.Admin
{
    public partial class QuanLyMaGiamGia : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

        /// <summary>Mã đang sửa ("" = đang thêm mới)</summary>
        private string MaDangSua
        {
            get { return Convert.ToString(ViewState["MaDangSua"]); }
            set { ViewState["MaDangSua"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                DatLaiForm();
                LoadDanhSach();
            }
        }

        private void LoadDanhSach()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                DataTable dt = new DataTable();
                new SqlDataAdapter("SELECT * FROM MaGiamGia ORDER BY TrangThai DESC, NgayKetThuc DESC", conn).Fill(dt);
                gvMa.DataSource = dt;
                gvMa.DataBind();
            }
        }

        /// <summary>Hiển thị mức giảm dễ đọc (gọi từ GridView)</summary>
        protected string MoTaMucGiam(object kieuGiam, object giaTri, object giamToiDa)
        {
            decimal gt = Convert.ToDecimal(giaTri);

            if (Convert.ToInt32(kieuGiam) == 1)
            {
                return gt.ToString("0") + "%" +
                    (giamToiDa == DBNull.Value ? "" : " (tối đa " + Convert.ToDecimal(giamToiDa).ToString("N0") + "đ)");
            }

            return gt.ToString("N0") + "đ";
        }


        // =========================================
        // LƯU (THÊM / SỬA)
        // =========================================

        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            // Kiểm tra thêm phía server (các điều kiện Validator không làm được)
            DateTime tuNgay, denNgay;
            if (!DateTime.TryParse(txtTuNgay.Text, out tuNgay) || !DateTime.TryParse(txtDenNgay.Text, out denNgay))
            {
                HienThongBao("Ngày không hợp lệ.", false);
                return;
            }
            if (denNgay < tuNgay)
            {
                HienThongBao("Ngày kết thúc phải sau hoặc bằng ngày bắt đầu.", false);
                return;
            }

            int kieuGiam = Convert.ToInt32(ddlKieuGiam.SelectedValue);
            int giaTri = Convert.ToInt32(txtGiaTri.Text.Trim());
            if (kieuGiam == 1 && giaTri > 100)
            {
                HienThongBao("Giảm theo % thì giá trị không được quá 100.", false);
                return;
            }

            string maCode = txtMaCode.Text.Trim().ToUpper();
            bool laThemMoi = MaDangSua == "";

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = laThemMoi
                    ? @"INSERT INTO MaGiamGia (MaCode, MoTa, KieuGiam, GiaTri, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc, SoLuotToiDa, TrangThai)
                        VALUES (@MaCode, @MoTa, @KieuGiam, @GiaTri, @GiamToiDa, @DonToiThieu, @TuNgay, @DenNgay, @SoLuot, @TrangThai)"
                    : @"UPDATE MaGiamGia
                        SET MoTa = @MoTa, KieuGiam = @KieuGiam, GiaTri = @GiaTri, GiamToiDa = @GiamToiDa,
                            DonToiThieu = @DonToiThieu, NgayBatDau = @TuNgay, NgayKetThuc = @DenNgay,
                            SoLuotToiDa = @SoLuot, TrangThai = @TrangThai
                        WHERE MaCode = @MaCode";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value = laThemMoi ? maCode : MaDangSua;
                cmd.Parameters.Add("@MoTa", SqlDbType.NVarChar, 200).Value = SoHoacNull(txtMoTa.Text, false);
                cmd.Parameters.Add("@KieuGiam", SqlDbType.TinyInt).Value = kieuGiam;
                cmd.Parameters.Add("@GiaTri", SqlDbType.Decimal).Value = giaTri;
                cmd.Parameters.Add("@GiamToiDa", SqlDbType.Decimal).Value =
                    kieuGiam == 1 ? SoHoacNull(txtGiamToiDa.Text, true) : DBNull.Value;
                cmd.Parameters.Add("@DonToiThieu", SqlDbType.Decimal).Value =
                    txtDonToiThieu.Text.Trim() == "" ? 0 : Convert.ToDecimal(txtDonToiThieu.Text.Trim());
                cmd.Parameters.Add("@TuNgay", SqlDbType.Date).Value = tuNgay;
                cmd.Parameters.Add("@DenNgay", SqlDbType.Date).Value = denNgay;
                cmd.Parameters.Add("@SoLuot", SqlDbType.Int).Value = SoHoacNull(txtSoLuot.Text, true);
                cmd.Parameters.Add("@TrangThai", SqlDbType.Bit).Value = chkTrangThai.Checked;

                try
                {
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                catch (SqlException ex)
                {
                    if (ex.Number == 2627 || ex.Number == 2601)
                    {
                        HienThongBao("Mã " + maCode + " đã tồn tại.", false);
                        return;
                    }
                    throw;
                }
            }

            HienThongBao(laThemMoi ? "Đã thêm mã " + maCode + "." : "Đã cập nhật mã " + MaDangSua + ".", true);
            DatLaiForm();
            LoadDanhSach();
        }

        /// <summary>Ô trống -> NULL; laSo = true thì đổi sang số</summary>
        private object SoHoacNull(string giaTri, bool laSo)
        {
            giaTri = giaTri.Trim();
            if (giaTri == "") return DBNull.Value;
            return laSo ? (object)Convert.ToInt32(giaTri) : giaTri;
        }


        // =========================================
        // NÚT TRÊN DÒNG: SỬA (đổ lên form), BẬT/TẮT
        // =========================================

        protected void gvMa_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string maCode = e.CommandArgument.ToString();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                if (e.CommandName == "BatTat")
                {
                    SqlCommand cmd = new SqlCommand("UPDATE MaGiamGia SET TrangThai = 1 - TrangThai WHERE MaCode = @MaCode", conn);
                    cmd.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value = maCode;
                    cmd.ExecuteNonQuery();
                    HienThongBao("Đã đổi trạng thái mã " + maCode + ".", true);
                }
                else if (e.CommandName == "Sua")
                {
                    SqlCommand cmd = new SqlCommand("SELECT * FROM MaGiamGia WHERE MaCode = @MaCode", conn);
                    cmd.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value = maCode;

                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            MaDangSua = maCode;
                            txtMaCode.Text = maCode;
                            txtMaCode.ReadOnly = true;          // không đổi khóa chính
                            txtMoTa.Text = r["MoTa"].ToString();
                            ddlKieuGiam.SelectedValue = r["KieuGiam"].ToString();
                            txtGiaTri.Text = Convert.ToDecimal(r["GiaTri"]).ToString("0");
                            txtGiamToiDa.Text = r["GiamToiDa"] == DBNull.Value ? "" : Convert.ToDecimal(r["GiamToiDa"]).ToString("0");
                            txtDonToiThieu.Text = Convert.ToDecimal(r["DonToiThieu"]).ToString("0");
                            txtSoLuot.Text = r["SoLuotToiDa"].ToString();
                            txtTuNgay.Text = Convert.ToDateTime(r["NgayBatDau"]).ToString("yyyy-MM-dd");
                            txtDenNgay.Text = Convert.ToDateTime(r["NgayKetThuc"]).ToString("yyyy-MM-dd");
                            chkTrangThai.Checked = Convert.ToBoolean(r["TrangThai"]);

                            lblTieuDeForm.Text = "Sửa mã " + maCode;
                            btnHuySua.Visible = true;
                        }
                    }
                }
            }

            LoadDanhSach();
        }

        protected void btnHuySua_Click(object sender, EventArgs e)
        {
            DatLaiForm();
        }

        private void DatLaiForm()
        {
            MaDangSua = "";
            txtMaCode.Text = "";
            txtMaCode.ReadOnly = false;
            txtMoTa.Text = "";
            ddlKieuGiam.SelectedIndex = 0;
            txtGiaTri.Text = "";
            txtGiamToiDa.Text = "";
            txtDonToiThieu.Text = "0";
            txtSoLuot.Text = "";
            txtTuNgay.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtDenNgay.Text = DateTime.Today.AddMonths(1).ToString("yyyy-MM-dd");
            chkTrangThai.Checked = true;
            lblTieuDeForm.Text = "Thêm mã mới";
            btnHuySua.Visible = false;
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "alert alert-success" : "alert alert-error";
        }
    }
}
