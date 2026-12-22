using System;
using System.Web.UI;

namespace TraiCayTuoi
{
    /// <summary>
    /// Trang Master: bố cục chung (header - nội dung - footer) cho mọi trang người dùng.
    /// Các trang nội dung (TrangChu, SanPham, ChiTietSanPham...) khai báo
    /// MasterPageFile="~/Site.Master" và chỉ viết phần nội dung trong thẻ asp:Content.
    /// </summary>
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}
