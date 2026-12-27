<%@ Page Title="Thanh toán" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ThanhToan.aspx.cs" Inherits="TraiCayTuoi.ThanhToan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Thanh toán</h1>
        </div>

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <div class="cart-layout">

            <%-- ============ CỘT TRÁI: THÔNG TIN GIAO HÀNG ============ --%>
            <div class="cart-table-box">

                <h3 class="box-title">Thông tin người nhận</h3>

                <asp:ValidationSummary ID="vsThanhToan" runat="server" CssClass="validation-summary"
                    HeaderText="Vui lòng kiểm tra lại:" ValidationGroup="ThanhToan" />

                <div class="form-row">
                    <div class="form-group">
                        <label>Họ tên người nhận <span class="required">*</span></label>
                        <asp:TextBox ID="txtTenNguoiNhan" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvTen" runat="server" ControlToValidate="txtTenNguoiNhan"
                            ValidationGroup="ThanhToan" ErrorMessage="Vui lòng nhập họ tên người nhận."
                            Text="Không được để trống." Display="Dynamic" CssClass="error" />
                    </div>

                    <div class="form-group">
                        <label>Số điện thoại <span class="required">*</span></label>
                        <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="form-control" MaxLength="10" />
                        <asp:RequiredFieldValidator ID="rfvSdt" runat="server" ControlToValidate="txtSoDienThoai"
                            ValidationGroup="ThanhToan" ErrorMessage="Vui lòng nhập số điện thoại."
                            Text="Không được để trống." Display="Dynamic" CssClass="error" />
                        <asp:RegularExpressionValidator ID="revSdt" runat="server" ControlToValidate="txtSoDienThoai"
                            ValidationGroup="ThanhToan" ValidationExpression="^0\d{9}$"
                            ErrorMessage="Số điện thoại phải gồm 10 chữ số, bắt đầu bằng 0."
                            Text="Gồm 10 chữ số, bắt đầu bằng 0." Display="Dynamic" CssClass="error" />
                    </div>
                </div>

                <div class="form-group">
                    <label>Địa chỉ giao hàng <span class="required">*</span></label>
                    <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control" MaxLength="255"
                        placeholder="Số nhà, đường, phường/xã, quận/huyện, Hà Nội" />
                    <asp:RequiredFieldValidator ID="rfvDiaChi" runat="server" ControlToValidate="txtDiaChi"
                        ValidationGroup="ThanhToan" ErrorMessage="Vui lòng nhập địa chỉ giao hàng."
                        Text="Không được để trống." Display="Dynamic" CssClass="error" />
                </div>

                <div class="form-group">
                    <label>Ghi chú cho cửa hàng</label>
                    <asp:TextBox ID="txtGhiChu" runat="server" CssClass="form-control" TextMode="MultiLine" MaxLength="500"
                        placeholder="Ví dụ: giao giờ hành chính, gọi trước khi giao..." />
                </div>

                <h3 class="box-title">Hình thức thanh toán</h3>

                <%-- AutoPostBack: chọn "Chuyển khoản" thì hiện thông tin tài khoản ngay --%>
                <asp:RadioButtonList ID="rblThanhToan" runat="server" CssClass="payment-options"
                    AutoPostBack="true" OnSelectedIndexChanged="rblThanhToan_SelectedIndexChanged">
                    <asp:ListItem Value="COD" Selected="True">Thanh toán khi nhận hàng (COD)</asp:ListItem>
                    <asp:ListItem Value="Chuyển khoản">Chuyển khoản ngân hàng</asp:ListItem>
                </asp:RadioButtonList>

                <asp:Panel ID="pnlChuyenKhoan" runat="server" CssClass="bank-box" Visible="false">
                    <div class="bank-flex">
                        <asp:Image ID="imgQR" runat="server" CssClass="qr-image"
                            ImageUrl="~/Images/qr-chuyen-khoan.png" AlternateText="Mã QR chuyển khoản" />
                        <div>
                            <p>Sau khi đặt hàng, quý khách quét mã QR hoặc chuyển khoản theo thông tin dưới đây.
                               Cửa hàng xác nhận đã nhận tiền rồi mới giao hàng.</p>
                            <p>Ngân hàng: <strong><asp:Label ID="lblNganHang" runat="server" /></strong></p>
                            <p>Số tài khoản: <strong><asp:Label ID="lblSoTaiKhoan" runat="server" /></strong></p>
                            <p>Chủ tài khoản: <strong><asp:Label ID="lblChuTaiKhoan" runat="server" /></strong></p>
                            <p>Nội dung chuyển khoản: <strong>BONI + mã đơn hàng</strong> (hiện sau khi đặt hàng)</p>
                        </div>
                    </div>
                </asp:Panel>
            </div>

            <%-- ============ CỘT PHẢI: ĐƠN HÀNG ============ --%>
            <div class="cart-summary">
                <h3>Đơn hàng của bạn</h3>

                <asp:Repeater ID="rptSanPham" runat="server">
                    <ItemTemplate>
                        <div class="order-line">
                            <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt="" />
                            <div class="order-line-name">
                                <%# Eval("TenSP") %>
                                <div class="muted"><%# Eval("SoLuong") %> <%# Eval("DonVi") %> × <%# String.Format("{0:N0}đ", Eval("DonGia")) %></div>
                            </div>
                            <strong><%# String.Format("{0:N0}đ", Eval("ThanhTien")) %></strong>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <%-- MÃ GIẢM GIÁ --%>
                <asp:Panel ID="pnlMaGiam" runat="server" CssClass="coupon-box" DefaultButton="btnApDung">
                    <asp:TextBox ID="txtMaGiam" runat="server" CssClass="form-control" MaxLength="30" placeholder="Mã giảm giá" />
                    <asp:Button ID="btnApDung" runat="server" Text="Áp dụng" CssClass="btn"
                        CausesValidation="false" OnClick="btnApDung_Click" />
                </asp:Panel>
                <asp:Label ID="lblMaGiam" runat="server" Visible="false" />
                <asp:LinkButton ID="btnBoMa" runat="server" CssClass="link-danger" Visible="false"
                    CausesValidation="false" OnClick="btnBoMa_Click">Bỏ mã</asp:LinkButton>

                <div class="sum-row"><span>Tạm tính</span><asp:Label ID="lblTamTinh" runat="server" /></div>
                <div class="sum-row"><span>Phí giao hàng</span><asp:Label ID="lblPhiGiao" runat="server" /></div>
                <div class="sum-row"><span>Giảm giá</span><asp:Label ID="lblGiamGia" runat="server" /></div>
                <div class="sum-row total"><span>Tổng thanh toán</span><asp:Label ID="lblTongTien" runat="server" /></div>

                <asp:Button ID="btnDatHang" runat="server" Text="Đặt hàng" CssClass="btn btn-lg"
                    ValidationGroup="ThanhToan" OnClick="btnDatHang_Click" />

                <asp:HyperLink ID="lnkQuayLai" runat="server" NavigateUrl="~/GioHang.aspx" CssClass="back-link">← Quay lại giỏ hàng</asp:HyperLink>
            </div>

        </div>
    </div>

</asp:Content>
