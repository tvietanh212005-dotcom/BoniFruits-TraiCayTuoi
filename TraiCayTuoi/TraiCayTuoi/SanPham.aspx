<%@ Page Title="Sản phẩm" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SanPham.aspx.cs" Inherits="TraiCayTuoi.SanPham" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <%-- TIÊU ĐỀ: đổi theo danh mục đang xem --%>
        <div class="page-title">
            <h1><asp:Label ID="lblTieuDe" runat="server" Text="Danh sách sản phẩm" /></h1>
            <p>Khám phá các loại trái cây tươi ngon tại BONI FRUITS</p>
        </div>

        <%-- TÌM KIẾM (DefaultButton: nhấn Enter trong ô là tìm) --%>
        <asp:Panel ID="pnlTimKiem" runat="server" CssClass="search-box" DefaultButton="btnTimKiem">
            <asp:TextBox ID="txtTimKiem" runat="server" MaxLength="100"
                placeholder="Nhập tên trái cây cần tìm..." />
            <asp:Button ID="btnTimKiem" runat="server" Text="Tìm kiếm" CssClass="btn"
                OnClick="btnTimKiem_Click" />
        </asp:Panel>

        <%-- LỌC THEO DANH MỤC --%>
        <div class="category-filter">
            <asp:HyperLink ID="lnkTatCa" runat="server" NavigateUrl="~/SanPham.aspx">Tất cả</asp:HyperLink>

            <asp:Repeater ID="rptDanhMuc" runat="server">
                <ItemTemplate>
                    <a href='<%# "SanPham.aspx?MaDM=" + Eval("MaDM") %>'
                       class='<%# Convert.ToInt32(Eval("MaDM")) == MaDMDangChon ? "active" : "" %>'>
                        <%# Eval("TenDM") %>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <%-- SỐ KẾT QUẢ --%>
        <div class="result-info">
            <asp:Label ID="lblKetQua" runat="server" />
        </div>

        <%-- DANH SÁCH SẢN PHẨM --%>
        <div class="products">

            <asp:Repeater ID="rptSanPham" runat="server">
                <ItemTemplate>

                    <div class="product">

                        <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>'>
                            <img src='<%# "Images/" + Eval("HinhAnh") %>'
                                 class="product-image"
                                 alt='<%# Eval("TenSP") %>' />
                        </a>

                        <h3>
                            <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>'>
                                <%# Eval("TenSP") %>
                            </a>
                        </h3>

                        <div class="origin">
                            <%# Eval("TenDM") %> · <%# Eval("XuatXu") %>
                        </div>

                        <div class="description">
                            <%# Eval("MoTa") %>
                        </div>

                        <%-- Đơn vị lấy từ CSDL: kg / quả / chai --%>
                        <div class="price">
                            <%# String.Format("{0:N0}đ / {1}", Eval("DonGia"), Eval("DonVi")) %>
                        </div>

                        <div class='<%# Convert.ToInt32(Eval("SoLuong")) > 0 ? "stock" : "stock out" %>'>
                            <%# Convert.ToInt32(Eval("SoLuong")) > 0
                                    ? "Còn lại: " + Eval("SoLuong") + " " + Eval("DonVi")
                                    : "Hết hàng" %>
                        </div>

                        <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>' class="btn">
                            Xem sản phẩm
                        </a>

                    </div>

                </ItemTemplate>
            </asp:Repeater>

        </div>

        <%-- KHÔNG CÓ SẢN PHẨM NÀO --%>
        <asp:Panel ID="pnlKhongCo" runat="server" CssClass="empty-message" Visible="false">
            Không tìm thấy sản phẩm phù hợp.
            <asp:HyperLink ID="lnkXemTatCa" runat="server" NavigateUrl="~/SanPham.aspx">Xem tất cả sản phẩm</asp:HyperLink>
        </asp:Panel>

    </div>

</asp:Content>
