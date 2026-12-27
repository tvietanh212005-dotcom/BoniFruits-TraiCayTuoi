<%@ Page Title="Chi tiết đơn hàng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="XemDonHang.aspx.cs" Inherits="TraiCayTuoi.XemDonHang" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="breadcrumb">
            <asp:HyperLink ID="lnkDonHang" runat="server" NavigateUrl="~/DonHang.aspx">← Đơn hàng của tôi</asp:HyperLink>
        </div>

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <div class="order-head">
            <h1>Đơn hàng #<asp:Label ID="lblMaDH" runat="server" /></h1>
            <asp:Label ID="lblTrangThai" runat="server" />
        </div>

        <%-- CÁC BƯỚC XỬ LÝ ĐƠN --%>
        <asp:Literal ID="litTienTrinh" runat="server" />

        <div class="cart-layout">

            <div class="cart-table-box" id="san-pham">
                <h3 class="box-title">Sản phẩm</h3>

                <asp:Repeater ID="rptChiTiet" runat="server">
                    <ItemTemplate>
                        <div class="order-line">
                            <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt="" />
                            <div class="order-line-name">
                                <a href='<%# ResolveUrl("~/ChiTietSanPham.aspx?MaSP=" + Eval("MaSP")) %>'><%# Eval("TenSP") %></a>
                                <div class="muted"><%# Eval("SoLuong") %> <%# Eval("DonVi") %> × <%# String.Format("{0:N0}đ", Eval("DonGia")) %></div>
                                <%-- Đơn đã giao: gợi ý đánh giá sản phẩm --%>
                                <asp:HyperLink ID="lnkDanhGia" runat="server"
                                    Visible='<%# DaGiao && !Convert.ToBoolean(Eval("DaDanhGia")) %>'
                                    NavigateUrl='<%# "~/ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") + "#danh-gia" %>'
                                    CssClass="small-link">★ Đánh giá sản phẩm</asp:HyperLink>
                                <%# DaGiao && Convert.ToBoolean(Eval("DaDanhGia")) ? "<span class='paid'>✓ Đã đánh giá</span>" : "" %>
                            </div>
                            <strong><%# String.Format("{0:N0}đ", Eval("ThanhTien")) %></strong>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <h3 class="box-title">Thông tin giao hàng</h3>
                <div class="info-lines">
                    <p>Người nhận: <strong><asp:Label ID="lblNguoiNhan" runat="server" /></strong></p>
                    <p>Số điện thoại: <strong><asp:Label ID="lblSdt" runat="server" /></strong></p>
                    <p>Địa chỉ: <strong><asp:Label ID="lblDiaChi" runat="server" /></strong></p>
                    <p>Ghi chú: <asp:Label ID="lblGhiChu" runat="server" /></p>
                    <p>Ngày đặt: <asp:Label ID="lblNgayDat" runat="server" /></p>
                </div>
            </div>

            <div class="cart-summary">
                <h3>Thanh toán</h3>
                <div class="sum-row"><span>Tạm tính</span><asp:Label ID="lblTamTinh" runat="server" /></div>
                <div class="sum-row"><span>Phí giao hàng</span><asp:Label ID="lblPhiGiao" runat="server" /></div>
                <div class="sum-row"><span>Giảm giá <asp:Label ID="lblMaCode" runat="server" CssClass="muted" /></span><asp:Label ID="lblGiamGia" runat="server" /></div>
                <div class="sum-row total"><span>Tổng cộng</span><asp:Label ID="lblTongTien" runat="server" /></div>
                <div class="sum-row"><span>Hình thức</span><asp:Label ID="lblPhuongThuc" runat="server" /></div>
                <div class="sum-row"><span>Thanh toán</span><asp:Label ID="lblDaThanhToan" runat="server" /></div>

                <%-- Chỉ hủy được khi đơn còn "Chờ xác nhận" --%>
                <asp:Button ID="btnHuyDon" runat="server" Text="Hủy đơn hàng" CssClass="btn btn-danger btn-lg"
                    Visible="false" CausesValidation="false" OnClick="btnHuyDon_Click"
                    OnClientClick="return confirm('Bạn chắc chắn muốn hủy đơn hàng này?');" />
            </div>

        </div>
    </div>

</asp:Content>
