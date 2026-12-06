
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>

<%
    if (session.getAttribute("userId") == null ||
        !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Map<String, Object> stats =
        (Map<String, Object>) request.getAttribute("stats");

    int availableBooks = 0;
    int borrowedBooks = 0;
    int reservations = 0;
    BigDecimal unpaidFines = BigDecimal.ZERO;

    if (stats != null) {
        availableBooks = ((Number) stats.get("availableBooks")).intValue();
        borrowedBooks = ((Number) stats.get("borrowedBooks")).intValue();
        reservations = ((Number) stats.get("reservations")).intValue();

        Object fineValue = stats.get("unpaidFines");
        if (fineValue instanceof BigDecimal) {
            unpaidFines = (BigDecimal) fineValue;
        } else if (fineValue instanceof Number) {
            unpaidFines = BigDecimal.valueOf(
                ((Number) fineValue).doubleValue());
        }
    }

    String studentName = (String) session.getAttribute("fullName");
    if (studentName == null) {
        studentName = "Student";
    }

    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard | Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f4f6fb;
            color: #17233f;
        }

        .sidebar {
            width: 250px;
            height: 100vh;
            position: fixed;
            background: #101d3a;
            color: white;
            padding: 30px 20px;
            overflow-y: auto;
        }

        .logo {
            color: #e8bd63;
            font-size: 25px;
            font-weight: bold;
            margin-bottom: 40px;
        }

        .sidebar a {
            display: block;
            color: #dce3f2;
            text-decoration: none;
            padding: 14px;
            margin-bottom: 8px;
            border-radius: 7px;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background: #26395e;
            color: #e8bd63;
        }

        .main {
            margin-left: 250px;
            padding: 35px;
        }

        .welcome {
            background: linear-gradient(120deg, #101d3a, #293f69);
            color: white;
            padding: 35px;
            border-radius: 15px;
            margin-bottom: 30px;
        }

        .welcome h1 {
            margin-bottom: 12px;
        }

        .welcome p {
            color: #dce3f2;
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .card {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
            border-left: 4px solid #c39432;
        }

        .card h3 {
            color: #777;
            font-size: 15px;
            margin-bottom: 15px;
        }

        .number {
            color: #c39432;
            font-size: 30px;
            font-weight: bold;
        }

        .section {
            background: white;
            padding: 25px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
        }

        .section h2 {
            margin-bottom: 18px;
            color: #101d3a;
        }

        .quick-links {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
        }

        .quick-links a {
            background: #101d3a;
            color: white;
            text-decoration: none;
            padding: 13px 20px;
            border-radius: 7px;
        }

        .quick-links a:hover {
            background: #293f69;
        }

        .empty {
            color: #888;
            padding: 15px 0;
        }

        @media(max-width: 750px) {
            .sidebar {
                width: 100%;
                height: auto;
                position: relative;
            }

            .main {
                margin-left: 0;
                padding: 20px;
            }
        }
    </style>
</head>

<body>

<div class="sidebar">

    <div class="logo">LIBRA</div>

    <a href="<%= context %>/student/dashboard" class="active">Dashboard</a>
    <a href="<%= context %>/student/library-books">Search Books</a>
    <a href="<%= context %>/student/my-books">My Borrowed Books</a>
    <a href="<%= context %>/student/my-reservations">My Reservations</a>
    <a href="<%= context %>/student/my-fines">My Fines</a>
    <a href="<%= context %>/student/notifications">🔔 Notifications</a>
    <a href="<%= context %>/student/borrowing-history">Borrowing History</a>
    <a href="<%= context %>/student/profile">My Profile</a>
    <a href="<%= context %>/student/change-password.jsp">Change Password</a>
    <a href="<%= context %>/logout">Logout</a>

</div>

<div class="main">

    <div class="welcome">
        <h1>Welcome, <%= studentName %>!</h1>
        <p>Explore books, manage your borrowing activity and discover new knowledge.</p>
    </div>

    <div class="cards">

        <div class="card">
            <h3>Available Books</h3>
            <div class="number"><%= availableBooks %></div>
        </div>

        <div class="card">
            <h3>My Borrowed Books</h3>
            <div class="number"><%= borrowedBooks %></div>
        </div>

        <div class="card">
            <h3>My Reservations</h3>
            <div class="number"><%= reservations %></div>
        </div>

        <div class="card">
            <h3>Unpaid Fines</h3>
            <div class="number">&#8377; <%= unpaidFines.setScale(2, java.math.RoundingMode.HALF_UP).toPlainString() %></div>
        </div>

    </div>

    <div class="section">
        <h2>Quick Actions</h2>

        <div class="quick-links">
            <a href="<%= context %>/student/library-books">Explore Books</a>
            <a href="<%= context %>/student/my-books">View My Books</a>
            <a href="<%= context %>/student/my-reservations">My Reservations</a>
            <a href="<%= context %>/student/notifications">🔔 Notifications</a>
            <a href="<%= context %>/student/profile">Edit Profile</a>
        </div>
    </div>

    <div class="section">
        <h2>My Recent Borrowing Activity</h2>
        <p class="empty">
            Visit Borrowing History to view your borrowing records.
        </p>
        <div class="quick-links">
            <a href="<%= context %>/student/borrowing-history">View Borrowing History</a>
        </div>
    </div>

</div>

</body>
</html>
