using System;

namespace TraiCayTuoi.UserControls
{
    public partial class UC_Footer : System.Web.UI.UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Năm hiện tại, tự đổi theo thời gian
            lblNam.Text = DateTime.Now.Year.ToString();
        }
    }
}
