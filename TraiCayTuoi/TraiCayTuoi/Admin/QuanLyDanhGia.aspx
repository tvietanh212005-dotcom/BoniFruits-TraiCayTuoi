<%@ Page Title="Đánh giá sản phẩm" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyDanhGia.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyDanhGia" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Đánh giá sản phẩm</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnLoc">
        <asp:DropDownList ID="ddlSoSao" runat="server" CssClass="form-control">
            <asp:ListItem Value="0" Text="Tất cả số sao" />
            <asp:ListItem Value="5" Text="5 sao" />
            <asp:ListItem Value="4" Text="4 sao" />
            <asp:ListItem Value="3" Text="3 sao" />
            <asp:ListItem Value="2" Text="2 sao" />
            <asp:ListItem Value="1" Text="1 sao" />
        </asp:DropDownList>
        <asp:DropDownList ID="ddlHienThi" runat="server" CssClass="form-control">
            <asp:ListItem Value="" Text="Tất cả" />
            <asp:ListItem Value="1" Text="Đang hiển thị" />
            <asp:ListItem Value="0" Text="Đã ẩn" />
            <asp:ListItem Value="moi" Text="Đánh giá 1-2 sao chưa xem" />
        </asp:DropDownList>
        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="btn" OnClick="btnLoc_Click" />
    </asp:Panel>

    <div class="panel">
        <%-- Chỉ hiện khi còn đánh giá xấu chưa xem --%>
        <asp:Button ID="btnDaXemTatCa" runat="server" Text="Đánh dấu tất cả đã xem" CssClass="btn btn-light"
            OnClick="btnDaXemTatCa_Click" Visible="false" />

        <asp:GridView ID="gvDanhGia" runat="server"
            AutoGenerateColumns="false"
            CssClass="data-table"
            GridLines="None"
            AllowPaging="true" PageSize="15"
            OnPageIndexChanging="gvDanhGia_PageIndexChanging"
            OnRowCommand="gvDanhGia_RowCommand"
            EmptyDataText="Chưa có đánh giá nào.">
            <Columns>
                <asp:BoundField DataField="NgayDanhGia" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy}" />
                <asp:BoundField DataField="TenSP" HeaderText="Sản phẩm" />
                <asp:BoundField DataField="HoTen" HeaderText="Khách hàng" />
                <asp:TemplateField HeaderText="Số sao">
                    <ItemTemplate>
                        <span class="stars"><%# Eval("SoSao") %> ★</span>
                        <%-- Đánh giá 1-2 sao chưa xem: gắn nhãn "Mới" --%>
                        <%# LaDanhGiaXauMoi(Eval("SoSao"), Eval("DaXem")) ? "<span class='badge badge-cancel'>Mới</span>" : "" %>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Nội dung">
                    <ItemTemplate><%# Server.HtmlEncode(Convert.ToString(Eval("NoiDung"))) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Hiển thị">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("HienThi")) ? "badge badge-done" : "badge badge-cancel" %>'>
                            <%# Convert.ToBoolean(Eval("HienThi")) ? "Hiện" : "Ẩn" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField>
                    <ItemTemplate>
                        <div class="row-actions">
                            <asp:LinkButton ID="btnAnHien" runat="server" CommandName="AnHien" CommandArgument='<%# Eval("MaDG") %>'
                                Text='<%# Convert.ToBoolean(Eval("HienThi")) ? "Ẩn" : "Hiện" %>' />
                            <asp:LinkButton ID="btnDaXem" runat="server" CommandName="DaXem" CommandArgument='<%# Eval("MaDG") %>'
                                Text="Đã xem" Visible='<%# LaDanhGiaXauMoi(Eval("SoSao"), Eval("DaXem")) %>' />
                            <%-- Xóa: chỉ quản trị viên (nhân viên chỉ được ẩn, không xóa được đánh giá của khách) --%>
                            <asp:LinkButton ID="btnXoa" runat="server" CommandName="Xoa" CommandArgument='<%# Eval("MaDG") %>'
                                Text="Xóa" CssClass="link-danger" Visible='<%# LaQuanTri %>'
                                OnClientClick="return confirm('Xóa vĩnh viễn đánh giá này? Không thể khôi phục.');" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="pager" />
        </asp:GridView>
    </div>

</asp:Content>
