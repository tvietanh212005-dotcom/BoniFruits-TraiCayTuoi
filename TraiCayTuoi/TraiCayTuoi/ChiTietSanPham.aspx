<%@ Page Title="Chi tiết sản phẩm" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ChiTietSanPham.aspx.cs" Inherits="TraiCayTuoi.ChiTietSanPham" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="container">

        <%-- ĐƯỜNG DẪN (BREADCRUMB) + TÌM KIẾM --%>
        <div class="breadcrumb">
            <asp:HyperLink ID="lnkTrangChu" runat="server" NavigateUrl="~/TrangChu.aspx">⌂ Trang chủ</asp:HyperLink>
            <span>›</span>
            <asp:HyperLink ID="lnkDanhMuc" runat="server" NavigateUrl="~/SanPham.aspx">Sản phẩm</asp:HyperLink>
            <span>›</span>
            <asp:Label ID="lblTenBreadcrumb" runat="server" />

            <%-- CausesValidation="false": nút tìm kiếm không bị chặn bởi Validator số lượng --%>
            <asp:Panel ID="pnlTimKiem" runat="server" CssClass="detail-search" DefaultButton="btnSearchDetail">
                <asp:TextBox ID="txtSearchDetail" runat="server" MaxLength="100" placeholder="Tìm kiếm sản phẩm..." />
                <asp:Button ID="btnSearchDetail" runat="server" Text="🔍" CssClass="btn"
                    CausesValidation="false" OnClick="btnSearchDetail_Click" />
            </asp:Panel>
        </div>

        <%-- THÔNG TIN SẢN PHẨM --%>
        <div class="product-detail">

            <div class="image-box">
                <asp:Image ID="imgSanPham" runat="server" CssClass="main-product-image" />
            </div>

            <div class="product-info">

                <h1><asp:Label ID="lblTenSP" runat="server" /></h1>

                <div class="meta">
                    Danh mục: <strong><asp:Label ID="lblDanhMuc" runat="server" /></strong><br />
                    Xuất xứ: <strong><asp:Label ID="lblXuatXu" runat="server" /></strong><br />
                    Tình trạng: <strong><asp:Label ID="lblTonKho" runat="server" /></strong>
                </div>

                <div class="price">
                    <asp:Label ID="lblDonGia" runat="server" /> /
                    <asp:Label ID="lblDonVi" runat="server" />
                </div>

                <hr />

                <h3>Số lượng:</h3>

                <div class="quantity">
                    <asp:Button ID="btnGiam" runat="server" Text="−" CausesValidation="false" OnClick="btnGiam_Click" />

                    <asp:TextBox ID="txtSoLuong" runat="server" Text="1" MaxLength="4"
                        AutoPostBack="true" OnTextChanged="txtSoLuong_TextChanged" />

                    <asp:Button ID="btnTang" runat="server" Text="+" CausesValidation="false" OnClick="btnTang_Click" />
                </div>

                <%-- KIỂM TRA SỐ LƯỢNG: bắt buộc nhập, là số nguyên từ 1 đến số tồn kho --%>
                <asp:RequiredFieldValidator ID="rfvSoLuong" runat="server"
                    ControlToValidate="txtSoLuong"
                    ErrorMessage="Vui lòng nhập số lượng."
                    Display="Dynamic" CssClass="error" />

                <asp:RangeValidator ID="rvSoLuong" runat="server"
                    ControlToValidate="txtSoLuong"
                    Type="Integer" MinimumValue="1" MaximumValue="1"
                    Display="Dynamic" CssClass="error" />

                <div class="summary">
                    <div>Đơn giá: <asp:Label ID="lblDonGia2" runat="server" /></div>
                    <div>Số lượng: <asp:Label ID="lblSoLuong2" runat="server" Text="1" /></div>
                    <hr />
                    <div class="total">Tổng tiền: <asp:Label ID="lblTongTien" runat="server" /></div>
                </div>

                <div class="rating-line">
                    <asp:Label ID="lblSaoTrungBinh" runat="server" />
                </div>

                <asp:Button ID="btnThemGioHang" runat="server"
                    Text="🛒  Thêm vào giỏ hàng" CssClass="btn btn-lg"
                    OnClick="btnThemGioHang_Click" />

                <asp:Panel ID="pnlDaThem" runat="server" CssClass="alert alert-success" Visible="false">
                    <asp:Label ID="lblThongBao" runat="server" EnableViewState="false" />
                    <asp:HyperLink ID="lnkXemGio" runat="server" NavigateUrl="~/GioHang.aspx">Xem giỏ hàng →</asp:HyperLink>
                </asp:Panel>

            </div>
        </div>

        <%-- DỊCH VỤ --%>
        <div class="service-box">
            <div class="service-item">
                <span class="service-icon">🚚</span>
                <div>
                    <strong>Giao hàng nhanh chóng</strong>
                    <p>Giao hỏa tốc nội thành Hà Nội</p>
                </div>
            </div>
            <div class="service-item">
                <span class="service-icon">🛡</span>
                <div>
                    <strong>Cam kết chất lượng</strong>
                    <p>Trái cây tươi ngon, có nguồn gốc rõ ràng</p>
                </div>
            </div>
        </div>

        <%-- MÔ TẢ --%>
        <div class="info-box">
            <h2>Mô tả sản phẩm</h2>
            <div class="text"><asp:Label ID="lblMoTa" runat="server" /></div>
        </div>

        <%-- CÔNG DỤNG --%>
        <div class="info-box">
            <h2>Công dụng</h2>
            <div class="text"><asp:Label ID="lblCongDung" runat="server" /></div>
        </div>

        <%-- LƯU Ý: nội dung khác nhau cho nước ép và trái cây --%>
        <div class="info-box">
            <h2>Quý khách lưu ý</h2>
            <asp:Literal ID="litLuuY" runat="server" />
        </div>

        <%-- ĐÁNH GIÁ SẢN PHẨM --%>
        <div class="info-box" id="danh-gia">
            <h2>Đánh giá sản phẩm</h2>

            <div class="review-summary">
                <asp:Label ID="lblTongQuanDanhGia" runat="server" />
            </div>

            <%-- FORM VIẾT ĐÁNH GIÁ: chỉ hiện khi khách đã mua và nhận hàng --%>
            <asp:Panel ID="pnlVietDanhGia" runat="server" CssClass="review-form" Visible="false">
                <h3>Viết đánh giá của bạn</h3>

                <asp:RadioButtonList ID="rblSoSao" runat="server" RepeatDirection="Horizontal" CssClass="star-select">
                    <asp:ListItem Value="5" Text="★★★★★" />
                    <asp:ListItem Value="4" Text="★★★★" />
                    <asp:ListItem Value="3" Text="★★★" />
                    <asp:ListItem Value="2" Text="★★" />
                    <asp:ListItem Value="1" Text="★" />
                </asp:RadioButtonList>
                <asp:RequiredFieldValidator ID="rfvSoSao" runat="server"
                    ControlToValidate="rblSoSao" ValidationGroup="DanhGia"
                    ErrorMessage="Vui lòng chọn số sao." Display="Dynamic" CssClass="error" />

                <asp:TextBox ID="txtNoiDungDanhGia" runat="server" TextMode="MultiLine" MaxLength="1000"
                    CssClass="form-control" placeholder="Chia sẻ cảm nhận của bạn về sản phẩm..." />

                <asp:Button ID="btnGuiDanhGia" runat="server" Text="Gửi đánh giá" CssClass="btn"
                    ValidationGroup="DanhGia" OnClick="btnGuiDanhGia_Click" />
            </asp:Panel>

            <%-- Thông báo khi không được viết đánh giá (chưa đăng nhập, chưa mua, đã đánh giá...) --%>
            <asp:Label ID="lblDanhGiaInfo" runat="server" CssClass="review-note" />

            <%-- DANH SÁCH ĐÁNH GIÁ --%>
            <asp:Repeater ID="rptDanhGia" runat="server">
                <ItemTemplate>
                    <div class="review-item">
                        <div class="review-head">
                            <strong><%# Eval("HoTen") %></strong>
                            <%# VeSao(Convert.ToDouble(Eval("SoSao"))) %>
                            <span class="review-date"><%# Eval("NgayDanhGia", "{0:dd/MM/yyyy}") %></span>
                        </div>
                        <%-- Server.HtmlEncode: hiện bình luận dạng chữ thường, chặn khách chèn mã HTML/JavaScript --%>
                        <div class="review-text"><%# Server.HtmlEncode(Convert.ToString(Eval("NoiDung"))) %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

    </div>

</asp:Content>
