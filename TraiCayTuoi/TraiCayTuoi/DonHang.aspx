<%@ Page Title="Đơn hàng của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DonHang.aspx.cs" Inherits="TraiCayTuoi.DonHangPage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Đơn hàng của tôi</h1>
        </div>

        <%-- LỌC THEO TRẠNG THÁI --%>
        <div class="category-filter">
            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control filter-select"
                AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_SelectedIndexChanged">
                <asp:ListItem Value="" Text="Tất cả đơn hàng" />
                <asp:ListItem Value="Chờ xác nhận" />
                <asp:ListItem Value="Đang giao" />
                <asp:ListItem Value="Đã giao" />
                <asp:ListItem Value="Đã hủy" />
            </asp:DropDownList>
        </div>

        <div class="table-box">
            <%-- GridView có phân trang (AllowPaging) - 10 đơn mỗi trang --%>
            <asp:GridView ID="gvDonHang" runat="server"
                AutoGenerateColumns="false"
                CssClass="data-table"
                GridLines="None"
                AllowPaging="true" PageSize="10"
                OnPageIndexChanging="gvDonHang_PageIndexChanging"
                EmptyDataText="Bạn chưa có đơn hàng nào.">
                <Columns>
                    <asp:BoundField DataField="MaDH" HeaderText="Mã đơn" DataFormatString="#{0}" />
                    <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                    <asp:BoundField DataField="SoSanPham" HeaderText="Số sản phẩm" />
                    <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0}đ" />
                    <asp:BoundField DataField="PhuongThucTT" HeaderText="Thanh toán" />
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate>
                            <span class='<%# "badge " + CssTrangThai(Eval("TrangThai").ToString()) %>'><%# Eval("TrangThai") %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <%-- HyperLinkField: tạo link kèm tham số MaDH --%>
                    <asp:HyperLinkField Text="Xem chi tiết" DataNavigateUrlFields="MaDH"
                        DataNavigateUrlFormatString="~/XemDonHang.aspx?MaDH={0}" />
                </Columns>
                <PagerStyle CssClass="pager" />
            </asp:GridView>
        </div>

    </div>

</asp:Content>
