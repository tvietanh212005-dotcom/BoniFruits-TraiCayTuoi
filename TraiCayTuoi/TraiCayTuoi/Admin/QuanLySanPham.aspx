<%@ Page Title="Quản lý sản phẩm" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLySanPham.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLySanPham" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="admin-head">
        <h1>Quản lý sản phẩm</h1>
        <asp:HyperLink ID="lnkThem" runat="server" NavigateUrl="~/Admin/SanPhamForm.aspx" CssClass="btn">+ Thêm sản phẩm</asp:HyperLink>
    </div>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- Cảnh báo sản phẩm đang bán mà đã hết hàng (cùng điều kiện với số cam trên menu) --%>
    <asp:HyperLink ID="lnkHetHang" runat="server" CssClass="alert alert-warning alert-link"
        NavigateUrl="~/Admin/QuanLySanPham.aspx?loc=het" Visible="false" />

    <%-- BỘ LỌC --%>
    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnLoc">
        <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control" placeholder="Tìm theo tên sản phẩm..." />

        <asp:DropDownList ID="ddlDanhMuc" runat="server" CssClass="form-control" />

        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="form-control">
            <asp:ListItem Value="" Text="Tất cả trạng thái" />
            <asp:ListItem Value="1" Text="Đang bán" />
            <asp:ListItem Value="0" Text="Đã ẩn" />
            <asp:ListItem Value="saphet" Text="Sắp hết hàng (≤ 10)" />
            <asp:ListItem Value="het" Text="Đang bán nhưng hết hàng" />
        </asp:DropDownList>

        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="btn" OnClick="btnLoc_Click" />
    </asp:Panel>

    <div class="panel">
        <p class="muted"><asp:Label ID="lblSoLuong" runat="server" /></p>

        <asp:GridView ID="gvSanPham" runat="server"
            AutoGenerateColumns="false"
            DataKeyNames="MaSP"
            CssClass="data-table"
            GridLines="None"
            AllowPaging="true" PageSize="10"
            OnPageIndexChanging="gvSanPham_PageIndexChanging"
            OnRowCommand="gvSanPham_RowCommand"
            EmptyDataText="Không có sản phẩm nào.">
            <Columns>

                <asp:TemplateField HeaderText="Ảnh">
                    <ItemTemplate>
                        <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' class="thumb" alt="" />
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Sản phẩm">
                    <ItemTemplate>
                        <strong><%# Eval("TenSP") %></strong>
                        <div class="muted">Mã: <%# Eval("MaSP") %> · <%# Eval("XuatXu") %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="TenDM" HeaderText="Danh mục" />

                <asp:TemplateField HeaderText="Giá bán">
                    <ItemTemplate>
                        <%# String.Format("{0:N0}đ / {1}", Eval("DonGia"), Eval("DonVi")) %>
                    </ItemTemplate>
                </asp:TemplateField>

                <%-- Tồn kho <= 10: tô đỏ để admin biết cần nhập thêm --%>
                <asp:TemplateField HeaderText="Tồn kho">
                    <ItemTemplate>
                        <span class='<%# Convert.ToInt32(Eval("SoLuong")) <= 10 ? "stock-low" : "" %>'><%# Eval("SoLuong") %></span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="DaBan" HeaderText="Đã bán" />

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("TrangThai")) ? "badge badge-done" : "badge badge-cancel" %>'>
                            <%# Convert.ToBoolean(Eval("TrangThai")) ? "Đang bán" : "Đã ẩn" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="row-actions">
                            <a href='<%# ResolveUrl("~/Admin/SanPhamForm.aspx?MaSP=" + Eval("MaSP")) %>'>Sửa</a>

                            <asp:LinkButton ID="btnAnHien" runat="server"
                                CommandName="AnHien" CommandArgument='<%# Eval("MaSP") %>'
                                Text='<%# Convert.ToBoolean(Eval("TrangThai")) ? "Ẩn" : "Hiện" %>' />

                            <asp:LinkButton ID="btnXoa" runat="server" CssClass="link-danger"
                                CommandName="Xoa" CommandArgument='<%# Eval("MaSP") %>'
                                OnClientClick="return confirm('Xóa hẳn sản phẩm này? Chỉ xóa được khi chưa có trong đơn hàng nào.');">Xóa</asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>

            </Columns>
            <PagerStyle CssClass="pager" />
        </asp:GridView>
    </div>

</asp:Content>
