
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.Map" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "";

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    if (session.getAttribute("userId") == null
            || !"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (request.getAttribute("profile") == null) {
        response.sendRedirect(request.getContextPath() + "/student/profile");
        return;
    }

    Map<String, Object> profile =
            (Map<String, Object>) request.getAttribute("profile");

    String result = request.getParameter("result");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Profile | Libra</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif;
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
            max-width: 850px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .profile-card {
            background: white;
            padding: 35px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.06);
        }

        h1 {
            color: #101d3a;
            margin-bottom: 10px;
        }

        .subtitle {
            color: #777;
            margin-bottom: 30px;
        }

        .profile-icon {
            width: 85px;
            height: 85px;
            background: #101d3a;
            color: #e8bd63;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 35px;
            margin: 0 auto 25px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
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

        input[readonly] {
            background: #f0f2f6;
            color: #737b88;
            cursor: not-allowed;
        }

        .buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 25px;
        }

        button, .back-btn {
            border: none;
            padding: 13px 22px;
            border-radius: 7px;
            cursor: pointer;
            font-size: 15px;
            text-decoration: none;
        }

        button {
            background: #101d3a;
            color: white;
        }

        button:hover {
            background: #c49a43;
            color: #101d3a;
        }

        .back-btn {
            background: #edf0f5;
            color: #101d3a;
        }

        .note {
            color: #888;
            font-size: 13px;
            margin-top: 7px;
        }

        .message {
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .success {
            background: #e5f7ed;
            color: #21864c;
        }

        .error {
            background: #ffe8e8;
            color: #c0392b;
        }

        @media(max-width: 600px) {
            .profile-card {
                padding: 22px;
            }
        }
    </style>
</head>

<body>

<header>
    <h2>LIBRA | Student Portal</h2>
</header>

<div class="container">

    <div class="profile-card">

        <div class="profile-icon">👤</div>

        <h1>My Profile</h1>

        <p class="subtitle">
            View and update your personal information.
        </p>

        <% if ("success".equals(result)) { %>
            <div class="message success">
                Your profile has been updated successfully!
            </div>
        <% } %>

        <% if ("invalid".equals(error)) { %>
            <div class="message error">
                Please enter a valid name and 10-digit phone number.
            </div>
        <% } else if ("database".equals(error)) { %>
            <div class="message error">
                Unable to update your profile. Please try again.
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/student/profile"
              method="post">

            <div class="form-group">
                <label for="fullName">Full Name</label>

                <input type="text"
                       id="fullName"
                       name="fullName"
                       value="<%= escapeHtml(profile.get("fullName")) %>"
                       maxlength="150"
                       placeholder="Enter your full name"
                       required>
            </div>

            <div class="form-group">
                <label for="email">Email Address</label>

                <input type="email"
                       id="email"
                       value="<%= escapeHtml(profile.get("email")) %>"
                       readonly>

                <p class="note">
                    Email changes require verification.
                </p>
            </div>

            <div class="form-group">
                <label for="studentId">Student ID</label>

                <input type="text"
                       id="studentId"
                       value="<%= escapeHtml(profile.get("studentId")) %>"
                       readonly>
            </div>

            <div class="form-group">
                <label for="phone">Phone Number</label>

                <input type="tel"
                       id="phone"
                       name="phone"
                       value="<%= escapeHtml(profile.get("phone")) %>"
                       pattern="[0-9]{10}"
                       maxlength="10"
                       minlength="10"
                       placeholder="Enter your phone number"
                       required>

                <p class="note">
                    Enter a 10-digit phone number.
                </p>
            </div>

            <div class="buttons">

                <button type="submit">
                    Save Changes
                </button>

                <a href="student-dashboard.jsp" class="back-btn">
                    Back to Dashboard
                </a>

            </div>

        </form>

    </div>

</div>

</body>
</html>
