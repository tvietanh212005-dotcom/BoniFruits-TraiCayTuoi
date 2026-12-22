using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// CÁC QUY TẮC TÍNH TIỀN CỦA ĐƠN HÀNG - đặt ở 1 chỗ để Giỏ hàng, Thanh toán
    /// và lúc lưu đơn đều tính GIỐNG NHAU. Muốn đổi phí ship chỉ sửa ở đây.
    /// </summary>
    public static class QuyTacDonHang
    {
        public const decimal PHI_GIAO_HANG = 30000;        // 30.000đ
        public const decimal MIEN_PHI_GIAO_TU = 500000;    // đơn từ 500.000đ được miễn phí

        public static decimal TinhPhiGiaoHang(decimal tamTinh)
        {
            if (tamTinh <= 0) return 0;
            return tamTinh >= MIEN_PHI_GIAO_TU ? 0 : PHI_GIAO_HANG;
        }

        /// <summary>Số tiền cần mua thêm để được miễn phí giao hàng (0 = đã được miễn phí).</summary>
        public static decimal ConThieuDeMienPhi(decimal tamTinh)
        {
            return tamTinh >= MIEN_PHI_GIAO_TU ? 0 : MIEN_PHI_GIAO_TU - tamTinh;
        }


        /// <summary>
        /// KIỂM TRA MÃ GIẢM GIÁ và tính số tiền được giảm.
        /// Trả về true nếu dùng được; ngược lại "loi" chứa lý do.
        /// conn/tran: truyền vào khi kiểm tra BÊN TRONG giao dịch lưu đơn.
        /// </summary>
        public static bool KiemTraMaGiamGia(SqlConnection conn, SqlTransaction tran,
            string maCode, decimal tamTinh, out decimal soTienGiam, out string loi)
        {
            soTienGiam = 0;
            loi = "";

            string sql = @"
                SELECT KieuGiam, GiaTri, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc,
                       SoLuotToiDa, SoLuotDaDung, TrangThai
                FROM MaGiamGia
                WHERE MaCode = @MaCode";

            SqlCommand cmd = new SqlCommand(sql, conn, tran);
            cmd.Parameters.Add("@MaCode", SqlDbType.VarChar, 30).Value = maCode;

            using (SqlDataReader r = cmd.ExecuteReader())
            {
                if (!r.Read() || !Convert.ToBoolean(r["TrangThai"]))
                {
                    loi = "Mã giảm giá không tồn tại.";
                    return false;
                }

                DateTime homNay = DateTime.Today;
                if (homNay < Convert.ToDateTime(r["NgayBatDau"]) || homNay > Convert.ToDateTime(r["NgayKetThuc"]))
                {
                    loi = "Mã giảm giá đã hết hạn hoặc chưa đến ngày sử dụng.";
                    return false;
                }

                if (r["SoLuotToiDa"] != DBNull.Value &&
                    Convert.ToInt32(r["SoLuotDaDung"]) >= Convert.ToInt32(r["SoLuotToiDa"]))
                {
                    loi = "Mã giảm giá đã hết lượt sử dụng.";
                    return false;
                }

                decimal donToiThieu = Convert.ToDecimal(r["DonToiThieu"]);
                if (tamTinh < donToiThieu)
                {
                    loi = "Mã này chỉ áp dụng cho đơn từ " + donToiThieu.ToString("N0") + "đ.";
                    return false;
                }

                int kieuGiam = Convert.ToInt32(r["KieuGiam"]);
                decimal giaTri = Convert.ToDecimal(r["GiaTri"]);

                if (kieuGiam == 1)
                {
                    // Giảm theo %: làm tròn xuống đến hàng nghìn, không vượt quá mức tối đa
                    soTienGiam = Math.Floor(tamTinh * giaTri / 100 / 1000) * 1000;

                    if (r["GiamToiDa"] != DBNull.Value)
                    {
                        soTienGiam = Math.Min(soTienGiam, Convert.ToDecimal(r["GiamToiDa"]));
                    }
                }
                else
                {
                    soTienGiam = giaTri;
                }

                // Không giảm quá giá trị hàng
                soTienGiam = Math.Min(soTienGiam, tamTinh);
                return true;
            }
        }

        /// <summary>Bản tiện lợi: tự mở kết nối (dùng khi khách bấm "Áp dụng").</summary>
        public static bool KiemTraMaGiamGia(string maCode, decimal tamTinh, out decimal soTienGiam, out string loi)
        {
            string cs = ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(cs))
            {
                conn.Open();
                return KiemTraMaGiamGia(conn, null, maCode, tamTinh, out soTienGiam, out loi);
            }
        }
    }
}
