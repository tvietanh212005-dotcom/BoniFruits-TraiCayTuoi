<%@ Page Title="Không tìm thấy trang" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="KhongTimThay.aspx.cs" Inherits="TraiCayTuoi.KhongTimThay" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">
        <div class="form-box not-found">
            <div class="not-found-code">404</div>
            <h1>Không tìm thấy trang</h1>
            <p>Trang bạn tìm có thể đã bị đổi tên, đã xóa hoặc địa chỉ bị gõ sai.</p>

            <div class="btn-row">
                <asp:HyperLink ID="lnkTrangChu" runat="server" NavigateUrl="~/TrangChu.aspx" CssClass="btn">Về trang chủ</asp:HyperLink>
                <asp:HyperLink ID="lnkSanPham" runat="server" NavigateUrl="~/SanPham.aspx" CssClass="btn btn-light">Xem sản phẩm</asp:HyperLink>
            </div>
        </div>
    </div>

</asp:Content>
