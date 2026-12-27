<%@ Page Title="Liên hệ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="LienHe.aspx.cs" Inherits="TraiCayTuoi.LienHe" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Liên hệ</h1>
            <p>Hỏi về sản phẩm, đặt giỏ quà hay góp ý, BONI FRUITS sẽ gọi lại cho bạn sớm nhất</p>
        </div>

        <div class="account-grid">

            <%-- THÔNG TIN CỬA HÀNG --%>
            <div class="form-box contact-info">
                <h2>Thông tin cửa hàng</h2>
                <ul>
                    <li>
                        <strong>📍 Địa chỉ</strong>
                        <asp:Literal ID="litDiaChi" runat="server" Text="<%$ AppSettings:DiaChi %>" />
                        <br /><asp:HyperLink ID="lnkBanDo" runat="server" Target="_blank" CssClass="small-link">Xem trên Google Maps</asp:HyperLink>
                    </li>
                    <li><strong>📞 Trái cây (Zalo)</strong> <asp:HyperLink ID="lnkHotline" runat="server" /></li>
                    <li><strong>🎁 Quà tặng, giỏ quà</strong> <asp:HyperLink ID="lnkHotlineQuaTang" runat="server" /></li>
                    <li><strong>🕘 Giờ mở cửa</strong> <asp:Literal ID="litGioMoCua" runat="server" Text="<%$ AppSettings:GioMoCua %>" /></li>
                </ul>

                <div class="social-links">
                    <asp:HyperLink ID="lnkFacebook1" runat="server" Target="_blank" NavigateUrl="<%$ AppSettings:FacebookTraiCay %>">Facebook Trái cây</asp:HyperLink>
                    <asp:HyperLink ID="lnkFacebook2" runat="server" Target="_blank" NavigateUrl="<%$ AppSettings:FacebookQuaTang %>">Facebook Quà tặng</asp:HyperLink>
                    <asp:HyperLink ID="lnkZalo" runat="server" Target="_blank" NavigateUrl="<%$ AppSettings:Zalo %>">Zalo</asp:HyperLink>
                </div>
            </div>

            <%-- FORM GỬI TIN NHẮN --%>
            <div class="form-box">
                <h2>Gửi tin nhắn</h2>

                <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

                <asp:Panel ID="pnlForm" runat="server">
                    <div class="form-group">
                        <label>Họ và tên <span class="required">*</span></label>
                        <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                            ErrorMessage="Vui lòng nhập họ tên." Display="Dynamic" CssClass="error" />
                    </div>

                    <div class="form-group">
                        <label>Số điện thoại <span class="required">*</span></label>
                        <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="form-control" MaxLength="10" />
                        <asp:RequiredFieldValidator ID="rfvSdt" runat="server" ControlToValidate="txtSoDienThoai"
                            ErrorMessage="Vui lòng nhập số điện thoại để cửa hàng gọi lại." Display="Dynamic" CssClass="error" />
                        <asp:RegularExpressionValidator ID="revSdt" runat="server" ControlToValidate="txtSoDienThoai"
                            ValidationExpression="^0\d{9}$" ErrorMessage="Số điện thoại gồm 10 chữ số, bắt đầu bằng 0."
                            Display="Dynamic" CssClass="error" />
                    </div>

                    <div class="form-group">
                        <label>Email (không bắt buộc)</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                            ValidationExpression="^[\w\.\-]+@[\w\-]+(\.[\w\-]+)+$" ErrorMessage="Email không đúng định dạng."
                            Display="Dynamic" CssClass="error" />
                    </div>

                    <div class="form-group">
                        <label>Chủ đề</label>
                        <asp:DropDownList ID="ddlChuDe" runat="server" CssClass="form-control">
                            <asp:ListItem>Hỏi về sản phẩm</asp:ListItem>
                            <asp:ListItem>Đặt giỏ quà / quà doanh nghiệp</asp:ListItem>
                            <asp:ListItem>Đơn hàng của tôi</asp:ListItem>
                            <asp:ListItem>Góp ý</asp:ListItem>
                            <asp:ListItem>Khác</asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group">
                        <label>Nội dung <span class="required">*</span></label>
                        <asp:TextBox ID="txtNoiDung" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="5" />
                        <asp:RequiredFieldValidator ID="rfvNoiDung" runat="server" ControlToValidate="txtNoiDung"
                            ErrorMessage="Vui lòng nhập nội dung." Display="Dynamic" CssClass="error" />
                        <%-- TextBox nhiều dòng không giới hạn được bằng MaxLength -> kiểm tra độ dài bằng biểu thức --%>
                        <asp:RegularExpressionValidator ID="revNoiDung" runat="server" ControlToValidate="txtNoiDung"
                            ValidationExpression="^[\s\S]{10,1000}$" ErrorMessage="Nội dung từ 10 đến 1000 ký tự."
                            Display="Dynamic" CssClass="error" />
                    </div>

                    <asp:Button ID="btnGui" runat="server" Text="Gửi tin nhắn" CssClass="btn btn-lg" OnClick="btnGui_Click" />
                </asp:Panel>
            </div>

        </div>
    </div>

</asp:Content>
