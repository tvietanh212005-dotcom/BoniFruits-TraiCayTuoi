<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="UC_Header.ascx.cs" Inherits="TraiCayTuoi.UserControls.UC_Header" %>

<%-- =====================================================================
     UC_Header: phần đầu trang dùng chung (logo + menu + tài khoản)
     Được nhúng vào Site.Master nên mọi trang đều có, sửa 1 chỗ là đổi cả web.
     ===================================================================== --%>

<div class="site-header">
    <div class="header-inner">

        <%-- LOGO --%>
        <asp:HyperLink ID="lnkLogo" runat="server" NavigateUrl="~/TrangChu.aspx" CssClass="logo">
            <asp:Image ID="imgLogo" runat="server" ImageUrl="~/Images/logo.jpg" AlternateText="BONI FRUITS" />
        </asp:HyperLink>

        <%-- MENU --%>
        <div class="menu">

            <asp:HyperLink ID="lnkTrangChu" runat="server" NavigateUrl="~/TrangChu.aspx">Trang chủ</asp:HyperLink>

            <%-- Menu "Sản phẩm" xổ xuống danh sách danh mục lấy từ bảng DanhMuc --%>
            <div class="dropdown">
                <asp:HyperLink ID="lnkSanPham" runat="server" NavigateUrl="~/SanPham.aspx">Sản phẩm ▾</asp:HyperLink>

                <div class="dropdown-content">
                    <asp:HyperLink ID="lnkTatCa" runat="server" NavigateUrl="~/SanPham.aspx">Tất cả sản phẩm</asp:HyperLink>

                    <asp:Repeater ID="rptDanhMuc" runat="server">
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/SanPham.aspx?MaDM=" + Eval("MaDM")) %>'>
                                <%# Eval("TenDM") %>
                            </a>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <%-- Số món trong giỏ được gán ở Page_PreRender (sau khi các nút "Thêm vào giỏ" đã chạy) --%>
            <asp:HyperLink ID="lnkGioHang" runat="server" NavigateUrl="~/GioHang.aspx">Giỏ hàng</asp:HyperLink>

            <asp:HyperLink ID="lnkDonHang" runat="server" NavigateUrl="~/DonHang.aspx">Đơn hàng</asp:HyperLink>

            <asp:HyperLink ID="lnkLienHe" runat="server" NavigateUrl="~/LienHe.aspx">Liên hệ</asp:HyperLink>
        </div>

        <%-- TÀI KHOẢN: chưa đăng nhập -> hiện Đăng nhập / Đăng ký --%>
        <asp:Panel ID="pnlChuaDangNhap" runat="server" CssClass="user-box">
            <asp:HyperLink ID="lnkDangNhap" runat="server" NavigateUrl="~/DangNhap.aspx" CssClass="btn-outline">Đăng nhập</asp:HyperLink>
            <asp:HyperLink ID="lnkDangKy" runat="server" NavigateUrl="~/DangKy.aspx">Đăng ký</asp:HyperLink>
        </asp:Panel>

        <%-- TÀI KHOẢN: đã đăng nhập -> hiện tên + Đăng xuất --%>
        <asp:Panel ID="pnlDaDangNhap" runat="server" CssClass="user-box" Visible="false">
            <span>Xin chào, <strong><asp:Label ID="lblHoTen" runat="server" /></strong></span>

            <asp:HyperLink ID="lnkTaiKhoan" runat="server" NavigateUrl="~/TaiKhoan.aspx">Tài khoản</asp:HyperLink>

            <asp:HyperLink ID="lnkQuanTri" runat="server" NavigateUrl="~/Admin/TrangChuAdmin.aspx" Visible="false">Quản trị</asp:HyperLink>

            <asp:LinkButton ID="btnDangXuat" runat="server" CssClass="btn-outline"
                CausesValidation="false" OnClick="btnDangXuat_Click">Đăng xuất</asp:LinkButton>
        </asp:Panel>

    </div>
</div>
