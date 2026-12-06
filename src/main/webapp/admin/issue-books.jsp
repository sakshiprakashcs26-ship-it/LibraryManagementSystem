
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    Object userRole = session.getAttribute("role");
    Object userId = session.getAttribute("userId");

    if (userId == null || !"ADMIN".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String result = request.getParameter("result");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Issue Books | Libra</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif; }
        body { background: #f4f6fb; color: #17233f; }
        header { background: #101d3a; color: white; padding: 22px 7%; }
        header h2 { color: #e8bd63; }
        .container { max-width: 750px; margin: 45px auto; padding: 20px; }
        .form-card { background: white; padding: 35px; border-radius: 14px;
            box-shadow: 0 8px 25px rgba(0,0,0,0.08); }
        h1 { color: #101d3a; margin-bottom: 10px; }
        .subtitle { color: #777; margin-bottom: 30px; }
        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 8px; font-weight: bold; }
        input { width: 100%; padding: 13px; border: 1px solid #d5dbea;
            border-radius: 7px; font-size: 15px; }
        input:focus { border-color: #d6a849; outline: none; }
        .buttons { display: flex; gap: 15px; margin-top: 28px; flex-wrap: wrap; }
        button, .back-btn { padding: 13px 24px; border: none;
            border-radius: 7px; font-size: 15px; cursor: pointer;
            text-decoration: none; text-align: center; }
        button { background: #d6a849; color: #101d3a; font-weight: bold; }
        .back-btn { background: #e9edf5; color: #17233f; }
        .message { padding: 13px; border-radius: 7px; margin-bottom: 20px; }
        .success { background: #e3f6eb; color: #21834b; }
        .error { background: #fdeaea; color: #c04444; }
        @media(max-width: 600px) {
            .form-card { padding: 22px; }
            .buttons { flex-direction: column; }
        }
    </style>
</head>
<body>
<header><h2>LIBRA | Admin Panel</h2></header>

<div class="container">
    <div class="form-card">
        <h1>Issue a Book</h1>
        <p class="subtitle">Enter student and book details to issue a library book.</p>

        <% if ("success".equals(result)) { %>
            <div class="message success">Book issued successfully!</div>
        <% } %>

        <% if ("student-not-found".equals(error)) { %>
            <div class="message error">Student not found or account is blocked.</div>
        <% } else if ("book-not-found".equals(error)) { %>
            <div class="message error">Book ID does not exist.</div>
        <% } else if ("no-copies".equals(error)) { %>
            <div class="message error">No available copies of this book.</div>
        <% } else if ("invalid-date".equals(error)) { %>
            <div class="message error">Due date must be later than issue date.</div>
        <% } else if ("invalid-input".equals(error)) { %>
            <div class="message error">Please enter valid details.</div>
        <% } else if ("database".equals(error)) { %>
            <div class="message error">Database error. Please try again.</div>
        <% } %>

        <form action="<%= request.getContextPath() %>/admin/issue-book" method="post">
            <div class="form-group">
                <label for="studentId">Student ID</label>
                <input type="text" id="studentId" name="studentId"
                       placeholder="Enter Student ID" required>
            </div>

            <div class="form-group">
                <label for="bookId">Book ID</label>
                <input type="number" id="bookId" name="bookId"
                       min="1" placeholder="Enter Book ID" required>
            </div>

            <div class="form-group">
                <label for="issueDate">Issue Date</label>
                <input type="date" id="issueDate" name="issueDate" required>
            </div>

            <div class="form-group">
                <label for="dueDate">Due Date</label>
                <input type="date" id="dueDate" name="dueDate" required>
            </div>

            <div class="buttons">
                <button type="submit">Issue Book</button>
                <a href="admin-dashboard.jsp" class="back-btn">Back to Dashboard</a>
            </div>
        </form>
    </div>
</div>

<script>
    const issueDate = document.getElementById("issueDate");
    const dueDate = document.getElementById("dueDate");

    issueDate.addEventListener("change", function () {
        dueDate.min = issueDate.value;

        if (dueDate.value && dueDate.value <= issueDate.value) {
            dueDate.value = "";
        }
    });
</script>
</body>
</html>
