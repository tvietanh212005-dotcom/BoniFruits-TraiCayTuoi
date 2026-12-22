using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace TraiCayTuoi
{
    public partial class ChiTietSanPham : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadChiTietSanPham();
            }
        }


        // =========================================
        // LẤY MÃ SẢN PHẨM TRÊN URL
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


            // Nếu URL không có MaSP
            if (maSP <= 0)
            {
                Response.Redirect("SanPham.aspx");
                return;
            }


            using (SqlConnection conn =
                   new SqlConnection(connectionString))
            {

                string sql = @"
                    SELECT
                        MaSP,
                        TenSP,
                        MoTa,
                        DonGia,
                        SoLuong,
                        HinhAnh,
                        LoaiSP,
                        DonVi,
                        CongDung
                    FROM SanPham
                    WHERE MaSP = @MaSP
                      AND TrangThai = 1
                ";


                SqlCommand cmd =
                    new SqlCommand(sql, conn);


                cmd.Parameters.Add(
                    "@MaSP",
                    SqlDbType.Int
                ).Value = maSP;


                conn.Open();


                SqlDataReader reader =
                    cmd.ExecuteReader();


                if (reader.Read())
                {

                    // TÊN SẢN PHẨM

                    lblTenSP.Text =
                        reader["TenSP"].ToString();
                    string loaiSP = reader["LoaiSP"].ToString();
                    if (loaiSP == "Nước ép")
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

                    lblTenBreadcrumb.Text =
                        reader["TenSP"].ToString();


                    // HÌNH ẢNH

                    imgSanPham.ImageUrl =
                        "Images/" +
                        reader["HinhAnh"].ToString();


                    // MÔ TẢ

                    lblMoTa.Text =
                        reader["MoTa"].ToString();


                    // CÔNG DỤNG

                    if (reader["CongDung"] != DBNull.Value)
                    {
                        lblCongDung.Text =
                            reader["CongDung"].ToString();
                    }
                    else
                    {
                        lblCongDung.Text =
                            "Thông tin công dụng đang được cập nhật.";
                    }


                    // ĐƠN GIÁ

                    decimal donGia =
                        Convert.ToDecimal(reader["DonGia"]);


                    lblDonGia.Text =
                        donGia.ToString("N0") + "đ";


                    lblDonGia2.Text =
                        donGia.ToString("N0") + "đ";


                    // ĐƠN VỊ

                    if (reader["DonVi"] != DBNull.Value &&
                    !string.IsNullOrEmpty(reader["DonVi"].ToString()))
                    {
                        lblDonVi.Text = reader["DonVi"].ToString();
                    }
                    else
                    {
                        lblDonVi.Text = "kg";
                    }


                    // SỐ LƯỢNG MẶC ĐỊNH

                    txtSoLuong.Text = "1";

                    lblSoLuong2.Text = "1";


                    // TỔNG TIỀN

                    lblTongTien.Text =
                        donGia.ToString("N0") + "đ";
                }
                else
                {
                    Response.Redirect("SanPham.aspx");
                }

                reader.Close();
            }
        }


        // =========================================
        // GIẢM SỐ LƯỢNG
        // =========================================

        protected void btnGiam_Click(object sender, EventArgs e)
        {
            int soLuong;

            if (!int.TryParse(txtSoLuong.Text, out soLuong))
            {
                soLuong = 1;
            }


            if (soLuong > 1)
            {
                soLuong--;
            }


            txtSoLuong.Text =
                soLuong.ToString();


            lblSoLuong2.Text =
                soLuong.ToString();


            TinhTongTien();
        }


        // =========================================
        // TĂNG SỐ LƯỢNG
        // =========================================

        protected void btnTang_Click(object sender, EventArgs e)
        {
            int soLuong;

            if (!int.TryParse(txtSoLuong.Text, out soLuong))
            {
                soLuong = 1;
            }


            soLuong++;


            txtSoLuong.Text =
                soLuong.ToString();


            lblSoLuong2.Text =
                soLuong.ToString();


            TinhTongTien();
        }


        // =========================================
        // TÍNH TỔNG TIỀN
        // =========================================

        private void TinhTongTien()
        {
            int soLuong;

            if (!int.TryParse(txtSoLuong.Text, out soLuong))
            {
                soLuong = 1;
            }


            decimal donGia;


            using (SqlConnection conn =
                   new SqlConnection(connectionString))
            {

                string sql = @"
                    SELECT DonGia
                    FROM SanPham
                    WHERE MaSP = @MaSP
                ";


                SqlCommand cmd =
                    new SqlCommand(sql, conn);


                int maSP = GetMaSP();


                cmd.Parameters.Add(
                    "@MaSP",
                    SqlDbType.Int
                ).Value = maSP;


                conn.Open();


                object result =
                    cmd.ExecuteScalar();


                if (result == null)
                {
                    return;
                }


                donGia =
                    Convert.ToDecimal(result);
            }


            decimal tongTien =
                donGia * soLuong;


            lblTongTien.Text =
                tongTien.ToString("N0") + "đ";


            lblSoLuong2.Text =
                soLuong.ToString();
        }


        // =========================================
        // TÌM KIẾM
        // =========================================

        protected void btnSearchDetail_Click(
            object sender,
            EventArgs e)
        {
            string tuKhoa =
                txtSearchDetail.Text.Trim();


            Response.Redirect(
                "SanPham.aspx?tuKhoa=" +
                Server.UrlEncode(tuKhoa)
            );
        }


        // =========================================
        // THÊM VÀO GIỎ HÀNG
        // =========================================

        protected void btnThemGioHang_Click(
            object sender,
            EventArgs e)
        {
            // Phần giỏ hàng sẽ làm ở bước tiếp theo.

            Response.Write(
                "<script>alert('Đã thêm sản phẩm vào giỏ hàng!');</script>"
            );
        }
    }
}