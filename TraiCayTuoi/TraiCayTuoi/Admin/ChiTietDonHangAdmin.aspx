<%@ Page Title="Xử lý đơn hàng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="ChiTietDonHangAdmin.aspx.cs" Inherits="TraiCayTuoi.Admin.ChiTietDonHangAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="admin-head">
        <h1>Đơn hàng #<asp:Label ID="lblMaDH" runat="server" /> <asp:Label ID="lblTrangThai" runat="server" /></h1>
        <asp:HyperLink ID="lnkQuayLai" runat="server" NavigateUrl="~/Admin/QuanLyDonHang.aspx">← Danh sách đơn hàng</asp:HyperLink>
    </div>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- NÚT XỬ LÝ: chỉ hiện những bước được phép theo trạng thái hiện tại --%>
    <div class="panel action-bar">
        <asp:Button ID="btnXacNhan" runat="server" Text="✓ Xác nhận & giao hàng" CssClass="btn"
            CommandArgument="Đang giao" OnCommand="DoiTrangThai_Command"
            OnClientClick="return confirm('Xác nhận đơn và chuyển sang Đang giao?');" />
        <asp:Button ID="btnDaGiao" runat="server" Text="✓ Đã giao thành công" CssClass="btn"
            CommandArgument="Đã giao" OnCommand="DoiTrangThai_Command"
            OnClientClick="return confirm('Xác nhận khách đã nhận hàng?');" />
        <asp:Button ID="btnHuy" runat="server" Text="Hủy đơn" CssClass="btn btn-danger"
            CommandArgument="Đã hủy" OnCommand="DoiTrangThai_Command"
            OnClientClick="return confirm('Hủy đơn này? Tồn kho sẽ được cộng lại.');" />
        <asp:Button ID="btnDaThanhToan" runat="server" Text="Xác nhận đã nhận tiền chuyển khoản" CssClass="btn btn-light"
            OnClick="btnDaThanhToan_Click" />
        <%-- Chỉ quản trị viên, chỉ đơn đã hủy (đơn đã giao là doanh thu, không được xóa) --%>
        <asp:Button ID="btnXoaDon" runat="server" Text="Xóa vĩnh viễn đơn này" CssClass="btn btn-danger"
            OnClick="btnXoaDon_Click"
            OnClientClick="return confirm('Xóa vĩnh viễn đơn đã hủy này? Không thể khôi phục và đơn sẽ không còn trong thống kê.');" />
        <asp:Label ID="lblKetThuc" runat="server" CssClass="muted" />
    </div>

    <div class="cart-layout">

        <div class="cart-table-box">
            <h3 class="box-title">Sản phẩm</h3>
            <asp:GridView ID="gvChiTiet" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None">
                <Columns>
                    <asp:TemplateField HeaderText="Sản phẩm">
                        <ItemTemplate>
                            <div class="cart-product">
                                <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt="" />
                                <span><%# Eval("TenSP") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="DonGia" HeaderText="Đơn giá" DataFormatString="{0:N0}đ" />
                    <asp:TemplateField HeaderText="Số lượng">
                        <ItemTemplate><%# Eval("SoLuong") %> <%# Eval("DonVi") %></ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="ThanhTien" HeaderText="Thành tiền" DataFormatString="{0:N0}đ" />
                </Columns>
            </asp:GridView>

            <h3 class="box-title">Giao hàng</h3>
            <div class="info-lines">
                <p>Người nhận: <strong><asp:Label ID="lblNguoiNhan" runat="server" /></strong></p>
                <p>Số điện thoại: <strong><asp:Label ID="lblSdt" runat="server" /></strong></p>
                <p>Địa chỉ: <strong><asp:Label ID="lblDiaChi" runat="server" /></strong></p>
                <p>Ghi chú của khách: <asp:Label ID="lblGhiChu" runat="server" /></p>
            </div>

            <h3 class="box-title">Tài khoản đặt hàng</h3>
            <div class="info-lines">
                <p><asp:Label ID="lblKhachHang" runat="server" /></p>
                <p><asp:HyperLink ID="lnkDonCuaKhach" runat="server">Xem các đơn khác của khách này →</asp:HyperLink></p>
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
            <div class="sum-row"><span>Ngày đặt</span><asp:Label ID="lblNgayDat" runat="server" /></div>
            <div class="sum-row"><span>Cập nhật lần cuối</span><asp:Label ID="lblNgayCapNhat" runat="server" /></div>
        </div>

    </div>

</asp:Content>
