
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
    if (session.getAttribute("userId") == null
            || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (request.getAttribute("issuedBooks") == null
            && request.getAttribute("loadError") == null) {
        response.sendRedirect(request.getContextPath() + "/admin/returns");
        return;
    }

    List<Map<String, Object>> issuedBooks =
            (List<Map<String, Object>>) request.getAttribute("issuedBooks");

    String loadError = (String) request.getAttribute("loadError");
    String result = request.getParameter("result");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Returns | Libra</title>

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
            max-width: 1250px;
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
            min-width: 1050px;
            border-collapse: collapse;
        }

        th, td {
            padding: 15px 12px;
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

        .return-btn {
            background: #d6a849;
            color: #101d3a;
            padding: 9px 14px;
            border: none;
            border-radius: 6px;
            font-weight: bold;
            cursor: pointer;
        }

        .return-btn:hover {
            background: #c39432;
        }

        .empty {
            text-align: center;
            color: #888;
            padding: 35px;
        }

        .message {
            padding: 14px;
            border-radius: 7px;
            margin-bottom: 20px;
        }

        .success {
            background: #e3f6eb;
            color: #21834b;
        }

        .error {
            background: #fdeaea;
            color: #c04444;
        }

        .fine-note {
            color: #777;
            font-size: 12px;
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
    <h2>LIBRA | Admin Panel</h2>
</header>

<div class="container">

    <div class="top-section">
        <div>
            <h1>Book Returns</h1>
            <p class="subtitle">
                Manage issued books and process student returns.
            </p>
        </div>

        <a href="admin-dashboard.jsp" class="back-btn">
            Back to Dashboard
        </a>
    </div>

    <% if ("success".equals(result)) { %>
        <div class="message success">
            Book returned successfully! Available quantity has been updated.
        </div>
    <% } %>

    <% if ("already-returned".equals(error)) { %>
        <div class="message error">
            This book has already been returned.
        </div>
    <% } else if ("not-found".equals(error)) { %>
        <div class="message error">
            The borrowing transaction was not found.
        </div>
    <% } else if ("invalid".equals(error)) { %>
        <div class="message error">
            Invalid transaction ID.
        </div>
    <% } else if ("database".equals(error)) { %>
        <div class="message error">
            Database error. Please try again.
        </div>
    <% } %>

    <% if (loadError != null) { %>
        <div class="message error">
            <%= escapeHtml(loadError) %>
        </div>
    <% } %>

    <div class="search-box">
        <input type="text"
               id="searchInput"
               placeholder="Search by Student ID, Book ID or Book Title..."
               oninput="searchReturns()">
    </div>

    <div class="table-container">

        <table id="returnsTable">

            <thead>
                <tr>
                    <th>Transaction ID</th>
                    <th>Student ID</th>
                    <th>Student Name</th>
                    <th>Book ID</th>
                    <th>Book Title</th>
                    <th>Issue Date</th>
                    <th>Due Date</th>
                    <th>Fine (₹)</th>
                    <th>Action</th>
                </tr>
            </thead>

            <tbody>

                <% if (issuedBooks == null || issuedBooks.isEmpty()) { %>

                    <tr>
                        <td colspan="9" class="empty">
                            No issued books to display yet.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (Map<String, Object> book : issuedBooks) { %>

                        <tr>

                            <td><%= escapeHtml(book.get("transactionId")) %></td>

                            <td><%= escapeHtml(book.get("studentId")) %></td>

                            <td><%= escapeHtml(book.get("studentName")) %></td>

                            <td><%= escapeHtml(book.get("bookId")) %></td>

                            <td><strong>
                                <%= escapeHtml(book.get("bookTitle")) %>
                            </strong></td>

                            <td><%= escapeHtml(book.get("issueDate")) %></td>

                            <td><%= escapeHtml(book.get("dueDate")) %></td>

                            <td>
                                <span class="fine-note">
                                    Not calculated
                                </span>
                            </td>

                            <td>
                                <form action="<%= request.getContextPath() %>/admin/returns"
                                      method="post"
                                      onsubmit="return confirm('Are you sure you want to mark this book as returned?');">

                                    <input type="hidden"
                                           name="transactionId"
                                           value="<%= escapeHtml(book.get("transactionId")) %>">

                                    <button type="submit" class="return-btn">
                                        Return Book
                                    </button>

                                </form>
                            </td>

                        </tr>

                    <% } %>

                <% } %>

            </tbody>

        </table>

    </div>

</div>

<script>
    function searchReturns() {
        const input = document.getElementById("searchInput")
            .value.toLowerCase();

        const rows = document.querySelectorAll(
            "#returnsTable tbody tr"
        );

        rows.forEach(function(row) {
            row.style.display =
                row.innerText.toLowerCase().includes(input) ? "" : "none";
        });
    }
</script>

</body>
</html>
