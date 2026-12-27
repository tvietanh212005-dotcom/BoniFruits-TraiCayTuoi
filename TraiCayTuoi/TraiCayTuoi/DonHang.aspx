<%@ Page Title="Đơn hàng của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DonHang.aspx.cs" Inherits="TraiCayTuoi.DonHangPage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container order-page">

        <div class="page-title">
            <h1>Đơn hàng của tôi</h1>
        </div>

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <%-- TAB TRẠNG THÁI (giống Shopee): link ?tab=..., số đỏ là số đơn cần chú ý --%>
        <div class="order-tabs">
            <asp:Repeater ID="rptTab" runat="server">
                <ItemTemplate>
                    <a href='<%# ResolveUrl("~/DonHang.aspx?tab=" + Eval("Ma")) %>'
                       class='<%# Eval("Ma").ToString() == TabHienTai ? "active" : "" %>'>
                        <%# Eval("Ten") %>
                        <%# Convert.ToInt32(Eval("SoDo")) > 0 ? "<span class='cart-count'>" + Eval("SoDo") + "</span>" : "" %>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <asp:Panel ID="pnlTrong" runat="server" CssClass="order-empty" Visible="false">
            <div class="order-empty-icon">📦</div>
            <p><asp:Literal ID="litTrong" runat="server" /></p>
            <asp:HyperLink ID="lnkMuaSam" runat="server" NavigateUrl="~/SanPham.aspx" CssClass="btn">Mua sắm ngay</asp:HyperLink>
        </asp:Panel>

        <%-- DANH SÁCH ĐƠN: mỗi đơn 1 thẻ, bên trong là Repeater lồng danh sách sản phẩm --%>
        <asp:Repeater ID="rptDonHang" runat="server"
            OnItemDataBound="rptDonHang_ItemDataBound"
            OnItemCommand="rptDonHang_ItemCommand">
            <ItemTemplate>
                <div class="order-card">

                    <div class="order-card-head">
                        <div>
                            <strong>Đơn #<%# Eval("MaDH") %></strong>
                            <span class="muted">· <%# Eval("NgayDat", "{0:dd/MM/yyyy HH:mm}") %></span>
                        </div>
                        <div class="order-status">
                            <span class="muted"><%# MoTaTrangThai(Eval("TrangThai").ToString()) %></span>
                            <span class='<%# "badge " + CssTrangThai(Eval("TrangThai").ToString()) %>'><%# Eval("TrangThai") %></span>
                        </div>
                    </div>

                    <%-- Repeater lồng: nạp trong rptDonHang_ItemDataBound --%>
                    <asp:Repeater ID="rptSanPham" runat="server">
                        <ItemTemplate>
                            <div class="order-line">
                                <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt="" />
                                <div class="order-line-name">
                                    <%# Server.HtmlEncode(Eval("TenSP").ToString()) %>
                                    <div class="muted">x<%# Eval("SoLuong") %> <%# Eval("DonVi") %></div>
                                </div>
                                <span><%# Eval("DonGia", "{0:N0}đ") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Literal ID="litConLai" runat="server" />

                    <div class="order-card-foot">
                        <div>
                            <%-- Chuyển khoản chưa trả tiền: nhắc khách --%>
                            <asp:Label ID="lblNhacTien" runat="server" CssClass="unpaid"
                                Text="Chưa thanh toán - vui lòng chuyển khoản theo hướng dẫn trong chi tiết đơn"
                                Visible='<%# CanNhacTien(Eval("PhuongThucTT"), Eval("DaThanhToan"), Eval("TrangThai")) %>' />
                        </div>
                        <div class="order-total">
                            Thành tiền: <strong><%# Eval("TongTien", "{0:N0}đ") %></strong>
                        </div>
                    </div>

                    <div class="order-actions">
                        <asp:HyperLink ID="lnkDanhGia" runat="server" CssClass="btn"
                            NavigateUrl='<%# "~/XemDonHang.aspx?MaDH=" + Eval("MaDH") + "#san-pham" %>'
                            Visible='<%# Convert.ToBoolean(Eval("ChuaDanhGia")) %>'>Đánh giá</asp:HyperLink>
                        <asp:LinkButton ID="btnMuaLai" runat="server" CssClass="btn"
                            CommandName="MuaLai" CommandArgument='<%# Eval("MaDH") %>'
                            Visible='<%# Eval("TrangThai").ToString() == "Đã giao" || Eval("TrangThai").ToString() == "Đã hủy" %>'>Mua lại</asp:LinkButton>
                        <asp:HyperLink ID="lnkChiTiet" runat="server" CssClass="btn btn-light"
                            NavigateUrl='<%# "~/XemDonHang.aspx?MaDH=" + Eval("MaDH") %>'>Xem chi tiết</asp:HyperLink>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>

        <%-- PHÂN TRANG ĐƠN GIẢN: ?tab=...&trang=2 --%>
        <div class="order-pager">
            <asp:HyperLink ID="lnkTrangTruoc" runat="server" CssClass="btn btn-light">← Trang trước</asp:HyperLink>
            <asp:Label ID="lblTrang" runat="server" CssClass="muted" />
            <asp:HyperLink ID="lnkTrangSau" runat="server" CssClass="btn btn-light">Trang sau →</asp:HyperLink>
        </div>

    </div>

</asp:Content>
