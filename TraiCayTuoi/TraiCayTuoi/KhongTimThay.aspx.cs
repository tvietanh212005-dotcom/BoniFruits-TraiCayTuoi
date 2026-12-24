using System;

namespace TraiCayTuoi
{
    /// <summary>
    /// Trang 404. Global.asax (Application_Error) chuyển sang đây khi địa chỉ không tồn tại.
    /// Vẫn trả mã 404 để trình duyệt / công cụ tìm kiếm biết trang không có thật.
    /// </summary>
    public partial class KhongTimThay : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.StatusCode = 404;
            Response.TrySkipIisCustomErrors = true;
        }
    }
}
