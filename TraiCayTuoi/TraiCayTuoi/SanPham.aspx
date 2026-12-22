<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="SanPham.aspx.cs" Inherits="TraiCayTuoi.SanPham" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <title>Sản phẩm - Trái cây tươi</title>

    <style>

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background-color: #f7f5ed;
            color: #174b3a;
        }

        /* HEADER */

        .header {
            height: 115px;
            background-color: white;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 6%;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }

        .logo {
            width: 85px;
            height: 85px;
            object-fit: contain;
        }

        .menu {
            display: flex;
            align-items: center;
            gap: 45px;
        }

        .menu a {
            text-decoration: none;
            color: #174b3a;
            font-size: 20px;
            font-weight: bold;
            padding: 14px 22px;
            border-radius: 12px;
        }

        .menu a:hover {
            background-color: #174b3a;
            color: white;
        }

        .menu .active {
            border: 2px solid #174b3a;
        }

        /* TITLE */

        .page-title {
            text-align: center;
            margin-top: 45px;
        }

        .page-title h1 {
            font-size: 40px;
            margin-bottom: 12px;
            color: #174b3a;
        }

        .page-title p {
            color: #666;
            font-size: 18px;
        }

        /* SEARCH */

        .search-box {
            width: 80%;
            max-width: 900px;
            margin: 35px auto;
            display: flex;
            justify-content: center;
            gap: 10px;
        }

        .search-box input {
            width: 70%;
            height: 48px;
            border: 1px solid #ccc;
            border-radius: 8px;
            padding: 0 18px;
            font-size: 16px;
        }

        .search-box button {
            height: 48px;
            padding: 0 25px;
            border: none;
            border-radius: 8px;
            background-color: #174b3a;
            color: white;
            font-size: 16px;
            cursor: pointer;
        }

        .search-box button:hover {
            background-color: #0f392c;
        }

        /* PRODUCT LIST */

        .product-container {
            width: 90%;
            max-width: 1300px;
            margin: 30px auto 80px;

            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 30px;
        }

        .product {
            background-color: white;
            border-radius: 18px;
            padding: 20px;
            text-align: center;

            box-shadow: 0 5px 18px rgba(0,0,0,0.08);

            transition: 0.3s;
        }

        .product:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.15);
        }

        .product-image {
            width: 100%;
            height: 220px;
            object-fit: contain;
            border-radius: 12px;
            margin-bottom: 15px;
        }

        .product h2 {
            font-size: 22px;
            margin: 10px 0;
            color: #174b3a;
        }

        .description {
            color: #666;
            font-size: 14px;
            min-height: 42px;
            margin-bottom: 10px;
        }

        .price {
            color: #d85c45;
            font-size: 19px;
            font-weight: bold;
            margin: 12px 0;
        }

        .quantity {
            color: #777;
            font-size: 14px;
            margin-bottom: 15px;
        }

        .btn-detail {
            display: inline-block;
            background-color: #174b3a;
            color: white;
            text-decoration: none;
            padding: 11px 25px;
            border-radius: 8px;
            font-size: 15px;
        }

        .btn-detail:hover {
            background-color: #0f392c;
        }

        /* RESPONSIVE */

        @media (max-width: 1000px) {

            .product-container {
                grid-template-columns: repeat(2, 1fr);
            }

            .menu {
                gap: 10px;
            }

        }

        @media (max-width: 600px) {

            .product-container {
                grid-template-columns: 1fr;
            }

            .header {
                padding: 0 20px;
            }

            .menu a {
                font-size: 14px;
                padding: 8px;
            }

        }

    </style>

</head>

<body>

<form id="form1" runat="server">

    <!-- HEADER -->

    <div class="header">

        <img src="Images/logo.jpg" class="logo" />

        <div class="menu">

            <a href="TrangChu.aspx">Trang chủ</a>

            <a href="SanPham.aspx" class="active">
                Sản phẩm
            </a>

            <a href="#">Giỏ hàng</a>

            <a href="#">Đơn hàng</a>

            <a href="#">Đăng nhập</a>

        </div>

    </div>


    <!-- TIÊU ĐỀ -->

    <div class="page-title">

        <h1>Danh sách sản phẩm</h1>

        <p>
            Khám phá các loại trái cây tươi ngon tại BONI FRUITS
        </p>

    </div>


    <!-- TÌM KIẾM -->

    <div class="search-box">

        <asp:TextBox
            ID="txtTimKiem"
            runat="server"
            placeholder="Nhập tên trái cây cần tìm...">
        </asp:TextBox>

        <asp:Button
            ID="btnTimKiem"
            runat="server"
            Text="Tìm kiếm"
            OnClick="btnTimKiem_Click" />

    </div>


    <!-- DANH SÁCH SẢN PHẨM -->

    <div class="product-container">

        <asp:Repeater
            ID="rptSanPham"
            runat="server">

            <ItemTemplate>

                <div class="product">

                    <img
                        src='<%# "Images/" + Eval("HinhAnh") %>'
                        class="product-image"
                        alt='<%# Eval("TenSP") %>' />

                    <h2>
                        <%# Eval("TenSP") %>
                    </h2>

                    <div class="description">
                        <%# Eval("MoTa") %>
                    </div>

                    <div class="price">

                        <%# String.Format("{0:N0}đ / kg", Eval("DonGia")) %>

                    </div>

                    <div class="quantity">

                        Còn lại:
                        <%# Eval("SoLuong") %> kg

                    </div>

                    <a
                        href='<%# "ChiTietSanPham.aspx?MaSP=" + Eval("MaSP") %>'
                        class="btn-detail">

                        Xem sản phẩm

                    </a>

                </div>

            </ItemTemplate>

        </asp:Repeater>

   <div class="price">
    <%# String.Format("{0:N0}đ / {1}", Eval("DonGia"), Eval("DonVi")) %>
</div>

<asp:PlaceHolder
    ID="phSoLuong"
    runat="server"
    Visible='<%# Eval("LoaiSP").ToString() != "Nước ép" %>'>

    <div class="quantity">
        Còn lại:
        <%# Eval("SoLuong") %>
        <%# Eval("DonVi") %>
    </div>

</asp:PlaceHolder>

</form>

</body>
</html>