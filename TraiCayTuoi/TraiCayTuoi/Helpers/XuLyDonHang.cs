using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// QUY TẮC CHUYỂN TRẠNG THÁI ĐƠN HÀNG (dùng ở trang quản trị)
    ///
    ///   Chờ xác nhận ──► Đang giao ──► Đã giao
    ///        │               │
    ///        └──► Đã hủy ◄───┘
    ///
    /// - Không quay ngược (Đã giao không thể về Đang giao...).
    /// - Hủy đơn: trả lại tồn kho + trả lại lượt dùng mã giảm giá.
    /// - Giao thành công đơn COD: tự đánh dấu "đã thanh toán" (khách trả tiền khi nhận).
    /// </summary>
    public static class XuLyDonHang
    {
        public const string CHO_XAC_NHAN = "Chờ xác nhận";
        public const string DANG_GIAO = "Đang giao";
        public const string DA_GIAO = "Đã giao";
        public const string DA_HUY = "Đã hủy";

        /// <summary>Từ trạng thái hiện tại có được chuyển sang trạng thái mới không?</summary>
        public static bool DuocChuyen(string hienTai, string moi)
        {
            switch (hienTai)
            {
                case CHO_XAC_NHAN: return moi == DANG_GIAO || moi == DA_HUY;
                case DANG_GIAO: return moi == DA_GIAO || moi == DA_HUY;
                default: return false;      // Đã giao / Đã hủy: kết thúc, không đổi nữa
            }
        }

        /// <summary>
        /// Đổi trạng thái trong 1 giao dịch. Trả về "" nếu thành công, ngược lại là lý do lỗi.
        /// </summary>
        public static string DoiTrangThai(int maDH, string trangThaiMoi)
        {
            string cs = ConfigurationManager.ConnectionStrings["TraiCayTuoi"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(cs))
            {
                conn.Open();
                SqlTransaction tran = conn.BeginTransaction();

                try
                {
                    // 1. Đọc trạng thái hiện tại (khóa dòng đơn hàng đến hết giao dịch)
                    SqlCommand cmdDoc = new SqlCommand(@"
                        SELECT TrangThai
                        FROM DonHang WITH (UPDLOCK, ROWLOCK)
                        WHERE MaDH = @MaDH", conn, tran);
                    cmdDoc.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;

                    string hienTai;
                    using (SqlDataReader r = cmdDoc.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            tran.Rollback();
                            return "Không tìm thấy đơn hàng.";
                        }
                        hienTai = r["TrangThai"].ToString();
                    }

                    if (!DuocChuyen(hienTai, trangThaiMoi))
                    {
                        tran.Rollback();
                        return "Không thể chuyển đơn từ \"" + hienTai + "\" sang \"" + trangThaiMoi + "\".";
                    }

                    // 2. Cập nhật trạng thái (+ tự đánh dấu đã thanh toán nếu giao xong đơn COD)
                    SqlCommand cmdCapNhat = new SqlCommand(@"
                        UPDATE DonHang
                        SET TrangThai = @Moi,
                            NgayCapNhat = GETDATE(),
                            DaThanhToan = CASE WHEN @Moi = N'Đã giao' AND PhuongThucTT = N'COD'
                                               THEN 1 ELSE DaThanhToan END
                        WHERE MaDH = @MaDH AND TrangThai = @HienTai", conn, tran);
                    cmdCapNhat.Parameters.Add("@Moi", SqlDbType.NVarChar, 50).Value = trangThaiMoi;
                    cmdCapNhat.Parameters.Add("@HienTai", SqlDbType.NVarChar, 50).Value = hienTai;
                    cmdCapNhat.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                    cmdCapNhat.ExecuteNonQuery();

                    // 3. Hủy đơn -> trả kho + trả lượt mã giảm giá
                    if (trangThaiMoi == DA_HUY)
                    {
                        SqlCommand cmdKho = new SqlCommand(@"
                            UPDATE sp
                            SET sp.SoLuong = sp.SoLuong + ct.SoLuong
                            FROM SanPham sp
                            INNER JOIN ChiTietDonHang ct ON ct.MaSP = sp.MaSP
                            WHERE ct.MaDH = @MaDH", conn, tran);
                        cmdKho.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                        cmdKho.ExecuteNonQuery();

                        SqlCommand cmdMa = new SqlCommand(@"
                            UPDATE MaGiamGia
                            SET SoLuotDaDung = SoLuotDaDung - 1
                            WHERE SoLuotDaDung > 0
                              AND MaCode = (SELECT MaCode FROM DonHang WHERE MaDH = @MaDH)", conn, tran);
                        cmdMa.Parameters.Add("@MaDH", SqlDbType.Int).Value = maDH;
                        cmdMa.ExecuteNonQuery();
                    }

                    tran.Commit();
                    return "";
                }
                catch
                {
                    tran.Rollback();
                    throw;
                }
            }
        }

        /// <summary>Lớp CSS cho nhãn trạng thái (dùng chung nhiều trang)</summary>
        public static string CssTrangThai(string trangThai)
        {
            switch (trangThai)
            {
                case CHO_XAC_NHAN: return "badge badge-wait";
                case DANG_GIAO: return "badge badge-ship";
                case DA_GIAO: return "badge badge-done";
                default: return "badge badge-cancel";
            }
        }
    }
}
