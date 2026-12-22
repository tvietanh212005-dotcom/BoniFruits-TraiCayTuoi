using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace TraiCayTuoi
{
    public partial class SanPham : System.Web.UI.Page
    {
        string connectionString =
            ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string tuKhoa = Request.QueryString["tuKhoa"];

                if (!string.IsNullOrEmpty(tuKhoa))
                {
                    txtTimKiem.Text = tuKhoa;
                    TimKiemSanPham(tuKhoa);
                }
                else
                {
                    LoadSanPham();
                }
            }
        }
        private void TimKiemSanPham(string tuKhoa)
        {
            using (SqlConnection conn =
                   new SqlConnection(connectionString))
            {
                string sql = @"
            SELECT MaSP,
                   TenSP,
                   MoTa,
                   DonGia,
                   SoLuong,
                   HinhAnh,
                   LoaiSP
            FROM SanPham
            WHERE TrangThai = 1
            AND (
                TenSP LIKE @TuKhoa
                OR LoaiSP LIKE @TuKhoa
            )
            ORDER BY MaSP
        ";

                SqlCommand cmd =
                    new SqlCommand(sql, conn);

                cmd.Parameters.Add(
                    "@TuKhoa",
                    SqlDbType.NVarChar,
                    100
                ).Value = "%" + tuKhoa + "%";


                SqlDataAdapter da =
                    new SqlDataAdapter(cmd);


                DataTable dt =
                    new DataTable();


                da.Fill(dt);


                rptSanPham.DataSource =
                    dt;

                rptSanPham.DataBind();
            }
        }


        // HIỂN THỊ DANH SÁCH SẢN PHẨM
        private void LoadSanPham()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string sql = @"
                    SELECT MaSP,
                           TenSP,
                           MoTa,
                           DonGia,
                           SoLuong,
                           HinhAnh,
                           LoaiSP
                    FROM SanPham
                    WHERE TrangThai = 1
                    ORDER BY MaSP
                ";

                SqlDataAdapter da =
                    new SqlDataAdapter(sql, conn);

                DataTable dt = new DataTable();

                da.Fill(dt);

                rptSanPham.DataSource = dt;

                rptSanPham.DataBind();
            }
        }


        // TÌM KIẾM SẢN PHẨM
        protected void btnTimKiem_Click(object sender, EventArgs e)
        {
            string tuKhoa = txtTimKiem.Text.Trim();

            if (string.IsNullOrEmpty(tuKhoa))
            {
                LoadSanPham();
                return;
            }

            TimKiemSanPham(tuKhoa);
        }
    
    }
}