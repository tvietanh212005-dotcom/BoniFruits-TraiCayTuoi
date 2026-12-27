<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="TrangChu.aspx.cs" Inherits="TraiCayTuoi.TrangChu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <%-- ẢNH BÌA --%>
    <div class="banner-wrapper">
        <div class="banner">
            <img src="Images/banner.jpg" alt="BONI FRUITS - Trái cây tươi" />
        </div>
    </div>

    <%-- GIỚI THIỆU --%>
    <div class="intro">
        <h1>Trái cây tươi mỗi ngày</h1>
        <div class="line"></div>
        <p>BONI FRUITS chuyên trái cây cắt sẵn, fruit box, hộp hoa quả quà tặng và nước ép tươi.</p>
        <p>Trái cây nhập khẩu và trái cây Việt Nam được lựa chọn kỹ, chỉ cắt gọt sau khi chốt đơn.</p>
    </div>

    <%-- SẢN PHẨM THEO TỪNG DANH MỤC
         Repeater ngoài: lặp qua bảng DanhMuc
         Repeater trong: lấy 4 sản phẩm của danh mục đó (hàm LaySanPhamTheoDanhMuc) --%>
    <div class="container">

        <asp:Repeater ID="rptDanhMuc" runat="server">
            <ItemTemplate>

                <div class="category-section">

                    <div class="section-head">
                        <h2><%# Eval("TenDM") %></h2>
                        <a href='<%# "SanPham.aspx?MaDM=" + Eval("MaDM") %>'>Xem tất cả →</a>
                    </div>

                    <div class="products">

                        <asp:Repeater ID="rptSanPham" runat="server"
                            DataSource='<%# LaySanPhamTheoDanhMuc(Convert.ToInt32(Eval("MaDM"))) %>'>
                            <ItemTemplate>

                                <div class="product">
                                    <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>' title='<%# Server.HtmlEncode(Eval("TenSP").ToString()) %>'>
                                        <img src='<%# "Images/" + Eval("HinhAnh") %>'
                                             class="product-image"
                                             alt='<%# Eval("TenSP") %>' />
                                    </a>

                                    <h3>
                                        <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>' title='<%# Server.HtmlEncode(Eval("TenSP").ToString()) %>'>
                                            <%# Eval("TenSP") %>
                                        </a>
                                    </h3>

                                    <div class="origin">Xuất xứ: <%# Eval("XuatXu") %></div>

                                    <div class="price">
                                        <%# String.Format("{0:N0}đ / {1}", Eval("DonGia"), Eval("DonVi")) %>
                                    </div>

                                    <a href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>' class="btn">
                                        Xem sản phẩm
                                    </a>
                                </div>

                            </ItemTemplate>
                        </asp:Repeater>

                    </div>
                </div>

            </ItemTemplate>
        </asp:Repeater>

    </div>

</asp:Content>
