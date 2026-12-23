<%@ Page Title="Sản phẩm" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="SanPhamForm.aspx.cs" Inherits="TraiCayTuoi.Admin.SanPhamForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="admin-head">
        <h1><asp:Label ID="lblTieuDe" runat="server" Text="Thêm sản phẩm" /></h1>
        <asp:HyperLink ID="lnkQuayLai" runat="server" NavigateUrl="~/Admin/QuanLySanPham.aspx">← Danh sách sản phẩm</asp:HyperLink>
    </div>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <asp:ValidationSummary ID="vsSanPham" runat="server" CssClass="validation-summary"
        HeaderText="Vui lòng kiểm tra lại:" ValidationGroup="SanPham" />

    <div class="admin-form-grid">

        <%-- ============ CỘT TRÁI: THÔNG TIN ============ --%>
        <div class="panel">

            <div class="form-group">
                <label>Tên sản phẩm <span class="required">*</span></label>
                <asp:TextBox ID="txtTenSP" runat="server" CssClass="form-control" MaxLength="100" />
                <asp:RequiredFieldValidator ID="rfvTenSP" runat="server" ControlToValidate="txtTenSP"
                    ValidationGroup="SanPham" ErrorMessage="Tên sản phẩm không được để trống."
                    Text="Không được để trống." Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Danh mục <span class="required">*</span></label>
                    <asp:DropDownList ID="ddlDanhMuc" runat="server" CssClass="form-control" />
                </div>
                <div class="form-group">
                    <label>Xuất xứ</label>
                    <asp:TextBox ID="txtXuatXu" runat="server" CssClass="form-control" MaxLength="50" placeholder="Việt Nam, Mỹ, Úc..." />
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Giá bán (đồng) <span class="required">*</span></label>
                    <asp:TextBox ID="txtDonGia" runat="server" CssClass="form-control" MaxLength="10" placeholder="Ví dụ: 89000" />
                    <asp:RequiredFieldValidator ID="rfvDonGia" runat="server" ControlToValidate="txtDonGia"
                        ValidationGroup="SanPham" ErrorMessage="Giá bán không được để trống."
                        Text="Không được để trống." Display="Dynamic" CssClass="error" />
                    <asp:RangeValidator ID="rvDonGia" runat="server" ControlToValidate="txtDonGia"
                        ValidationGroup="SanPham" Type="Integer" MinimumValue="1000" MaximumValue="100000000"
                        ErrorMessage="Giá bán là số nguyên từ 1.000 đến 100.000.000 (không gõ dấu chấm)."
                        Text="Số từ 1.000 đến 100.000.000, không gõ dấu chấm." Display="Dynamic" CssClass="error" />
                </div>
                <div class="form-group">
                    <label>Đơn vị tính <span class="required">*</span></label>
                    <asp:DropDownList ID="ddlDonVi" runat="server" CssClass="form-control">
                        <asp:ListItem>kg</asp:ListItem>
                        <asp:ListItem>quả</asp:ListItem>
                        <asp:ListItem>hộp</asp:ListItem>
                        <asp:ListItem>khay</asp:ListItem>
                        <asp:ListItem>giỏ</asp:ListItem>
                        <asp:ListItem>tráp</asp:ListItem>
                        <asp:ListItem>set</asp:ListItem>
                        <asp:ListItem>chai</asp:ListItem>
                        <asp:ListItem>bó</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="form-group">
                <label>Số lượng tồn kho <span class="required">*</span></label>
                <asp:TextBox ID="txtSoLuong" runat="server" CssClass="form-control" MaxLength="6" Text="0" />
                <asp:RequiredFieldValidator ID="rfvSoLuong" runat="server" ControlToValidate="txtSoLuong"
                    ValidationGroup="SanPham" ErrorMessage="Số lượng không được để trống."
                    Text="Không được để trống." Display="Dynamic" CssClass="error" />
                <asp:RangeValidator ID="rvSoLuong" runat="server" ControlToValidate="txtSoLuong"
                    ValidationGroup="SanPham" Type="Integer" MinimumValue="0" MaximumValue="100000"
                    ErrorMessage="Số lượng là số nguyên từ 0 đến 100.000."
                    Text="Số nguyên từ 0 đến 100.000." Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Mô tả ngắn</label>
                <asp:TextBox ID="txtMoTa" runat="server" CssClass="form-control" TextMode="MultiLine" MaxLength="500" />
            </div>

            <div class="form-group">
                <label>Công dụng</label>
                <asp:TextBox ID="txtCongDung" runat="server" CssClass="form-control" TextMode="MultiLine" MaxLength="1000"
                    placeholder="Mỗi ý một dòng" />
            </div>

            <div class="form-check">
                <asp:CheckBox ID="chkTrangThai" runat="server" Text=" Đang bán (bỏ chọn để ẩn khỏi trang bán hàng)" Checked="true" />
            </div>
        </div>

        <%-- ============ CỘT PHẢI: ẢNH ============ --%>
        <div class="panel">
            <label class="block-label">Ảnh sản phẩm</label>

            <asp:Image ID="imgHienTai" runat="server" CssClass="preview-image" Visible="false" />
            <asp:Label ID="lblChuaCoAnh" runat="server" CssClass="muted" Text="Chưa có ảnh." />

            <%-- FileUpload: chọn ảnh từ máy. Kiểm tra định dạng + dung lượng ở phía server --%>
            <asp:FileUpload ID="fuHinhAnh" runat="server" CssClass="form-control file-input" accept=".jpg,.jpeg,.png,.webp" />
            <p class="muted">Chấp nhận JPG, PNG, WEBP, tối đa 2MB. Khi sửa, không chọn ảnh mới thì giữ ảnh cũ.</p>

            <asp:Button ID="btnLuu" runat="server" Text="Lưu sản phẩm" CssClass="btn btn-lg"
                ValidationGroup="SanPham" OnClick="btnLuu_Click" />
        </div>

    </div>

</asp:Content>
