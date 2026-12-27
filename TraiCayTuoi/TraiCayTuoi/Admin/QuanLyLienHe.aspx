<%@ Page Title="Tin nhắn liên hệ" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyLienHe.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyLienHe" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Tin nhắn liên hệ</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnLoc">
        <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="form-control" MaxLength="100"
            placeholder="Tên, số điện thoại hoặc nội dung..." />
        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control">
            <asp:ListItem Value="0" Text="Chưa xử lý" />
            <asp:ListItem Value="1" Text="Đã xử lý" />
            <asp:ListItem Value="" Text="Tất cả" />
        </asp:DropDownList>
        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="btn" OnClick="btnLoc_Click" />
    </asp:Panel>

    <div class="panel">
        <asp:Label ID="lblSoLuong" runat="server" CssClass="muted" />

        <asp:GridView ID="gvLienHe" runat="server"
            AutoGenerateColumns="false"
            CssClass="data-table"
            GridLines="None"
            AllowPaging="true" PageSize="15"
            OnPageIndexChanging="gvLienHe_PageIndexChanging"
            OnRowCommand="gvLienHe_RowCommand"
            EmptyDataText="Không có tin nhắn nào.">
            <Columns>
                <asp:BoundField DataField="NgayGui" HeaderText="Ngày gửi" DataFormatString="{0:dd/MM/yyyy HH:mm}" />

                <asp:TemplateField HeaderText="Người gửi">
                    <ItemTemplate>
                        <strong><%# Server.HtmlEncode(Eval("HoTen").ToString()) %></strong>
                        <div><a href='<%# "tel:" + Eval("SoDienThoai") %>'><%# Eval("SoDienThoai") %></a></div>
                        <div class="muted"><%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Nội dung">
                    <ItemTemplate>
                        <strong><%# Server.HtmlEncode(Eval("ChuDe").ToString()) %></strong>
                        <div class="message-text"><%# Server.HtmlEncode(Eval("NoiDung").ToString()) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("DaXuLy")) ? "badge badge-done" : "badge badge-wait" %>'>
                            <%# Convert.ToBoolean(Eval("DaXuLy")) ? "Đã xử lý" : "Chưa xử lý" %>
                        </span>
                        <div class="muted"><%# Eval("NgayXuLy", "{0:dd/MM HH:mm}") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField>
                    <ItemTemplate>
                        <asp:LinkButton ID="btnXuLy" runat="server" CommandName="DoiTrangThai" CommandArgument='<%# Eval("MaLH") %>'
                            Text='<%# Convert.ToBoolean(Eval("DaXuLy")) ? "Mở lại" : "Đánh dấu đã xử lý" %>' />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="pager" />
        </asp:GridView>
    </div>

</asp:Content>
