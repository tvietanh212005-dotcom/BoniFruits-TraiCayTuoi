using System.Collections.Generic;
using System.Linq;
using System.Web;
using TraiCayTuoi.Models;

namespace TraiCayTuoi.Helpers
{
    /// <summary>
    /// GIỎ HÀNG LƯU TRONG SESSION
    ///   Session["GioHang"] = List&lt;GioHangItem&gt;
    /// - Mỗi người dùng có Session riêng nên có giỏ hàng riêng.
    /// - Mọi trang đều thao tác giỏ hàng qua lớp này, không đụng trực tiếp vào Session.
    /// </summary>
    public static class GioHang
    {
        const string KEY = "GioHang";

        /// <summary>Lấy giỏ hàng hiện tại (chưa có thì tạo mới).</summary>
        public static List<GioHangItem> Lay()
        {
            var session = HttpContext.Current.Session;

            List<GioHangItem> gio = session[KEY] as List<GioHangItem>;
            if (gio == null)
            {
                gio = new List<GioHangItem>();
                session[KEY] = gio;
            }

            return gio;
        }

        /// <summary>
        /// Thêm sản phẩm. Nếu đã có trong giỏ thì cộng dồn số lượng
        /// (không vượt quá tồn kho). Trả về số lượng thực tế trong giỏ sau khi thêm.
        /// </summary>
        public static int Them(GioHangItem moi)
        {
            List<GioHangItem> gio = Lay();
            GioHangItem daCo = gio.FirstOrDefault(x => x.MaSP == moi.MaSP);

            if (daCo == null)
            {
                moi.SoLuong = GioiHan(moi.SoLuong, moi.TonKho);
                gio.Add(moi);
                return moi.SoLuong;
            }

            daCo.TonKho = moi.TonKho;      // cập nhật tồn kho mới nhất
            daCo.DonGia = moi.DonGia;      // và giá mới nhất
            daCo.SoLuong = GioiHan(daCo.SoLuong + moi.SoLuong, daCo.TonKho);
            return daCo.SoLuong;
        }

        /// <summary>Đổi số lượng của 1 sản phẩm (số lượng &lt;= 0 thì xóa khỏi giỏ).</summary>
        public static void CapNhat(int maSP, int soLuong)
        {
            List<GioHangItem> gio = Lay();
            GioHangItem item = gio.FirstOrDefault(x => x.MaSP == maSP);

            if (item == null)
            {
                return;
            }

            if (soLuong <= 0)
            {
                gio.Remove(item);
            }
            else
            {
                item.SoLuong = GioiHan(soLuong, item.TonKho);
            }
        }

        public static void Xoa(int maSP)
        {
            Lay().RemoveAll(x => x.MaSP == maSP);
        }

        public static void XoaHet()
        {
            HttpContext.Current.Session.Remove(KEY);
        }

        /// <summary>Tổng số món (cộng số lượng) - hiện trên menu.</summary>
        public static int TongSoLuong()
        {
            var session = HttpContext.Current.Session;
            List<GioHangItem> gio = session == null ? null : session[KEY] as List<GioHangItem>;
            return gio == null ? 0 : gio.Sum(x => x.SoLuong);
        }

        /// <summary>Tạm tính = tổng thành tiền các dòng.</summary>
        public static decimal TamTinh()
        {
            return Lay().Sum(x => x.ThanhTien);
        }

        static int GioiHan(int soLuong, int tonKho)
        {
            if (soLuong < 1) soLuong = 1;
            if (tonKho > 0 && soLuong > tonKho) soLuong = tonKho;
            return soLuong;
        }
    }
}
