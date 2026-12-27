<%@ Page Title="Giỏ hàng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GioHang.aspx.cs" Inherits="TraiCayTuoi.GioHangPage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <div class="page-title">
            <h1>Giỏ hàng</h1>
        </div>

        <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

        <%-- GIỎ HÀNG TRỐNG --%>
        <asp:Panel ID="pnlTrong" runat="server" CssClass="empty-message" Visible="false">
            <p>Giỏ hàng của bạn đang trống.</p>
            <br />
            <asp:HyperLink ID="lnkMuaSam" runat="server" NavigateUrl="~/SanPham.aspx" CssClass="btn">Tiếp tục mua sắm</asp:HyperLink>
        </asp:Panel>

        <%-- CÓ SẢN PHẨM --%>
        <asp:Panel ID="pnlCoHang" runat="server" CssClass="cart-layout">

            <div class="cart-table-box">

                <%-- GridView: mỗi dòng 1 sản phẩm. DataKeyNames giữ MaSP của từng dòng --%>
                <asp:GridView ID="gvGioHang" runat="server"
                    AutoGenerateColumns="false"
                    DataKeyNames="MaSP"
                    CssClass="data-table cart-table"
                    GridLines="None"
                    OnRowCommand="gvGioHang_RowCommand">
                    <Columns>

                        <asp:TemplateField HeaderText="Sản phẩm">
                            <ItemTemplate>
                                <div class="cart-product">
                                    <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt='<%# Eval("TenSP") %>' />
                                    <div>
                                        <a href='<%# ResolveUrl("~/ChiTietSanPham.aspx?MaSP=" + Eval("MaSP")) %>'><%# Eval("TenSP") %></a>
                                        <div class="muted">Còn <%# Eval("TonKho") %> <%# Eval("DonVi") %></div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Đơn giá">
                            <ItemTemplate>
                                <%# String.Format("{0:N0}đ / {1}", Eval("DonGia"), Eval("DonVi")) %>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Số lượng">
                            <ItemTemplate>
                                <asp:TextBox ID="txtSoLuong" runat="server" CssClass="qty-input"
                                    Text='<%# Eval("SoLuong") %>' MaxLength="4" />
                                <asp:RangeValidator ID="rvSoLuong" runat="server"
                                    ControlToValidate="txtSoLuong" Type="Integer"
                                    MinimumValue="0" MaximumValue='<%# Eval("TonKho") %>'
                                    ErrorMessage='<%# "Tối đa " + Eval("TonKho") %>'
                                    Display="Dynamic" CssClass="error" ValidationGroup="GioHang" />
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Thành tiền">
                            <ItemTemplate>
                                <strong class="price-text"><%# String.Format("{0:N0}đ", Eval("ThanhTien")) %></strong>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField>
                            <ItemTemplate>
                                <%-- CommandName/CommandArgument được xử lý trong gvGioHang_RowCommand --%>
                                <asp:LinkButton ID="btnXoa" runat="server" CssClass="link-danger"
                                    CommandName="Xoa" CommandArgument='<%# Eval("MaSP") %>'
                                    CausesValidation="false"
                                    OnClientClick="return confirm('Xóa sản phẩm này khỏi giỏ hàng?');">Xóa</asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>
                </asp:GridView>

                <div class="cart-actions">
                    <asp:HyperLink ID="lnkTiepTuc" runat="server" NavigateUrl="~/SanPham.aspx">← Tiếp tục mua sắm</asp:HyperLink>

                    <div>
                        <asp:Button ID="btnXoaHet" runat="server" Text="Xóa hết" CssClass="btn btn-light"
                            CausesValidation="false" OnClick="btnXoaHet_Click"
                            OnClientClick="return confirm('Xóa toàn bộ giỏ hàng?');" />
                        <asp:Button ID="btnCapNhat" runat="server" Text="Cập nhật giỏ hàng" CssClass="btn"
                            ValidationGroup="GioHang" OnClick="btnCapNhat_Click" />
                    </div>
                </div>
                <p class="muted">Sửa số lượng rồi bấm "Cập nhật giỏ hàng". Nhập 0 để bỏ sản phẩm.</p>
            </div>

            <%-- TÓM TẮT TIỀN --%>
            <div class="cart-summary">
                <h3>Tóm tắt đơn hàng</h3>

                <div class="sum-row"><span>Tạm tính</span><asp:Label ID="lblTamTinh" runat="server" /></div>
                <div class="sum-row"><span>Phí giao hàng</span><asp:Label ID="lblPhiGiao" runat="server" /></div>

                <asp:Label ID="lblGoiYMienPhi" runat="server" CssClass="free-ship-hint" />

                <div class="sum-row total"><span>Tổng cộng</span><asp:Label ID="lblTongCong" runat="server" /></div>
                <p class="muted">Mã giảm giá được nhập ở bước thanh toán.</p>

                <asp:Button ID="btnThanhToan" runat="server" Text="Tiến hành thanh toán" CssClass="btn btn-lg"
                    ValidationGroup="GioHang" OnClick="btnThanhToan_Click" />
            </div>

        </asp:Panel>

    </div>

</asp:Content>
