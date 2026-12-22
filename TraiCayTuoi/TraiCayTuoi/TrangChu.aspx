<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="TrangChu.aspx.cs"
    Inherits="TraiCayTuoi.TrangChu" %>

<!DOCTYPE html>

<html>
<head runat="server">

    <title>BONI FRUITS - Trái cây tươi</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1" />

    <style>

        /* ==============================
           CÀI ĐẶT CHUNG
           ============================== */

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;

            background-color: #f7f3eb;

            color: #174b3a;
        }


        /* ==============================
           THANH MENU
           ============================== */

        .navbar {

            width: 100%;

            height: 85px;

            background-color: #ffffff;

            display: flex;

            align-items: center;

            padding: 0 45px;

            box-shadow: 0 2px 10px
                rgba(0,0,0,0.08);

            position: sticky;

            top: 0;

            z-index: 1000;
        }


        /* ==============================
           LOGO
           ============================== */

        .logo {

            width: 170px;

            height: 70px;

            display: flex;

            align-items: center;

            justify-content: flex-start;
        }


        .logo img {

            width: 120px;

            height: 65px;

            object-fit: contain;

            display: block;
        }


        /* ==============================
           MENU BÊN PHẢI
           ============================== */

        .menu {

            margin-left: auto;

            display: flex;

            align-items: center;

            gap: 5px;
        }


        .menu a {

            text-decoration: none;

            color: #174b3a;

            font-size: 16px;

            font-weight: bold;

            padding: 12px 17px;

            border-radius: 7px;

            transition: all 0.25s;
        }


        .menu a:hover {

            background-color: #e7f0e9;

            color: #0c704b;
        }


        /* ==============================
           KHU VỰC BANNER
           ============================== */

        .banner-wrapper {

            width: 94%;

            max-width: 1500px;

            margin: 25px auto 0 auto;

            overflow: hidden;

            border-radius: 18px;

            box-shadow: 0 5px 20px
                rgba(0,0,0,0.12);

            background-color: white;
        }


        .banner {

            width: 100%;

            height: 420px;

            overflow: hidden;
        }


        .banner img {

            width: 100%;

            height: 100%;

            object-fit: cover;

            object-position: center;

            display: block;
        }


        /* ==============================
           GIỚI THIỆU
           ============================== */

        .intro {

            width: 90%;

            max-width: 1100px;

            margin: 50px auto 35px auto;

            text-align: center;
        }


        .intro h1 {

            font-size: 34px;

            color: #174b3a;

            margin-bottom: 15px;
        }


        .intro p {

            font-size: 17px;

            color: #666666;

            line-height: 1.8;

            margin-bottom: 5px;
        }


        /* ==============================
           ĐƯỜNG TRANG TRÍ
           ============================== */

        .line {

            width: 80px;

            height: 3px;

            background-color: #174b3a;

            margin: 18px auto 25px auto;

            border-radius: 5px;
        }


        /* ==============================
           SẢN PHẨM NỔI BẬT
           ============================== */

        .products-section {

            width: 90%;

            max-width: 1200px;

            margin: 0 auto;

            padding-bottom: 60px;
        }


        .section-title {

            text-align: center;

            font-size: 30px;

            color: #174b3a;

            margin-bottom: 30px;
        }


        .products {

            display: grid;

            grid-template-columns:
                repeat(4, 1fr);

            gap: 25px;
        }


        /* ==============================
           THẺ SẢN PHẨM
           ============================== */

        .product {

            background-color: white;

            border-radius: 15px;

            padding: 25px 20px;

            text-align: center;

            box-shadow:
                0 4px 15px
                rgba(0,0,0,0.08);

            transition: 0.3s;
        }


        .product:hover {

            transform: translateY(-5px);

            box-shadow:
                0 8px 22px
                rgba(0,0,0,0.13);
        }


       .fruit {
    width: 100%;
    height: 180px;
    display: flex;
    justify-content: center;
    align-items: center;
    margin-bottom: 15px;
    overflow: hidden;
}

.fruit img {
    width: 100%;
    height: 100%;
    object-fit: contain;
    display: block;
}


        .product h3 {

            font-size: 20px;

            color: #174b3a;

            margin-bottom: 10px;
        }


        .price {

            color: #d85c45;

            font-size: 17px;

            font-weight: bold;

            margin-bottom: 18px;
        }


        /* ==============================
           NÚT
           ============================== */

        .btn {

            display: inline-block;

            padding: 10px 20px;

            background-color: #174b3a;

            color: white;

            text-decoration: none;

            border-radius: 7px;

            font-size: 14px;

            transition: 0.3s;
        }


        .btn:hover {

            background-color: #287354;
        }


        /* ==============================
           FOOTER
           ============================== */

        .footer {

            background-color: #174b3a;

            color: white;

            text-align: center;

            padding: 30px 20px;

            line-height: 1.8;
        }


        .footer h3 {

            font-size: 23px;

            margin-bottom: 5px;
        }


        /* ==============================
           MÀN HÌNH NHỎ
           ============================== */

        @media (max-width: 1000px) {

            .navbar {

                padding: 0 20px;
            }


            .menu a {

                font-size: 14px;

                padding: 10px;
            }


            .banner {

                height: 350px;
            }


            .products {

                grid-template-columns:
                    repeat(2, 1fr);
            }
        }


        @media (max-width: 650px) {

            .navbar {

                height: auto;

                padding: 12px;

                flex-direction: column;
            }


            .logo {

                justify-content: center;

                height: 60px;
            }


            .menu {

                margin: 5px 0;

                flex-wrap: wrap;

                justify-content: center;
            }


            .menu a {

                font-size: 13px;

                padding: 8px;
            }


            .banner-wrapper {

                width: 96%;

                margin-top: 15px;
            }


            .banner {

                height: 230px;
            }


            .intro h1 {

                font-size: 26px;
            }


            .products {

                grid-template-columns: 1fr;
            }

        }

    </style>

</head>


<body>

<form id="form1" runat="server">


    <!-- =================================
         THANH MENU
         ================================= -->

    <div class="navbar">


        <!-- LOGO BONI -->

        <div class="logo">

            <img src="Images/logo.jpg"
                 alt="BONI FRUITS" />

        </div>


        <!-- MENU -->

        <div class="menu">

            <a href="TrangChu.aspx">
                Trang chủ
            </a>

            <a href="SanPham.aspx">
                Sản phẩm
            </a>

            <a href="GioHang.aspx">
                Giỏ hàng
            </a>

            <a href="DonHang.aspx">
                Đơn hàng
            </a>

            <a href="DangNhap.aspx">
                Đăng nhập
            </a>

        </div>

    </div>



    <!-- =================================
         ẢNH BÌA
         ================================= -->

    <div class="banner-wrapper">

        <div class="banner">

            <img src="Images/banner.jpg"
                 alt="BONI FRUITS - Trái cây tươi" />

        </div>

    </div>



    <!-- =================================
         GIỚI THIỆU
         ================================= -->

    <div class="intro">

        <h1>
            Trái cây tươi mỗi ngày
        </h1>

        <div class="line"></div>

        <p>
            BONI FRUITS cung cấp trái cây
            tươi ngon, chất lượng và an toàn.
        </p>

        <p>
            Trái cây nhập khẩu và trái cây
            nội địa được lựa chọn kỹ càng.
        </p>

    </div>



    <!-- =================================
         SẢN PHẨM NỔI BẬT
         ================================= -->

    <div class="products-section">

        <h2 class="section-title">
            Sản phẩm nổi bật
        </h2>


        <div class="products">


            <!-- SẢN PHẨM 1 -->

            <div class="product">

                <div class="fruit">
    <img src="Images/tao-my.jpg" alt="Táo Mỹ" />
</div>

                <h3>
                    Táo Mỹ

                </h3>

                <div class="price">
                    80.000đ / kg
                </div>

                <a href="SanPham.aspx"
                   class="btn">
                    Xem sản phẩm
                </a>

            </div>


            <!-- SẢN PHẨM 2 -->

            <div class="product">

               <div class="fruit">
    <img src="Images/cam-uc.jpg" alt="Cam Úc" />
</div>

                <h3>
                    Cam Úc
                </h3>

                <div class="price">
                    95.000đ / kg
                </div>

                <a href="SanPham.aspx"
                   class="btn">
                    Xem sản phẩm
                </a>

            </div>


            <!-- SẢN PHẨM 3 -->

            <div class="product">

                <div class="fruit">
    <img src="Images/xoai-cat.jpg" alt="Xoài Cát" />
</div>

                <h3>
                    Xoài Cát
                </h3>

                <div class="price">
                    70.000đ / kg
                </div>

                <a href="SanPham.aspx"
                   class="btn">
                    Xem sản phẩm
                </a>

            </div>


            <!-- SẢN PHẨM 4 -->

            <div class="product">

                <div class="fruit">
    <img src="Images/nho-my.jpg" alt="Nho Mỹ" />
</div>

                <h3>
                    Nho Mỹ
                </h3>

                <div class="price">
                    120.000đ / kg
                </div>

                <a href="SanPham.aspx"
                   class="btn">
                    Xem sản phẩm
                </a>

            </div>


        </div>

    </div>



    <!-- =================================
         FOOTER
         ================================= -->

    <div class="footer">

        <h3>
            BONI FRUITS
        </h3>

        <p>
            Trái cây tươi - Chất lượng - An toàn
        </p>

        <p>
            © 2026 BONI FRUITS
        </p>

    </div>


</form>

</body>

</html>