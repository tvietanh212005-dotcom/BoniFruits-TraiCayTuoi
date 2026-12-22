<%@ Page Title="Tổng quan" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="TrangChuAdmin.aspx.cs" Inherits="TraiCayTuoi.Admin.TrangChuAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Tổng quan</h1>

    <%-- SỐ LIỆU NHANH: mỗi ô là 1 câu lệnh ExecuteScalar --%>
    <div class="stat-grid">
        <div class="stat-card">
            <div class="label">Sản phẩm đang bán</div>
            <div class="value"><asp:Label ID="lblSoSanPham" runat="server" Text="0" /></div>
        </div>
        <div class="stat-card">
            <div class="label">Khách hàng</div>
            <div class="value"><asp:Label ID="lblSoKhachHang" runat="server" Text="0" /></div>
        </div>
        <div class="stat-card">
            <div class="label">Đơn chờ xác nhận</div>
            <div class="value"><asp:Label ID="lblDonChoXacNhan" runat="server" Text="0" /></div>
        </div>
        <div class="stat-card">
            <div class="label">Doanh thu (đơn đã giao)</div>
            <div class="value money"><asp:Label ID="lblDoanhThu" runat="server" Text="0đ" /></div>
        </div>
    </div>

    <div class="admin-two-col">

        <%-- ĐƠN MỚI NHẤT --%>
        <div class="panel">
            <h3 class="box-title">Đơn hàng mới nhất</h3>
            <asp:GridView ID="gvDonMoi" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                EmptyDataText="Chưa có đơn hàng.">
                <Columns>
                    <asp:HyperLinkField DataTextField="MaDH" DataTextFormatString="#{0}" HeaderText="Mã"
                        DataNavigateUrlFields="MaDH" DataNavigateUrlFormatString="~/Admin/ChiTietDonHangAdmin.aspx?MaDH={0}" />
                    <asp:BoundField DataField="NgayDat" HeaderText="Ngày" DataFormatString="{0:dd/MM HH:mm}" />
                    <asp:BoundField DataField="TenNguoiNhan" HeaderText="Người nhận" />
                    <asp:BoundField DataField="TongTien" HeaderText="Tổng" DataFormatString="{0:N0}đ" />
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate>
                            <span class='<%# TraiCayTuoi.Helpers.XuLyDonHang.CssTrangThai(Eval("TrangThai").ToString()) %>'><%# Eval("TrangThai") %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <%-- SẮP HẾT HÀNG --%>
        <div class="panel">
            <h3 class="box-title">Sản phẩm sắp hết hàng (≤ 10)</h3>
            <asp:GridView ID="gvSapHet" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                EmptyDataText="Không có sản phẩm nào sắp hết.">
                <Columns>
                    <asp:BoundField DataField="TenSP" HeaderText="Sản phẩm" />
                    <asp:TemplateField HeaderText="Còn">
                        <ItemTemplate><span class="stock-low"><%# Eval("SoLuong") %> <%# Eval("DonVi") %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:HyperLinkField Text="Nhập thêm" DataNavigateUrlFields="MaSP"
                        DataNavigateUrlFormatString="~/Admin/SanPhamForm.aspx?MaSP={0}" />
                </Columns>
            </asp:GridView>
        </div>

    </div>

    <%-- THÔNG TIN ĐỒ ÁN --%>
    <div class="panel project-info">
        <h2>WEBSITE BÁN TRÁI CÂY BONI FRUITS</h2>
        <p>Môn học: Phát triển web nâng cao</p>
        <p><strong>Giáo viên hướng dẫn:</strong> Vũ Đình Thắng</p>
        <p><strong>Sinh viên thực hiện:</strong></p>
        <ul>
            <li>Trần Việt Anh</li>
            <li>Nguyễn Bích Ngọc</li>
            <li>Nguyễn Duy Hoàng Phúc</li>
            <li>Nông Văn Trường</li>
        </ul>
    </div>

</asp:Content>
