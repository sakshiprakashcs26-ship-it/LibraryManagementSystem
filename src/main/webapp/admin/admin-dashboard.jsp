
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>

<%
    Map<String, Integer> stats =
        (Map<String, Integer>) request.getAttribute("stats");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f4f6fa;
            color: #26364e;
        }

        .sidebar {
            position: fixed;
            top: 0;
            left: 0;
            width: 250px;
            height: 100vh;
            background: #14243e;
            padding: 25px 18px 30px;
            color: white;
            overflow-y: auto;
            overflow-x: hidden;
            z-index: 1000;
            scrollbar-width: thin;
            scrollbar-color: #526782 #14243e;
        }

        .logo {
            font-size: 25px;
            font-weight: bold;
            color: #e5bd70;
            padding: 0 12px 30px;
        }

        .sidebar p {
            color: #9eabc0;
            font-size: 12px;
            padding: 12px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .sidebar a {
            display: block;
            color: #d4dbe5;
            text-decoration: none;
            padding: 13px 14px;
            border-radius: 7px;
            margin-bottom: 7px;
            transition: 0.3s;
            font-size: 14px;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background: #304b70;
            color: #e5bd70;
        }

        .sidebar .profile-link {
            background: rgba(229, 189, 112, 0.12);
            color: #e5bd70;
            border: 1px solid rgba(229, 189, 112, 0.35);
            font-weight: 600;
        }

        .sidebar .profile-link:hover {
            background: #e5bd70;
            color: #14243e;
        }

        .sidebar .logout-link {
            margin-top: 8px;
        }

        .main {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 35px;
            flex-wrap: wrap;
            gap: 15px;
        }

        .topbar h1 {
            font-size: 27px;
            color: #17243b;
        }

        .admin-profile {
            background: white;
            padding: 11px 18px;
            border-radius: 9px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.05);
        }

        .welcome {
            background: linear-gradient(110deg, #14243e, #304b70);
            color: white;
            padding: 28px;
            border-radius: 13px;
            margin-bottom: 30px;
        }

        .welcome h2 {
            color: #e5bd70;
            margin-bottom: 9px;
        }

        .welcome p {
            color: #d4dbe5;
            line-height: 1.6;
        }

        .section-title {
            font-size: 20px;
            margin-bottom: 20px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
            gap: 20px;
            margin-bottom: 35px;
        }

        .stat-card {
            background: white;
            padding: 23px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.04);
            border-left: 4px solid #c69b4b;
            transition: 0.3s;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-card .icon {
            font-size: 27px;
            margin-bottom: 13px;
        }

        .stat-card h3 {
            color: #7b8492;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 9px;
        }

        .stat-card .number {
            font-size: 29px;
            font-weight: bold;
            color: #14243e;
        }

        .quick-actions {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.04);
        }

        .actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 15px;
        }

        .action-link {
            display: block;
            text-decoration: none;
            color: #26364e;
            background: #f4f6fa;
            padding: 19px;
            border-radius: 9px;
            transition: 0.3s;
        }

        .action-link:hover {
            background: #f8efdd;
            color: #9b702b;
            transform: translateY(-3px);
        }

        .action-link span {
            font-size: 23px;
            display: block;
            margin-bottom: 9px;
        }

        footer {
            text-align: center;
            color: #929aa7;
            margin-top: 35px;
            font-size: 13px;
        }

        @media (max-width: 750px) {
            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
                max-height: 400px;
            }

            .main {
                margin-left: 0;
                padding: 20px;
            }

            .sidebar a {
                display: block;
            }
        }
    </style>
</head>

<body>

<aside class="sidebar">

    <div class="logo">📚 LIBRA</div>

    <p>Main Menu</p>

    <a href="<%= request.getContextPath() %>/admin/dashboard" class="active">
        🏠 Dashboard
    </a>

    <a href="books.jsp">
        📚 Manage Books
    </a>

    <a href="<%= request.getContextPath() %>/admin/manage-students">
        👥 Manage Students
    </a>

    <a href="issue-books.jsp">
        📖 Issue Books
    </a>

    <a href="returns.jsp">
        ↩️ Book Returns
    </a>

    <a href="reservations.jsp">
        🔖 Reservations
    </a>

    <a href="fines.jsp">
        💰 Fine Management
    </a>

    <p>Account</p>

    <a class="profile-link"
       href="<%= request.getContextPath() %>/admin/profile">
        👤 My Profile
    </a>

    <a class="logout-link"
       href="<%= request.getContextPath() %>/logout">
        🚪 Logout
    </a>

</aside>

<main class="main">

    <div class="topbar">
        <h1>Admin Dashboard</h1>
        <div class="admin-profile">👤 Administrator</div>
    </div>

    <section class="welcome">
        <h2>Welcome, Admin!</h2>
        <p>
            Manage your library efficiently. Monitor books,
            students, borrowing activities and reservations
            from one place.
        </p>
    </section>

    <h2 class="section-title">Library Overview</h2>

    <section class="stats">

        <div class="stat-card">
            <div class="icon">📚</div>
            <h3>Total Books</h3>
            <div class="number"><%= stats != null ? stats.get("totalBooks") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">✅</div>
            <h3>Available Books</h3>
            <div class="number"><%= stats != null ? stats.get("availableBooks") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">📖</div>
            <h3>Issued Books</h3>
            <div class="number"><%= stats != null ? stats.get("issuedBooks") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">👥</div>
            <h3>Total Students</h3>
            <div class="number"><%= stats != null ? stats.get("totalStudents") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">⏰</div>
            <h3>Overdue Books</h3>
            <div class="number"><%= stats != null ? stats.get("overdueBooks") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">💰</div>
            <h3>Unpaid Fines</h3>
            <div class="number"><%= stats != null ? stats.get("unpaidFines") : 0 %></div>
        </div>

        <div class="stat-card">
            <div class="icon">🔖</div>
            <h3>Active Reservations</h3>
            <div class="number"><%= stats != null ? stats.get("activeReservations") : 0 %></div>
        </div>

    </section>

    <section class="quick-actions">

        <h2 class="section-title">Quick Actions</h2>

        <div class="actions">

            <a href="books.jsp" class="action-link">
                <span>➕</span>
                Add New Book
            </a>

            <a href="<%= request.getContextPath() %>/admin/manage-students"
               class="action-link">
                <span>👥</span>
                Manage Students
            </a>

            <a href="issue-books.jsp" class="action-link">
                <span>📖</span>
                Issue a Book
            </a>

            <a href="reservations.jsp" class="action-link">
                <span>🔖</span>
                View Reservations
            </a>

        </div>

    </section>

    <footer>
        © 2026 Libra Library Management System. All Rights Reserved.
    </footer>

</main>

</body>
</html>
