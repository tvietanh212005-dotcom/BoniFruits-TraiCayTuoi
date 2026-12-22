<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="ChiTietSanPham.aspx.cs"
    Inherits="TraiCayTuoi.ChiTietSanPham" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">

    <meta charset="utf-8" />

    <title>Chi tiết sản phẩm - BONI FRUITS</title>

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

        /* BREADCRUMB */

        .breadcrumb {
            width: 90%;
            max-width: 1300px;
            margin: 30px auto 20px;

            display: flex;
            align-items: center;
            gap: 10px;

            font-size: 16px;
        }

        .breadcrumb a {
            color: #174b3a;
            text-decoration: none;
            font-weight: bold;
        }

        .breadcrumb a:hover {
            text-decoration: underline;
        }

        /* SEARCH */

        .detail-search {
            margin-left: auto;

            display: flex;
            gap: 8px;
        }

        .detail-search input {
            width: 250px;
            height: 40px;

            border: 1px solid #ccc;
            border-radius: 8px;

            padding: 0 12px;
        }

        .detail-search button {
            height: 40px;
            width: 50px;

            border: none;
            border-radius: 8px;

            background-color: #174b3a;
            color: white;

            cursor: pointer;
        }

        /* PRODUCT DETAIL */

        .product-detail {
            width: 90%;
            max-width: 1100px;

            margin: 30px auto;

            background-color: white;

            border-radius: 18px;

            padding: 40px;

            display: grid;
            grid-template-columns: 1fr 1fr;

            gap: 50px;

            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
        }

        .product-image {
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .main-product-image {
            width: 100%;
            max-width: 450px;
            height: 450px;

            object-fit: contain;

            border-radius: 15px;
        }

        .product-info h1 {
            font-size: 34px;
            margin-top: 0;
            margin-bottom: 20px;
        }

        .price {
            color: #d85c45;
            font-size: 25px;
            font-weight: bold;
        }

        /* QUANTITY */

        .quantity {
            display: flex;
            align-items: center;
            gap: 8px;

            margin: 15px 0 25px;
        }

        .quantity button {
            width: 40px;
            height: 40px;

            border: 1px solid #ccc;
            background-color: white;

            font-size: 22px;

            cursor: pointer;
        }

        .quantity input {
            width: 60px;
            height: 40px;

            text-align: center;

            border: 1px solid #ccc;
        }

        /* SUMMARY */

        .summary {
            font-size: 16px;
            color: #555;

            line-height: 2;
        }

        .summary .total {
            font-size: 22px;
            font-weight: bold;
            color: #d85c45;
        }

        /* CART */

        .btn-cart {
            width: 100%;
            height: 50px;

            border: none;
            border-radius: 10px;

            background-color: #174b3a;
            color: white;

            font-size: 17px;
            font-weight: bold;

            cursor: pointer;

            margin-top: 15px;
        }

        .btn-cart:hover {
            background-color: #0f392c;
        }

        /* SERVICE */

        .service-box {
            width: 90%;
            max-width: 1100px;

            margin: 20px auto;

            display: grid;
            grid-template-columns: 1fr 1fr;

            gap: 20px;
        }

        .service-item {
            background-color: white;

            border-radius: 15px;

            padding: 20px;

            display: flex;
            gap: 15px;

            box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        }

        .service-icon {
            font-size: 35px;
        }

        .service-item strong {
            font-size: 18px;
        }

        .service-item p {
            color: #666;
            margin-bottom: 0;
        }

        /* DESCRIPTION */

        .description,
        .benefits,
        .notice {

            width: 90%;
            max-width: 1100px;

            margin: 25px auto;

            background-color: white;

            padding: 30px;

            border-radius: 15px;

            box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        }

        .description h2,
        .benefits h2,
        .notice h2 {

            color: #174b3a;

            margin-top: 0;
        }

        .description-text,
        .benefits-text {

            color: #555;

            font-size: 16px;

            line-height: 1.8;
            white-space: pre-line;
        }

        .notice li {
            margin-bottom: 10px;
            color: #555;
        }

        /* RESPONSIVE */

        @media (max-width: 800px) {

            .product-detail {
                grid-template-columns: 1fr;
            }

            .service-box {
                grid-template-columns: 1fr;
            }

            .detail-search {
                display: none;
            }
            .benefits {
    margin-top: 35px;
    padding: 30px;
    background-color: #fff;
    border-radius: 15px;
    box-shadow: 0 5px 18px rgba(0,0,0,0.08);
}

.benefits h2 {
    color: #174b3a;
    margin-bottom: 20px;
}

.benefits .content {
    color: #666;
    font-size: 17px;
    line-height: 1.8;
    white-space: pre-line;
}

.notice {
    margin-top: 35px;
    padding: 30px;
    background-color: #fff;
    border-radius: 15px;
    box-shadow: 0 5px 18px rgba(0,0,0,0.08);
}

.notice h2 {
    color: #174b3a;
    margin-bottom: 20px;
}

.notice ol {
    margin: 0;
    padding-left: 35px;
}

.notice li {
    color: #555;
    font-size: 17px;
    line-height: 1.8;
    margin-bottom: 8px;
}

        }

    </style>

</head>

<body>

<form id="form1" runat="server">

    <!-- BREADCRUMB -->

    <div class="breadcrumb">

        <a href="TrangChu.aspx">
            ⌂ Trang chủ
        </a>

        <span>›</span>

        <a href="SanPham.aspx">
            Sản phẩm
        </a>

        <span>›</span>

        <asp:Label
            ID="lblTenBreadcrumb"
            runat="server">
        </asp:Label>


        <div class="detail-search">

            <asp:TextBox
                ID="txtSearchDetail"
                runat="server"
                placeholder="Tìm kiếm sản phẩm...">
            </asp:TextBox>

            <asp:Button
                ID="btnSearchDetail"
                runat="server"
                Text="🔍"
                OnClick="btnSearchDetail_Click" />

        </div>

    </div>


    <!-- PRODUCT DETAIL -->

    <div class="product-detail">

        <div class="product-image">

            <asp:Image
                ID="imgSanPham"
                runat="server"
                CssClass="main-product-image" />

        </div>


        <div class="product-info">

            <h1>

                <asp:Label
                    ID="lblTenSP"
                    runat="server">
                </asp:Label>

            </h1>


            <div class="price">

                <asp:Label
                    ID="lblDonGia"
                    runat="server">
                </asp:Label>

                /

                <asp:Label
                    ID="lblDonVi"
                    runat="server">
                </asp:Label>

            </div>


            <hr />


            <h3>Số lượng:</h3>


            <div class="quantity">

                <asp:Button
                    ID="btnGiam"
                    runat="server"
                    Text="−"
                    OnClick="btnGiam_Click" />


                <asp:TextBox
                    ID="txtSoLuong"
                    runat="server"
                    Text="1">
                </asp:TextBox>


                <asp:Button
                    ID="btnTang"
                    runat="server"
                    Text="+"
                    OnClick="btnTang_Click" />

            </div>


            <div class="summary">

                <div>

                    <span>Đơn giá:</span>

                    <asp:Label
                        ID="lblDonGia2"
                        runat="server">
                    </asp:Label>

                </div>


                <div>

                    <span>Số lượng:</span>

                    <asp:Label
                        ID="lblSoLuong2"
                        runat="server">
                        1
                    </asp:Label>

                </div>


                <hr />


                <div class="total">

                    <span>Tổng tiền:</span>

                    <asp:Label
                        ID="lblTongTien"
                        runat="server">
                    </asp:Label>

                </div>

            </div>


            <asp:Button
                ID="btnThemGioHang"
                runat="server"
                Text="🛒  Thêm vào giỏ hàng"
                CssClass="btn-cart"
                OnClick="btnThemGioHang_Click" />

        </div>

    </div>


    <!-- SERVICE -->

    <div class="service-box">

        <div class="service-item">

            <span class="service-icon">🚚</span>

            <div>

                <strong>
                    Giao hàng nhanh chóng
                </strong>

                <p>
                    Giao hoả tốc nội thành Hà Nội
                </p>

            </div>

        </div>


        <div class="service-item">

            <span class="service-icon">🛡</span>

            <div>

                <strong>
                    Cam kết chất lượng
                </strong>

                <p>
                    Trái cây tươi ngon, có nguồn gốc rõ ràng
                </p>

            </div>

        </div>

    </div>


    <!-- DESCRIPTION -->

    <div class="description">

        <h2>
            Mô tả sản phẩm
        </h2>

        <div class="description-text">

            <asp:Label
                ID="lblMoTa"
                runat="server">
            </asp:Label>

        </div>

    </div>


    <!-- BENEFITS -->

    <div class="benefits">

        <h2>
            Công dụng
        </h2>

        <div class="benefits-text">

            <asp:Label
                ID="lblCongDung"
                runat="server">
            </asp:Label>

        </div>

    </div>


    <!-- NOTICE -->

    <div class="notice">
    <h2>Quý khách lưu ý</h2>

    <asp:Literal ID="litLuuY" runat="server"></asp:Literal>
</div>

    


</form>

</body>

</html>