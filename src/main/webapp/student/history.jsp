
<%@ page contentType="text/html;charset=UTF-8" language="java"
    import="java.util.List,java.util.Map" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "—";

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

    if (request.getAttribute("borrowingHistory") == null
            && request.getAttribute("loadError") == null) {

        response.sendRedirect(
                request.getContextPath() + "/student/borrowing-history");
        return;
    }

    List<Map<String, Object>> borrowingHistory =
            (List<Map<String, Object>>) request.getAttribute("borrowingHistory");

    String loadError = (String) request.getAttribute("loadError");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Borrowing History | Libra</title>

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
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .top-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 25px;
        }

        h1 {
            color: #101d3a;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #777;
        }

        .back-btn {
            background: #101d3a;
            color: white;
            padding: 12px 20px;
            border-radius: 7px;
            text-decoration: none;
        }

        .search-box, .table-container {
            background: white;
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
        }

        .search-box input {
            width: 100%;
            padding: 14px;
            border: 1px solid #d5dbea;
            border-radius: 7px;
            font-size: 15px;
        }

        .table-container {
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 850px;
            border-collapse: collapse;
        }

        th, td {
            padding: 16px 12px;
            text-align: left;
            border-bottom: 1px solid #edf0f5;
        }

        th {
            background: #101d3a;
            color: white;
        }

        tr:hover {
            background: #f8f9fc;
        }

        .status {
            display: inline-block;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .returned {
            background: #e5f7ed;
            color: #21864c;
        }

        .issued {
            background: #fff3d8;
            color: #946515;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        @media(max-width: 600px) {
            .top-section {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<header>
    <h2>LIBRA | Student Portal</h2>
</header>

<div class="container">

    <div class="top-section">
        <div>
            <h1>Borrowing History</h1>
            <p class="subtitle">
                View all your previously borrowed and returned books.
            </p>
        </div>

        <a href="student-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if (loadError != null) { %>
        <div class="error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="search-box">
        <input type="text"
               id="searchInput"
               placeholder="Search by book title or transaction ID..."
               oninput="searchHistory()">
    </div>

    <div class="table-container">

        <table id="historyTable">

            <thead>
                <tr>
                    <th>Transaction ID</th>
                    <th>Book Title</th>
                    <th>Author</th>
                    <th>Issue Date</th>
                    <th>Return Date</th>
                    <th>Status</th>
                </tr>
            </thead>

            <tbody>

                <% if (borrowingHistory == null || borrowingHistory.isEmpty()) { %>

                    <tr>
                        <td colspan="6" class="empty">
                            Your borrowing history will appear here.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> record : borrowingHistory) {

                        String status = String.valueOf(record.get("status"));

                        String statusClass =
                                "RETURNED".equals(status) ? "returned" : "issued";
                    %>

                        <tr>

                            <td>
                                <%= escapeHtml(record.get("transactionId")) %>
                            </td>

                            <td>
                                <strong>
                                    <%= escapeHtml(record.get("bookTitle")) %>
                                </strong>
                            </td>

                            <td>
                                <%= escapeHtml(record.get("author")) %>
                            </td>

                            <td>
                                <%= escapeHtml(record.get("issueDate")) %>
                            </td>

                            <td>
                                <%= escapeHtml(record.get("returnDate")) %>
                            </td>

                            <td>
                                <span class="status <%= statusClass %>">
                                    <%= escapeHtml(status) %>
                                </span>
                            </td>

                        </tr>

                    <% } %>

                <% } %>

            </tbody>

        </table>

    </div>

</div>

<script>
    function searchHistory() {

        const input = document.getElementById("searchInput")
            .value.toLowerCase();

        const rows = document.querySelectorAll(
            "#historyTable tbody tr"
        );

        rows.forEach(function(row) {

            row.style.display =
                row.innerText.toLowerCase().includes(input) ? "" : "none";

        });
    }
</script>

</body>
</html>
