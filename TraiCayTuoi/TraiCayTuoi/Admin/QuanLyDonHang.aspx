<%@ Page Title="Quản lý đơn hàng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyDonHang.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyDonHang" %>
<%@ Import Namespace="TraiCayTuoi.Helpers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Quản lý đơn hàng</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- SỐ ĐƠN THEO TRẠNG THÁI (bấm để lọc nhanh) --%>
    <div class="status-tabs">
        <asp:Repeater ID="rptDemTrangThai" runat="server">
            <ItemTemplate>
                <a href='<%# ResolveUrl("~/Admin/QuanLyDonHang.aspx?tt=" + Server.UrlEncode(Eval("TrangThai").ToString())) %>'
                   class='<%# XuLyDonHang.CssTrangThai(Eval("TrangThai").ToString()) %>'>
                    <%# Eval("TrangThai") %>: <%# Eval("SoDon") %>
                </a>
            </ItemTemplate>
        </asp:Repeater>
        <asp:HyperLink ID="lnkChuaNhanTien" runat="server" CssClass="badge-money" NavigateUrl="~/Admin/QuanLyDonHang.aspx?tien=chua" />
    </div>

    <%-- BỘ LỌC --%>
    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnLoc">
        <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control" placeholder="Mã đơn, tên hoặc SĐT người nhận" />

        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control">
            <asp:ListItem Value="" Text="Tất cả trạng thái" />
            <asp:ListItem Value="Chờ xác nhận" />
            <asp:ListItem Value="Đang giao" />
            <asp:ListItem Value="Đã giao" />
            <asp:ListItem Value="Đã hủy" />
        </asp:DropDownList>

        <asp:DropDownList ID="ddlThanhToan" runat="server" CssClass="form-control">
            <asp:ListItem Value="" Text="Mọi thanh toán" />
            <asp:ListItem Value="chua" Text="Chuyển khoản chưa nhận tiền" />
        </asp:DropDownList>

        <span class="muted">Từ</span>
        <asp:TextBox ID="txtTuNgay" runat="server" CssClass="form-control" TextMode="Date" />
        <span class="muted">đến</span>
        <asp:TextBox ID="txtDenNgay" runat="server" CssClass="form-control" TextMode="Date" />

        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="btn" OnClick="btnLoc_Click" />
        <asp:HyperLink ID="lnkXoaLoc" runat="server" NavigateUrl="~/Admin/QuanLyDonHang.aspx">Xóa lọc</asp:HyperLink>
    </asp:Panel>

    <div class="panel">
        <p class="muted"><asp:Label ID="lblTongKet" runat="server" /></p>

        <asp:GridView ID="gvDonHang" runat="server"
            AutoGenerateColumns="false"
            CssClass="data-table"
            GridLines="None"
            AllowPaging="true" PageSize="15"
            OnPageIndexChanging="gvDonHang_PageIndexChanging"
            EmptyDataText="Không có đơn hàng nào.">
            <Columns>
                <asp:BoundField DataField="MaDH" HeaderText="Mã" DataFormatString="#{0}" />
                <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" DataFormatString="{0:dd/MM/yyyy HH:mm}" />

                <asp:TemplateField HeaderText="Người nhận">
                    <ItemTemplate>
                        <strong><%# Server.HtmlEncode(Eval("TenNguoiNhan").ToString()) %></strong>
                        <div class="muted"><%# Eval("SoDienThoai") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0}đ" />

                <asp:TemplateField HeaderText="Thanh toán">
                    <ItemTemplate>
                        <%# Eval("PhuongThucTT") %>
                        <div class='<%# Convert.ToBoolean(Eval("DaThanhToan")) ? "paid" : "unpaid" %>'>
                            <%# Convert.ToBoolean(Eval("DaThanhToan")) ? "Đã thanh toán" : "Chưa thanh toán" %>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# XuLyDonHang.CssTrangThai(Eval("TrangThai").ToString()) %>'><%# Eval("TrangThai") %></span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:HyperLinkField Text="Xử lý →" DataNavigateUrlFields="MaDH"
                    DataNavigateUrlFormatString="~/Admin/ChiTietDonHangAdmin.aspx?MaDH={0}" />
            </Columns>
            <PagerStyle CssClass="pager" />
        </asp:GridView>
    </div>

</asp:Content>
