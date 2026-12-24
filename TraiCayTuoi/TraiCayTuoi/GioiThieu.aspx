<%@ Page Title="Giới thiệu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GioiThieu.aspx.cs" Inherits="TraiCayTuoi.GioiThieu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Về BONI FRUITS</h1>
            <p>Trái cây cắt sẵn, fruit box, giỏ quà và nước ép tươi tại Hà Nội</p>
        </div>

        <%-- GIỚI THIỆU NGẮN --%>
        <div class="about-intro">
            <p>
                BONI FRUITS chuyên trái cây cắt sẵn, fruit box, hộp hoa quả quà tặng và nước ép tươi.
                Trái cây nhập khẩu và trái cây Việt Nam được lựa chọn kỹ, chỉ cắt gọt sau khi chốt đơn
                để giữ độ tươi ngon khi đến tay khách.
            </p>
            <p>
                Bên cạnh trái cây ăn hằng ngày, cửa hàng nhận làm giỏ quà, tráp quà trái cây cho mọi dịp:
                quà tặng, tân gia, sinh nhật, cúng lễ, quà Tết và set quà doanh nghiệp.
            </p>
        </div>

        <%-- 4 NHÓM SẢN PHẨM: link thẳng tới danh mục --%>
        <h2 class="about-heading">Sản phẩm của chúng tôi</h2>
        <div class="about-grid">
            <asp:Repeater ID="rptDanhMuc" runat="server">
                <ItemTemplate>
                    <a class="about-card about-link" href='<%# ResolveUrl("~/SanPham.aspx?MaDM=" + Eval("MaDM")) %>'>
                        <h3><%# Server.HtmlEncode(Eval("TenDM").ToString()) %></h3>
                        <p><%# Eval("SoSanPham") %> sản phẩm đang bán →</p>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <%-- CAM KẾT --%>
        <h2 class="about-heading">Cam kết của BONI FRUITS</h2>
        <div class="about-grid">
            <div class="about-card">
                <div class="about-icon">🍎</div>
                <h3>Tươi mỗi ngày</h3>
                <p>Quả được chọn kỹ, cắt gọt sau khi chốt đơn, không dùng hàng cắt sẵn từ hôm trước.</p>
            </div>
            <div class="about-card">
                <div class="about-icon">🎁</div>
                <h3>Đóng gói chỉn chu</h3>
                <p>Hộp, giỏ, tráp được trang trí cẩn thận, phù hợp để biếu tặng.</p>
            </div>
            <div class="about-card">
                <div class="about-icon">🚚</div>
                <h3>Giao hàng tận nơi</h3>
                <p>Phí giao <asp:Literal ID="litPhiGiao" runat="server" />, miễn phí cho đơn từ <asp:Literal ID="litMienPhi" runat="server" />.</p>
            </div>
            <div class="about-card">
                <div class="about-icon">💳</div>
                <h3>Thanh toán linh hoạt</h3>
                <p>Thanh toán khi nhận hàng (COD) hoặc chuyển khoản qua mã QR.</p>
            </div>
        </div>

        <%-- KÊNH LIÊN HỆ --%>
        <div class="about-contact">
            <div>
                <h2>Ghé thăm hoặc liên hệ với chúng tôi</h2>
                <p>📍 <asp:Literal ID="litDiaChi" runat="server" Text="<%$ AppSettings:DiaChi %>" /></p>
                <p>🕘 <asp:Literal ID="litGioMoCua" runat="server" Text="<%$ AppSettings:GioMoCua %>" /></p>
                <p>📞 Trái cây: <asp:HyperLink ID="lnkHotline" runat="server" /> · 🎁 Quà tặng: <asp:HyperLink ID="lnkHotlineQuaTang" runat="server" /></p>
            </div>
            <asp:HyperLink ID="lnkLienHe" runat="server" NavigateUrl="~/LienHe.aspx" CssClass="btn btn-lg">Gửi tin nhắn cho cửa hàng</asp:HyperLink>
        </div>

    </div>

</asp:Content>
