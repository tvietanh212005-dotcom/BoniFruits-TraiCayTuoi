<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="UC_Footer.ascx.cs" Inherits="TraiCayTuoi.UserControls.UC_Footer" %>

<%-- UC_Footer: phần chân trang dùng chung, nhúng trong Site.Master --%>

<div class="site-footer">
    <div class="container">
        <div class="footer-grid">

            <div>
                <h3>BONI FRUITS</h3>
                <p>Trái cây tươi - Chất lượng - An toàn.</p>
                <p>Trái cây Việt Nam, trái cây nhập khẩu và nước ép tươi mỗi ngày.</p>
            </div>

            <div>
                <h4>Liên kết</h4>
                <ul>
                    <li><asp:HyperLink ID="lnkTrangChu" runat="server" NavigateUrl="~/TrangChu.aspx">Trang chủ</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkSanPham" runat="server" NavigateUrl="~/SanPham.aspx">Sản phẩm</asp:HyperLink></li>
                    <li><asp:HyperLink ID="lnkGioHang" runat="server" NavigateUrl="~/GioHang.aspx">Giỏ hàng</asp:HyperLink></li>
                </ul>
            </div>

            <div>
                <h4>Liên hệ</h4>
                <ul>
                    <li>Hà Nội, Việt Nam</li>
                    <li>Hotline: 0900 000 000</li>
                    <li>Email: lienhe@bonifruits.vn</li>
                </ul>
            </div>

        </div>

        <div class="footer-bottom">
            © <asp:Label ID="lblNam" runat="server" /> BONI FRUITS - Đồ án môn Phát triển web nâng cao
        </div>
    </div>
</div>
