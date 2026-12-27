<%@ Page Title="Thống kê" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true"
    CodeBehind="ThongKe.aspx.cs" Inherits="TraiCayTuoi.Admin.ThongKe" %>

<asp:Content ID="Head" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Thư viện vẽ biểu đồ Chart.js --%>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js"></script>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="admin-head">
        <h1>Thống kê doanh thu</h1>
    </div>

    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <%-- CHỌN KHOẢNG THỜI GIAN --%>
    <asp:Panel ID="pnlLoc" runat="server" CssClass="admin-filter panel" DefaultButton="btnXem">
        <span class="muted">Từ ngày</span>
        <asp:TextBox ID="txtTuNgay" runat="server" CssClass="form-control" TextMode="Date" />
        <span class="muted">đến</span>
        <asp:TextBox ID="txtDenNgay" runat="server" CssClass="form-control" TextMode="Date" />

        <asp:RadioButtonList ID="rblNhom" runat="server" RepeatDirection="Horizontal" CssClass="inline-radio">
            <asp:ListItem Value="ngay" Text="Theo ngày" />
            <asp:ListItem Value="thang" Text="Theo tháng" Selected="True" />
        </asp:RadioButtonList>

        <asp:Button ID="btnXem" runat="server" Text="Xem thống kê" CssClass="btn" OnClick="btnXem_Click" />
        <asp:Button ID="btnXuatCSV" runat="server" Text="Xuất Excel (CSV)" CssClass="btn btn-light" OnClick="btnXuatCSV_Click" />

        <div class="quick-range">
            Nhanh:
            <asp:LinkButton ID="lnk7Ngay" runat="server" CommandArgument="7" OnCommand="KhoangNhanh_Command">7 ngày</asp:LinkButton>
            <asp:LinkButton ID="lnk30Ngay" runat="server" CommandArgument="30" OnCommand="KhoangNhanh_Command">30 ngày</asp:LinkButton>
            <asp:LinkButton ID="lnkThangNay" runat="server" CommandArgument="thangnay" OnCommand="KhoangNhanh_Command">Tháng này</asp:LinkButton>
            <asp:LinkButton ID="lnk6Thang" runat="server" CommandArgument="6thang" OnCommand="KhoangNhanh_Command">6 tháng</asp:LinkButton>
            <asp:LinkButton ID="lnkNamNay" runat="server" CommandArgument="namnay" OnCommand="KhoangNhanh_Command">Năm nay</asp:LinkButton>
        </div>
    </asp:Panel>

    <%-- SỐ LIỆU TỔNG --%>
    <div class="stat-grid six">
        <div class="stat-card"><div class="label">Doanh thu (đơn đã giao)</div><div class="value money"><asp:Label ID="lblDoanhThu" runat="server" /></div></div>
        <div class="stat-card"><div class="label">Số đơn đã giao</div><div class="value"><asp:Label ID="lblSoDon" runat="server" /></div></div>
        <div class="stat-card"><div class="label">Giá trị trung bình / đơn</div><div class="value"><asp:Label ID="lblTrungBinh" runat="server" /></div></div>
        <div class="stat-card"><div class="label">Sản phẩm bán ra</div><div class="value"><asp:Label ID="lblSoSanPham" runat="server" /></div></div>
        <div class="stat-card"><div class="label">Đơn bị hủy</div><div class="value"><asp:Label ID="lblDonHuy" runat="server" /></div></div>
        <div class="stat-card"><div class="label">Khách hàng mới</div><div class="value"><asp:Label ID="lblKhachMoi" runat="server" /></div></div>
    </div>

    <%-- BIỂU ĐỒ --%>
    <div class="panel">
        <h3 class="box-title"><asp:Label ID="lblTieuDeBieuDo" runat="server" /></h3>
        <div class="chart-box"><canvas id="bieuDoDoanhThu"></canvas></div>
    </div>

    <div class="admin-two-col">

        <div>
            <%-- BẢNG THEO KỲ --%>
            <div class="panel">
                <h3 class="box-title">Chi tiết theo kỳ</h3>
                <asp:GridView ID="gvTheoKy" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                    EmptyDataText="Không có dữ liệu.">
                    <Columns>
                        <asp:BoundField DataField="Ky" HeaderText="Kỳ" />
                        <asp:BoundField DataField="SoDon" HeaderText="Số đơn" />
                        <asp:BoundField DataField="DoanhThu" HeaderText="Doanh thu" DataFormatString="{0:N0}đ" />
                    </Columns>
                </asp:GridView>
            </div>

            <%-- THEO TRẠNG THÁI --%>
            <div class="panel">
                <h3 class="box-title">Đơn hàng theo trạng thái</h3>
                <asp:GridView ID="gvTrangThai" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                    EmptyDataText="Không có đơn nào.">
                    <Columns>
                        <asp:BoundField DataField="TrangThai" HeaderText="Trạng thái" />
                        <asp:BoundField DataField="SoDon" HeaderText="Số đơn" />
                        <asp:BoundField DataField="TongTien" HeaderText="Tổng giá trị" DataFormatString="{0:N0}đ" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>

        <div>
            <%-- TOP SẢN PHẨM --%>
            <div class="panel">
                <h3 class="box-title">Top 10 sản phẩm bán chạy</h3>
                <asp:GridView ID="gvTopSanPham" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                    EmptyDataText="Chưa có sản phẩm nào được bán trong khoảng này.">
                    <Columns>
                        <asp:TemplateField HeaderText="#">
                            <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="TenSP" HeaderText="Sản phẩm" />
                        <asp:TemplateField HeaderText="Đã bán">
                            <ItemTemplate><%# Eval("SoLuong") %> <%# Eval("DonVi") %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="DoanhThu" HeaderText="Tiền hàng" DataFormatString="{0:N0}đ" />
                    </Columns>
                </asp:GridView>
            </div>

            <%-- THEO DANH MỤC --%>
            <div class="panel">
                <h3 class="box-title">Tiền hàng theo danh mục</h3>
                <asp:GridView ID="gvDanhMuc" runat="server" AutoGenerateColumns="false" CssClass="data-table" GridLines="None"
                    EmptyDataText="Không có dữ liệu.">
                    <Columns>
                        <asp:BoundField DataField="TenDM" HeaderText="Danh mục" />
                        <asp:BoundField DataField="SoLuong" HeaderText="Số lượng" />
                        <asp:BoundField DataField="DoanhThu" HeaderText="Tiền hàng" DataFormatString="{0:N0}đ" />
                        <asp:TemplateField HeaderText="Tỷ lệ">
                            <ItemTemplate><%# String.Format("{0:0.0}%", Eval("TyLe")) %></ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
                <p class="muted">Tiền hàng = số lượng × đơn giá, chưa tính phí giao và mã giảm giá.</p>
            </div>
        </div>

    </div>

    <%-- DỮ LIỆU BIỂU ĐỒ: code-behind ghi ra 2 mảng JavaScript (nhãn + doanh thu + số đơn) --%>
    <script>
        var nhan = <asp:Literal ID="litNhan" runat="server" Text="[]" />;
        var doanhThu = <asp:Literal ID="litDoanhThu" runat="server" Text="[]" />;
        var soDon = <asp:Literal ID="litSoDon" runat="server" Text="[]" />;

        if (window.Chart) {
            new Chart(document.getElementById('bieuDoDoanhThu'), {
                data: {
                    labels: nhan,
                    datasets: [
                        { type: 'bar',  label: 'Doanh thu (đ)', data: doanhThu, backgroundColor: '#2f7a5a', yAxisID: 'y' },
                        { type: 'line', label: 'Số đơn', data: soDon, borderColor: '#d85c45', backgroundColor: '#d85c45', yAxisID: 'y1', tension: 0.3 }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y:  { beginAtZero: true, position: 'left',
                              ticks: { callback: function (v) { return v.toLocaleString('vi-VN') + 'đ'; } } },
                        y1: { beginAtZero: true, position: 'right', grid: { drawOnChartArea: false },
                              ticks: { precision: 0 } }
                    },
                    plugins: {
                        tooltip: { callbacks: { label: function (c) {
                            return c.dataset.label + ': ' + c.parsed.y.toLocaleString('vi-VN');
                        } } }
                    }
                }
            });
        }
    </script>

</asp:Content>
