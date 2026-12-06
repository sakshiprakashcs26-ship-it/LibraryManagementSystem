<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Libra - Library Management System</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f8f7f3;
            color: #17243b;
        }

        header {
            background: #14243e;
            color: white;
            padding: 22px 8%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            font-size: 26px;
            font-weight: bold;
            color: #e5bd70;
        }

        nav a {
            color: white;
            text-decoration: none;
            margin-left: 25px;
            font-size: 15px;
        }

        nav a:hover {
            color: #e5bd70;
        }

        .hero {
            min-height: 530px;
            padding: 90px 8%;
            display: flex;
            align-items: center;
            background: linear-gradient(110deg, #14243e 55%, #263d5d);
            color: white;
        }

        .hero-content {
            max-width: 650px;
        }

        .hero h1 {
            font-size: 52px;
            line-height: 1.2;
            margin-bottom: 22px;
        }

        .hero h1 span {
            color: #e5bd70;
        }

        .hero p {
            font-size: 17px;
            line-height: 1.8;
            color: #d4dbe5;
            margin-bottom: 32px;
        }

        .btn {
            display: inline-block;
            background: #e5bd70;
            color: #14243e;
            padding: 14px 28px;
            border-radius: 6px;
            text-decoration: none;
            font-weight: bold;
            transition: 0.3s;
        }

        .btn:hover {
            background: white;
            transform: translateY(-3px);
        }

        .features {
            padding: 65px 8%;
            text-align: center;
        }

        .features h2 {
            font-size: 32px;
            margin-bottom: 12px;
        }

        .subtitle {
            color: #6d7582;
            margin-bottom: 40px;
        }

        .feature-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 25px;
        }

        .feature-card {
            background: white;
            padding: 32px 22px;
            border-radius: 12px;
            box-shadow: 0 5px 20px rgba(20,36,62,0.08);
            transition: 0.3s;
        }

        .feature-card:hover {
            transform: translateY(-7px);
        }

        .feature-card .icon {
            font-size: 38px;
            margin-bottom: 15px;
        }

        .feature-card h3 {
            margin-bottom: 12px;
        }

        .feature-card p {
            color: #6d7582;
            line-height: 1.6;
        }

        footer {
            background: #14243e;
            color: #d4dbe5;
            text-align: center;
            padding: 25px;
        }

        @media (max-width: 650px) {
            header {
                flex-direction: column;
                gap: 18px;
            }

            nav a {
                margin: 0 7px;
            }

            .hero {
                padding: 65px 7%;
            }

            .hero h1 {
                font-size: 38px;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">📚 LIBRA</div>

    <nav>
        <a href="index.jsp">Home</a>
        <a href="#features">Features</a>
        <a href="login.jsp">Login</a>
    </nav>
</header>

<section class="hero">
    <div class="hero-content">
        <h1>Discover a World of <span>Knowledge</span></h1>

        <p>
            Welcome to Libra Library Management System.
            Explore books, manage your reading journey and
            experience a smarter way to access knowledge.
        </p>

        <a href="login.jsp" class="btn">Get Started →</a>
    </div>
</section>

<section class="features" id="features">
    <h2>Everything You Need</h2>
    <p class="subtitle">A smarter and simpler library experience.</p>

    <div class="feature-container">

        <div class="feature-card">
            <div class="icon">📖</div>
            <h3>Explore Books</h3>
            <p>Search and discover books from our library collection.</p>
        </div>

        <div class="feature-card">
            <div class="icon">🔖</div>
            <h3>Reserve Books</h3>
            <p>Reserve your favourite books when copies are unavailable.</p>
        </div>

        <div class="feature-card">
            <div class="icon">📅</div>
            <h3>Track Borrowing</h3>
            <p>Keep track of issue dates, due dates and returns.</p>
        </div>

        <div class="feature-card">
            <div class="icon">👤</div>
            <h3>Personal Account</h3>
            <p>Manage your profile and view your library history.</p>
        </div>

    </div>
</section>

<footer>
    <p>© 2026 Libra Library Management System. All Rights Reserved.</p>
</footer>

</body>
</html>