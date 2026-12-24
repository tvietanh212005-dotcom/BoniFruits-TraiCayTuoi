using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;

namespace TraiCayTuoi
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // Code that runs on application startup
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
        }

        // =========================================
        // LỖI 404: gõ sai địa chỉ -> hiện trang "Không tìm thấy" thân thiện.
        // Chỉ bắt lỗi 404; lỗi khác (lỗi code, lỗi CSDL) vẫn hiện trang lỗi chi tiết
        // của ASP.NET để dễ sửa khi phát triển.
        // =========================================
        void Application_Error(object sender, EventArgs e)
        {
            HttpException loi = Server.GetLastError() as HttpException;

            if (loi != null && loi.GetHttpCode() == 404)
            {
                Server.ClearError();
                Response.Clear();
                Server.Transfer("~/KhongTimThay.aspx");
            }
        }
    }
}