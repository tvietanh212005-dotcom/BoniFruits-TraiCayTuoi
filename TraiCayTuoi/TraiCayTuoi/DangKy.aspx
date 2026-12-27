<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DangKy.aspx.cs" Inherits="TraiCayTuoi.DangKy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-box">

        <h1>Đăng ký tài khoản</h1>
        <p class="sub">Tạo tài khoản để đặt hàng và theo dõi đơn hàng</p>

        <%-- Tổng hợp tất cả lỗi kiểm tra ở một chỗ --%>
        <asp:ValidationSummary ID="vsDangKy" runat="server"
            CssClass="validation-summary"
            HeaderText="Vui lòng kiểm tra lại:"
            ValidationGroup="DangKy" />

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <%-- HỌ TÊN --%>
        <div class="form-group">
            <label for="<%= txtHoTen.ClientID %>">Họ và tên <span class="required">*</span></label>
            <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control" MaxLength="100" />
            <asp:RequiredFieldValidator ID="rfvHoTen" runat="server"
                ControlToValidate="txtHoTen" ValidationGroup="DangKy"
                ErrorMessage="Họ tên không được để trống." Text="Họ tên không được để trống."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- EMAIL --%>
        <div class="form-group">
            <label for="<%= txtEmail.ClientID %>">Email <span class="required">*</span></label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" TextMode="Email" />
            <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                ControlToValidate="txtEmail" ValidationGroup="DangKy"
                ErrorMessage="Email không được để trống." Text="Email không được để trống."
                Display="Dynamic" CssClass="error" />
            <asp:RegularExpressionValidator ID="revEmail" runat="server"
                ControlToValidate="txtEmail" ValidationGroup="DangKy"
                ValidationExpression="^[\w\.\-]+@[\w\-]+(\.[\w\-]+)+$"
                ErrorMessage="Email không đúng định dạng (ví dụ: ten@gmail.com)." Text="Email không đúng định dạng."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- SỐ ĐIỆN THOẠI --%>
        <div class="form-group">
            <label for="<%= txtSoDienThoai.ClientID %>">Số điện thoại <span class="required">*</span></label>
            <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="form-control" MaxLength="10" />
            <asp:RequiredFieldValidator ID="rfvSoDienThoai" runat="server"
                ControlToValidate="txtSoDienThoai" ValidationGroup="DangKy"
                ErrorMessage="Số điện thoại không được để trống." Text="Số điện thoại không được để trống."
                Display="Dynamic" CssClass="error" />
            <asp:RegularExpressionValidator ID="revSoDienThoai" runat="server"
                ControlToValidate="txtSoDienThoai" ValidationGroup="DangKy"
                ValidationExpression="^0\d{9}$"
                ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." Text="Số điện thoại phải gồm 10 chữ số, bắt đầu bằng 0."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- ĐỊA CHỈ --%>
        <div class="form-group">
            <label for="<%= txtDiaChi.ClientID %>">Địa chỉ</label>
            <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control" MaxLength="255" />
        </div>

        <%-- MẬT KHẨU --%>
        <div class="form-group">
            <label for="<%= txtMatKhau.ClientID %>">Mật khẩu <span class="required">*</span></label>
            <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
            <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server"
                ControlToValidate="txtMatKhau" ValidationGroup="DangKy"
                ErrorMessage="Mật khẩu không được để trống." Text="Mật khẩu không được để trống."
                Display="Dynamic" CssClass="error" />
            <asp:RegularExpressionValidator ID="revMatKhau" runat="server"
                ControlToValidate="txtMatKhau" ValidationGroup="DangKy"
                ValidationExpression="^.{6,50}$"
                ErrorMessage="Mật khẩu phải có ít nhất 6 ký tự." Text="Mật khẩu phải có ít nhất 6 ký tự."
                Display="Dynamic" CssClass="error" />
        </div>

        <%-- NHẬP LẠI MẬT KHẨU: CompareValidator so sánh với ô mật khẩu --%>
        <div class="form-group">
            <label for="<%= txtNhapLai.ClientID %>">Nhập lại mật khẩu <span class="required">*</span></label>
            <asp:TextBox ID="txtNhapLai" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
            <asp:RequiredFieldValidator ID="rfvNhapLai" runat="server"
                ControlToValidate="txtNhapLai" ValidationGroup="DangKy"
                ErrorMessage="Vui lòng nhập lại mật khẩu." Text="Vui lòng nhập lại mật khẩu."
                Display="Dynamic" CssClass="error" />
            <asp:CompareValidator ID="cvNhapLai" runat="server"
                ControlToValidate="txtNhapLai" ControlToCompare="txtMatKhau"
                Operator="Equal" ValidationGroup="DangKy"
                ErrorMessage="Mật khẩu nhập lại không khớp." Text="Mật khẩu nhập lại không khớp."
                Display="Dynamic" CssClass="error" />
        </div>

        <asp:Button ID="btnDangKy" runat="server" Text="Đăng ký" CssClass="btn btn-lg"
            ValidationGroup="DangKy" OnClick="btnDangKy_Click" />

        <div class="form-footer">
            Đã có tài khoản?
            <asp:HyperLink ID="lnkDangNhap" runat="server" NavigateUrl="~/DangNhap.aspx">Đăng nhập</asp:HyperLink>
        </div>

    </div>

</asp:Content>
