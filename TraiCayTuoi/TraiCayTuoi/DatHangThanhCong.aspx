<%@ Page Title="Đặt hàng thành công" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DatHangThanhCong.aspx.cs" Inherits="TraiCayTuoi.DatHangThanhCong" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="form-box success-box">
        <div class="success-icon">✓</div>
        <h1>Đặt hàng thành công!</h1>
        <p class="sub">Cảm ơn bạn đã mua hàng tại BONI FRUITS.</p>

        <div class="sum-row"><span>Mã đơn hàng</span><strong>#<asp:Label ID="lblMaDH" runat="server" /></strong></div>
        <div class="sum-row"><span>Tổng thanh toán</span><strong class="price-text"><asp:Label ID="lblTongTien" runat="server" /></strong></div>
        <div class="sum-row"><span>Hình thức thanh toán</span><asp:Label ID="lblPhuongThuc" runat="server" /></div>
        <div class="sum-row"><span>Trạng thái</span><asp:Label ID="lblTrangThai" runat="server" /></div>

        <%-- Chỉ hiện khi khách chọn chuyển khoản --%>
        <asp:Panel ID="pnlChuyenKhoan" runat="server" CssClass="bank-box" Visible="false">
            <p><strong>Vui lòng chuyển khoản để cửa hàng xử lý đơn:</strong></p>
            <div class="bank-flex">
                <asp:Image ID="imgQR" runat="server" CssClass="qr-image"
                    ImageUrl="~/Images/qr-chuyen-khoan.png" AlternateText="Mã QR chuyển khoản" />
                <div>
                    <p>Ngân hàng: <strong><asp:Label ID="lblNganHang" runat="server" /></strong></p>
                    <p>Số tài khoản: <strong><asp:Label ID="lblSoTaiKhoan" runat="server" /></strong></p>
                    <p>Chủ tài khoản: <strong><asp:Label ID="lblChuTaiKhoan" runat="server" /></strong></p>
                    <p>Số tiền: <strong><asp:Label ID="lblSoTienCK" runat="server" /></strong></p>
                    <p>Nội dung: <strong><asp:Label ID="lblNoiDungCK" runat="server" /></strong></p>
                </div>
            </div>
            <p class="muted">Quét mã xong, quý khách nhập đúng số tiền và nội dung ở trên để cửa hàng đối chiếu.</p>
        </asp:Panel>

        <div class="btn-row">
            <asp:HyperLink ID="lnkXemDon" runat="server" CssClass="btn">Xem đơn hàng</asp:HyperLink>
            <asp:HyperLink ID="lnkMuaTiep" runat="server" NavigateUrl="~/SanPham.aspx" CssClass="btn btn-light">Tiếp tục mua sắm</asp:HyperLink>
        </div>
    </div>

</asp:Content>
