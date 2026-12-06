<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("userId") == null ||
        !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String status = request.getParameter("status");
    String message = "";

    if ("success".equals(status)) {
        message = "Your password has been changed successfully!";
    } else if ("incorrect".equals(status)) {
        message = "Your current password is incorrect.";
    } else if ("mismatch".equals(status)) {
        message = "New password and confirmation do not match.";
    } else if ("weak".equals(status)) {
        message = "Your new password must contain at least 8 characters.";
    } else if ("same".equals(status)) {
        message = "Your new password must be different from your current password.";
    } else if ("error".equals(status)) {
        message = "Something went wrong. Please try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Change Password | Libra</title>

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

        header {
            background: #101d3a;
            color: white;
            padding: 22px 7%;
        }

        header h2 {
            color: #e8bd63;
        }

        .container {
            max-width: 550px;
            margin: 55px auto;
            padding: 0 20px;
        }

        .card {
            background: white;
            padding: 35px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.06);
        }

        .icon {
            width: 75px;
            height: 75px;
            background: #101d3a;
            color: #e8bd63;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            margin: 0 auto 25px;
        }

        h1 {
            text-align: center;
            color: #101d3a;
            margin-bottom: 10px;
        }

        .subtitle {
            text-align: center;
            color: #777;
            margin-bottom: 30px;
        }

        .message {
            padding: 12px;
            margin-bottom: 20px;
            border-radius: 7px;
            background: #fff3df;
            color: #79520b;
            text-align: center;
        }

        .success {
            background: #e5f7eb;
            color: #176b35;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            font-weight: bold;
            margin-bottom: 8px;
        }

        input {
            width: 100%;
            padding: 13px;
            border: 1px solid #d5dbea;
            border-radius: 7px;
            font-size: 15px;
        }

        input:focus {
            outline: none;
            border-color: #c49a43;
        }

        .hint {
            color: #888;
            font-size: 12px;
            margin-top: 7px;
        }

        button {
            width: 100%;
            padding: 14px;
            background: #101d3a;
            color: white;
            border: none;
            border-radius: 7px;
            font-size: 16px;
            cursor: pointer;
            margin-top: 10px;
        }

        button:hover {
            background: #c49a43;
            color: #101d3a;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 22px;
            color: #101d3a;
            text-decoration: none;
        }

        .back:hover {
            color: #c49a43;
        }
    </style>
</head>

<body>

<header>
    <h2>LIBRA | Student Portal</h2>
</header>

<div class="container">
    <div class="card">

        <div class="icon">🔒</div>

        <h1>Change Password</h1>

        <p class="subtitle">
            Keep your account safe with a strong password.
        </p>

        <% if (!message.isEmpty()) { %>
            <div class="message <%= "success".equals(status) ? "success" : "" %>">
                <%= message %>
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/student/change-password"
              method="post">

            <div class="form-group">
                <label>Current Password</label>
                <input type="password" name="currentPassword"
                       placeholder="Enter current password" required>
            </div>

            <div class="form-group">
                <label>New Password</label>
                <input type="password" id="newPassword"
                       name="newPassword"
                       placeholder="Enter new password"
                       minlength="8" required>
                <p class="hint">Minimum 8 characters.</p>
            </div>

            <div class="form-group">
                <label>Confirm New Password</label>
                <input type="password" id="confirmPassword"
                       name="confirmPassword"
                       placeholder="Confirm new password"
                       minlength="8" required>
            </div>

            <button type="submit">Update Password</button>
        </form>

        <a href="<%= request.getContextPath() %>/student/student-dashboard.jsp"
           class="back">← Back to Dashboard</a>

    </div>
</div>

<script>
    document.querySelector("form").addEventListener("submit", function(event) {
        const newPassword = document.getElementById("newPassword").value;
        const confirmPassword = document.getElementById("confirmPassword").value;

        if (newPassword !== confirmPassword) {
            event.preventDefault();
            alert("New password and confirmation do not match!");
        }
    });
</script>

</body>
</html>