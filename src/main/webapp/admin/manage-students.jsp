
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.List,java.util.Map" %>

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
    List<Map<String, Object>> students =
            (List<Map<String, Object>>) request.getAttribute("students");

    String errorMessage =
            (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manage Students - Libra</title>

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

        header {
            background: #14243e;
            color: white;
            padding: 20px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            font-size: 25px;
            font-weight: bold;
            color: #e5bd70;
        }

        header a {
            color: white;
            text-decoration: none;
        }

        main {
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }

        h1 {
            color: #14243e;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #7b8492;
            margin-bottom: 25px;
        }

        .card {
            background: white;
            padding: 25px;
            border-radius: 13px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            overflow-x: auto;
        }

        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }

        .search {
            padding: 12px 15px;
            border: 1px solid #d8dce3;
            border-radius: 7px;
            width: 280px;
            max-width: 100%;
            font-size: 14px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 850px;
        }

        th {
            background: #14243e;
            color: white;
            padding: 14px;
            text-align: left;
            font-size: 13px;
        }

        td {
            padding: 14px;
            border-bottom: 1px solid #edf0f4;
            font-size: 14px;
        }

        tr:hover {
            background: #f8f9fc;
        }

        .status {
            display: inline-block;
            padding: 6px 11px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .active {
            background: #e3f6eb;
            color: #21834b;
        }

        .blocked {
            background: #fdeaea;
            color: #c04444;
        }

        .action-btn {
            border: none;
            border-radius: 6px;
            padding: 8px 12px;
            cursor: pointer;
            font-weight: 600;
        }

        .block-btn {
            background: #fdeaea;
            color: #c04444;
        }

        .unblock-btn {
            background: #e3f6eb;
            color: #21834b;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #7b8492;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .back {
            display: inline-block;
            margin-top: 25px;
            color: #3566a5;
            text-decoration: none;
            font-weight: 600;
        }

        @media(max-width: 600px) {
            .card {
                padding: 15px;
            }

            .search {
                width: 100%;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">📚 LIBRA</div>
    <a href="admin-dashboard.jsp">← Dashboard</a>
</header>

<main>

    <h1>Manage Students</h1>

    <p class="subtitle">
        View registered students and manage their account status.
    </p>

    <section class="card">

        <% if (errorMessage != null) { %>
            <div class="error">
                <%= escapeHtml(errorMessage) %>
            </div>
        <% } %>

        <div class="toolbar">
            <h2>Student Records</h2>

            <input type="text"
                   id="studentSearch"
                   class="search"
                   placeholder="Search students...">
        </div>

        <table id="studentsTable">

            <thead>
                <tr>
                    <th>User ID</th>
                    <th>Full Name</th>
                    <th>Email</th>
                    <th>Student ID</th>
                    <th>Phone</th>
                    <th>Registered On</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <% if (students == null || students.isEmpty()) { %>

                    <tr>
                        <td colspan="8" class="empty">
                            No registered students found.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> student : students) {

                        String status = String.valueOf(
                                student.get("accountStatus"));

                        boolean active = "ACTIVE".equals(status);
                    %>

                        <tr>

                            <td><%= escapeHtml(student.get("userId")) %></td>

                            <td>
                                <strong>
                                    <%= escapeHtml(student.get("fullName")) %>
                                </strong>
                            </td>

                            <td><%= escapeHtml(student.get("email")) %></td>

                            <td><%= escapeHtml(student.get("studentId")) %></td>

                            <td><%= escapeHtml(student.get("phone")) %></td>

                            <td><%= escapeHtml(student.get("createdAt")) %></td>

                            <td>
                                <span class="status <%= active ? "active" : "blocked" %>">
                                    <%= escapeHtml(status) %>
                                </span>
                            </td>

                            <td>

                                <form action="<%= request.getContextPath() %>/admin/update-student-status"
                                      method="post"
                                      style="display:inline;"
                                      onsubmit="return confirm('Are you sure you want to change this student account status?');">

                                    <input type="hidden"
                                           name="userId"
                                           value="<%= escapeHtml(student.get("userId")) %>">

                                    <input type="hidden"
                                           name="status"
                                           value="<%= active ? "BLOCKED" : "ACTIVE" %>">

                                    <button type="submit"
                                            class="action-btn <%= active ? "block-btn" : "unblock-btn" %>">

                                        <%= active ? "Block" : "Unblock" %>

                                    </button>

                                </form>

                            </td>

                        </tr>

                    <% } %>

                <% } %>

            </tbody>

        </table>

    </section>

    <a href="admin-dashboard.jsp" class="back">
        ← Back to Dashboard
    </a>

</main>

<script>
    const searchInput = document.getElementById("studentSearch");

    searchInput.addEventListener("input", function () {

        const filter = this.value.toLowerCase();

        const rows = document.querySelectorAll(
            "#studentsTable tbody tr"
        );

        rows.forEach(function (row) {

            row.style.display =
                row.innerText.toLowerCase().includes(filter)
                    ? ""
                    : "none";

        });
    });
</script>

</body>
</html>
