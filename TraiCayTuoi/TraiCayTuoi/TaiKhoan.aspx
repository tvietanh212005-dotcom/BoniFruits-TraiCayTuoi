<%@ Page Title="Tài khoản của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="TaiKhoan.aspx.cs" Inherits="TraiCayTuoi.TaiKhoanPage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Tài khoản của tôi</h1>
        </div>

        <div class="account-grid">

            <%-- ============ THÔNG TIN CÁ NHÂN (ValidationGroup="ThongTin") ============ --%>
            <div class="form-box">
                <h2>Thông tin cá nhân</h2>

                <asp:Label ID="lblThongBaoTT" runat="server" Visible="false" />

                <div class="form-group">
                    <label>Email (không đổi được)</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>

                <div class="form-group">
                    <label>Họ và tên <span class="required">*</span></label>
                    <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                        ValidationGroup="ThongTin" ErrorMessage="Họ tên không được để trống."
                        Display="Dynamic" CssClass="error" />
                </div>

                <div class="form-group">
                    <label>Số điện thoại <span class="required">*</span></label>
                    <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="form-control" MaxLength="10" />
                    <asp:RequiredFieldValidator ID="rfvSdt" runat="server" ControlToValidate="txtSoDienThoai"
                        ValidationGroup="ThongTin" ErrorMessage="Số điện thoại không được để trống."
                        Display="Dynamic" CssClass="error" />
                    <asp:RegularExpressionValidator ID="revSdt" runat="server" ControlToValidate="txtSoDienThoai"
                        ValidationGroup="ThongTin" ValidationExpression="^0\d{9}$"
                        ErrorMessage="Số điện thoại gồm 10 chữ số, bắt đầu bằng 0."
                        Display="Dynamic" CssClass="error" />
                </div>

                <div class="form-group">
                    <label>Địa chỉ</label>
                    <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control" MaxLength="255" />
                </div>

                <asp:Button ID="btnLuuThongTin" runat="server" Text="Lưu thay đổi" CssClass="btn btn-lg"
                    ValidationGroup="ThongTin" OnClick="btnLuuThongTin_Click" />
            </div>

            <%-- ============ ĐỔI MẬT KHẨU (ValidationGroup="DoiMatKhau") ============ --%>
            <div class="form-box">
                <h2>Đổi mật khẩu</h2>

                <asp:Label ID="lblThongBaoMK" runat="server" Visible="false" />

                <div class="form-group">
                    <label>Mật khẩu hiện tại</label>
                    <asp:TextBox ID="txtMatKhauCu" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator ID="rfvMKCu" runat="server" ControlToValidate="txtMatKhauCu"
                        ValidationGroup="DoiMatKhau" ErrorMessage="Vui lòng nhập mật khẩu hiện tại."
                        Display="Dynamic" CssClass="error" />
                </div>

                <div class="form-group">
                    <label>Mật khẩu mới</label>
                    <asp:TextBox ID="txtMatKhauMoi" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
                    <asp:RequiredFieldValidator ID="rfvMKMoi" runat="server" ControlToValidate="txtMatKhauMoi"
                        ValidationGroup="DoiMatKhau" ErrorMessage="Vui lòng nhập mật khẩu mới."
                        Display="Dynamic" CssClass="error" />
                    <asp:RegularExpressionValidator ID="revMKMoi" runat="server" ControlToValidate="txtMatKhauMoi"
                        ValidationGroup="DoiMatKhau" ValidationExpression="^.{6,50}$"
                        ErrorMessage="Mật khẩu mới phải có ít nhất 6 ký tự."
                        Display="Dynamic" CssClass="error" />
                </div>

                <div class="form-group">
                    <label>Nhập lại mật khẩu mới</label>
                    <asp:TextBox ID="txtNhapLai" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
                    <asp:CompareValidator ID="cvNhapLai" runat="server"
                        ControlToValidate="txtNhapLai" ControlToCompare="txtMatKhauMoi"
                        ValidationGroup="DoiMatKhau" ErrorMessage="Mật khẩu nhập lại không khớp."
                        Display="Dynamic" CssClass="error" />
                    <asp:RequiredFieldValidator ID="rfvNhapLai" runat="server" ControlToValidate="txtNhapLai"
                        ValidationGroup="DoiMatKhau" ErrorMessage="Vui lòng nhập lại mật khẩu mới."
                        Display="Dynamic" CssClass="error" />
                </div>

                <asp:Button ID="btnDoiMatKhau" runat="server" Text="Đổi mật khẩu" CssClass="btn btn-lg"
                    ValidationGroup="DoiMatKhau" OnClick="btnDoiMatKhau_Click" />
            </div>

        </div>
    </div>

</asp:Content>
