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
