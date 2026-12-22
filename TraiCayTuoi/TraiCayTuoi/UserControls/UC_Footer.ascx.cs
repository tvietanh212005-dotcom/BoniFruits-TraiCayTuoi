using System;
using System.Configuration;

namespace TraiCayTuoi.UserControls
{
    public partial class UC_Footer : System.Web.UI.UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Năm hiện tại, tự đổi theo thời gian
            lblNam.Text = DateTime.Now.Year.ToString();

            // Số điện thoại: bấm vào là gọi được trên điện thoại (tel:)
            lnkHotline.Text = ConfigurationManager.AppSettings["Hotline"];
            lnkHotline.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineSo"];

            lnkHotlineQuaTang.Text = ConfigurationManager.AppSettings["HotlineQuaTang"];
            lnkHotlineQuaTang.NavigateUrl = "tel:" + ConfigurationManager.AppSettings["HotlineQuaTangSo"];
        }
    }
}
