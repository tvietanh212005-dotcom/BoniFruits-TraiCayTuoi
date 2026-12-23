<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DangNhap.aspx.cs" Inherits="TraiCayTuoi.DangNhap" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <%-- DefaultButton: nhấn Enter là đăng nhập --%>
    <asp:Panel ID="pnlDangNhap" runat="server" CssClass="form-box" DefaultButton="btnDangNhap">

        <h1>Đăng nhập</h1>
        <p class="sub">Chào mừng bạn quay lại BONI FRUITS</p>

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <%-- EMAIL --%>
        <div class="form-group">
            <label for="<%= txtEmail.ClientID %>">Email</label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" TextMode="Email" />
            <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                ControlToValidate="txtEmail" ValidationGroup="DangNhap"
                ErrorMessage="Vui lòng nhập email."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- MẬT KHẨU --%>
        <div class="form-group">
            <label for="<%= txtMatKhau.ClientID %>">Mật khẩu</label>
            <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
            <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server"
                ControlToValidate="txtMatKhau" ValidationGroup="DangNhap"
                ErrorMessage="Vui lòng nhập mật khẩu."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- GHI NHỚ EMAIL BẰNG COOKIE --%>
        <div class="form-check">
            <asp:CheckBox ID="chkGhiNho" runat="server" Text=" Ghi nhớ email trên máy này" />
        </div>

        <asp:Button ID="btnDangNhap" runat="server" Text="Đăng nhập" CssClass="btn btn-lg"
            ValidationGroup="DangNhap" OnClick="btnDangNhap_Click" />

        <div class="form-footer">
            Chưa có tài khoản?
            <asp:HyperLink ID="lnkDangKy" runat="server" NavigateUrl="~/DangKy.aspx">Đăng ký ngay</asp:HyperLink>
        </div>

        <%-- Tài khoản mẫu để thầy/nhóm thử nhanh (tạo bởi 01_CapNhat_GiaiDoan1.sql) --%>
        <div class="demo-account">
            <strong>Tài khoản dùng thử:</strong><br />
            Admin: admin@bonifruits.vn / Admin@123<br />
            Khách hàng: khach@bonifruits.vn / Khach@123
        </div>

    </asp:Panel>

</asp:Content>
