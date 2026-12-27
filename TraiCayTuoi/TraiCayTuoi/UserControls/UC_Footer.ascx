<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="UC_Footer.ascx.cs" Inherits="TraiCayTuoi.UserControls.UC_Footer" %>

<%-- =====================================================================
     UC_Footer: chân trang dùng chung, nhúng trong Site.Master.
     Thông tin cửa hàng đọc từ Web.config (appSettings) bằng biểu thức
     <%$ AppSettings:TenKhoa %> -> đổi thông tin chỉ cần sửa Web.config.
     ===================================================================== --%>

<div class="site-footer">
    <div class="container">
        <div class="footer-grid">

            <div>
                <h3>BONI FRUITS</h3>
                <p>Trái cây cắt sẵn, fruit box, hộp hoa quả quà tặng và nước ép tươi mỗi ngày.</p>
                <p>Giỏ quà, tráp quà trái cây cho mọi dịp: tân gia, sinh nhật, cúng lễ, quà Tết, quà doanh nghiệp.</p>

                <div class="social-links">
                    <asp:HyperLink ID="lnkFacebook1" runat="server" Target="_blank"
                        NavigateUrl="<%$ AppSettings:FacebookTraiCay %>">Facebook Trái cây</asp:HyperLink>
                    <asp:HyperLink ID="lnkFacebook2" runat="server" Target="_blank"
                        NavigateUrl="<%$ AppSettings:FacebookQuaTang %>">Facebook Quà tặng</asp:HyperLink>
                    <asp:HyperLink ID="lnkInstagram" runat="server" Target="_blank"
                        NavigateUrl="<%$ AppSettings:Instagram %>">Instagram</asp:HyperLink>
                    <asp:HyperLink ID="lnkTikTok" runat="server" Target="_blank"
                        NavigateUrl="<%$ AppSettings:TikTok %>">TikTok</asp:HyperLink>
                    <asp:HyperLink ID="lnkZalo" runat="server" Target="_blank"
                        NavigateUrl="<%$ AppSettings:Zalo %>">Zalo</asp:HyperLink>
                </div>
            </div>

            <div>
                <h4>Liên kết</h4>
                <ul>
                    <li><asp:HyperLink ID="lnkTrangChu" runat="server" NavigateUrl="~/TrangChu.aspx">Trang chủ</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkSanPham" runat="server" NavigateUrl="~/SanPham.aspx">Sản phẩm</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkGioHang" runat="server" NavigateUrl="~/GioHang.aspx">Giỏ hàng</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkDonHang" runat="server" NavigateUrl="~/DonHang.aspx">Đơn hàng của tôi</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkGioiThieu" runat="server" NavigateUrl="~/GioiThieu.aspx">Giới thiệu</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkLienHe" runat="server" NavigateUrl="~/LienHe.aspx">Liên hệ</asp:HyperLink></li>
                </ul>
            </div>

            <div>
                <h4>Liên hệ</h4>
                <ul>
                    <li>📍 <asp:Literal ID="litDiaChi" runat="server" Text="<%$ AppSettings:DiaChi %>" /></li>
                    <li>📞 Trái cây: <asp:HyperLink ID="lnkHotline" runat="server" /> (Zalo)</li>
                    <li>🎁 Quà tặng: <asp:HyperLink ID="lnkHotlineQuaTang" runat="server" /></li>
                    <li>🕘 <asp:Literal ID="litGioMoCua" runat="server" Text="<%$ AppSettings:GioMoCua %>" /></li>
                </ul>
            </div>

        </div>

        <div class="footer-bottom">
            © <asp:Label ID="lblNam" runat="server" /> BONI FRUITS - Đồ án môn Phát triển web nâng cao
        </div>
    </div>
</div>
