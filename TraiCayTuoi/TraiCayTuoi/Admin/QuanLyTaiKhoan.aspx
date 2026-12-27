<%@ Page Title="Tài khoản nhân viên" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyTaiKhoan.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyTaiKhoan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Tài khoản quản trị &amp; nhân viên</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- FORM CẤP TÀI KHOẢN MỚI --%>
    <div class="panel">
        <h3 class="box-title">Cấp tài khoản mới</h3>
        <p class="muted">
            Khách hàng tự đăng ký trên trang bán hàng. Tài khoản nhân viên và quản trị viên chỉ được tạo ở đây.
            Người nhận đăng nhập bằng mật khẩu bạn đặt, sau đó tự đổi ở mục "Tài khoản".
        </p>

        <asp:ValidationSummary ID="vsTaiKhoan" runat="server" CssClass="validation-summary"
            HeaderText="Vui lòng kiểm tra lại:" ValidationGroup="TaiKhoan" />

        <div class="coupon-form">
            <div class="form-group">
                <label>Họ tên <span class="required">*</span></label>
                <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control" MaxLength="100" />
                <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen" ValidationGroup="TaiKhoan"
                    ErrorMessage="Nhập họ tên." Text="*" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Email đăng nhập <span class="required">*</span></label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="100" placeholder="ten@bonifruits.vn" />
                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="TaiKhoan"
                    ErrorMessage="Nhập email." Text="*" Display="Dynamic" CssClass="error" />
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ValidationGroup="TaiKhoan"
                    ValidationExpression="^[\w\.\-]+@[\w\-]+(\.[\w\-]+)+$"
                    ErrorMessage="Email không đúng định dạng." Text="Sai định dạng" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Số điện thoại</label>
                <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="form-control" MaxLength="10" />
                <asp:RegularExpressionValidator ID="revSdt" runat="server" ControlToValidate="txtSoDienThoai" ValidationGroup="TaiKhoan"
                    ValidationExpression="^0\d{9}$"
                    ErrorMessage="Số điện thoại gồm 10 số, bắt đầu bằng 0." Text="10 số" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Vai trò</label>
                <asp:DropDownList ID="ddlVaiTro" runat="server" CssClass="form-control">
                    <asp:ListItem Value="2" Text="Nhân viên" />
                    <asp:ListItem Value="0" Text="Quản trị viên" />
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <label>Mật khẩu <span class="required">*</span></label>
                <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
                <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau" ValidationGroup="TaiKhoan"
                    ErrorMessage="Nhập mật khẩu." Text="*" Display="Dynamic" CssClass="error" />
                <asp:RegularExpressionValidator ID="revMatKhau" runat="server" ControlToValidate="txtMatKhau" ValidationGroup="TaiKhoan"
                    ValidationExpression="^.{6,50}$"
                    ErrorMessage="Mật khẩu từ 6 đến 50 ký tự." Text="6-50 ký tự" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Nhập lại mật khẩu <span class="required">*</span></label>
                <asp:TextBox ID="txtNhapLai" runat="server" CssClass="form-control" TextMode="Password" MaxLength="50" />
                <asp:CompareValidator ID="cvNhapLai" runat="server" ControlToValidate="txtNhapLai" ControlToCompare="txtMatKhau"
                    ValidationGroup="TaiKhoan" ErrorMessage="Mật khẩu nhập lại không khớp." Text="Không khớp"
                    Display="Dynamic" CssClass="error" />
                <asp:RequiredFieldValidator ID="rfvNhapLai" runat="server" ControlToValidate="txtNhapLai" ValidationGroup="TaiKhoan"
                    ErrorMessage="Nhập lại mật khẩu." Text="*" Display="Dynamic" CssClass="error" />
            </div>
        </div>

        <asp:Button ID="btnTao" runat="server" Text="Cấp tài khoản" CssClass="btn"
            ValidationGroup="TaiKhoan" OnClick="btnTao_Click" />
    </div>

    <%-- DANH SÁCH TÀI KHOẢN NỘI BỘ --%>
    <div class="panel">
        <h3 class="box-title">Danh sách</h3>

        <asp:GridView ID="gvTaiKhoan" runat="server"
            AutoGenerateColumns="false"
            CssClass="data-table"
            GridLines="None"
            DataKeyNames="MaKH"
            OnRowCommand="gvTaiKhoan_RowCommand"
            EmptyDataText="Chưa có tài khoản nào.">
            <Columns>
                <asp:TemplateField HeaderText="Tài khoản">
                    <ItemTemplate>
                        <strong><%# Server.HtmlEncode(Eval("HoTen").ToString()) %></strong>
                        <%# LaToi(Eval("MaKH")) ? "<span class='muted'>(bạn)</span>" : "" %>
                        <div class="muted"><%# Eval("Email") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="SoDienThoai" HeaderText="Điện thoại" />

                <asp:TemplateField HeaderText="Vai trò">
                    <ItemTemplate>
                        <span class='<%# Convert.ToInt32(Eval("Quyen")) == 0 ? "badge badge-ship" : "badge badge-wait" %>'>
                            <%# TraiCayTuoi.Helpers.PhanQuyen.TenVaiTro(Eval("Quyen")) %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="NgayTao" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy}" />

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("TrangThai")) ? "badge badge-done" : "badge badge-cancel" %>'>
                            <%# Convert.ToBoolean(Eval("TrangThai")) ? "Hoạt động" : "Bị khóa" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <%-- Không hiện thao tác ở dòng của chính mình: tránh tự khóa / tự hạ quyền --%>
                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="row-actions">
                            <asp:LinkButton ID="btnDoiVaiTro" runat="server" Visible='<%# !LaToi(Eval("MaKH")) %>'
                                CommandName="DoiVaiTro" CommandArgument='<%# Eval("MaKH") %>'
                                Text='<%# Convert.ToInt32(Eval("Quyen")) == 0 ? "Hạ thành nhân viên" : "Nâng thành quản trị" %>'
                                OnClientClick="return confirm('Đổi vai trò tài khoản này?');" />
                            <asp:LinkButton ID="btnDatLaiMK" runat="server" Visible='<%# !LaToi(Eval("MaKH")) %>'
                                CommandName="DatLaiMatKhau" CommandArgument='<%# Eval("MaKH") %>' Text="Đặt lại mật khẩu"
                                OnClientClick="return confirm('Tạo mật khẩu tạm mới cho tài khoản này?');" />
                            <asp:LinkButton ID="btnKhoa" runat="server" Visible='<%# !LaToi(Eval("MaKH")) %>'
                                CommandName="KhoaMo" CommandArgument='<%# Eval("MaKH") %>'
                                CssClass='<%# Convert.ToBoolean(Eval("TrangThai")) ? "link-danger" : "" %>'
                                Text='<%# Convert.ToBoolean(Eval("TrangThai")) ? "Khóa" : "Mở khóa" %>'
                                OnClientClick="return confirm('Đổi trạng thái tài khoản này?');" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>

        <p class="muted">
            Không xóa tài khoản vì đơn hàng và lịch sử xử lý vẫn gắn với người đó. Nhân viên nghỉ việc thì bấm "Khóa":
            họ bị đăng xuất ngay ở lần bấm tiếp theo và không đăng nhập lại được.
        </p>
    </div>

</asp:Content>
