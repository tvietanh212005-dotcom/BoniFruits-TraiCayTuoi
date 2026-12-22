using System;

namespace TraiCayTuoi.Models
{
    /// <summary>
    /// Một dòng trong giỏ hàng (lưu trong Session).
    /// [Serializable]: cho phép lưu đối tượng vào Session ở mọi chế độ lưu trữ.
    /// </summary>
    [Serializable]
    public class GioHangItem
    {
        public int MaSP { get; set; }
        public string TenSP { get; set; }
        public string HinhAnh { get; set; }
        public string DonVi { get; set; }
        public decimal DonGia { get; set; }
        public int SoLuong { get; set; }

        /// <summary>Tồn kho lúc thêm vào giỏ (để giới hạn số lượng nhập).</summary>
        public int TonKho { get; set; }

        /// <summary>Thành tiền = Đơn giá x Số lượng (tính tự động, không lưu riêng).</summary>
        public decimal ThanhTien
        {
            get { return DonGia * SoLuong; }
        }
    }
}
