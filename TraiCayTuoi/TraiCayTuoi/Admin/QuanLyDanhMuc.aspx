<%@ Page Title="Quản lý danh mục" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyDanhMuc.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyDanhMuc" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Quản lý danh mục</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- THÊM DANH MỤC --%>
    <asp:Panel ID="pnlThem" runat="server" CssClass="panel admin-filter" DefaultButton="btnThem">
        <asp:TextBox ID="txtTenDM" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tên danh mục mới" />
        <asp:TextBox ID="txtThuTu" runat="server" CssClass="form-control small-input" MaxLength="3" placeholder="Thứ tự" />
        <asp:Button ID="btnThem" runat="server" Text="+ Thêm" CssClass="btn" ValidationGroup="Them" OnClick="btnThem_Click" />

        <asp:RequiredFieldValidator ID="rfvTenDM" runat="server" ControlToValidate="txtTenDM"
            ValidationGroup="Them" ErrorMessage="Nhập tên danh mục." Display="Dynamic" CssClass="error" />
        <asp:RangeValidator ID="rvThuTu" runat="server" ControlToValidate="txtThuTu"
            ValidationGroup="Them" Type="Integer" MinimumValue="0" MaximumValue="999"
            ErrorMessage="Thứ tự là số từ 0 đến 999." Display="Dynamic" CssClass="error" />
    </asp:Panel>

    <%-- DANH SÁCH: sửa / xóa ngay trên dòng của GridView --%>
    <div class="panel">
        <asp:GridView ID="gvDanhMuc" runat="server"
            AutoGenerateColumns="false"
            DataKeyNames="MaDM"
            CssClass="data-table"
            GridLines="None"
            OnRowEditing="gvDanhMuc_RowEditing"
            OnRowCancelingEdit="gvDanhMuc_RowCancelingEdit"
            OnRowUpdating="gvDanhMuc_RowUpdating"
            OnRowDeleting="gvDanhMuc_RowDeleting">
            <Columns>

                <asp:BoundField DataField="MaDM" HeaderText="Mã" ReadOnly="true" />

                <%-- ItemTemplate: khi xem.  EditItemTemplate: khi bấm "Sửa" --%>
                <asp:TemplateField HeaderText="Tên danh mục">
                    <ItemTemplate><%# Eval("TenDM") %></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtSuaTen" runat="server" CssClass="form-control" Text='<%# Bind("TenDM") %>' MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvSuaTen" runat="server" ControlToValidate="txtSuaTen"
                            ValidationGroup="Sua" ErrorMessage="Không được để trống." Display="Dynamic" CssClass="error" />
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thứ tự hiển thị">
                    <ItemTemplate><%# Eval("ThuTu") %></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtSuaThuTu" runat="server" CssClass="form-control small-input" Text='<%# Bind("ThuTu") %>' MaxLength="3" />
                        <asp:RangeValidator ID="rvSuaThuTu" runat="server" ControlToValidate="txtSuaThuTu"
                            ValidationGroup="Sua" Type="Integer" MinimumValue="0" MaximumValue="999"
                            ErrorMessage="Số 0-999." Display="Dynamic" CssClass="error" />
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="SoSanPham" HeaderText="Số sản phẩm" ReadOnly="true" />

                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="row-actions">
                            <%-- CommandName "Edit"/"Delete" là tên có sẵn: GridView tự gọi RowEditing/RowDeleting --%>
                            <asp:LinkButton ID="btnSua" runat="server" CommandName="Edit" CausesValidation="false">Sửa</asp:LinkButton>
                            <asp:LinkButton ID="btnXoa" runat="server" CommandName="Delete" CausesValidation="false" CssClass="link-danger"
                                OnClientClick="return confirm('Xóa danh mục này?');">Xóa</asp:LinkButton>
                        </div>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <div class="row-actions">
                            <asp:LinkButton ID="btnLuu" runat="server" CommandName="Update" ValidationGroup="Sua">Lưu</asp:LinkButton>
                            <asp:LinkButton ID="btnHuy" runat="server" CommandName="Cancel" CausesValidation="false">Hủy</asp:LinkButton>
                        </div>
                    </EditItemTemplate>
                </asp:TemplateField>

            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
