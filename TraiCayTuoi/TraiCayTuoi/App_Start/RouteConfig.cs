using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Routing;
using Microsoft.AspNet.FriendlyUrls;

namespace TraiCayTuoi
{
    public static class RouteConfig
    {
        public static void RegisterRoutes(RouteCollection routes)
        {
            var settings = new FriendlyUrlSettings();
            settings.AutoRedirectMode = RedirectMode.Permanent;
            routes.EnableFriendlyUrls(settings);

            // TRANG 404 cho địa chỉ gõ sai không có đuôi (vd. /abcxyz).
            // Những địa chỉ này IIS xử lý như file tĩnh, không đi qua ASP.NET,
            // nên Application_Error trong Global.asax không bắt được -> phải dùng route.
            // - Đặt SAU FriendlyUrls: trang có thật (/LienHe, /Admin/ThongKe...) được khớp trước.
            // - Ràng buộc "[^.]+": không rỗng (trang chủ "/" vẫn do defaultDocument xử lý)
            //   và không có dấu chấm (file .css, .jpg, .axd... vẫn do IIS phục vụ bình thường).
            // - Routing tự bỏ qua file và thư mục có thật trên ổ đĩa.
            routes.MapPageRoute(
                "KhongTimThay",
                "{*duongDan}",
                "~/KhongTimThay.aspx",
                false,
                null,
                new RouteValueDictionary { { "duongDan", @"[^.]+" } });
        }
    }
}
