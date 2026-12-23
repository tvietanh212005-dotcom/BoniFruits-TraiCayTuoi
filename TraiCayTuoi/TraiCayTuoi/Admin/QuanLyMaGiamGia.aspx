<%@ Page Title="Mã giảm giá" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="QuanLyMaGiamGia.aspx.cs" Inherits="TraiCayTuoi.Admin.QuanLyMaGiamGia" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h1>Mã giảm giá</h1>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- FORM THÊM / SỬA --%>
    <div class="panel">
        <h3 class="box-title"><asp:Label ID="lblTieuDeForm" runat="server" Text="Thêm mã mới" /></h3>

        <asp:ValidationSummary ID="vsMa" runat="server" CssClass="validation-summary"
            HeaderText="Vui lòng kiểm tra lại:" ValidationGroup="Ma" />

        <div class="coupon-form">
            <div class="form-group">
                <label>Mã <span class="required">*</span></label>
                <asp:TextBox ID="txtMaCode" runat="server" CssClass="form-control" MaxLength="30" placeholder="VD: TET2027" />
                <asp:RequiredFieldValidator ID="rfvMa" runat="server" ControlToValidate="txtMaCode" ValidationGroup="Ma"
                    ErrorMessage="Nhập mã giảm giá." Text="*" Display="Dynamic" CssClass="error" />
                <asp:RegularExpressionValidator ID="revMa" runat="server" ControlToValidate="txtMaCode" ValidationGroup="Ma"
                    ValidationExpression="^[A-Za-z0-9]{3,30}$" ErrorMessage="Mã gồm 3-30 chữ cái/số, không dấu, không khoảng trắng."
                    Text="3-30 chữ/số" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Kiểu giảm</label>
                <asp:DropDownList ID="ddlKieuGiam" runat="server" CssClass="form-control">
                    <asp:ListItem Value="1" Text="Giảm theo %" />
                    <asp:ListItem Value="2" Text="Giảm số tiền" />
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <label>Giá trị <span class="required">*</span></label>
                <asp:TextBox ID="txtGiaTri" runat="server" CssClass="form-control" MaxLength="9" placeholder="10 (%) hoặc 20000 (đ)" />
                <asp:RequiredFieldValidator ID="rfvGiaTri" runat="server" ControlToValidate="txtGiaTri" ValidationGroup="Ma"
                    ErrorMessage="Nhập giá trị giảm." Text="*" Display="Dynamic" CssClass="error" />
                <asp:RangeValidator ID="rvGiaTri" runat="server" ControlToValidate="txtGiaTri" ValidationGroup="Ma"
                    Type="Integer" MinimumValue="1" MaximumValue="10000000"
                    ErrorMessage="Giá trị là số nguyên dương." Text="Số nguyên dương" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Giảm tối đa (đ, chỉ cho %)</label>
                <asp:TextBox ID="txtGiamToiDa" runat="server" CssClass="form-control" MaxLength="9" placeholder="Để trống = không giới hạn" />
                <asp:RangeValidator ID="rvGiamToiDa" runat="server" ControlToValidate="txtGiamToiDa" ValidationGroup="Ma"
                    Type="Integer" MinimumValue="1000" MaximumValue="10000000"
                    ErrorMessage="Giảm tối đa là số từ 1.000." Text="Số từ 1.000" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Đơn tối thiểu (đ)</label>
                <asp:TextBox ID="txtDonToiThieu" runat="server" CssClass="form-control" MaxLength="9" Text="0" />
                <asp:RangeValidator ID="rvDonToiThieu" runat="server" ControlToValidate="txtDonToiThieu" ValidationGroup="Ma"
                    Type="Integer" MinimumValue="0" MaximumValue="100000000"
                    ErrorMessage="Đơn tối thiểu là số không âm." Text="Số không âm" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Số lượt tối đa</label>
                <asp:TextBox ID="txtSoLuot" runat="server" CssClass="form-control" MaxLength="6" placeholder="Để trống = không giới hạn" />
                <asp:RangeValidator ID="rvSoLuot" runat="server" ControlToValidate="txtSoLuot" ValidationGroup="Ma"
                    Type="Integer" MinimumValue="1" MaximumValue="100000"
                    ErrorMessage="Số lượt là số nguyên dương." Text="Số nguyên dương" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Từ ngày <span class="required">*</span></label>
                <asp:TextBox ID="txtTuNgay" runat="server" CssClass="form-control" TextMode="Date" />
                <asp:RequiredFieldValidator ID="rfvTuNgay" runat="server" ControlToValidate="txtTuNgay" ValidationGroup="Ma"
                    ErrorMessage="Chọn ngày bắt đầu." Text="*" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group">
                <label>Đến ngày <span class="required">*</span></label>
                <asp:TextBox ID="txtDenNgay" runat="server" CssClass="form-control" TextMode="Date" />
                <asp:RequiredFieldValidator ID="rfvDenNgay" runat="server" ControlToValidate="txtDenNgay" ValidationGroup="Ma"
                    ErrorMessage="Chọn ngày kết thúc." Text="*" Display="Dynamic" CssClass="error" />
            </div>

            <div class="form-group wide">
                <label>Mô tả</label>
                <asp:TextBox ID="txtMoTa" runat="server" CssClass="form-control" MaxLength="200" placeholder="VD: Giảm 10% dịp Tết" />
            </div>
        </div>

        <div class="form-check">
            <asp:CheckBox ID="chkTrangThai" runat="server" Text=" Đang hoạt động" Checked="true" />
        </div>

        <asp:Button ID="btnLuu" runat="server" Text="Lưu mã" CssClass="btn" ValidationGroup="Ma" OnClick="btnLuu_Click" />
        <asp:Button ID="btnHuySua" runat="server" Text="Hủy sửa" CssClass="btn btn-light" CausesValidation="false"
            Visible="false" OnClick="btnHuySua_Click" />
    </div>

    <%-- DANH SÁCH --%>
    <div class="panel">
        <asp:GridView ID="gvMa" runat="server"
            AutoGenerateColumns="false"
            DataKeyNames="MaCode"
            CssClass="data-table"
            GridLines="None"
            OnRowCommand="gvMa_RowCommand"
            EmptyDataText="Chưa có mã giảm giá.">
            <Columns>
                <asp:TemplateField HeaderText="Mã">
                    <ItemTemplate>
                        <strong><%# Eval("MaCode") %></strong>
                        <div class="muted"><%# Server.HtmlEncode(Convert.ToString(Eval("MoTa"))) %></div>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Mức giảm">
                    <ItemTemplate><%# MoTaMucGiam(Eval("KieuGiam"), Eval("GiaTri"), Eval("GiamToiDa")) %></ItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="DonToiThieu" HeaderText="Đơn tối thiểu" DataFormatString="{0:N0}đ" />

                <asp:TemplateField HeaderText="Thời hạn">
                    <ItemTemplate>
                        <%# Eval("NgayBatDau", "{0:dd/MM/yyyy}") %> - <%# Eval("NgayKetThuc", "{0:dd/MM/yyyy}") %>
                        <%# Convert.ToDateTime(Eval("NgayKetThuc")) < DateTime.Today ? "<div class=\"stock-low\">Hết hạn</div>" : "" %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Đã dùng">
                    <ItemTemplate>
                        <%# Eval("SoLuotDaDung") %> / <%# Eval("SoLuotToiDa") == DBNull.Value ? "∞" : Eval("SoLuotToiDa").ToString() %>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='<%# Convert.ToBoolean(Eval("TrangThai")) ? "badge badge-done" : "badge badge-cancel" %>'>
                            <%# Convert.ToBoolean(Eval("TrangThai")) ? "Bật" : "Tắt" %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="row-actions">
                            <asp:LinkButton ID="btnSua" runat="server" CommandName="Sua" CommandArgument='<%# Eval("MaCode") %>'
                                CausesValidation="false">Sửa</asp:LinkButton>
                            <asp:LinkButton ID="btnBatTat" runat="server" CommandName="BatTat" CommandArgument='<%# Eval("MaCode") %>'
                                CausesValidation="false" Text='<%# Convert.ToBoolean(Eval("TrangThai")) ? "Tắt" : "Bật" %>' />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

</asp:Content>
