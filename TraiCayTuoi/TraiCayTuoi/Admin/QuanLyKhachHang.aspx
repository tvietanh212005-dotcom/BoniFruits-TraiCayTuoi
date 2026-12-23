<%@ Page Title="Quản lý khách hàng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyKhachHang.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyKhachHang" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Quản lý khách hàng</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnLoc">
        <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control" placeholder="Tên, email hoặc số điện thoại" />
        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control">
            <asp:ListItem Value="" Text="Tất cả" />
            <asp:ListItem Value="1" Text="Đang hoạt động" />
            <asp:ListItem Value="0" Text="Bị khóa" />
        </asp:DropDownList>
        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="btn" OnClick="btnLoc_Click" />
    </asp:Panel>

    <div class="panel">
        <p class="muted"><asp:Label ID="lblSoLuong" runat="server" /></p>

        <asp:GridView ID="gvKhachHang" runat="server"
            AutoGenerateColumns="false"
            CssClass="data-table"
            GridLines="None"
            AllowPaging="true" PageSize="15"
            OnPageIndexChanging="gvKhachHang_PageIndexChanging"
            OnRowCommand="gvKhachHang_RowCommand"
            EmptyDataText="Không có khách hàng nào.">
            <Columns>
                <asp:BoundField DataField="MaKH" HeaderText="Mã" />

                <asp:TemplateField HeaderText="Khách hàng">
                    <ItemTemplate>
                        <strong><%# Server.HtmlEncode(Eval("HoTen").ToString()) %></strong>
                        <div class="muted"><%# Eval("Email") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="SoDienThoai" HeaderText="Điện thoại" />
                <asp:BoundField DataField="NgayTao" HeaderText="Ngày đăng ký" DataFormatString="{0:dd/MM/yyyy}" />
                <asp:BoundField DataField="SoDon" HeaderText="Số đơn" />
                <asp:BoundField DataField="DaChi" HeaderText="Đã chi (đơn đã giao)" DataFormatString="{0:N0}đ" />

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("TrangThai")) ? "badge badge-done" : "badge badge-cancel" %>'>
                            <%# Convert.ToBoolean(Eval("TrangThai")) ? "Hoạt động" : "Bị khóa" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="row-actions">
                            <a href='<%# ResolveUrl("~/Admin/QuanLyDonHang.aspx?MaKH=" + Eval("MaKH")) %>'>Đơn hàng</a>
                            <asp:LinkButton ID="btnKhoa" runat="server"
                                CommandName="KhoaMo" CommandArgument='<%# Eval("MaKH") %>'
                                CssClass='<%# Convert.ToBoolean(Eval("TrangThai")) ? "link-danger" : "" %>'
                                Text='<%# Convert.ToBoolean(Eval("TrangThai")) ? "Khóa" : "Mở khóa" %>'
                                OnClientClick="return confirm('Đổi trạng thái tài khoản này?');" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="pager" />
        </asp:GridView>
    </div>

</asp:Content>
